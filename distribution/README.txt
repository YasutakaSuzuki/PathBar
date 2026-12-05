Path Bar 1.0.0
==============

[日本語]  (English below)

Finder のツールバーに置くボタンです。Windows のエクスプローラのアドレスバーのように、
いま開いているフォルダのパスをコピーしたり、パスを貼り付けてそこへ移動したりできます。

■ インストール
1. 「Path Bar」を「Applications（アプリケーション）」フォルダへドラッグします。
2. Finder で「アプリケーション」フォルダを開きます。
3. ⌘（command）キーを押しながら、「Path Bar」を Finder のツールバーへドラッグします。
4. 初めてクリックしたときに「"Path Bar"が"Finder"を制御するアクセスを求めています」と
   表示されたら「許可」を押してください。

■ 使い方
  クリック ................ いま開いているフォルダのパスをコピー（「Copied」と表示）
  ⇧ + クリック ............ コピーしてあるパスへ移動
                            （フォルダなら開き、ファイルならそのファイルを選択）
  ⌘ + ⇧ + クリック ....... パスを入力する欄を表示（Return で移動、esc で閉じる）

  ※ キーは、ボタンを押してから一瞬（0.2 秒ほど）押したままにしてください。
  ※ ⌥（option）+ クリックは Finder が元のウインドウを閉じる操作なので、何もしません。
  ※ ⌘ だけのクリックは Finder がボタンを動かす操作になります。

  移動先には、次のような書き方が使えます:
    /Users/you/Documents   ~/Documents   "/path/with spaces"   file:///Users/you

■ 許可を取り消してしまったとき
  システム設定 → プライバシーとセキュリティ → オートメーション →
  「Path Bar」の「Finder」をオンにしてください。

■ アンインストール
  ⌘ を押しながらツールバーのボタンを外へドラッグし、
  「アプリケーション」フォルダの「Path Bar」をゴミ箱に入れてください。

■ 動作環境
  macOS 13 Ventura 以降（Apple シリコン / Intel）


[English]

A button for the Finder toolbar. Like the address bar in Windows Explorer,
it copies the path of the folder you are viewing, and takes you to a pasted path.

- Install
1. Drag "Path Bar" into the Applications folder.
2. Open the Applications folder in Finder.
3. Hold ⌘ (command) and drag "Path Bar" onto the Finder toolbar.
4. The first time you click it, macOS asks whether "Path Bar" may control "Finder".
   Click "Allow".

- Usage
  Click ................... Copy the path of the current folder ("Copied" appears)
  Shift + click ........... Go to the path on the clipboard
                            (opens a folder, or selects a file in its folder)
  Command + Shift + click . Show a box to type a path (Return to go, Esc to close)

  * Keep the keys held for a moment (about 0.2 s) after clicking.
  * Option + click does nothing, because Finder uses it to close the window.
  * Command + click alone is Finder's gesture for moving toolbar buttons.

  Paths can be written as:
    /Users/you/Documents   ~/Documents   "/path/with spaces"   file:///Users/you

- If you denied the permission
  System Settings > Privacy & Security > Automation >
  turn on "Finder" under "Path Bar".

- Uninstall
  Hold ⌘ and drag the button off the toolbar, then move "Path Bar"
  from the Applications folder to the Trash.

- Requirements
  macOS 13 Ventura or later (Apple silicon / Intel)

© 2026 Yasutaka Suzuki
