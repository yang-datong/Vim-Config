" CATALOGUE OUTLINE:
"0. 变量控制区域
"1. 基本配置区域
"2. 按键映射区域
"3. 插件配置区域
"4. 自定义命令、按键区域
"5. 自动执行命令区域
"6. Coc-nvim 区域


"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                     0. 变量控制区域                               "
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
func CheckIsSetMinimunMode()
  if g:minimun_use == 1
    let g:is_latex=0
    let g:is_markdown=0
    let g:is_lua=0
    let g:latex_full_compiled_mode=0
    let g:is_vim_studio=0
    let g:is_Android_jni=0
    let g:is_nvim_notify=0
    let g:is_coc_vim=0
    let g:is_inscape=0
    let g:is_ask=0
  endif
endfunc


func CheckISLargeFile(maxSize)
  let l:fsize = getfsize(expand("<afile>:p"))
  if l:fsize > a:maxSize
    let b:is_large_file = 1
    let b:coc_enabled = 0
    " 仅对当前大文件 buffer 关闭语法高亮、折行、交换文件和自动折叠，避免全局污染
    setlocal syntax=OFF
    setlocal nowrap
    setlocal noswapfile
    setlocal foldmethod=manual
    echo "[Large File Mode]"
    " 超大文件（>100MB）额外关闭局部撤销历史并允许隐藏即卸载，避免内存暴涨
    if l:fsize > 100000000
      setlocal undolevels=-1
      setlocal bufhidden=unload
    endif
  endif
endfunc

func! AutoformatIfSmall(maxLine,exceptionLine)
  if (line('$') < a:maxLine) && (line('$') != a:exceptionLine)
    Autoformat
  endif
endfunc
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                      2. 按键映射区域                              "
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Call shell to install command tools {
func AskUserInstall(cmd,packager)
  if !has('mac') && !has('linux')
    return
  endif

  if g:is_ask == 0
    return 
  endif

  let answer = confirm("Whether to install " . a:cmd . "?")
  if answer ==# '1' "Exc键为0,Enter或O键为1（其他键无用）
    if a:packager == 'default' "传入default则表示系统默认包管理器
      if has('mac')
        exec '!brew install ' . a:cmd
      elseif has('linux')
        echo "Please use: 'sudo apt install " . a:cmd . "', will into the vim-terminal , Are you ready?"
        "exec '!sudo apt install ' . a:cmd "不能直接输入密码
        exec ':terminal sudo apt install -y ' . a:cmd
        startinsert "进入vim输入模式
      elseif has('win32')
        exec '!choco install ' . a:cmd
      endif
    elseif a:packager == 'pip3.10'
      exec '!pip3.10 install ' . a:cmd
    endif
  endif
endfunc
" }

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                  4. 自定义命令、按键区域                          "
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" 高亮具有相同编号的相关寄存器的函数 {
func! HighlightSimilarRegisters()
  " 如果之前有高亮，先清除掉 (使用 w: 变量使其仅对当前窗口有效)
  if exists('w:similar_reg_match_id')
    silent! call matchdelete(w:similar_reg_match_id)
    unlet w:similar_reg_match_id
  endif

  " 保存当前的寄存器 "a" 的内容
  let l:save_a = getreg('a')
  let l:save_a_type = getregtype('a')

  " 在 Visual 模式下，将选中的文本复制到寄存器 "a" 中
  normal! gv"ay

  " 获取选中的文本
  let l:selected_text = getreg('a')

  " 恢复寄存器 "a" 的内容
  call setreg('a', l:save_a, l:save_a_type)

  " 正则表达式，检查选中的文本是否为 w, x, q, s, v 中的一个字母开头，后跟数字
  " ^...$ 确保完全匹配选中的内容
  if l:selected_text =~# '^\v[wxqdsv]\d+$'
    " 从选中的文本中提取数字部分
    " 例如，从 "w12" 中提取出 "12"
    let l:number = substitute(l:selected_text, '^\v[wxqsv]', '', '')

    " 构建用于高亮的正则表达式
    " \v<...> 表示匹配独立的单词
    " [wxqsv] 匹配这五个字母中的任意一个
    " l:number 是我们刚刚提取出来的数字
    let l:highlight_pattern = '\v<[wxqsv]' . l:number . '>'

    " 添加新的高亮，并将其 ID 保存到窗口变量中
    let w:similar_reg_match_id = matchadd('SimilarRegsHighlight', l:highlight_pattern)
  endif
endfunc
" }


" Hex model edit{
function! ToggleHexMode()
  " 对于非文本类型的文件&filetype会为空，则开启转换十六进制模式
  if &filetype == "" || &filetype == "xxd"
    if exists('b:hexmode') && b:hexmode
      " 如果已经在十六进制模式下，则关闭它
      %!xxd -r
      set filetype=
      let b:hexmode = 0
    else
      %!xxd
      set filetype=xxd
      let b:hexmode = 1
    endif
  endif
endfunction
" }

" Expand lowercase command alias only when typed as the command itself {
func! ExpandCommandAlias(alias, target, allow_visual)
  if getcmdtype() !=# ':'
    return a:alias
  endif
  let l:cmd = getcmdline()
  if l:cmd ==# a:alias || (a:allow_visual && l:cmd ==# "'<,'>" . a:alias)
    return a:target
  endif
  return a:alias
endfunc
" }

" Copy current file path and line number (or range) to system clipboard {
func! CopyFilePathAndLine(has_range, line1, line2)
  let l:name = expand('%')
  if empty(l:name)
    echohl WarningMsg | echom '当前缓冲区没有关联文件路径' | echohl None
    return
  endif

  let l:path = fnamemodify(l:name, ':.')
  if a:has_range
    let l:range_str = (a:line1 == a:line2) ? string(a:line1) : (a:line1 . '-' . a:line2)
  else
    let l:range_str = string(line('.'))
  endif
  let l:result = l:path . ':' . l:range_str

  silent! call setreg('+', l:result)
  if has('mac')
    silent! call setreg('*', l:result)
  endif
  call setreg('"', l:result)

  if has('nvim')
    call v:lua.vim.notify('Copied: ' . l:result, 2)
  else
    echom 'Copied: ' . l:result
  endif
endfunc
" }

" For mutable GDB points
func GetAllMarksToGDBDbgPoints()
    "只支持字母标记，其他标记会造成混乱
    let marks = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z']
    let mark_lines = []

    for mark in marks
        let lnum = line("'" . mark)
        if lnum > 0
            call add(mark_lines, {'mark': mark, 'line': lnum})
        endif
    endfor

    "echo mark_lines
    let DBGPoints = ""
    for it in mark_lines
      let ex = printf("-ex \"b %s:%d\" ",expand('%'),it['line'])
      let DBGPoints .= ex
    endfor
    return DBGPoints
endfunction

" Need install iTerm2 or terminator
func OpenWindowIntoGDB(isMultiPoints)
  let gdb_file = ''
  for file in ["./ffmpeg_g", expand('%:t:r'), "./build/" . expand('%:t:r'), "a.out", "./build/a.out"]
    if filereadable(file)
      let gdb_file = file
      break
    endif
  endfor

  if gdb_file == '' && !filereadable("./gdb.sh")
    echo "Not found the executable file"
    return -1
  endif

  "let cwd = expand('%:p:h') "BUG:当编辑子目录文件时，会导致gdb无法找到文件
  let cwd = getcwd() "NOTE:使用当前工作目录
  "命令前面使用一个空格可以让当前命令不记录到history
  if has('mac')
    let s:osascript_base = "osascript -e 'tell application \"iTerm2\" to set newWindow to (create window with default profile)' -e 'tell application \"System Events\" to keystroke \""
    let gdb_cmd = filereadable("./gdb.sh") ?
          \   printf("!%s cd %s && ./gdb.sh -o \\\"b %s:%d\\\" -o \\\"r\\\" \" & return & delay 0.01 & key code 36'",
          \          s:osascript_base, cwd, expand('%:t'), line('.')) :
          \   printf("!%s cd %s && gdb %s -o \\\"b %s:%d\\\" -o \\\"r\\\" \" & return & delay 0.01 & key code 36'",
          \          s:osascript_base, cwd, gdb_file, expand('%:t'), line('.'))
  elseif has('linux')
    let s:terminator_prefix = "terminator -x fish -c 'pwd && "
    let gdb_cmd = filereadable("./gdb.sh") ?
          \   printf("!%s./gdb.sh -ex \"b %s:%d\"; exec fish'",
          \          s:terminator_prefix, expand('%'), line('.')) :
          \   printf("!%sgdb %s -ex \"b %s:%d\" -ex \"r\"; exec fish'",
          \          s:terminator_prefix, gdb_file, expand('%'), line('.'))
  endif

  if a:isMultiPoints == 1
    let points = GetAllMarksToGDBDbgPoints()
    if has('mac')
      echo "TODO"
    elseif has('linux')
      let s:terminator_prefix = "terminator -x fish -c 'pwd && "
      let gdb_cmd = filereadable("./gdb.sh") ?
            \   printf("!%s./gdb.sh %s; exec fish'", s:terminator_prefix, points) :
            \   printf("!%sgdb %s %s; exec fish'", s:terminator_prefix, gdb_file, points)
    endif
  endif

  "echo gdb_cmd
  silent exec gdb_cmd
endfunc
" }


func OpenVimWindowIntoGDB(isMultiPoints)
  let gdb_file = ''
  for file in ["./ffmpeg_g", expand('%:t:r'), "./build/" . expand('%:t:r'), "a.out", "./build/a.out"]
    if filereadable(file)
      let gdb_file = file
      break
    endif
  endfor

  if gdb_file == '' && !filereadable("./gdb.sh")
    echo "Not found the executable file"
    return -1
  endif

  "let cwd = expand('%:p:h') "BUG:当编辑子目录文件时，会导致gdb无法找到文件
  let cwd = getcwd() "NOTE:使用当前工作目录
  "命令前面使用一个空格可以让当前命令不记录到history

  if has('mac')
    let gdb_cmd = filereadable("./gdb.sh") ?
          \   printf("cd %s && ./gdb.sh -o \"b %s:%d\" -o \"r\"",
          \          cwd, expand('%:t'), line('.')) :
          \   printf("cd %s && lldb %s -o \"b %s:%d\" -o \"r\"",
          \          cwd, gdb_file, expand('%:t'), line('.'))
  elseif has('linux')
    let gdb_cmd = filereadable("./gdb.sh") ?
          \   printf("./gdb.sh -ex \"b %s:%d\"",
          \          expand('%'), line('.')) :
          \   printf("gdb %s -ex \"b %s:%d\" -ex \"r\"",
          \          gdb_file, expand('%'), line('.'))
  endif

  if a:isMultiPoints == 1
    let points = GetAllMarksToGDBDbgPoints()
    if has('mac')
      echo "TODO"
    elseif has('linux')
      let gdb_cmd = filereadable("./gdb.sh") ?
            \   printf("./gdb.sh %s'", points) :
            \   printf("gdb %s %s'", gdb_file, points)
    endif
  endif

  "echo gdb_cmd
  ""在一个新标签页打开
  silent exec "tabnew | terminal " . gdb_cmd | normal i
  "在底部（一半）打开
  "silent exec "botright split | terminal " . gdb_cmd | normal i
  silent exec "setlocal laststatus=0"
endfunc
  

" Show all snippets command {
" Public Interface for tex.snippets
func GetAllSnippets()
  call UltiSnips#SnippetsInCurrentScope(1)
  let list = []
  for [key, info] in items(g:current_ulti_dict_info)
    call add(list, key)
  endfor
  return list
endfunc
"}


" Fast into head/source file {
func TryFindHeadfile(name)
  if filereadable(a:name . '.hpp')
    return ".hpp"
  elseif filereadable(a:name . '.h')
    return ".h"
  else
    return ""
  endif
endfunc

func FindAndEditHeaderFile(filename,filetype,dir)
  " 定义要搜索的目录数组
  let directories = ['.', 'include', 'inc', '../include', '../inc', a:dir]

  " 遍历目录数组
  for directory in directories
    " 检查目录中是否包含 .h 或 .hpp 文件
    let c_head = directory . '/' .  a:filename  .'.h'
    let cpp_head = directory . '/' .  a:filename  .'.hpp'
    if filereadable(cpp_head) "优先hpp
      execute "e " . cpp_head
      return
    elseif filereadable(c_head)
      execute "e " . c_head
      return
    endif
  endfor
  " 如果没有找到文件，则在当前目录创建一个
  if a:filetype == 'cpp'
    let filetype = '.hpp'
  elseif a:filetype == 'c'
    let filetype = '.h'
  endif

  let answer = confirm("New create: " . a:filename . filetype . "?")
  if answer ==# '1' "Exc键为0,Enter或O键为1（其他键无用）
    execute "e " . a:filename . filetype
  endif
endfunc

func FindAndEditSourceFile(filename,filetype,dir)
  " 定义要搜索的目录数组
  let directories = ['.', '..', 'src', 'source', '../src', '../source', a:dir]
  " 遍历目录数组
  for directory in directories
    " 检查目录中是否包含 .h 或 .hpp 文件
    let c_src = directory . '/' .  a:filename  .'.c'
    let cpp_src = directory . '/' .  a:filename  .'.cpp'
    if filereadable(cpp_src) "优先cpp
      execute "e " . cpp_src
      return
    elseif filereadable(c_src)
      execute "e " . c_src
      return
    endif
  endfor
  " 如果没有找到文件，则在当前目录创建一个
  if a:filetype == 'hpp'
    let filetype = '.cpp'
  elseif a:filetype == 'h'
    let filetype = '.c'
  endif

  let answer = confirm("New create: " . a:filename . filetype . "?")
  if answer ==# '1' "Exc键为0,Enter或O键为1（其他键无用）
    execute "e " . a:filename . filetype
  endif
endfunc

func IntoHeadrOrSourceFile()
  let filename = expand('%:t:r')
  let filetype = expand('%:e')
  let dir = expand('%:p:h')
  if filename == 'main'
    return
  endif
  if filetype == 'cpp' || filetype == 'c'
    call FindAndEditHeaderFile(filename,filetype,dir)
  elseif filetype == 'hpp' || filetype == 'h'
    call FindAndEditSourceFile(filename,filetype,dir)
  endif
endfunc
" }


" Fast start file execution {
func Run()
  exec "w"
  let filetype = &filetype
  let exec_cmd = ''

  if filetype == 'c' || filetype == 'cpp' || expand('%:t') == 'CMakeLists.txt' || expand('%:t') == 'Makefile' || filetype == 'asm'
    let compiler = filetype == 'c' ? 'gcc' : 'g++'
    " NOTE: 1. 直接在源代码中声明 -> 执行程序要传入的参数(只能在第一、二行)
    let args = stridx(getline(1), '// arg') == 0 ? strpart(getline(1), strlen('// arg')) : ''
    if args == ''
      let args = stridx(getline(2), '// arg') == 0 ? strpart(getline(2), strlen('// arg')) : ''
    endif
    let make_cmd = "make -j4 && if [ -f a.out ]; then ./a.out ". args ."; fi"
    let make2_cmd = "make -C build -j4 && if [ -f build/a.out ]; then ./build/a.out ". args ."; fi"
    let cmake_build_cmd = "cmake -B build . && cmake --build build -j4 && if [ -f ./build/a.out ]; then ./build/a.out ". args ."; fi"
    let meson_build_cmd = "meson setup build . && ninja -C build -j4 && if [ -f ./build/a.out ]; then ./build/a.out ". args ."; fi"

    " NOTE: 2. 直接在源代码中声明 -> 编译程序后执行的命令，比如执行程序，或执行测试脚本(只能在第一、二、三行)
    let run = stridx(getline(1), '// run') == 0 ? strpart(getline(1), strlen('// run')) : ''
    if run == ''
      let run = stridx(getline(2), '// run') == 0 ? strpart(getline(2), strlen('// run')) : ''
    endif
    if run == ''
      let run = stridx(getline(3), '// run') == 0 ? strpart(getline(3), strlen('// run')) : ''
    endif
    if run != ''
      let run = " && " . run
    endif

    if filereadable('build.sh')
      let exec_cmd = "!bash -c ./build.sh" . run
    elseif filereadable('Makefile')
      let exec_cmd = "!bash -c '" . make_cmd . run . "'"
    elseif filereadable('./build/Makefile')
      let exec_cmd = "!bash -c '" . make2_cmd . run . "'"
    elseif filereadable('CMakeLists.txt')
      let exec_cmd = "!bash -c '" . cmake_build_cmd . run . "'"
    elseif filereadable('meson.build')
      let exec_cmd = "!bash -c '" . meson_build_cmd . run . "'" 
    else
      " NOTE: 3. 直接在源代码中声明 -> 编译参数(只能在第一行)
      let firstLine = getline(1)
      let remainingChars = stridx(firstLine, filetype == 'c' ? '// gcc' : '// g++') == 0 ? strpart(firstLine, strlen(filetype == 'c' ? '// gcc' : '// g++')) : ''
      let exec_cmd = printf("!%s %% -o %%< -g3 -O0 -Wall -std=%s %s", compiler, filetype == 'c' ? 'c99' : 'c++14', remainingChars)
      let exec_cmd = exec_cmd . ' && ./%<' . args . run
    endif
  elseif filetype == 'python'
    let firstLine = getline(1)
    let remainingChars = stridx(firstLine, '#manim') == 0 ? strpart(firstLine, strlen('#manim')) : ''
    let exec_cmd = remainingChars != '' ? '!manim ' . remainingChars . ' % Demo' : '!python3.10 %'
  elseif &filetype == 'sh'
    :! bash %
  elseif &filetype == 'tex'
    "Vimtex
    normal \ll 
  elseif &filetype == 'markdown'
    :MarkdownPreview
  elseif &filetype == 'html'
    :! open %
  endif

  " NOTE: 4. （最高优先级）直接在源代码中声明 -> 由用户自定义的执行命令(只能在第一行)：
  " 1. 可以定义如何编译
  " 2. 可以定义如何编译+运行
  " 3. 可以定义如何编译+运行+传入参数
  let me = stridx(getline(1), '// ME:') == 0 ? strpart(getline(1), strlen('// ME:')) : ''
  "对于nasm编译器，无法使用// 注释
  if me == ''
    let me = stridx(getline(1), '; ME:') == 0 ? strpart(getline(1), strlen('; ME:')) : ''
  endif
  let exec_cmd = me != '' ? '!' . me : exec_cmd
  if exec_cmd != ''
    exec exec_cmd
  endif
endfunc
" }

" Switch Theme {
func ToggleTheme()
  if g:current_theme == 'dark'
    set background=dark
    colorscheme seoul256
    let g:current_theme = 'light'
  else
    "set background=light
    "colorscheme oxocarbon
    colorscheme vscode
    let g:current_theme = 'dark'
  endif
endfunc
" }

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                  5. 自动执行命令区域                              "
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Auto add File Content{
func SetTitle()
  if &filetype == 'sh'
    call setline(1, "#!/bin/bash")
  endif
  if &filetype == 'cpp'
    call setline(1, "#include <iostream>")
  endif
  if &filetype == 'c'
    call setline(1, "#include <stdio.h>")
  endif
  if &filetype == 'python'
    call setline(1, "#!/usr/local/bin/python3.10")
  endif
  call setline(2,"")
  normal G
endfunc
" }

"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"                  6. Coc-nvim 区域                                 "
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
func DiagnosticNotify() abort
  let l:info = get(b:, 'coc_diagnostic_info', {})
  if empty(l:info) | return '' | endif
  let l:msgs = []
  let l:level = 'info'
   if get(l:info, 'warning', 0)
    let l:level = 'warn'
  endif
  if get(l:info, 'error', 0)
    let l:level = 'error'
  endif
 
  if get(l:info, 'error', 0)
    call add(l:msgs, 'Errors: ' . l:info['error'])
  endif
  if get(l:info, 'warning', 0)
    call add(l:msgs, 'Warnings: ' . l:info['warning'])
  endif
  if get(l:info, 'information', 0)
    call add(l:msgs, 'Infos: ' . l:info['information'])
  endif
  if get(l:info, 'hint', 0)
    call add(l:msgs, 'Hints: ' . l:info['hint'])
  endif
  let l:msg = join(l:msgs, "\n")
  "if empty(l:msg) | let l:msg = ' All OK' | endif
  if empty(l:msg) | return 0 | endif
  call v:lua.coc_diag_notify(l:msg, l:level)
endfunc
