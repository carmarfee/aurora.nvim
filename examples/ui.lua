-- From the project root: nvim --clean -S examples/ui.lua
local api = vim.api
local rain = vim.fn.readfile("examples/rain.go")
vim.opt.runtimepath:prepend(vim.fn.getcwd())
-- Match the Go syntax options in the basic preview.
vim.g.go_highlight_functions = 1
vim.g.go_highlight_function_calls = 1
vim.g.go_highlight_operators = 1
vim.cmd("colorscheme aurora")

local function scratch(name, lines)
  local buf = api.nvim_create_buf(false, true)
  api.nvim_buf_set_name(buf, name)
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  api.nvim_set_current_buf(buf)
  vim.bo.filetype = "go"
  vim.opt_local.tabstop = 4
  vim.opt_local.number = true
  vim.opt_local.numberwidth = 3
  vim.opt_local.cursorline = true
  return buf
end

local editor = scratch("rain.go", rain)
vim.wo.winbar = "  %t  /  Scratch  %=  Simulated type hints  "
vim.wo.statusline = "  za  Fold    gt  Diff    12G i Ctrl-N  Complete  %=  %l:%c  "
vim.bo.complete = "."
vim.opt_local.foldcolumn = "1"
vim.cmd("6,11fold")
api.nvim_win_set_cursor(0, { 6, 0 })

-- Static inline text uses the same highlight as LSP hints. No server runs.
local hints = api.nvim_create_namespace("aurora.ui.hints")
local function hint(row, kind)
  local col = assert(rain[row]:find(" :=", 1, true)) - 1
  api.nvim_buf_set_extmark(editor, hints, row - 1, col, {
    virt_text = { { ": " .. kind, "LspInlayHint" } },
    virt_text_pos = "inline",
  })
end
hint(14, "int")
hint(15, "string")

-- Remove the comment, change the sample and add a log line in a separate copy.
local after = vim.deepcopy(rain)
after[8] = '\t\treturn "thunder.wav"'
table.insert(after, 15, '\tfmt.Println("Level", level)')
table.remove(after, 5)

vim.cmd("tab split")
scratch("Diff (before)", rain)
vim.wo.winbar = "  Before  %=  rain.go  "
vim.wo.statusline = "  [c  Prev    ]c  Next  %=  %l:%c  "
vim.cmd("rightbelow vsplit")
scratch("Diff (after)", after)
vim.wo.winbar = "  After  %=  rain.go  "
vim.wo.statusline = "  Ctrl-W w  Switch    gT  Back  "
vim.cmd("diffthis")
vim.cmd("wincmd h")
vim.cmd("diffthis")
vim.cmd("diffupdate")
vim.cmd("tabprevious")
