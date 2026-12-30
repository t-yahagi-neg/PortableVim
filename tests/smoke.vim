set nomore
try
  SS
  SS
  call assert_equal(2,&shiftwidth)
  call assert_equal($VIMRUNTIME,&runtimepath)
  call assert_false(&loadplugins)
  call assert_equal(12,len(filter(getmatches(),'v:val.group ==# "PVGuide"')))
  call assert_equal('#!/bin/zsh',maparg('_sh','i',1))
  set clipboard=
  call setline(1,'abcd')
  call cursor(1,2)
  call assert_equal('',maparg('<F12>','i'))
  call feedkeys("i\<C-j>nextjj",'xt')
  call assert_equal(['abcd','next'],getline(1,'$'))
  call feedkeys("0i    \<S-Tab>jj",'xt')
  call assert_equal('  next',getline(2))
  call setreg('z','keep','v')
  call setreg('"',['あ','い'],'V')
  call feedkeys('gg0 p','xt')
  call assert_equal(['aあ','いbcd','  next'],getline(1,'$'))
  call assert_equal('keep',getreg('z'))
  call assert_equal('V',getregtype('"'))
  call setreg('"',['一jj','  二()'],'V')
  call feedkeys("gg0a\<C-v>X\<Esc>",'xt')
  call assert_equal(['a一jj','  二()Xあ','いbcd','  next'],getline(1,'$'))
  silent %delete _
  call feedkeys("i(abc)jj",'xt')
  call assert_equal('(abc)',getline(1))
  call feedkeys("A[\<BS>jj",'xt')
  call assert_equal('(abc)',getline(1))
  call feedkeys("A\"hi\"jj",'xt')
  call assert_equal('(abc)"hi"',getline(1))
  call setline(1,['  hello','  world'])
  setlocal filetype=python
  normal ggVj /
  call assert_equal(['  # hello','  # world'],getline(1,2))
  normal ggVj /
  call assert_equal(['  hello','  world'],getline(1,2))
  normal gcc
  call assert_equal('  # hello',getline(1))
  edit! 日本\ 語.txt
  let current = expand('%:p')
  call feedkeys(' e','xt')
  call assert_true(get(b:,'pv_tree',0))
  call assert_equal(current,b:paths[line('.')-1])
  let width = winwidth(0)
  call assert_equal(28,width)
  call feedkeys(' >','xt')
  call assert_equal(width+1,winwidth(0))
  call feedkeys(' <','xt')
  call feedkeys("\<CR>",'xt')
  call assert_equal(current,expand('%:p'))
  call feedkeys("\<C-t>",'xt')
  call assert_equal(1,winnr('$'))
  call feedkeys("\<C-n>",'xt')
  call cursor(index(b:labels,'+ child')+1,1)
  call feedkeys("\<CR>",'xt')
  call assert_true(index(b:labels,'    hidden.txt') >= 0)
  normal q
  call feedkeys(' ha','xt')
  edit child/hidden.txt
  call feedkeys(' ha','xt')
  call feedkeys(' h1','xt')
  call assert_equal(current,expand('%:p'))
  call feedkeys(' hn','xt')
  call assert_equal('hidden.txt',expand('%:t'))
  call feedkeys(' hd','xt')
  call feedkeys(' hp','xt')
  call assert_equal(current,expand('%:p'))
  normal gg0
  call feedkeys(' fw','xt')
  call assert_equal(2,len(getqflist()))
  cclose
  call feedkeys(" ff日本\<CR>",'xt')
  call assert_equal(1,len(getqflist()))
  cclose
  call feedkeys(" fgno-such-text\<CR>",'xt')
  call assert_equal(0,len(getqflist()))
  for key in ['ff','fg','fw','fr','fk','fh','fc','fy','fb','sv','sh','q','w','p','e','/']
    call assert_false(empty(maparg(' '.key,'n')),key)
  endfor
catch
  call add(v:errors,v:throwpoint.' '.v:exception)
endtry
if !empty(v:errors)
  call writefile(v:errors,'errors.log')
  cquit
endif
qa!
