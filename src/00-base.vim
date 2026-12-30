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
