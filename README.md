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

~~~vim
" PortableVim 1.1.0
if has('nvim') || v:version < 800 || !has('eval')
  finish
endif
set nocompatible
set encoding=utf-8
scriptencoding utf-8
let s:entry = expand('<sfile>:p')
let s:root = fnamemodify(s:entry, ':h')
let &runtimepath = escape($VIMRUNTIME, ',')
if exists('+packpath')
  let &packpath = escape(s:root, ',')
endif
set noloadplugins noexrc nomodeline
let mapleader = ' '
let g:python_recommended_style = 0
filetype plugin indent on
if has('syntax')
  syntax enable
endif
set shiftwidth=2 tabstop=2 softtabstop=2 autoindent expandtab
set showmode number relativenumber incsearch hlsearch autowrite laststatus=0
set cursorline cursorcolumn list listchars=tab:>-,trail:.,nbsp:+
set backspace=indent,eol,start hidden wildmenu
if has('folding')
  set foldmethod=indent nofoldenable
endif
if has('clipboard')
  set clipboard=unnamed
  if has('unnamedplus') || has('mac') || has('win32')
    set clipboard=unnamedplus
  endif
endif
if exists('+termguicolors') && ($COLORTERM =~? 'truecolor\|24bit' || has('gui_running'))
  set termguicolors
endif
if has('gui_running') || &t_Co >= 256 || (exists('+termguicolors') && &termguicolors)
  set background=dark
  highlight Normal guifg=#cad3f5 guibg=#24273a ctermfg=189 ctermbg=235
  highlight LineNr guifg=#939ab7 ctermfg=103
  highlight CursorLineNr guifg=#f5a97f gui=bold ctermfg=216 cterm=bold
  highlight CursorLine guibg=#363a4f ctermbg=237 cterm=NONE
  highlight! link CursorColumn CursorLine
  highlight PVGuide guibg=#494d64 ctermbg=239
  highlight Comment guifg=#939ab7 ctermfg=103
  highlight String guifg=#a6da95 ctermfg=150
  highlight Statement guifg=#c6a0f6 ctermfg=183
  highlight Function guifg=#8aadf4 ctermfg=111
  highlight Type guifg=#eed49f ctermfg=223
  highlight Identifier guifg=#f5bde6 ctermfg=218
  highlight Constant guifg=#f5a97f ctermfg=216
else
  highlight default link PVGuide NonText
endif
function! s:Guides() abort
  if !exists('*getmatches') || !exists('*matchadd')
    return
  endif
  for m in getmatches()
    if m.group ==# 'PVGuide'
      call matchdelete(m.id)
    endif
  endfor
  if &buftype ==# '' && line('$') < 20000 && exists('*matchadd')
    for level in range(0,11)
      call matchadd('PVGuide', '^ \{'.(level*2).'}\zs \ze ', -1)
    endfor
  endif
endfunction
augroup PortableVim
  autocmd!
  autocmd BufWinEnter,WinEnter,FileType * call <SID>Guides()
augroup END
call s:Guides()
command! SS execute 'source ' . fnameescape(s:entry)
nnoremap <silent> <leader>w :write<CR>
nnoremap <silent> <leader>q :quit<CR>
nnoremap <silent> <leader>sv :vsplit<CR>
nnoremap <silent> <leader>sh :split<CR>
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>
noremap ss ^
noremap ;; $
inoremap jj <Esc>
inoremap <C-j> <C-o>o
inoremap <F12> <C-o>o
inoremap <S-Tab> <C-d>
inoremap <C-k> <C-o>O
noreabbrev _sh #!/bin/zsh
function! s:Comment(first,last) abort
  let fmt = &l:commentstring
  if stridx(fmt,'%s') < 0 || fmt ==# '%s' || empty(&filetype)
    let fmt = '# %s'
  endif
  let i = stridx(fmt,'%s')
  let left = substitute(strpart(fmt,0,i),'\s*$','','')
  let right = substitute(strpart(fmt,i+2),'^\s*','','')
  if empty(left)
    return
  endif
  let rows = getline(a:first,a:last)
  let parts = []
  let remove = 1
  for row in rows
    let pad = matchstr(row,'^\s*')
    let body = strpart(row,strlen(pad))
    let marked = stridx(body,left) == 0 && (empty(right) || strpart(body,strlen(body)-strlen(right)) ==# right)
    if !empty(body) && !marked
      let remove = 0
    endif
    call add(parts,[pad,body])
  endfor
  let out = []
  for [pad,body] in parts
    if !empty(body)
      if remove
        let body = strpart(body,strlen(left),strlen(body)-strlen(left)-strlen(right))
        let body = substitute(body,'^ ','','')
        if !empty(right)
          let body = substitute(body,' $','','')
        endif
      else
        let body = left.' '.body.(empty(right) ? '' : ' '.right)
      endif
    endif
    call add(out,pad.body)
  endfor
  call setline(a:first,out)
endfunction
nnoremap <silent> gcc :<C-U>call <SID>Comment(line('.'),min([line('$'),line('.')+v:count1-1]))<CR>
xnoremap <silent> gc :<C-U>call <SID>Comment(line("'<"),line("'>"))<CR>
nmap <leader>/ gcc
xmap <leader>/ gc

let s:pairs = {'(':')','[':']','{':'}','"':'"',"'":"'"}
function! s:Pair(k) abort
  let pos = col('.')-1
  let prev = pos ? getline('.')[pos-1] : ''
  let next = getline('.')[pos]
  if pumvisible() || prev ==# '\'
    return a:k
  endif
  if next ==# a:k && index(values(s:pairs),a:k) >= 0
    return "\<Right>"
  endif
  if !has_key(s:pairs,a:k) || next =~# '\k' || (a:k ==# s:pairs[a:k] && prev =~# '\k')
    return a:k
  endif
  return a:k.s:pairs[a:k]."\<Left>"
endfunction
function! s:Inside() abort
  let p = col('.')-1
  return p > 0 && !pumvisible() && get(s:pairs,getline('.')[p-1],'!missing') ==# getline('.')[p]
endfunction
for s:key in ['(',')','[',']','{','}','"',"'"]
  execute 'inoremap <expr> '.s:key.' <SID>Pair('.string(s:key).')'
endfor
inoremap <expr> <BS> <SID>Inside() ? "\<BS>\<Del>" : "\<BS>"
inoremap <expr> <CR> <SID>Inside() && getline('.')[col('.')-2] =~# '[([{]' ? "\<CR>\<C-o>O" : "\<CR>"

" Paste linewise yanks as characterwise text, preserving internal newlines.
function! s:PutText() abort
  let lines = getreg('"',1,1)
  if empty(lines)
    return
  endif
  let saved = getreg('z',1,1)
  let kind = getregtype('z')
  try
    call setreg('z',lines,'v')
    normal! "zgp
  finally
    call setreg('z',saved,empty(kind) ? 'v' : kind)
  endtry
endfunction
nnoremap <silent> <leader>p :<C-U>call <SID>PutText()<CR>
function! s:Children(dir) abort
  if exists('*readdir')
    let names = readdir(a:dir)
  else
    let names = map(globpath(escape(a:dir,','),'*',1,1)+globpath(escape(a:dir,','),'.*',1,1),'fnamemodify(v:val,":t")')
  endif
  let dirs = []
  let files = []
  for name in sort(names)
    if name ==# '.' || name ==# '..'
      continue
    endif
    let path = a:dir . (a:dir =~# '[/\\]$' ? '' : '/') . name
    if getftype(path) ==# 'dir'
      call add(dirs,path)
    elseif getftype(path) ==# 'file'
      call add(files,path)
    endif
  endfor
  return dirs+files
endfunction
function! s:Rows(dir,level) abort
  try
    let paths = s:Children(a:dir)
  catch
    return
  endtry
  for path in paths
    let opened = has_key(b:expanded,path)
    let prefix = isdirectory(path) ? (opened ? '- ' : '+ ') : '  '
    call add(b:paths,path)
    call add(b:labels,repeat('  ',a:level).prefix.fnamemodify(path,':t'))
    if opened && isdirectory(path) && a:level < 40
      call s:Rows(path,a:level+1)
    endif
  endfor
endfunction
function! s:Draw(target) abort
  let b:paths = [fnamemodify(b:base,':h')]
  let b:labels = ['..  '.b:base]
  call s:Rows(b:base,0)
  setlocal modifiable
  silent %delete _
  call setline(1,b:labels)
  setlocal nomodifiable nomodified
  call cursor(max([1,index(b:paths,a:target)+1]),1)
endfunction
function! s:Open() abort
  let path = b:paths[line('.')-1]
  if line('.') == 1
    let old = b:base
    let b:base = path
    call s:Draw(old)
  elseif isdirectory(path)
    if has_key(b:expanded,path)
      call remove(b:expanded,path)
    else
      let b:expanded[path] = 1
    endif
    call s:Draw(path)
  else
    let dest = b:dest
    if !win_gotoid(dest)
      rightbelow vnew
    endif
    execute 'edit '.fnameescape(path)
  endif
endfunction
function! s:Tree(find) abort
  let id = get(t:,'pv_tree',0)
  if win_id2win(id) && !a:find
    call win_gotoid(id)
    if winnr("$") == 1
      enew
    else
      close
    endif
    return
  endif
  if get(b:,'pv_tree',0)
    return
  endif
  let dest = win_getid()
  let target = a:find ? expand('%:p') : ''
  let base = empty(target) ? getcwd() : fnamemodify(target,':h')
  if !win_gotoid(id)
    topleft 28vnew
    let t:pv_tree = win_getid()
    let b:pv_tree = 1
    let b:expanded = {}
    setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile nowrap
    setlocal nonumber norelativenumber nolist winfixwidth nocursorcolumn
    call s:Guides()
    nnoremap <silent><buffer> <CR> :call <SID>Open()<CR>
    nnoremap <silent><buffer> r :call <SID>Draw(b:paths[line('.')-1])<CR>
    nnoremap <silent><buffer> q :call <SID>Tree(0)<CR>
    nnoremap <silent><buffer> - gg:call <SID>Open()<CR>
  endif
  let b:dest = dest
  let b:base = base
  call s:Draw(target)
endfunction
function! s:Resize(delta) abort
  let n = win_id2win(get(t:,'pv_tree',0))
  if n
    execute 'vertical '.n.'resize '.a:delta
  endif
endfunction
nnoremap <silent> <C-t> :call <SID>Tree(0)<CR>
nnoremap <silent> <C-n> :call <SID>Tree(0)<CR>
nnoremap <silent> <leader>e :call <SID>Tree(1)<CR>
nnoremap <silent> <leader>> :call <SID>Resize('+1')<CR>
nnoremap <silent> <leader><lt> :call <SID>Resize('-1')<CR>
function! s:Search(kind,query) abort
  if a:kind !=# 'ff' && empty(a:query)
    return
  endif
  let queue = [getcwd()]
  let hits = []
  let skipped = 0
  let scanned = 0
  try
    while !empty(queue) && len(hits)<1000 && scanned<20000
      let dir = remove(queue,-1)
      try
        let paths = s:Children(dir)
      catch
        let skipped += 1
        continue
      endtry
      for path in paths
        let scanned += 1
        if scanned > 20000 || len(hits)>=1000
          break
        endif
        if isdirectory(path)
          if index(['node_modules','.git','__pycache__','.venv'],fnamemodify(path,':t')) < 0
            call add(queue,path)
          endif
        elseif a:kind ==# 'ff'
          let rel = fnamemodify(path,':.')
          if stridx(tolower(rel),tolower(a:query)) >= 0
            call add(hits,{'filename':path,'lnum':1,'text':rel})
          endif
        elseif !filereadable(path) || getfsize(path)>2097152 || getfsize(path)<0
          let skipped += 1
        else
          try
            let rows = readfile(path)
          catch
            let skipped += 1
            continue
          endtry
          if match(rows,"\n") >= 0
            let skipped += 1
            continue
          endif
          let num = 0
          for row in rows
            let num += 1
            let at = stridx(row,a:query)
            if at >= 0
              call add(hits,{'filename':path,'lnum':num,'col':at+1,'text':strpart(row,0,300)})
              if len(hits)>=1000
                break
              endif
            endif
          endfor
        endif
      endfor
    endwhile
  catch /^Vim:Interrupt$/
    echo 'Cancelled'
    return
  endtry
  call setqflist(hits,' ')
  if empty(hits)
    cclose
  else
    botright copen
  endif
  echo printf('%d results, %d skipped%s',len(hits),skipped,len(hits)>=1000 || scanned>=20000 ? ' (limit)' : '')
endfunction
nnoremap <leader>ff :call <SID>Search('ff',input('File: '))<CR>
nnoremap <leader>fg :call <SID>Search('fg',input('Text: '))<CR>
nnoremap <leader>fw :call <SID>Search('fw',expand('<cword>'))<CR>
nnoremap <leader>fb :ls<CR>:buffer<Space>
if has('viminfo')
  nnoremap <leader>fr :browse oldfiles<CR>
else
  nnoremap <leader>fr :ls<CR>
endif
nnoremap <leader>fh :help<Space>
nnoremap <leader>fk :map<CR>
nnoremap <leader>fc :command<CR>
nnoremap <leader>fy :registers<CR>
let s:favfile = s:root.'/favorites'
let s:memory = get(s:,'memory',[])
function! s:Favorite(action) abort
  let disk = getftype(s:favfile) ==# 'file' && filereadable(s:favfile)
  let allrows = disk ? readfile(s:favfile) : copy(s:memory)
  let prefix = getcwd()."\t"
  let paths = []
  for row in allrows
    if stridx(row,prefix) == 0
      call add(paths,strpart(row,strlen(prefix)))
    endif
  endfor
  let path = expand('%:p')
  let idx = index(paths,path)
  if a:action ==# 'a' || a:action ==# 'd'
    if empty(path) || &buftype !=# '' || path =~# '[\r\n\t]' || getcwd() =~# '[\r\n\t]'
      return
    endif
    if a:action ==# 'a' && idx < 0
      call add(allrows,prefix.path)
    elseif a:action ==# 'd' && idx >= 0
      call remove(allrows,index(allrows,prefix.path))
    else
      return
    endif
    if disk
      if filewritable(s:favfile) != 1
        echo 'Favorites read-only'
        return
      endif
      call writefile(allrows,s:favfile)
      echo 'Favorites saved'
    else
      let s:memory = allrows
      echo 'Favorites updated (session only)'
    endif
    return
  endif
  let total = len(paths)
  if !total
    echo 'No favorites'
    return
  endif
  if a:action ==# 'm'
    let menu = ['Favorites']
    for i in range(total)
      call add(menu,printf('%d. %s',i+1,fnamemodify(paths[i],':.')))
    endfor
    let pick = inputlist(menu)-1
  elseif a:action ==# 'n'
    let pick = (idx+1)%total
  elseif a:action ==# 'p'
    let pick = idx < 0 ? total-1 : (idx+total-1)%total
  else
    let pick = str2nr(a:action)-1
  endif
  if pick >= 0 && pick < total && filereadable(paths[pick])
    execute 'edit '.fnameescape(paths[pick])
  endif
endfunction
for s:action in split('amdpn12345','\zs')
  execute 'nnoremap <silent> <leader>h'.s:action.' :call <SID>Favorite('.string(s:action).')<CR>'
endfor
" MIT License
" 
" Copyright (c) 2021 Catppuccin
" 
" Permission is hereby granted, free of charge, to any person obtaining a copy
" of this software and associated documentation files (the "Software"), to deal
" in the Software without restriction, including without limitation the rights
" to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
" copies of the Software, and to permit persons to whom the Software is
" furnished to do so, subject to the following conditions:
" 
" The above copyright notice and this permission notice shall be included in all
" copies or substantial portions of the Software.
" 
" THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
" IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
" FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
" AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
" LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
" OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
" SOFTWARE.
~~~
