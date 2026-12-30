#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p dist/PortableVim
cat src/00-base.vim src/10-edit.vim src/20-tree.vim src/30-search.vim src/40-favorites.vim src/99-license.vim > dist/PortableVim/vimrc
{
  cat USAGE.md
  printf '\n%s\n' '~~~vim'
  cat dist/PortableVim/vimrc
  printf '%s\n' '~~~'
} > README.md
sed -n '/^~~~vim$/,/^~~~$/p' README.md | sed '1d;$d' | cmp - dist/PortableVim/vimrc
