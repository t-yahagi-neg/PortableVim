#!/bin/sh
set -eu
base=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
mkdir -p '独立 test' child .git node_modules .venv __pycache__
for d in child .git node_modules .venv __pycache__; do
  printf 'needle\n' > "$d/hidden.txt"
done
printf 'needle\n' > '日本 語.txt'
ln -s . child/loop
cp "$base/dist/PortableVim/vimrc" '独立 test/vimrc'
mkdir -p .vim/plugin
printf 'throw "Unexpected user plugin"\n' > .vim/plugin/bad.vim
export HOME="$tmp"
if ! PATH=/nonexistent COLORTERM=truecolor /usr/bin/vim -N -u "$tmp/独立 test/vimrc" -n -i NONE -es -S "$base/tests/smoke.vim"; then
  cat errors.log
  exit 1
fi
echo PASS
touch '独立 test/favorites'
PATH=/nonexistent /usr/bin/vim -N -u "$tmp/独立 test/vimrc" -n -i NONE -es -S "$base/tests/smoke.vim"
test "$(wc -l < '独立 test/favorites')" -eq 1
echo 'Favorites PASS'
