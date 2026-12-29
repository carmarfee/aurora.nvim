-- Optional integration test: nvim --clean --headless -l tests/snacks.lua
local api = vim.api
local editor, data = api.nvim_get_current_buf(), vim.fn.stdpath("data")
local picker = dofile("examples/snacks.lua")
assert(vim.fn.stdpath("data") == data and not vim.startswith(picker.history.path, data .. "/"))

local function preview(file)
  local lines = vim.fn.readfile(file)
  assert(
    vim.wait(3000, function()
      local item, win = picker:current(), picker.preview.win
      return item
        and item.file == file
        and win:valid()
        and vim.deep_equal(api.nvim_buf_get_lines(win.buf, 0, -1, false), lines)
    end, 10),
    "Missing preview for " .. file
  )
end
preview("examples/rain.go")
local input, list = picker.input.win, picker.list.win
assert(api.nvim_get_current_win() == input.win and picker.input:get() == "rain")
assert(#picker:items() == 4 and vim.wo[input.win].statuscolumn:find("SnacksPickerPrompt"))
assert(
  vim.wo[list.win].cursorline and vim.wo[list.win].winhighlight:find("CursorLine:SnacksPickerListCursorLine")
)

-- Tab marks one file and moves the current line and preview to the next.
api.nvim_feedkeys(vim.keycode("<Tab>"), "mx", false)
preview("examples/rain.lua")
assert(picker:selected()[1].file == "examples/rain.go")
local groups = {}
for _, mark in ipairs(api.nvim_buf_get_extmarks(list.buf, -1, 0, { 0, -1 }, { details = true })) do
  local detail = mark[4]
  if detail.hl_group then
    groups[detail.hl_group] = true
  end
  for _, chunk in ipairs(detail.virt_text or {}) do
    if chunk[2] == "SnacksPickerSelected" then
      groups[chunk[2]] = vim.trim(chunk[1]) == "[x]"
    end
  end
end
assert(
  groups.SnacksPickerMatch
    and groups.SnacksPickerSelected
    and groups.SnacksPickerDir
    and groups.SnacksPickerFile
)

local function check_colors()
  for suffix, target in pairs({
    [""] = "NormalFloat",
    Border = "FloatBorder",
    Title = "FloatTitle",
    Prompt = "Title",
    Match = "PmenuMatch",
    ListCursorLine = "Visual",
    Selected = "String",
    File = "Identifier",
    Totals = "LineNr",
  }) do
    local name = "SnacksPicker" .. suffix
    assert(api.nvim_get_hl(0, { name = name, link = true }).link == target, name)
  end
  local current = api.nvim_get_hl(0, { name = "SnacksPickerListCursorLine", link = false })
  for _, group in ipairs({ "SnacksPickerUnselected", "SnacksPickerDir" }) do
    local style = api.nvim_get_hl(0, { name = group, link = false })
    assert(style.fg and style.fg ~= current.bg and not style.bg, group)
  end
end
check_colors()
vim.cmd("colorscheme habamax")
require("aurora").setup({ integrations = { snacks = false } })
vim.cmd("colorscheme aurora")
assert(api.nvim_get_hl(0, { name = "SnacksPickerMatch", link = true }).link == "Special")
require("aurora").setup()
vim.cmd("colorscheme aurora")
check_colors()

api.nvim_buf_set_lines(input.buf, 0, -1, false, { "palette" })
api.nvim_exec_autocmds("TextChangedI", { buffer = input.buf })
preview("lua/aurora/palette.lua")
assert(#picker:items() == 1)
api.nvim_feedkeys(vim.keycode("<CR>"), "mx", false)
assert(vim.wait(3000, function()
  return picker.closed and #api.nvim_list_wins() == 1
end, 10))
assert(api.nvim_get_current_buf() == editor and not vim.bo.modified)
print("Snacks OK: picker, matching, selection, preview, colorscheme reload and close")
