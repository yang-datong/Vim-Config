---@diagnostic disable: undefined-global

--  Perl,Ruby 插件的checkhealth警告
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

--============================== UltiSnips ========================================
function GetAllSnippets()
  vim.cmd('call UltiSnips#SnippetsInCurrentScope(1)')
  local list = {}
  for key, info in pairs(vim.g.current_ulti_dict_info) do
    table.insert(list, key)
  end
  table.sort(list)

  local show = ""
  local tmp = list[1]
  for _, cmd in ipairs(list) do
    if cmd:sub(1, 1) == tmp:sub(1, 1) then
      show = show .. cmd .. "\t"
    else
      show = show .. "\n" .. cmd .. "\t"
      tmp = cmd
    end
  end

  vim.notify(show, "info", {
      title = "List of all available snippets for the current file",
      on_open = function(win)
        local buf = vim.api.nvim_win_get_buf(win)
        vim.api.nvim_buf_set_option(buf, "filetype", "markdown")
      end,
    })

end

--============================== Coc vim ========================================
-- 限制 coc.nvim 工作区只在当前 cwd 及子目录内解析（跨 macOS / Linux）
local function build_coc_ignored_folders(cwd)
  local ignored = {
    "$HOME",
    "$HOME/.cargo/**",
    "$HOME/.rustup/**",
    "$HOME/pkg/mod/**",
    "$HOMEBREW_PREFIX/**",
  }
  local dir = vim.fn.fnamemodify(cwd, ":h")
  while dir ~= "" do
    table.insert(ignored, dir)
    local parent = vim.fn.fnamemodify(dir, ":h")
    if parent == dir then break end
    dir = parent
  end
  return ignored
end

local function apply_coc_cwd_workspace(cwd)
  local ignored = build_coc_ignored_folders(cwd)
  local cfg = vim.g.coc_user_config or {}
  cfg["workspace.ignoredFolders"] = ignored
  cfg["workspace.bottomUpFiletypes"] = { "*" }
  vim.g.coc_user_config = cfg

  if vim.fn.exists("*coc#rpc#ready") == 1 and vim.fn["coc#rpc#ready"]() == 1 then
    vim.fn["coc#config"]("workspace.ignoredFolders", ignored)
  end
end

if vim.g.is_coc_vim ~= 0 then
  apply_coc_cwd_workspace(vim.fn.getcwd())

  vim.api.nvim_create_autocmd("DirChanged", {
    group = vim.api.nvim_create_augroup("CocScopeWorkspaceToCwd", { clear = true }),
    callback = function(ev)
      local new_cwd = (ev.file and ev.file ~= "") and ev.file or vim.fn.getcwd()
      apply_coc_cwd_workspace(new_cwd)
    end,
  })
end

--coc的函数补充后使用<C-j> <C-k>来跳转到上、下参数
vim.opt.updatetime = 300 -- or 100
local keyset = vim.keymap.set
local opts = {silent = true, noremap = true, expr = true, replace_keycodes = false}
keyset("i", "<Down>", 'coc#pum#visible() ? coc#pum#next(1) : v:lua.CheckBackspace() ? "<Down>" : coc#refresh()', opts)
keyset("i", "<Up>", [[coc#pum#visible() ? coc#pum#prev(1) : "\<Up>"]], opts)
keyset("i", "<cr>", [[coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"]], opts)
-- 检查光标是否在一行的开头，或者光标前面的字符是否是空白字符

function _G.CheckBackspace()
  local col = vim.fn.col('.') - 1
  return col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') ~= nil
end

-- Use K to show documentation in preview window
function _G.show_docs()
    local cw = vim.fn.expand('<cword>')
    if vim.fn.index({'vim', 'help'}, vim.bo.filetype) >= 0 then
        vim.api.nvim_command('h ' .. cw)
    elseif vim.api.nvim_eval('coc#rpc#ready()') then
        vim.fn.CocActionAsync('doHover')
    else
        vim.api.nvim_command('!' .. vim.o.keywordprg .. ' ' .. cw)
    end
end
keyset("n", "K", '<CMD>lua _G.show_docs()<CR>', {silent = true})

 --Use `:CocDiagnostics` to get all diagnostics of current buffer in location list
keyset("n", "[g", "<Plug>(coc-diagnostic-prev)", {silent = true})
keyset("n", "]g", "<Plug>(coc-diagnostic-next)", {silent = true})

-- "" Coc-vim jump definition
keyset("n", "gd", "<Plug>(coc-definition)", {silent = true})  --全能包括了vim默认的gf功能
--if vim.bo.filetype == 'python' or vim.bo.filetype == 'cpp' or vim.bo.filetype == 'c' or vim.bo.filetype == 'hpp' or vim.bo.filetype == 'h' or vim.api.nvim_get_var('is_vim_studio') == 1 then
  --keyset("n", "gf", "<Plug>(coc-definition)", {silent = true})
--end
keyset("n", "gt", "<Plug>(coc-type-definition)", {silent = true}) --对变量使用，比如对uint8_t使用会跳到typedef处，但是gd也可以跳，目前不太清楚有什么区别
keyset("n", "gi", "<Plug>(coc-implementation)", {silent = true}) --貌似没什么用
keyset("n", "gr", "<Plug>(coc-references)", {silent = true}) --通过小窗口的方式，查看交叉引用

-- Remap keys for apply code actions at the cursor position.
local opts = {silent = true, nowait = true}
keyset("x", "<leader>a", "<Plug>(coc-codeaction-selected)", opts)
keyset("n", "<leader>a", "<Plug>(coc-codeaction-selected)", opts)

keyset("n", "<leader>ac", "<Plug>(coc-codeaction-cursor)", opts)
-- Remap keys for apply source code actions for current file.
keyset("n", "<leader>as", "<Plug>(coc-codeaction-source)", opts)
keyset("n", "<leader>qf", "<Plug>(coc-fix-current)", opts) --快速修复操作代码建议
keyset("n", "<leader>rn", "<Plug>(coc-rename)", {silent = true}) --当前文件内字符共同重新命令

-- Remap keys for apply refactor code actions.
keyset("n", "<leader>re", "<Plug>(coc-codeaction-refactor)", { silent = true })
keyset("x", "<leader>r", "<Plug>(coc-codeaction-refactor-selected)", { silent = true })
keyset("n", "<leader>r", "<Plug>(coc-codeaction-refactor-selected)", { silent = true })

keyset("n", "<C-c>", "<Plug>(coc-cursors-position)", {silent = true})
keyset("n", "<C-x>", "<Plug>(coc-cursors-word)", {silent = true})
keyset("x", "<C-x>", "<Plug>(coc-cursors-range)", {silent = true})

vim.api.nvim_create_augroup('CocGroup', {})

-- 高亮显示符号及其引用（鼠标处于空闲状态） 
vim.api.nvim_create_autocmd('CursorHold', {
  group = 'CocGroup',
  callback = function()
    if vim.b.coc_enabled ~= 0 then
      pcall(vim.fn.CocActionAsync, 'highlight')
    end
  end,
  desc = 'Highlight symbol under cursor on CursorHold'
})

-- Update signature help on jump placeholder
vim.api.nvim_create_autocmd('User', {
  group = 'CocGroup',
  pattern = 'CocJumpPlaceholder',
  command = "call CocActionAsync('showSignatureHelp')",
  desc = 'Update signature help on jump placeholder'
})

--======================================================================
--" Option {
--  "CocInstall coc-clangd coc-jedi coc-sh  coc-java coc-html coc-rome  coc-texlab coc-vimlsp coc-highlight coc-git coc-tsserver coc-cmake coc-json
--    "- CocInstall -> https://github.com/neoclide/coc.nvim/wiki/Using-coc-extensions
--  "语法检查：
--    "- python : CocInstall coc-pyright
--    "- js : coc-eslint
--    "- shell: brew install shellcheck
--  "显示snipt片段的提示:
--    "- CocInstall coc-snippets
--  "clangd 配置语法识别参数:
--    "- 文件在 用户目录下的 compile_flags.txt文件，比如配置头文件路径
--  "Coc 自动导入包 CocAction 类似于java import 包
--
--  "卸载：
--    "- :CocList extensions
--    "- 选中按<Tab> 再按u



--============================== Notify ====================================
local coc_status_record = {}

function coc_status_notify(msg, level)
  local notify_opts = { title = "LSP Status", timeout = 500, hide_from_history = true, on_close = reset_coc_status_record }
  if coc_status_record and coc_status_record.id then
    notify_opts["replace"] = coc_status_record.id
  end
  coc_status_record = vim.notify(msg, level, notify_opts)
end

function reset_coc_status_record(window)
  coc_status_record = {}
end

local coc_diag_record = {}

function coc_diag_notify(msg, level)
  local notify_opts = { title = "LSP Diagnostics", timeout = 500, on_close = reset_coc_diag_record }
  if coc_diag_record and coc_diag_record.id then
    notify_opts["replace"] = coc_diag_record.id
  end
  coc_diag_record = vim.notify(msg, level, notify_opts)
end

function reset_coc_diag_record(window)
  coc_diag_record = {}
end

--============================== Vim-Marks ====================================
require'marks'.setup {
  default_mappings = true,
  builtin_marks = { ".", "<", ">", "^" },
  cyclic = true,
  force_write_shada = false,
  refresh_interval = 250,
  sign_priority = { lower=10, upper=15, builtin=8, bookmark=20 },
  excluded_filetypes = {},
  excluded_buftypes = {},
  bookmark_0 = {
    sign = "⚑",
    virt_text = "hello world",
    annotate = false,
  },
  mappings = {}
}



--============================== nvim-Treesitter ===============================
require('nvim-treesitter').setup()
require('nvim-treesitter').install({ "asm", "nasm", "glsl", "c", "cpp", "python", "bash" })

local ts_highlight_filetypes = {
  asm = true,
  nasm = true,
  glsl = true,
}

local c_cpp_filetypes = {
  c = true,
  cpp = true,
}

local LARGE_FILE_MAX_BYTES = 300 * 1024
local LARGE_FILE_MAX_LINES = 5000

local function is_ts_eligible_buffer(buf, max_filesize, max_lines)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return false, false
  end
  if vim.b[buf].is_large_file == 1 then
    return false, true
  end
  if vim.api.nvim_buf_line_count(buf) > max_lines then
    return false, true
  end
  local filename = vim.api.nvim_buf_get_name(buf)
  if filename ~= "" then
    local ok, stats = pcall(vim.uv.fs_stat, filename)
    if ok and stats and stats.size > max_filesize then
      return false, true
    end
  end
  return true, false
end

local function apply_c_cpp_highlight_guard(buf)
  local ft = vim.bo[buf].filetype
  if not c_cpp_filetypes[ft] then return end

  local _, is_large = is_ts_eligible_buffer(buf, LARGE_FILE_MAX_BYTES, LARGE_FILE_MAX_LINES)
  if not is_large then return end

  if vim.bo[buf].syntax ~= "OFF" then
    vim.bo[buf].syntax = "OFF"
  end
  pcall(vim.treesitter.stop, buf)
  vim.b[buf].coc_enabled = 0
end

local function apply_treesitter_folding(buf)
  local ft = vim.bo[buf].filetype
  if ft == "" then return end

  local eligible, is_large = is_ts_eligible_buffer(buf, LARGE_FILE_MAX_BYTES, LARGE_FILE_MAX_LINES)
  local use_ts_fold = false
  if eligible then
    local lang = vim.treesitter.language.get_lang(ft) or ft
    local ok_lang = lang ~= "" and pcall(vim.treesitter.language.add, lang)
    use_ts_fold = ok_lang and vim.treesitter.query.get(lang, "folds") ~= nil
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf and not vim.wo[win].diff then
      if use_ts_fold then
        vim.wo[win].foldmethod = "expr"
        vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      elseif is_large then
        vim.wo[win].foldmethod = "manual"
      end
    end
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TreesitterHighlightAndFold', { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    if ts_highlight_filetypes[ev.match] then
      local eligible = is_ts_eligible_buffer(buf, LARGE_FILE_MAX_BYTES, LARGE_FILE_MAX_LINES)
      if eligible then
        pcall(vim.treesitter.start, buf)
      end
    end
    apply_c_cpp_highlight_guard(buf)
    apply_treesitter_folding(buf)
  end,
})

vim.api.nvim_create_autocmd('Syntax', {
  group = vim.api.nvim_create_augroup('CCppLargeSyntaxGuard', { clear = true }),
  pattern = { 'c', 'cpp' },
  callback = function(ev)
    apply_c_cpp_highlight_guard(ev.buf)
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  group = vim.api.nvim_create_augroup('TreesitterWindowFoldSync', { clear = true }),
  callback = function(ev)
    apply_c_cpp_highlight_guard(ev.buf)
    apply_treesitter_folding(ev.buf)
  end,
})

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) then
    apply_c_cpp_highlight_guard(buf)
    apply_treesitter_folding(buf)
  end
end

--============================== gtrans ========================================
require('gtrans').setup()
