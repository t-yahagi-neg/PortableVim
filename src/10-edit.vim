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
function! s:ClipboardLines() abort
  let reg = has('clipboard') && !empty(&clipboard) ? '+' : '"'
  return getreg(reg,1,1)
endfunction
function! s:PutText() abort
  let lines = s:ClipboardLines()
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
inoremap <silent> <C-v> <C-r><C-o>=join(<SID>ClipboardLines(),"\n")<CR>
