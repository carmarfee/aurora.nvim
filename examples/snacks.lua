-- From the project root: nvim --clean -S examples/snacks.lua
local snacks = vim.env.AURORA_SNACKS or vim.fn.stdpath("data") .. "/lazy/snacks.nvim"
assert(
  vim.fn.filereadable(snacks .. "/lua/snacks/init.lua") == 1,
  "Set AURORA_SNACKS to the root of a local snacks.nvim checkout"
)
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd("colorscheme aurora")
vim.opt.runtimepath:append(snacks)
local pick = require("snacks").picker.pick

-- Keep the candidates local and in a predictable order without a file finder.
local items = {}
for _, file in ipairs({
  "examples/rain.go",
  "examples/rain.lua",
  "examples/rain.kt",
  "examples/rain.dart",
  "examples/preview.lua",
  "lua/aurora/palette.lua",
  "lua/aurora/ui.lua",
  "colors/aurora.lua",
}) do
  items[#items + 1] = { text = file, file = file }
end

-- Snacks opens its history under stdpath("data") when creating the picker.
-- Use Neovim's temporary directory and restore the environment immediately.
local data_home = vim.env.XDG_DATA_HOME
vim.env.XDG_DATA_HOME = vim.fn.tempname()
local ok, picker = pcall(pick, {
  title = "Aurora files",
  items = items,
  format = "file",
  preview = "file",
  pattern = "rain",
  sort = { fields = { "idx" } },
  prompt = "> ",
  icons = {
    files = { enabled = false },
    ui = { selected = "[x] ", unselected = "[ ] " },
  },
  confirm = "close",
})
vim.env.XDG_DATA_HOME = data_home
assert(ok, picker)
return picker
