# Path Bar

**An address bar for Finder.** One toolbar button to copy the path of the folder you are viewing, and to go to a path you paste.

[日本語はこちら](#日本語)

![Path Bar](screenshots/en/01_overview.png)

## Download

Get **PathBar-x.x.x.dmg** from [Releases](../../releases/latest). The app is signed with a Developer ID and notarized by Apple.

Requires macOS 13 Ventura or later (Apple silicon / Intel).

## Install

1. Open the dmg and drag **Path Bar** into the Applications folder.
2. Open the Applications folder in Finder.
3. Hold **⌘ (command)** and drag **Path Bar** onto the Finder toolbar.
4. The first time you click it, macOS asks whether Path Bar may control Finder. Click **Allow**.

## Usage

| Action | What it does |
|---|---|
| Click | Copies the path of the current folder. “Copied” appears on screen. |
| ⇧ Shift + click | Goes to the path on the clipboard. Opens a folder in the same window, or shows a file selected in its folder. |
| ⌘ Command + ⇧ Shift + click | Opens a box where you type a path. Return goes there, Esc closes the box. |

- Keep the keys held for a moment (about 0.2 s) after clicking.
- Option + click does nothing, because Finder uses it to close the window.
- Command + click alone is Finder’s gesture for moving toolbar buttons.

Paths can be written as `/Users/you/Documents`, `~/Documents`, `"/path/with spaces"`, `file:///Users/you`, or with Terminal-style escaped spaces (`\ `).

| | |
|---|---|
| ![Copy](screenshots/en/02_copy.png) | ![Go](screenshots/en/03_go.png) |
| ![Type a path](screenshots/en/04_type.png) | |

### If you denied the permission

System Settings › Privacy & Security › Automation › turn on **Finder** under **Path Bar**.

### Uninstall

Hold ⌘ and drag the button off the toolbar, then move Path Bar from the Applications folder to the Trash.

---

## 日本語

**Finder に、アドレスバーのような操作を。** ツールバーのボタン1つで、いま開いているフォルダのパスをコピーしたり、貼り付けたパスへ移動したりできます。

![Path Bar](screenshots/ja/01_overview.png)

### ダウンロード

[Releases](../../releases/latest) から **PathBar-x.x.x.dmg** をダウンロードしてください。Developer ID で署名し、Apple の公証（notarize）を受けています。

動作環境：macOS 13 Ventura 以降（Apple シリコン / Intel）

### インストール

1. dmg を開き、**Path Bar** を「アプリケーション」フォルダへドラッグします。
2. Finder で「アプリケーション」フォルダを開きます。
3. **⌘（command）** を押しながら、**Path Bar** を Finder のツールバーへドラッグします。
4. 初めてクリックしたときに「“Path Bar”が“Finder”を制御するアクセスを求めています」と出たら、**許可** を押します。

### 使い方

| 操作 | 動作 |
|---|---|
| クリック | いま開いているフォルダのパスをコピー。画面に「Copied」と出ます |
| ⇧ + クリック | コピーしてあるパスへ移動。フォルダなら今のウインドウで開き、ファイルなら場所を開いて選択します |
| ⌘ + ⇧ + クリック | パスを入力する欄を表示。Return で移動、esc で閉じます |

- キーは、クリックしてから一瞬（0.2 秒ほど）押したままにしてください。
- ⌥（option）+ クリックは、Finder がウインドウを閉じる操作なので何もしません。
- ⌘ だけのクリックは、Finder がボタンを動かす操作になります。

移動先には `/Users/you/Documents`、`~/Documents`、`"/空白 を含む/パス"`、`file:///Users/you`、ターミナル形式の `\ `（エスケープした空白）が使えます。

| | |
|---|---|
| ![コピー](screenshots/ja/02_copy.png) | ![移動](screenshots/ja/03_go.png) |
| ![入力](screenshots/ja/04_type.png) | |

#### 許可を取り消してしまったとき

システム設定 › プライバシーとセキュリティ › オートメーション › **Path Bar** の **Finder** をオンにしてください。

#### アンインストール

⌘ を押しながらツールバーのボタンを外へドラッグし、「アプリケーション」フォルダの Path Bar をゴミ箱に入れてください。

---

## ソースからビルドする / Building from source

Xcode のコマンドラインツールが必要です。

```bash
./build.sh            # 自分用：簡易署名で ~/Applications/Finderツール にインストール
./build.sh release    # 配布用：Developer ID で署名し、dmg を作って公証する
```

配布用の公証には、最初に一度だけ Apple ID の情報をキーチェーンに保存しておきます（App 用パスワードを聞かれます）。プロファイル名は `build.sh` の `NOTARY_PROFILE` です。

```bash
xcrun notarytool store-credentials "morg-notary" --apple-id <Apple ID> --team-id <チームID>
```

| ファイル | 内容 |
|---|---|
| `src/PathBar/main.swift` | クリックの種類ごとの動き |
| `src/Shared/Shared.swift` | Finder への命令、パスの整形、「Copied」表示 |
| `src/Shared/Prompt.swift` | 移動と入力欄 |
| `icons/make_icon.swift` | アイコンを描く（色や記号は `build.sh` で指定） |
| `screenshots/make_screenshots.swift` | 説明用スクショを作る（`swift screenshots/make_screenshots.swift`） |
| `distribution/README.txt` | dmg に入れる使い方 |

Finder への命令は AppleScript を経由せず Apple Event を直接送っているので、クリックから動き出すまでは 0.1 秒ほどです。

## License

[MIT](LICENSE) © 2026 Yasutaka Suzuki
