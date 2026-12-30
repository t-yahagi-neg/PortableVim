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
