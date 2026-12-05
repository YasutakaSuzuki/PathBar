// 2つのアプリで共通に使う部品
import AppKit

// MARK: - Finder の操作
// AppleScript を経由すると読み込みだけで 0.2 秒ほどかかるので、
// Finder へ Apple Event（AppleScript が内部で送っている命令）を直接送る。

enum Finder {
    static let bundleID = "com.apple.finder"

    /// 最前面のFinderウインドウのフォルダのパス（ウインドウが無ければデスクトップ）。
    /// 「最近の項目」などパスを持たない場所なら nil。
    static func currentFolderPath() -> String? {
        do {
            if try windowCount() == 0 {
                return FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first?.path
            }
            let url = try send("core", "getd", direct: frontWindowTarget,
                               params: ["rtyp": NSAppleEventDescriptor(typeCode: code("furl"))]).fileURLValue
            return url.map { PathText.dropTrailingSlash($0.path) }
        } catch {
            NSLog("Finder: \(error)")
            return nil
        }
    }

    /// フォルダを最前面のウインドウで開く（ウインドウが無ければ新しく開く）
    static func open(folder path: String) {
        let file = NSAppleEventDescriptor(fileURL: URL(fileURLWithPath: path))
        do {
            if try windowCount() > 0 {
                try send("core", "setd", direct: frontWindowTarget, params: ["data": file])
            } else {
                try send("aevt", "odoc", direct: file)
            }
        } catch {
            NSLog("Finder: \(error)")
        }
        activate()
    }

    /// ファイルの入っているフォルダを開いて、そのファイルを選択する
    static func reveal(file path: String) {
        do {
            try send("misc", "mvis", direct: NSAppleEventDescriptor(fileURL: URL(fileURLWithPath: path)))
        } catch {
            NSLog("Finder: \(error)")
        }
        activate()
    }

    static func activate() {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first?.activate()
    }

    // --- Apple Event の組み立て ---

    /// Finder window の数
    private static func windowCount() throws -> Int {
        Int(try send("core", "cnte", direct: .null(),
                     params: ["kocl": NSAppleEventDescriptor(typeCode: code("brow"))]).int32Value)
    }

    /// 「target of Finder window 1」を表す指定
    private static var frontWindowTarget: NSAppleEventDescriptor {
        let window = objectSpecifier(want: "brow", from: .null(), form: "indx",
                                     seld: NSAppleEventDescriptor(int32: 1))
        return objectSpecifier(want: "prop", from: window, form: "prop",
                               seld: NSAppleEventDescriptor(typeCode: code("fvtg")))
    }

    private static func objectSpecifier(want: String, from: NSAppleEventDescriptor, form: String,
                                        seld: NSAppleEventDescriptor) -> NSAppleEventDescriptor {
        let r = NSAppleEventDescriptor.record()
        r.setDescriptor(NSAppleEventDescriptor(typeCode: code(want)), forKeyword: code("want"))
        r.setDescriptor(from, forKeyword: code("from"))
        r.setDescriptor(NSAppleEventDescriptor(enumCode: code(form)), forKeyword: code("form"))
        r.setDescriptor(seld, forKeyword: code("seld"))
        return r.coerce(toDescriptorType: code("obj "))!
    }

    @discardableResult
    private static func send(_ eventClass: String, _ eventID: String, direct: NSAppleEventDescriptor,
                             params: [String: NSAppleEventDescriptor] = [:]) throws -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor.appleEvent(
            withEventClass: code(eventClass), eventID: code(eventID),
            targetDescriptor: NSAppleEventDescriptor(bundleIdentifier: bundleID),
            returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
        event.setParam(direct, forKeyword: keyDirectObject)
        for (key, value) in params { event.setParam(value, forKeyword: code(key)) }
        let reply = try event.sendEvent(options: [.waitForReply], timeout: 10)
        if let err = reply.paramDescriptor(forKeyword: keyErrorNumber), err.int32Value != 0 {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(err.int32Value))
        }
        return reply.paramDescriptor(forKeyword: keyDirectObject) ?? .null()
    }

    /// "core" のような4文字を、Apple Event の4文字コードにする
    private static func code(_ s: String) -> FourCharCode {
        s.utf8.reduce(0) { $0 << 8 | FourCharCode($1) }
    }
}

// MARK: - パス文字列の整形

enum PathText {
    /// 前後の空白・改行・引用符を除き、「~」「file://」「\ 」を展開する。パスにならなければ nil。
    static func normalize(_ raw: String) -> String? {
        var p = firstLine(raw)
        if p.isEmpty { return nil }

        // 引用符で囲まれていたら外す
        if p.count >= 2, let f = p.first, let l = p.last, (f == "\"" && l == "\"") || (f == "'" && l == "'") {
            p = String(p.dropFirst().dropLast())
        }
        // file:// URL
        if p.hasPrefix("file://") {
            guard let url = URL(string: p), url.isFileURL else { return nil }
            p = url.path
        }
        // ターミナルからコピーした「\ 」（エスケープした空白）を戻す
        p = p.replacingOccurrences(of: "\\ ", with: " ")
        // ~ をホームフォルダに展開
        p = (p as NSString).expandingTildeInPath

        guard p.hasPrefix("/") else { return nil }
        return p.count > 1 ? dropTrailingSlash(p) : p
    }

    /// 1行目を、前後の空白（全角スペースを含む）を除いて返す
    static func firstLine(_ s: String) -> String {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
        let line = trimmed.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        return line.trimmingCharacters(in: .whitespaces)
    }

    static func dropTrailingSlash(_ s: String) -> String {
        s.count > 1 && s.hasSuffix("/") ? String(s.dropLast()) : s
    }
}

// MARK: - 小さな通知（画面上部にふわっと出て消える）

enum HUD {
    /// 表示して、消えたらアプリを終了する
    static func show(_ title: String, detail: String? = nil, seconds: TimeInterval = 1.4) {
        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textColor = .labelColor

        let stack = NSStackView(views: [titleLabel])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 4
        if let detail {
            let d = NSTextField(labelWithString: detail)
            d.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
            d.textColor = .secondaryLabelColor
            d.lineBreakMode = .byTruncatingMiddle
            d.widthAnchor.constraint(lessThanOrEqualToConstant: 560).isActive = true
            stack.addArrangedSubview(d)
        }
        stack.edgeInsets = NSEdgeInsets(top: 7, left: 16, bottom: 7, right: 16)

        let bg = NSVisualEffectView()
        bg.material = .hudWindow
        bg.state = .active
        bg.blendingMode = .behindWindow
        bg.wantsLayer = true
        bg.layer?.cornerRadius = 10
        bg.layer?.masksToBounds = true
        bg.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: bg.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: bg.trailingAnchor),
            stack.topAnchor.constraint(equalTo: bg.topAnchor),
            stack.bottomAnchor.constraint(equalTo: bg.bottomAnchor),
        ])

        let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .statusBar
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .transient]
        panel.contentView = bg
        panel.setContentSize(bg.fittingSize)

        // マウスのある画面の上の方に出す
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main!
        let vf = screen.visibleFrame
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: vf.midX - size.width / 2, y: vf.maxY - size.height - 60))
        panel.alphaValue = 0
        panel.orderFrontRegardless()

        NSAnimationContext.runAnimationGroup { $0.duration = 0.12; panel.animator().alphaValue = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            NSAnimationContext.runAnimationGroup({ $0.duration = 0.3; panel.animator().alphaValue = 0 },
                                                 completionHandler: { NSApp.terminate(nil) })
        }
    }
}

// MARK: - アプリの起動

/// Dockに出さないアプリとして起動し、準備ができたら work を実行する
/// ⌥を押しながらのクリックは何もしない（Finderが元のウインドウを閉じる操作なので、巻き込まれないように）
func runApp(_ work: @escaping () -> Void) {
    if NSEvent.modifierFlags.contains(.option) { exit(0) }
    final class Delegate: NSObject, NSApplicationDelegate {
        let work: () -> Void
        init(_ work: @escaping () -> Void) { self.work = work }
        func applicationDidFinishLaunching(_ notification: Notification) { work() }
    }
    let app = NSApplication.shared
    let delegate = Delegate(work)
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    withExtendedLifetime(delegate) { app.run() }
}
