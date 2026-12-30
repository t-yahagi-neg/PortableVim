# PortableVim 1.1.0

通常のVim専用。必要なのはこのページ末尾の設定本文だけ。外部プラグイン、Git、ネット接続、管理者権限、専用フォントは不要。Vim 8以降の通常ビルド（+eval、+autocmd、+vertsplit、+quickfix、+syntax、+multi_byte、標準runtime）を想定。検証機はmacOSの /usr/bin/vim 9.1.1752。以下はmacOS・Unix系の例。

## 初回の準備

1. 未使用の場所に専用フォルダと空ファイルを用意する。既に同名のフォルダがある場合は、全手順で別の名前に統一する。mkdir が失敗した場合はそこで止める。

~~~sh
mkdir "$HOME/PortableVim"
touch "$HOME/PortableVim/vimrc"
~~~

2. 作成した vimrc をプレーンテキストのエディタで開く。末尾の「コピペ用全文」のコード内だけを先頭のコメントからライセンス末尾まで貼り付け、UTF-8で保存。通常のVimで貼るなら次のコマンドで開き、i → 貼り付け → Esc → :wq → Enter。自動インデントによる崩れを防ぐ。

~~~sh
/usr/bin/vim -N -u NONE -i NONE -n -c 'set paste' "$HOME/PortableVim/vimrc"
~~~

3. 作業対象のディレクトリから次のコマンドで起動する。既存のエイリアス、.vimrc、init.lua、シェル設定には一切追記しない。別の場所に通常のVimがある場合は実体の絶対パスを使う。

~~~sh
/usr/bin/vim -N -u "$HOME/PortableVim/vimrc" -i NONE
~~~

この起動では終了時に履歴を保存しない。最近開いたファイルを次回も使う場合のみ、専用の履歴ファイルを初回に準備して次の起動方法を使う。履歴にはファイル名やレジスタ内容などが残るので職場の規定に従う。

~~~sh
touch "$HOME/PortableVim/history"
/usr/bin/vim -N -u "$HOME/PortableVim/vimrc" -i "$HOME/PortableVim/history"
~~~

4. お気に入りは既定でセッション内のみ。終了後も残す場合は初回の起動前に次の空ファイルを用意する。作業ディレクトリごとにファイルの絶対パスを記録する。複数のVimから同時に更新しないこと。

~~~sh
touch "$HOME/PortableVim/favorites"
~~~

5. :version で通常のVimであること、:scriptnames で専用vimrcと標準runtimeのみが読み込まれていることを確認。:messages にエラーがなければ Space e でツリーを開き、q で閉じる。設定更新は別名の新規フォルダで上記を繰り返す。旧版への切替は起動パスを戻すだけ。

## 操作

Space は押して離してから次のキーを打つ。検索基点は :pwd で確認し、必要なら :cd で変更する。

|入力|動作|
|---|---|
|Space p / w / q|カーソル直後へ文字単位で貼付・保存・終了（行コピー時の末尾改行を除き、内部改行は保持）|
|Space sv / sh|縦・横分割|
|jj、Ctrl-J、Ctrl-K|挿入モード終了、下・上に行追加。Ctrl-Kは挿入時だけに変更|
|挿入中 F12 / Shift-Tab|現在行を分割せず下に新規行を作って入力 / インデントを1段戻す|
|ss、;;、Esc 2回|最初の非空白・行末・検索強調解除|
|Space /|現在行または選択行のコメント切替。通常のgcc、選択時gcも可|
|Ctrl-T、Ctrl-N、Space e|左ツリー切替（初期幅28列）、現在ファイルを親フォルダ内で選択。タグ戻りは :pop|
|Space > / <|ツリー幅を1列ずつ変更|
|ツリー内 Enter、-、r、q|展開・開く、親へ、更新、閉じる|
|Space ff|ファイル名・相対パスの部分一致。空入力で全候補|
|Space fg / fw|文字列・カーソル上の単語を全文検索。結果一覧はEnterで移動、:cclose で閉じる|
|Space ha / hd / hm|お気に入りに登録・解除・番号一覧から選択|
|Space hp / hn / h1〜h5|お気に入りの前・次・番号で直接開く|
|Space fb / fr|バッファ選択・保存された履歴。履歴無効時はfbを使用|
|Space fh / fk / fc / fy|ヘルプ入力・マップ・ユーザーコマンド・レジスタ一覧|
|_sh の後に空白、:SS|シバン展開、専用設定再読込|

## 仕様と制約

- ファイル検索は大文字小文字を区別しない。全文検索は保存済みファイルに対して大文字小文字を区別する文字列検索。1行1結果。入力確定後に実行し、Ctrl-Cで中断できる。ライブプレビューなし。
- 隠し項目を含む。検索は .git、node_modules、__pycache__、.venv ディレクトリを除外。リンクは追わない。2万項目または千結果で打切り。全文検索は2MiB超とNUL入りを省く。大規模な場所では :cd で範囲を絞る。
- ツリーはASCII表示。自動追従、Git・診断表示なし。配色はMacchiato近似。RGB非対応では256色または標準色。空白2個ごとに最大12段を着色し、2万行以上では読込時に無効化。空行の仮想線・構文範囲なし。
- 括弧・引用符は簡易補完。貼り付けが崩れる端末は :set paste と :set nopaste を使用。コメントはファイル種別のcommentstringを使い、種別なしは #。言語構文の解析なし。クリップボードはVimのビルドとOSに依存。
- ユーザーのプラグイン読込を停止し標準runtimeに限定。外部同梱物は配色由来のMIT表示のみ。通常起動ではVimのスワップファイル作成やautowriteによる編集中の保存があり得る。

## macOSでの⌘＋Return

挿入中のCtrl-O → o、Ctrl-J、F12は同じ動作。通常のReturnはカーソル位置で改行する。iTerm2の確認済み設定は⌘＋Returnで「Send Escape Sequence」に [24~ を指定する方式。ESCを含む5バイトがF12になる。この設定がある端末では追加操作不要。

標準ターミナルでは⌘＋Returnは「行をマークして改行を送信」。通常の改行と区別できず、メニューのキー解除だけではF12にならない。追加ソフトなしの仕事用環境ではCtrl-JまたはF12を使う。F12が音量キーになる場合はfnも押す。

### 任意設定（Karabiner-Elementsが既にあるMacのみ）

有効にすると標準ターミナル内の全セッション（シェルやNeovimも含む）で⌘＋ReturnがF12になる。iTerm2は対象外。既存設定を変えたくない場合はこの節を飛ばす。未使用のファイル名で準備する。

~~~sh
mkdir -p "$HOME/.config/karabiner/assets/complex_modifications"
touch "$HOME/.config/karabiner/assets/complex_modifications/portablevim-terminal.json"
~~~

以下のJSONのみを上記ファイルへ貼り付けて保存。Karabiner-Elements → Complex Modifications → Add predefined rule から「Terminal only: Command + Return to F12」を有効化する。戻す場合は同ルールのみ無効化または削除する。

~~~json
{
  "title": "PortableVim - macOS Terminal",
  "rules": [
    {
      "description": "Terminal only: Command + Return to F12",
      "manipulators": [
        {
          "type": "basic",
          "from": {
            "key_code": "return_or_enter",
            "modifiers": { "mandatory": ["command"] }
          },
          "to": [{ "key_code": "f12" }],
          "conditions": [
            {
              "type": "frontmost_application_if",
              "bundle_identifiers": ["^com\\.apple\\.Terminal$"]
            }
          ]
        }
      ]
    }
  ]
}
~~~

確認は挿入中に abcd の b と c の間で⌘＋Returnを押す。abcdがそのまま残り下に空行ができれば成功。ab と cd に分かれた場合は通常のReturnが届いている。

## コピペ用全文
