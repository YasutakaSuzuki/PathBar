#!/bin/zsh
# Path Bar をビルドする
#
#   ./build.sh           … 自分用。署名は簡易（ad-hoc）で、~/Applications/Finderツール にインストール
#   ./build.sh release   … 配布用。Developer ID で署名し、dmg を作って公証（notarize）する
#
# 配布用の公証には、最初に一度だけ次を自分で実行して、Apple ID の情報をキーチェーンに保存しておく:
#   xcrun notarytool store-credentials "morg-notary" --apple-id <Apple ID> --team-id <チームID>
#   （App 用パスワードを聞かれるので入力する。https://account.apple.com で作れる）
set -euo pipefail
cd "$(dirname "$0")"

NAME="Path Bar"                       # アプリ名（ツールバーのボタンの下にも出る）
EXE="PathBar"                         # 実行ファイル名・src 内のフォルダ名
BUNDLE_ID="com.yasutakasuzuki.PathBar"
VERSION="1.0.0"
BUILD_NUMBER="1"
MIN_MACOS="13.0"
NOTARY_PROFILE="morg-notary"
SIGN_ID="Developer ID Application"    # キーチェーンにある Developer ID 証明書

MODE=${1:-dev}
ICONS=dist/icons
APP="dist/$NAME.app"
mkdir -p "$ICONS"

# --- アイコン（青い背景に白いフォルダ、中に赤い現在地ピン） ---
swift icons/make_icon.swift cutout pin 3B82F6 1D4ED8 "$ICONS/pathbar.iconset" EF4444 >/dev/null
iconutil -c icns -o "$ICONS/pathbar.icns" "$ICONS/pathbar.iconset"

# --- アプリを組み立てる（Intel と Apple シリコンの両方で動く universal） ---
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos$MIN_MACOS" -o "dist/$EXE-$arch" src/Shared/*.swift "src/$EXE/main.swift"
done
lipo -create -output "$APP/Contents/MacOS/$EXE" "dist/$EXE-arm64" "dist/$EXE-x86_64"
rm -f "dist/$EXE-arm64" "dist/$EXE-x86_64"
cp "$ICONS/pathbar.icns" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$EXE</string>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$BUILD_NUMBER</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>LSMinimumSystemVersion</key><string>$MIN_MACOS</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
  <key>NSHumanReadableCopyright</key><string>© 2026 Yasutaka Suzuki</string>
  <!-- 実行中にDockにアイコンを出さない -->
  <key>LSUIElement</key><true/>
  <!-- Finder を操作する許可を求めるときの説明 -->
  <key>NSAppleEventsUsageDescription</key><string>Path Bar reads the path of the open Finder folder and navigates Finder to a path.</string>
</dict>
</plist>
PLIST

if [[ "$MODE" != "release" ]]; then
  # ---------- 自分用 ----------
  codesign --force -s - "$APP" 2>/dev/null
  DEST="$HOME/Applications/Finderツール"
  mkdir -p "$DEST"
  rm -rf "$DEST/$NAME.app"
  cp -R "$APP" "$DEST/"
  touch "$DEST/$NAME.app"   # Finderにアイコンを読み直させる
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST/$NAME.app"
  # 以前の名前のアプリを片付ける
  rm -rf "$DEST/Path.app" "$DEST/パスをコピー.app" "$DEST/パスへ移動.app"
  echo "✓ $DEST/$NAME.app"
  exit 0
fi

# ---------- 配布用 ----------
# 1. Developer ID で署名（Hardened Runtime・タイムスタンプ付き。公証に必要）
codesign --force --options runtime --timestamp --entitlements entitlements.plist -s "$SIGN_ID" "$APP"
codesign --verify --strict --verbose=2 "$APP"
echo "✓ 署名しました"

# 2. dmg を作る（アプリ・アプリケーションフォルダへのリンク・使い方）
STAGE=dist/dmg
DMG="release/PathBar-$VERSION.dmg"
rm -rf "$STAGE"; mkdir -p "$STAGE" release
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
cp "distribution/README.txt" "$STAGE/README - 使い方.txt"
rm -f "$DMG"
hdiutil create -volname "$NAME $VERSION" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
codesign --force --timestamp -s "$SIGN_ID" "$DMG"
rm -rf "$STAGE"
echo "✓ $DMG を作りました"

# 3. 公証（Apple のチェックを受ける）して、結果を dmg に付ける
if ! xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
  echo
  echo "公証用の情報がキーチェーンにありません。最初に一度だけ、次を実行してください:"
  echo "  xcrun notarytool store-credentials \"$NOTARY_PROFILE\" --apple-id <Apple ID> --team-id <チームID>"
  echo "そのあと、もう一度 ./build.sh release を実行してください。"
  exit 1
fi
xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"
spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG"
echo "✓ 公証済み: $DMG"
