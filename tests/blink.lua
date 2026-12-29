-- Optional integration test: nvim --clean --headless -l tests/blink.lua
local api = vim.api
dofile("examples/blink.lua")
local cmp = require("blink.cmp")
assert(
  vim.wait(2000, function()
    return vim.fn.exists("#BlinkCmpHighlights#ColorScheme") == 1
  end),
  "blink.cmp did not finish setup"
)

local function check_colors()
  for name, target in pairs({
    Menu = "Pmenu",
    MenuBorder = "FloatBorder",
    MenuSelection = "Visual",
    Label = "Identifier",
    LabelMatch = "PmenuMatch",
    KindText = "String",
    GhostText = "LspInlayHint",
    Doc = "NormalFloat",
    DocBorder = "FloatBorder",
  }) do
    local group = "BlinkCmp" .. name
    assert(api.nvim_get_hl(0, { name = group, link = true }).link == target, group)
  end
end
check_colors()
vim.cmd("colorscheme habamax")
require("aurora").setup({ integrations = { blink = false } })
vim.cmd("colorscheme aurora")
assert(api.nvim_get_hl(0, { name = "BlinkCmpMenuSelection", link = true }).link == "PmenuSel")
require("aurora").setup()
vim.cmd("colorscheme aurora")
check_colors()

local function check_completion()
  assert(
    vim.wait(2000, function()
      return cmp.is_menu_visible() and cmp.is_ghost_text_visible()
    end),
    "Missing completion menu or ghost text"
  )
  local menu
  for _, win in ipairs(api.nvim_list_wins()) do
    if vim.bo[api.nvim_win_get_buf(win)].filetype == "blink-cmp-menu" then
      menu = win
    end
  end
  local highlights = vim.wo[assert(menu, "Missing menu window")].winhighlight
  for _, link in ipairs({
    "Normal:BlinkCmpMenu",
    "FloatBorder:BlinkCmpMenuBorder",
    "CursorLine:BlinkCmpMenuSelection",
  }) do
    assert(highlights:find(link, 1, true), link)
  end
  local lines = api.nvim_buf_get_lines(api.nvim_win_get_buf(menu), 0, -1, false)
  local items = cmp.get_items()
  assert(#lines == 4 and #items == 4)
  for i, label in ipairs({ "rainCity", "rainForest", "rainHarbor", "rainWindow" }) do
    assert(items[i].source_id == "buffer" and items[i].label == label)
    assert(lines[i]:match(label .. "%s+Text%s+Buffer"))
  end
  local marks = api.nvim_buf_get_extmarks(0, -1, 0, -1, { type = "virt_text", details = true })
  assert(vim.deep_equal(marks[1][4].virt_text, { { "nCity", "BlinkCmpGhostText" } }))
  assert(cmp.select_next() and vim.wait(1000, function()
    return cmp.get_selected_item_idx() == 2
  end))
  assert(vim.fn.getline(".") == "\treturn rai")
  assert(cmp.accept() and vim.wait(1000, function()
    return not cmp.is_visible()
  end))
end

-- Feedkeys batches edits, so request completion explicitly with Ctrl-Space.
-- Stay in Insert mode while blink schedules its popup and applies the edit.
local ok, err
vim.keymap.set("i", "<F5>", function()
  ok, err = pcall(check_completion)
end, { buffer = true })
vim.o.showmode = false
api.nvim_feedkeys(vim.keycode("Arai<C-Space><F5><Esc>"), "xt", false)
assert(ok, err)
assert(vim.fn.getline(".") == "\treturn rainForest" and vim.bo.buftype == "nofile")
print("blink.cmp OK: theme reload, buffer candidates, menu, ghost text and acceptance")
