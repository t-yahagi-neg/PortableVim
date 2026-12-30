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
