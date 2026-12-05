// Path Bar の説明用スクショを作る（2880×1800、Mac App Store の大きさ）
//   swift screenshots/make_screenshots.swift
// captures/<言語>/ にある本物の画面（Finder のウインドウ・入力欄）に、説明文と印を重ねて、
// screenshots/ja/ と screenshots/en/ に書き出す。
import AppKit

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let W: CGFloat = 2880, H: CGFloat = 1800

func img(_ url: URL) -> NSImage {
    guard let rep = NSImageRep(contentsOf: url) else { fatalError(url.path) }
    let i = NSImage(size: NSSize(width: rep.pixelsWide, height: rep.pixelsHigh)); i.addRepresentation(rep); return i
}
// 上から height だけ残して切る（英語版で、日本語のパスバー・ステータスバーを外すため）
func keepTop(_ i: NSImage, _ height: CGFloat) -> NSImage {
    let out = NSImage(size: NSSize(width: i.size.width, height: height))
    out.lockFocus()
    i.draw(at: .zero, from: NSRect(x: 0, y: i.size.height - height, width: i.size.width, height: height), operation: .copy, fraction: 1)
    out.unlockFocus()
    return out
}
let appIcon = NSImage(contentsOf: root.deletingLastPathComponent().appendingPathComponent("dist/icons/pathbar.icns"))!

// ツールバーの Path Bar ボタンの中心（ウインドウ画像の中の位置、上から測る）
let buttonInWindow = CGPoint(x: 861, y: 52)

func color(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
}
let accent = color(0xFACC15)   // 印の黄色

// 上から測った座標で描くための変換
func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect { NSRect(x: x, y: H - y - h, width: w, height: h) }

func font(_ size: CGFloat, _ weight: NSFont.Weight = .regular) -> NSFont { .systemFont(ofSize: size, weight: weight) }
func mono(_ size: CGFloat) -> NSFont { .monospacedSystemFont(ofSize: size, weight: .medium) }

@discardableResult
func text(_ s: String, _ f: NSFont, _ c: NSColor, x: CGFloat, y: CGFloat, center: Bool = false) -> NSSize {
    let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c])
    let size = a.size()
    a.draw(at: NSPoint(x: center ? x - size.width / 2 : x, y: H - y - size.height))
    return size
}
func textSize(_ s: String, _ f: NSFont) -> NSSize { NSAttributedString(string: s, attributes: [.font: f]).size() }

func withShadow(blur: CGFloat, y: CGFloat, alpha: CGFloat, _ body: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let s = NSShadow(); s.shadowBlurRadius = blur; s.shadowOffset = NSSize(width: 0, height: -y)
    s.shadowColor = NSColor.black.withAlphaComponent(alpha); s.set()
    body()
    NSGraphicsContext.restoreGraphicsState()
}

func background() {
    NSGradient(colors: [color(0x0B1430), color(0x173A8C), color(0x2563EB)], atLocations: [0, 0.6, 1], colorSpace: .sRGB)!
        .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -60)
}

// Finder のウインドウ（角丸・影付き）を置き、左上の位置を返す
func window(_ i: NSImage, x: CGFloat, y: CGFloat) -> CGPoint {
    withShadow(blur: 70, y: 30, alpha: 0.55) {
        let rect = r(x, y, i.size.width, i.size.height)
        let path = NSBezierPath(roundedRect: rect, xRadius: 30, yRadius: 30)
        NSGraphicsContext.saveGraphicsState(); path.addClip()
        i.draw(in: rect); NSGraphicsContext.restoreGraphicsState()
        color(0xFFFFFF, 0.18).setStroke(); path.lineWidth = 2; path.stroke()
    }
    return CGPoint(x: x, y: y)
}

// キー（⇧ ⌘ クリック）を並べる。全体の幅を返す
func keys(_ items: [String], x: CGFloat, y: CGFloat, size: CGFloat = 46, dryRun: Bool = false) -> CGFloat {
    var cx = x
    let h = size * 1.9
    for (n, k) in items.enumerated() {
        if n > 0 {
            let p = textSize("+", font(size, .semibold))
            if !dryRun { text("+", font(size, .semibold), color(0xFFFFFF, 0.75), x: cx + 18, y: y + (h - p.height) / 2) }
            cx += p.width + 36
        }
        let f = font(size, .semibold)
        let t = textSize(k, f)
        let w = max(h, t.width + size * 1.1)
        if !dryRun {
            withShadow(blur: 10, y: 5, alpha: 0.35) {
                let p = NSBezierPath(roundedRect: r(cx, y, w, h), xRadius: size * 0.36, yRadius: size * 0.36)
                color(0xF8FAFC).setFill(); p.fill()
            }
            text(k, f, color(0x0F172A), x: cx + w / 2, y: y + (h - t.height) / 2, center: true)
        }
        cx += w
    }
    return cx - x
}

// ボタンを囲む黄色の輪と、押しているマウスポインタ
func markButton(at p: CGPoint) {
    withShadow(blur: 16, y: 4, alpha: 0.5) {
        let c = NSBezierPath(ovalIn: r(p.x - 50, p.y - 50, 100, 100))
        accent.setStroke(); c.lineWidth = 9; c.stroke()
    }
    // マウスポインタ（白い縁取りの黒い矢印）
    let k: CGFloat = 3.2
    let pts: [(CGFloat, CGFloat)] = [(0, 0), (0, 16), (3.6, 12.6), (6.2, 18.4), (8.6, 17.4), (6.0, 11.8), (11, 11.4)]
    let arrow = NSBezierPath()
    for (n, q) in pts.enumerated() {
        let pt = NSPoint(x: p.x + 14 + q.0 * k, y: H - (p.y + 16 + q.1 * k))
        if n == 0 { arrow.move(to: pt) } else { arrow.line(to: pt) }
    }
    arrow.close(); arrow.lineJoinStyle = .round
    withShadow(blur: 10, y: 5, alpha: 0.5) { NSColor.white.setFill(); arrow.fill() }
    NSColor.white.setStroke(); arrow.lineWidth = 7; arrow.stroke()
    NSColor.black.setFill(); arrow.fill()
}

// 「Copied」（アプリが出すものと同じ見た目）
func hud(_ s: String, centerX: CGFloat, y: CGFloat) {
    let f = font(40, .semibold)
    let t = textSize(s, f)
    let w = t.width + 96, h = t.height + 42
    withShadow(blur: 40, y: 14, alpha: 0.5) {
        let p = NSBezierPath(roundedRect: r(centerX - w / 2, y, w, h), xRadius: 24, yRadius: 24)
        color(0x2B2B2E, 0.94).setFill(); p.fill()
        color(0xFFFFFF, 0.16).setStroke(); p.lineWidth = 2; p.stroke()
    }
    text(s, f, .white, x: centerX, y: y + 21, center: true)
}

// クリップボードの中身を示す白い札
func clipboard(_ path: String, label: String, centerX: CGFloat, y: CGFloat) {
    let lf = font(30, .semibold), pf = mono(40)
    let symbol = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: nil)!
        .withSymbolConfiguration(.init(pointSize: 40, weight: .semibold))!
    let lt = textSize(label, lf), pt = textSize(path, pf)
    let w = 56 + 56 + 24 + max(lt.width, pt.width) + 56
    let h: CGFloat = 156
    let x = centerX - w / 2
    withShadow(blur: 40, y: 16, alpha: 0.45) {
        let p = NSBezierPath(roundedRect: r(x, y, w, h), xRadius: 32, yRadius: 32)
        color(0xFFFFFF).setFill(); p.fill()
    }
    let tinted = NSImage(size: symbol.size, flipped: false) { rect in
        symbol.draw(in: rect); color(0x2563EB).set(); rect.fill(using: .sourceAtop); return true
    }
    tinted.draw(in: r(x + 56, y + (h - 64) / 2, 64 * symbol.size.width / symbol.size.height, 64))
    text(label, lf, color(0x64748B), x: x + 56 + 56 + 24 + 8, y: y + 26)
    text(path, pf, color(0x0F172A), x: x + 56 + 56 + 24 + 8, y: y + 70)
}

// 上の見出し：キー・大きな見出し・説明
func header(keys k: [String], title: String, sub: String) {
    let kw = keys(k, x: 0, y: 0, dryRun: true)
    _ = keys(k, x: (W - kw) / 2, y: 110)
    text(title, font(104, .bold), .white, x: W / 2, y: 250, center: true)
    text(sub, font(46, .medium), color(0xFFFFFF, 0.78), x: W / 2, y: 400, center: true)
}

func render(_ out: URL, _ draw: () -> Void) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current?.imageInterpolation = .high
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: out)
    print("✓", out.path)
}

// 言語ごとの文言と配置
struct Lang {
    let code: String
    let cropBottomBars: Bool                // Finder の下のバーを切るか
    let click, clipboardLabel: String
    let tagline, tagline2, placeHint: String
    let copyTitle, copySub, goTitle, goSub, typeTitle, typeSub: String
    let rootPath, goPath: String
    let hudY, clipCopyY, clipGoY: CGFloat   // ウインドウの上端から測る
}
let langs = [
    Lang(code: "ja", cropBottomBars: false, click: "クリック", clipboardLabel: "クリップボード",
         tagline: "Finder に、アドレスバーのような操作を。",
         tagline2: "ツールバーのボタン1つで、パスのコピーと移動ができます。",
         placeHint: "ボタンは、⌘ を押しながら Path Bar を Finder のツールバーへドラッグして置きます。",
         copyTitle: "いまのフォルダのパスをコピー", copySub: "Finder のツールバーのボタンを押すだけ。画面に「Copied」と出ます。",
         goTitle: "コピーしたパスへ移動", goSub: "フォルダならそのまま開き、ファイルなら場所を開いて選択します。",
         typeTitle: "パスを入力して移動", typeSub: "行きたい場所のパスを入れて Return。esc で閉じます。",
         rootPath: "/Users/Shared/Path Bar Demo/プロジェクト", goPath: "/Users/Shared/Path Bar Demo/プロジェクト/資料/見積",
         hudY: 300, clipCopyY: 640, clipGoY: 470),
    Lang(code: "en", cropBottomBars: true, click: "Click", clipboardLabel: "Clipboard",
         tagline: "An address bar for Finder.",
         tagline2: "One toolbar button to copy a path, and to go to one.",
         placeHint: "To add the button, hold ⌘ and drag Path Bar onto the Finder toolbar.",
         copyTitle: "Copy the current folder’s path", copySub: "Just click the button in the Finder toolbar. “Copied” appears on screen.",
         goTitle: "Go to the copied path", goSub: "Opens a folder, or shows a file selected in its folder.",
         typeTitle: "Type a path and go", typeSub: "Enter a path and press Return. Press Esc to close.",
         rootPath: "/Users/Shared/Path Bar Demo/Projects", goPath: "/Users/Shared/Path Bar Demo/Projects/Docs/Quotes",
         hudY: 430, clipCopyY: 600, clipGoY: 470),
]

for L in langs {
    let caps = root.appendingPathComponent("captures/\(L.code)")
    let outDir = root.appendingPathComponent(L.code)
    try! FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
    func finder(_ name: String) -> NSImage {
        let i = img(caps.appendingPathComponent(name))
        return L.cropBottomBars ? keepTop(i, 842) : i   // 842 = パスバーの上の線まで
    }
    let finderRoot = finder("finder_root.png")
    let finderGo = finder("finder_go.png")
    let prompt = img(caps.appendingPathComponent("prompt.png"))
    let winX = (W - finderRoot.size.width) / 2
    let winY: CGFloat = 560 + (960 - finderRoot.size.height) / 2
    func save(_ name: String, _ draw: () -> Void) { render(outDir.appendingPathComponent(name), draw) }

    // 1. 概要
    save("01_overview.png") {
        background()
        withShadow(blur: 50, y: 20, alpha: 0.5) { appIcon.draw(in: r(300, 190, 420, 420)) }
        text("Path Bar", font(140, .bold), .white, x: 800, y: 210)
        text(L.tagline, font(60, .semibold), color(0xFFFFFF, 0.85), x: 806, y: 400)
        text(L.tagline2, font(44, .medium), color(0xFFFFFF, 0.65), x: 806, y: 500)

        let rows: [([String], String)] = [
            ([L.click], L.copyTitle),
            (["⇧", L.click], L.goTitle),
            (["⌘", "⇧", L.click], L.typeTitle),
        ]
        let top: CGFloat = 800, step: CGFloat = 230
        let panel = NSBezierPath(roundedRect: r(300, top - 70, 2280, step * 3 + 60), xRadius: 48, yRadius: 48)
        color(0xFFFFFF, 0.08).setFill(); panel.fill()
        color(0xFFFFFF, 0.14).setStroke(); panel.lineWidth = 2; panel.stroke()
        for (n, row) in rows.enumerated() {
            let y = top + CGFloat(n) * step
            _ = keys(row.0, x: 420, y: y, size: 50)
            text(row.1, font(66, .semibold), .white, x: 1160, y: y + 2)
            if n < rows.count - 1 {
                color(0xFFFFFF, 0.12).setFill(); NSBezierPath(rect: r(420, y + step - 50, 2040, 2)).fill()
            }
        }
        text(L.placeHint, font(40, .medium), color(0xFFFFFF, 0.6), x: W / 2, y: 1560, center: true)
    }

    // 2. クリック → コピー
    save("02_copy.png") {
        background()
        header(keys: [L.click], title: L.copyTitle, sub: L.copySub)
        let o = window(finderRoot, x: winX, y: winY)
        hud("Copied", centerX: o.x + 1430, y: o.y + L.hudY)
        clipboard(L.rootPath, label: L.clipboardLabel, centerX: W / 2, y: o.y + L.clipCopyY)
        markButton(at: CGPoint(x: o.x + buttonInWindow.x, y: o.y + buttonInWindow.y))
    }

    // 3. ⇧クリック → 移動
    save("03_go.png") {
        background()
        header(keys: ["⇧", L.click], title: L.goTitle, sub: L.goSub)
        let o = window(finderGo, x: winX, y: winY)
        clipboard(L.goPath, label: L.clipboardLabel, centerX: W / 2, y: o.y + L.clipGoY)
        markButton(at: CGPoint(x: o.x + buttonInWindow.x, y: o.y + buttonInWindow.y))
    }

    // 4. ⌘⇧クリック → 入力
    save("04_type.png") {
        background()
        header(keys: ["⌘", "⇧", L.click], title: L.typeTitle, sub: L.typeSub)
        let o = window(finderRoot, x: winX, y: winY)
        color(0x000000, 0.28).setFill()
        NSBezierPath(roundedRect: r(o.x, o.y, finderRoot.size.width, finderRoot.size.height), xRadius: 30, yRadius: 30).fill()
        // 入力欄の画像は影の余白を含む
        let ps = NSSize(width: prompt.size.width * 1.2, height: prompt.size.height * 1.2)
        prompt.draw(in: r((W - ps.width) / 2, o.y + 300, ps.width, ps.height))
        markButton(at: CGPoint(x: o.x + buttonInWindow.x, y: o.y + buttonInWindow.y))
    }
}
