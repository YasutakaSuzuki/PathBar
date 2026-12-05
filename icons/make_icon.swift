// SF Symbols の「フォルダ」と「矢印」で macOS 風のアプリアイコン（.iconset）を描く
// 使い方: swift make_icon.swift <デザイン> <記号名> <色1> <色2> <出力.iconset> [記号の色]
//   デザイン: cutout   … 白いフォルダを大きく描き、中に矢印を背景色で抜く
//             bigarrow … うすいフォルダの上に、白い太い矢印を大きく重ねる
//             badge    … 白いフォルダの右下に、大きな丸と矢印を重ねる
//   色は 16進数（例 3B82F6）。色1→色2 の縦グラデーションが背景になる。
//   記号の色を省略すると色2（cutout・badge）か白（bigarrow）になる。
import AppKit

let args = CommandLine.arguments
guard args.count >= 6 else {
    print("usage: make_icon.swift <cutout|bigarrow|badge> <arrowSymbol> <hex1> <hex2> <out.iconset>")
    exit(1)
}
let style = args[1]
let arrowName = args[2]
let top = color(args[3])
let bottom = color(args[4])
let outDir = URL(fileURLWithPath: args[5])
let symbolColor: NSColor? = args.count >= 7 ? color(args[6]) : nil

func color(_ hex: String) -> NSColor {
    let v = UInt32(hex, radix: 16) ?? 0
    return NSColor(srgbRed: CGFloat((v >> 16) & 0xff) / 255,
                   green: CGFloat((v >> 8) & 0xff) / 255,
                   blue: CGFloat(v & 0xff) / 255, alpha: 1)
}

func symbol(_ name: String, color: NSColor, weight: NSFont.Weight = .semibold) -> NSImage {
    guard let base = NSImage(systemSymbolName: name, accessibilityDescription: nil) else {
        print("記号が見つかりません: \(name)"); exit(1)
    }
    let config = NSImage.SymbolConfiguration(pointSize: 512, weight: weight)
        .applying(.init(paletteColors: [color]))
    return base.withSymbolConfiguration(config)!
}

// 記号を、指定した四角の中に縦横比を保って中央に収め、実際に描いた四角を返す
@discardableResult
func draw(_ img: NSImage, in box: NSRect, alpha: CGFloat = 1) -> NSRect {
    let s = img.size
    let scale = min(box.width / s.width, box.height / s.height)
    let w = s.width * scale, h = s.height * scale
    let r = NSRect(x: box.midX - w / 2, y: box.midY - h / 2, width: w, height: h)
    img.draw(in: r, from: .zero, operation: .sourceOver, fraction: alpha)
    return r
}

// フォルダの形を描く（縦横比 5:4、左上につまみ）。本体部分の四角を返す
@discardableResult
func drawFolder(in box: NSRect, color: NSColor, alpha: CGFloat = 1) -> NSRect {
    var w = box.width, h = w * 0.8
    if h > box.height { h = box.height; w = h / 0.8 }
    let r = NSRect(x: box.midX - w / 2, y: box.midY - h / 2, width: w, height: h)
    let rad = h * 0.12
    let tab = NSRect(x: r.minX, y: r.maxY - h * 0.3, width: w * 0.44, height: h * 0.3)
    let body = NSRect(x: r.minX, y: r.minY, width: w, height: h * 0.84)
    let p = NSBezierPath(roundedRect: tab, xRadius: rad * 0.8, yRadius: rad * 0.8)
    p.append(NSBezierPath(roundedRect: body, xRadius: rad, yRadius: rad))
    p.windingRule = .nonZero
    color.withAlphaComponent(alpha).setFill()
    p.fill()
    return body
}

func square(center c: NSPoint, size d: CGFloat) -> NSRect {
    NSRect(x: c.x - d / 2, y: c.y - d / 2, width: d, height: d)
}

// 地図の現在地ピン（しずく形に白い丸の穴）。box の高さいっぱいに描く
func drawPin(in box: NSRect, color: NSColor, hole: NSColor) {
    let h = box.height
    let r = h * 0.31
    let c = NSPoint(x: box.midX, y: box.maxY - r)
    let tip = NSPoint(x: box.midX, y: box.minY)
    let d = c.y - tip.y
    let a = acos(r / d) * 180 / .pi           // 先端から円への接線の角度
    let p = NSBezierPath()
    p.move(to: tip)
    p.appendArc(withCenter: c, radius: r, startAngle: -90 + a, endAngle: 270 - a, clockwise: false)
    p.close()
    color.setFill(); p.fill()
    let hr = r * 0.42
    hole.setFill()
    NSBezierPath(ovalIn: NSRect(x: c.x - hr, y: c.y - hr, width: hr * 2, height: hr * 2)).fill()
}

func render(px: Int) -> Data {
    let S = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current!.imageInterpolation = .high

    // 背景：macOS のアイコン枠に合わせた角丸の四角
    let inset = S * 0.09
    let bg = NSRect(x: inset, y: inset, width: S - inset * 2, height: S - inset * 2)
    let path = NSBezierPath(roundedRect: bg, xRadius: bg.width * 0.225, yRadius: bg.width * 0.225)
    NSGradient(starting: top, ending: bottom)!.draw(in: path, angle: -90)

    let W = bg.width
    switch style {
    case "cutout":
        let body = drawFolder(in: bg.insetBy(dx: W * 0.13, dy: W * 0.13), color: .white)
        var c = NSPoint(x: body.midX, y: body.midY - body.height * 0.02)
        // 三角形は重心が片寄って見えるので、見た目の中心に寄せる
        if arrowName.hasPrefix("arrowtriangle.right") { c.x += body.width * 0.03 }
        if arrowName.hasPrefix("arrowtriangle.down") { c.y -= body.height * 0.04 }
        if arrowName == "pin" {
            // ピンは縦長なので本体の高さに合わせ、少し上にはみ出させて目立たせる
            let ph = body.height * 0.86
            drawPin(in: NSRect(x: c.x - ph / 2, y: body.minY + body.height * 0.1, width: ph, height: ph),
                    color: symbolColor ?? bottom, hole: .white)
        } else {
            draw(symbol(arrowName, color: symbolColor ?? bottom, weight: .black), in: square(center: c, size: body.height * 0.8))
        }

    case "bigarrow":
        let body = drawFolder(in: bg.insetBy(dx: W * 0.08, dy: W * 0.08), color: .white, alpha: 0.3)
        let c = NSPoint(x: body.midX, y: body.midY)
        draw(symbol(arrowName, color: .white, weight: .black), in: square(center: c, size: W * 0.52))

    case "badge":
        let folderBox = NSRect(x: bg.minX + W * 0.08, y: bg.minY + W * 0.36, width: W * 0.68, height: W * 0.55)
        drawFolder(in: folderBox, color: .white)
        let d = W * 0.6
        let circle = NSRect(x: bg.maxX - d - W * 0.05, y: bg.minY + W * 0.05, width: d, height: d)
        NSGraphicsContext.saveGraphicsState()
        let sh = NSShadow()
        sh.shadowColor = NSColor.black.withAlphaComponent(0.25)
        sh.shadowBlurRadius = S * 0.02
        sh.set()
        NSColor.white.setFill(); NSBezierPath(ovalIn: circle).fill()
        NSGraphicsContext.restoreGraphicsState()
        draw(symbol(arrowName, color: bottom, weight: .black), in: circle.insetBy(dx: d * 0.2, dy: d * 0.2))

    default:
        print("デザイン名が違います: \(style)"); exit(1)
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

try? FileManager.default.removeItem(at: outDir)
try! FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        try! render(px: base * scale).write(to: outDir.appendingPathComponent(name))
    }
}
print("✓ \(outDir.path)")
