-- From the project root: nvim --clean -S examples/customize.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
local aurora = require("aurora")
local api = vim.api
local lines = vim.fn.readfile("examples/rain.go")
local buf = api.nvim_create_buf(false, true)
api.nvim_buf_set_name(buf, "rain.go")
api.nvim_buf_set_lines(buf, 0, -1, false, lines)
api.nvim_set_current_buf(buf)
vim.g.go_highlight_functions = 1
vim.g.go_highlight_function_calls = 1
vim.g.go_highlight_operators = 1
vim.bo.filetype = "go"
vim.bo.tabstop = 4
vim.bo.modifiable = false
vim.wo.number = true
vim.wo.numberwidth = 3
vim.wo.cursorline = true
vim.wo.winbar = "  rain.go  /  Scratch  %=  Aurora  /  Highlight lab  "
vim.o.laststatus = 2
api.nvim_win_set_cursor(0, { 8, 10 })

-- Apply actual groups to fixed ranges without requiring a Go parser or a plugin.
local ns = api.nvim_create_namespace("aurora.customize")
local function track(row, group)
  local first, last = lines[row]:find("track", 1, true)
  api.nvim_buf_set_extmark(buf, ns, row - 1, first - 1, { end_col = last, hl_group = group })
end
track(6, "@function")
track(15, "@function.call")

-- These samples are virtual text. Reloading the scheme repaints them in place.
local function sample(row, group, text)
  local chunks = text and { { ("%-21s"):format(group), "LineNr" }, { text, group } } or { { group, "Title" } }
  api.nvim_buf_set_extmark(buf, ns, row - 1, 0, { virt_text = chunks, virt_text_win_col = 38 })
end
sample(2, "Typography")
sample(3, "Comment", "// rain")
sample(4, "@function", "track")
sample(5, "@function.call", "track")
sample(9, "Shared matches")
sample(10, "PmenuMatch", "rain")
sample(11, "BlinkCmpLabelMatch", "rain")
sample(12, "SnacksPickerMatch", "rain")
sample(15, "Custom group")
sample(16, "AuroraBadge", " AURORA ")

local overrides = {
  Comment = { fg = "string" },
  ["@function.call"] = { fg = "number", underline = true },
  PmenuMatch = { fg = "number" },
  BlinkCmpLabelMatch = { fg = "type", underline = true },
  AuroraBadge = { fg = "bg", bg = "string", bold = true },
}
local state
local function flag(enabled)
  return enabled and "on" or "off"
end
local function apply()
  aurora.setup({
    transparent = state.transparent,
    bold = state.bold,
    italic = state.italic,
    highlights = state.overrides and overrides or {},
  })
  vim.cmd("colorscheme aurora")
  vim.wo.statusline = ("  t Transparent %s    b Bold %s    i Italic %s    o Overrides %s  %%=r Reset  "):format(
    flag(state.transparent),
    flag(state.bold),
    flag(state.italic),
    flag(state.overrides)
  )
end

local function reset()
  state = { transparent = false, bold = true, italic = true, overrides = false }
  apply()
end
for key, option in pairs({ t = "transparent", b = "bold", i = "italic", o = "overrides" }) do
  vim.keymap.set("n", key, function()
    state[option] = not state[option]
    apply()
  end, { buffer = buf, desc = "Toggle " .. option })
end
vim.keymap.set("n", "r", reset, { buffer = buf, desc = "Restore Aurora defaults" })
reset()
