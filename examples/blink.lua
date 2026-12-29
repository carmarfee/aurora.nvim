-- Run from the project root: nvim --clean -S examples/blink.lua
local api = vim.api
local blink = vim.env.AURORA_BLINK or vim.fn.stdpath("data") .. "/lazy/blink.cmp"
assert(
  vim.fn.filereadable(blink .. "/lua/blink/cmp/init.lua") == 1,
  "Set AURORA_BLINK to a local blink.cmp v1 checkout"
)
vim.opt.runtimepath:prepend(blink)
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd("colorscheme aurora")

local buf = api.nvim_create_buf(false, true)
api.nvim_buf_set_name(buf, "rain.go")
api.nvim_buf_set_lines(buf, 0, -1, false, {
  "package audio",
  "",
  "const (",
  '\trainCity   = "city.wav"',
  '\trainForest = "forest.wav"',
  '\trainHarbor = "harbor.wav"',
  '\trainWindow = "window.wav"',
  ")",
  "",
  "func track() string {",
  "\treturn ",
  "}",
})
api.nvim_set_current_buf(buf)
vim.g.go_highlight_functions = 1
vim.bo.filetype = "go"
vim.bo.tabstop = 4
vim.wo.number = true
vim.wo.cursorline = true
vim.wo.winbar = "  %t  /  Scratch  %=  blink.cmp  "
vim.wo.statusline = "  Arai  Complete    Ctrl-N/P  Move    Ctrl-Y  Accept    Ctrl-E  Cancel  "
api.nvim_win_set_cursor(0, { 11, 0 })

local function buffers()
  return { buf }
end

require("blink.cmp").setup({
  fuzzy = { implementation = "lua", sorts = { "label" } },
  cmdline = { enabled = false },
  sources = {
    default = { "buffer" },
    -- The buffer source normally skips scratch buffers.
    providers = { buffer = { opts = { get_bufnrs = buffers } } },
  },
  completion = {
    ghost_text = { enabled = true },
    list = { selection = { auto_insert = false } },
    menu = {
      border = "rounded",
      draw = { gap = 2, columns = { { "label" }, { "kind" }, { "source_name" } } },
    },
  },
})
