-- From the project root: nvim --clean -S examples/gitsigns.lua
local api = vim.api
local root = vim.fn.getcwd()
local plugin = vim.env.AURORA_GITSIGNS or vim.fn.stdpath("data") .. "/lazy/gitsigns.nvim"
assert(vim.fn.executable("git") == 1, "This lab needs Git on PATH")
assert(
  vim.fn.filereadable(plugin .. "/lua/gitsigns.lua") == 1,
  "Set AURORA_GITSIGNS to a local gitsigns.nvim checkout"
)
local rain = vim.fn.readfile("examples/rain.go")
vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:prepend(vim.fn.fnamemodify(plugin, ":p"))
vim.g.go_highlight_functions = 1
vim.g.go_highlight_function_calls = 1
vim.g.go_highlight_operators = 1
vim.cmd("colorscheme aurora")

-- Keep the index and both versions of rain.go inside Nvim's temporary directory.
local dir = vim.fn.tempname()
assert(vim.fn.mkdir(dir) == 1)
api.nvim_create_autocmd("VimLeavePre", {
  once = true,
  callback = function()
    vim.fn.chdir(root)
    vim.fn.delete(dir, "rf")
  end,
})
assert(vim.fn.chdir(dir) ~= "")

-- Isolate Git and Gitsigns from repository overrides inherited by this session.
for name in pairs(vim.fn.environ()) do
  if name:match("^GIT_") then
    vim.env[name] = nil
  end
end
vim.env.GIT_CONFIG_GLOBAL = dir .. "/gitconfig"
vim.env.GIT_CONFIG_NOSYSTEM = "1"
local function git(...)
  local result = vim.system({ "git", ... }, { cwd = dir }):wait()
  assert(result.code == 0, result.stderr)
end

local file = dir .. "/rain.go"
git("init", "-q")
assert(vim.fn.writefile(rain, file) == 0)
git("add", "rain.go") -- The index is the baseline. No commit needed.

rain[8] = '\t\treturn "thunder.wav"'
table.insert(rain, 15, '\tfmt.Println("Level", level)')
table.remove(rain, 5)
assert(vim.fn.writefile(rain, file) == 0)

local gs = require("gitsigns")
gs.setup({
  auto_attach = false,
  signs_staged_enable = false,
  signs = { add = { text = "+" }, change = { text = "~" }, delete = { text = "-" } },
  numhl = true,
  linehl = true,
})

vim.cmd("edit " .. vim.fn.fnameescape(file))
gs.attach()
vim.bo.tabstop = 4
vim.wo.number = true
vim.wo.signcolumn = "yes"
vim.o.laststatus = 2
vim.wo.statusline = "  %t  |  [c ]c  Navigate    gp  Preview    gl  Lines    gn  Numbers  %=  %l:%c  "
api.nvim_win_set_cursor(0, { 7, 0 })

local function map(key, action, desc)
  vim.keymap.set("n", key, action, { buffer = true, desc = desc })
end
map("[c", function()
  gs.nav_hunk("prev")
end, "Previous hunk")
map("]c", function()
  gs.nav_hunk("next")
end, "Next hunk")
map("gp", gs.preview_hunk, "Preview the current hunk")
map("gl", gs.toggle_linehl, "Toggle line highlights")
map("gn", gs.toggle_numhl, "Toggle line number highlights")
