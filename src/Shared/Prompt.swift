// 移動と入力欄（Path Bar の ⇧クリック・⌘クリック用）
import AppKit

func exists(_ path: String) -> Bool { FileManager.default.fileExists(atPath: path) }

func go(to path: String) {
    var isDir: ObjCBool = false
    FileManager.default.fileExists(atPath: path, isDirectory: &isDir)
    if isDir.boolValue && !NSWorkspace.shared.isFilePackage(atPath: path) {
        Finder.open(folder: path)
    } else {
        Finder.reveal(file: path)
    }
}

// MARK: - 入力欄（アイコンの右に見出しと入力欄を並べた小さなウインドウ）

final class PathPrompt: NSObject {
    let panel: NSPanel
    private let field = NSTextField()
    private let message = NSTextField(labelWithString: "Go to path")
    private(set) var result: String?

    init(initial: String) {
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 520, height: 100),
                        styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
        super.init()

        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.level = .floating   // 他のウインドウの後ろに隠れないように

        let icon = NSImageView(image: NSApp.applicationIconImage)
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([icon.widthAnchor.constraint(equalToConstant: 44),
                                     icon.heightAnchor.constraint(equalToConstant: 44)])

        message.font = .systemFont(ofSize: 13, weight: .semibold)

        field.stringValue = initial
        field.placeholderString = "/Users/…  or  ~/…"
        field.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        field.controlSize = .small
        field.bezelStyle = .roundedBezel
        field.usesSingleLineMode = true
        field.cell?.isScrollable = true
        field.cell?.wraps = false
        field.translatesAutoresizingMaskIntoConstraints = false
        field.widthAnchor.constraint(equalToConstant: 420).isActive = true

        let cancel = NSButton(title: "Cancel", target: self, action: #selector(cancelPressed))
        cancel.keyEquivalent = "\u{1b}"          // esc
        let goButton = NSButton(title: "Go", target: self, action: #selector(goPressed))
        goButton.keyEquivalent = "\r"            // return
        for b in [cancel, goButton] { b.controlSize = .small }

        let buttons = NSStackView(views: [NSView(), cancel, goButton])
        buttons.spacing = 8

        let column = NSStackView(views: [message, field, buttons])
        column.orientation = .vertical
        column.alignment = .leading
        column.spacing = 6
        buttons.widthAnchor.constraint(equalTo: field.widthAnchor).isActive = true

        let row = NSStackView(views: [icon, column])
        row.orientation = .horizontal
        row.alignment = .top
        row.spacing = 12
        row.edgeInsets = NSEdgeInsets(top: 14, left: 14, bottom: 12, right: 16)

        panel.contentView = row
        panel.setContentSize(row.fittingSize)
        panel.center()
    }

    /// 表示して、決定されたパス（キャンセルなら nil）を返す
    func run() -> String? {
        if #available(macOS 14.0, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(field)   // 最初から全選択された状態になる
        NSApp.runModal(for: panel)
        panel.orderOut(nil)
        return result
    }

    @objc private func goPressed() {
        if let p = PathText.normalize(field.stringValue), exists(p) {
            result = p
            NSApp.stopModal()
        } else {
            message.stringValue = "Not found"
            message.textColor = .systemRed
            NSSound.beep()
            panel.makeFirstResponder(field)
        }
    }

    @objc private func cancelPressed() {
        result = nil
        NSApp.stopModal()
    }
}

