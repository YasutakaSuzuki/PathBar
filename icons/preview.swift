// アイコン案の比較画像を作る
// 使い方: swift preview.swift <出力.png> <ラベル>=<コピーの.iconset>,<移動の.iconset> ...
// 各案について、大きいサイズと、ツールバー相当の小さいサイズ（明るい背景・暗い背景）を並べる
import AppKit

let args = Array(CommandLine.arguments.dropFirst())
let out = args[0]
let rows: [(String, String, String)] = args.dropFirst().map {
    let kv = $0.split(separator: "=", maxSplits: 1).map(String.init)
    let sets = kv[1].split(separator: ",").map(String.init)
    return (kv[0], sets[0], sets[1])
}

let rowH: CGFloat = 200, W: CGFloat = 1000, headH: CGFloat = 40
let H = headH + rowH * CGFloat(rows.count)
let scale: CGFloat = 2   // Retina で見たときと同じ密度にする
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
rep.size = NSSize(width: W, height: H)
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current!.imageInterpolation = .high

func text(_ s: String, _ x: CGFloat, _ y: CGFloat, size: CGFloat = 15, color: NSColor = .black, bold: Bool = false) {
    (s as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [
        .font: bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size),
        .foregroundColor: color])
}
func img(_ set: String, _ file: String) -> NSImage { NSImage(contentsOfFile: "\(set)/\(file)")! }

NSColor.white.setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()
let lightX: CGFloat = 400, darkX: CGFloat = 700
NSColor(white: 0.93, alpha: 1).setFill(); NSRect(x: lightX - 10, y: 0, width: 290, height: H - headH).fill()
NSColor(white: 0.18, alpha: 1).setFill(); NSRect(x: darkX - 10, y: 0, width: 310, height: H - headH).fill()
text("大きいサイズ（左：パスをコピー／右：パスへ移動）", 20, H - 28, size: 13, color: .gray)
text("ツールバー相当（32pt・16pt）", lightX, H - 28, size: 13, color: .gray)
text("暗い背景", darkX, H - 28, size: 13, color: .gray)

for (i, (label, copy, go)) in rows.enumerated() {
    let y = H - headH - rowH * CGFloat(i + 1)
    text(label, 20, y + rowH - 30, size: 16, bold: true)
    img(copy, "icon_128x128@2x.png").draw(in: NSRect(x: 30, y: y + 20, width: 140, height: 140))
    img(go, "icon_128x128@2x.png").draw(in: NSRect(x: 190, y: y + 20, width: 140, height: 140))
    for x in [lightX, darkX] {
        img(copy, "icon_32x32@2x.png").draw(in: NSRect(x: x, y: y + 70, width: 32, height: 32))
        img(go, "icon_32x32@2x.png").draw(in: NSRect(x: x + 80, y: y + 70, width: 32, height: 32))
        img(copy, "icon_16x16@2x.png").draw(in: NSRect(x: x + 170, y: y + 78, width: 16, height: 16))
        img(go, "icon_16x16@2x.png").draw(in: NSRect(x: x + 200, y: y + 78, width: 16, height: 16))
        let c: NSColor = x == darkX ? .white : .darkGray
        text("パスをコピー", x - 8, y + 46, size: 10, color: c)
        text("パスへ移動", x + 76, y + 46, size: 10, color: c)
    }
}
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("✓ \(out)")
