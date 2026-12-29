-- No plugins on the runtime path. Run with nvim --clean --headless -l tests/integrations.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
local api = vim.api
local aurora = require("aurora")
local function get(name, link)
  return api.nvim_get_hl(0, { name = name, link = link or false, create = false })
end

-- Make accidental attempts to load optional dependencies observable, even
-- when wrapped in pcall. The theme must also leave plugin setup to the user.
local attempts = {}
for _, module in ipairs({ "blink.cmp", "gitsigns", "snacks" }) do
  package.preload[module] = function()
    table.insert(attempts, module)
    error("Unexpected plugin load")
  end
end

local function apply(opts)
  aurora.setup(opts)
  vim.cmd("colorscheme aurora")
  assert(#attempts == 0, vim.inspect(attempts))
end

local samples = {
  blink = "BlinkCmpLabelMatch",
  gitsigns = "GitSignsAdd",
  snacks = "SnacksPickerMatch",
}
for disabled in pairs(samples) do
  apply({ integrations = { [disabled] = false } })
  for name, group in pairs(samples) do
    assert(vim.tbl_isempty(get(group, true)) == (disabled == name), group)
  end
end
apply({ integrations = { blink = false, gitsigns = false, snacks = false } })
for _, group in pairs(samples) do
  assert(vim.tbl_isempty(get(group)), group)
end
assert(get("Function").fg == 0x62E6FA)

for _, invalid in ipairs({ false, { snacks = "yes" }, { blnik = false } }) do
  assert(not pcall(aurora.setup, { integrations = invalid }))
end
vim.cmd("colorscheme aurora")
assert(vim.tbl_isempty(get("SnacksPickerMatch")))

-- All three integrations follow palette overrides. Changing a link's target
-- at runtime updates both matching ranges without reloading the scheme.
apply({ variant = "mist", palette = { func = "#99CDFF", string = "#A1EBB1", error = "#FDABAB" } })
assert(get("BlinkCmpLabelMatch", true).link == "PmenuMatch")
assert(get("SnacksPickerMatch", true).link == "PmenuMatch")
assert(get("SnacksPickerMatch").fg == 0x99CDFF and get("BlinkCmpKindMethod").fg == 0x99CDFF)
assert(get("GitSignsChange").fg == 0x99CDFF and get("GitSignsAdd").fg == 0xA1EBB1)
assert(get("GitSignsDelete").fg == 0xFDABAB and not get("GitSignsAddLn").fg)
assert(get("SnacksDashboardHeader").fg == 0x99CDFF and get("SnacksInputIcon").fg == 0x99CDFF)
assert(get("SnacksNotifierBorderError").fg == 0xFDABAB and get("SnacksNotifierTitleError").bold)
assert(get("SnacksIndentScope").nocombine and get("BlinkCmpLabelDeprecated").strikethrough)
for _, name in ipairs({ "BlinkCmpMenuSelection", "SnacksPickerListCursorLine" }) do
  assert(get(name).bg == get("Visual").bg and not get(name).fg, name)
end
api.nvim_set_hl(0, "PmenuMatch", { fg = "#EFB461" })
assert(get("BlinkCmpLabelMatch").fg == 0xEFB461 and get("SnacksPickerMatch").fg == 0xEFB461)
assert(get("Function").fg == 0x99CDFF)

vim.o.termguicolors = false
apply()
assert(get("BlinkCmpLabelMatch").ctermfg == 81 and get("GitSignsAddLn").ctermbg == 23)
assert(get("SnacksPickerMatch").ctermfg == 81 and get("SnacksNotifierBorderError").ctermbg == 236)
vim.g.aurora_terminal_profile = true
vim.cmd("colorscheme aurora")
assert(get("SnacksNotifierBorderError").ctermbg == 0)
assert(#attempts == 0)
print("Aurora integrations OK: no dependencies, switches, overrides, live links and terminal colors")
