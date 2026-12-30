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
