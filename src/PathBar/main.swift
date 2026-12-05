// Path Bar：Finderツールバー用のボタン1つで、パスのコピー・移動・入力をする
//   クリック          … いま開いているフォルダのパスをコピー（「Copied」と表示）
//   ⇧ + クリック      … クリップボードのパスへ移動（パスでなければ入力欄を出す）
//   ⌘ + ⇧ + クリック … 入力欄（Go to path）を出す。初期値はいまのフォルダのパス
//                      （⌘だけのクリックはFinderがボタンを動かす操作として受け取るので、アプリまで届かない。
//                        ⌘を含む組み合わせは ⇧ より先に判定する）
//   ⌥ + クリック      … 何もしない（Finderが元のウインドウを閉じる操作なので）
import AppKit

// 起動したらいちばん最初に読み取る（キーを離す前に）
let flags = NSEvent.modifierFlags

runApp {
    if flags.contains(.command) {
        if let p = PathPrompt(initial: Finder.currentFolderPath() ?? "").run() { go(to: p) }
        NSApp.terminate(nil)

    } else if flags.contains(.shift) {
        let clip = NSPasteboard.general.string(forType: .string) ?? ""
        if let p = PathText.normalize(clip), exists(p) {
            go(to: p)
        } else if let p = PathPrompt(initial: PathText.firstLine(clip)).run() {
            go(to: p)
        }
        NSApp.terminate(nil)

    } else {
        guard let path = Finder.currentFolderPath() else {
            HUD.show("No path")
            return
        }
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(path, forType: .string)
        HUD.show("Copied")
    }
}
