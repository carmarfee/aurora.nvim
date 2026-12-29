-- Run from the project root: nvim --clean -S examples/preview.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
-- Leave true-color detection to Neovim, including on macOS Terminal.
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.laststatus = 2

-- These switches are read when the bundled Go syntax file first loads.
vim.g.go_highlight_functions = 1
vim.g.go_highlight_function_calls = 1
vim.g.go_highlight_operators = 1
vim.cmd("colorscheme aurora")
vim.cmd("edit examples/rain.go")
vim.opt_local.tabstop = 4
vim.opt_local.statusline = "  %t  %=  %l:%c  |  %y  |  Aurora  "
vim.api.nvim_win_set_cursor(0, { 8, 10 })
