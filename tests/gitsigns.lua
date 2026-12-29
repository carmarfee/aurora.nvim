-- Optional integration test: nvim --clean --headless -l tests/gitsigns.lua
local root = vim.fn.getcwd()
dofile("examples/gitsigns.lua")
local api = vim.api
local gs = require("gitsigns")

local function signs()
  return api.nvim_buf_get_extmarks(0, -1, 0, -1, { type = "sign", details = true })
end

-- Gitsigns attaches asynchronously and renders signs for the visible rows.
assert(
  vim.wait(5000, function()
    vim.cmd("redraw")
    return #(gs.get_hunks() or {}) == 3 and #signs() == 3
  end, 20),
  "Timed out waiting for three hunks and signs"
)
assert(vim.fn.getcwd() ~= root and vim.b.gitsigns_status_dict.root == vim.fn.getcwd())
assert(not vim.bo.modified)

local hunks, marks = gs.get_hunks(), signs()
for i, expected in ipairs({
  { "Delete", 4, "-" },
  { "Change", 7, "~" },
  { "Add", 14, "+" },
}) do
  local kind, line, text = unpack(expected)
  local group, detail = "GitSigns" .. kind, marks[i][4]
  assert(hunks[i].type == kind:lower() and hunks[i].added.start == line)
  assert(marks[i][2] + 1 == line and vim.trim(detail.sign_text) == text)
  assert(detail.sign_hl_group == group and detail.number_hl_group == group .. "Nr")
  assert(detail.line_hl_group == group .. "Ln")
end

local function check_colors()
  for name, target in pairs({
    Add = "Added",
    Change = "Changed",
    Delete = "Removed",
    AddNr = "GitSignsAdd",
    ChangeNr = "GitSignsChange",
    DeleteNr = "GitSignsDelete",
    AddLn = "DiffAdd",
    ChangeLn = "DiffChange",
    AddPreview = "DiffAdd",
    DeletePreview = "DiffDelete",
    AddInline = "DiffText",
    ChangeInline = "DiffText",
    CurrentLineBlame = "Comment",
  }) do
    local group = "GitSigns" .. name
    assert(api.nvim_get_hl(0, { name = group, link = true }).link == target, group)
  end
  local removed = api.nvim_get_hl(0, { name = "GitSignsDeleteInline", link = false })
  assert(removed.bold and removed.fg == api.nvim_get_hl(0, { name = "Normal" }).fg)
  assert(removed.bg == api.nvim_get_hl(0, { name = "DiffText" }).bg)
  -- The surviving row above a deletion should retain its background.
  assert(not api.nvim_get_hl(0, { name = "GitSignsDeleteLn", link = false }).bg)
end
check_colors()
vim.cmd("colorscheme habamax")
require("aurora").setup({ integrations = { gitsigns = false } })
vim.cmd("colorscheme aurora")
assert(api.nvim_get_hl(0, { name = "GitSignsCurrentLineBlame", link = true }).link == "NonText")
require("aurora").setup()
vim.cmd("colorscheme aurora")
check_colors()

-- Exercise the buffer-local mappings and inspect the real popup.
vim.cmd("normal glgn")
assert(
  vim.wait(5000, function()
    vim.cmd("redraw")
    local mark = signs()[2]
    return mark and not mark[4].line_hl_group and not mark[4].number_hl_group
  end, 20),
  "Toggles did not clear line and number highlights"
)
for _, move in ipairs({ { "[c", 4 }, { "]c", 7 } }) do
  vim.cmd("normal " .. move[1])
  assert(
    vim.wait(5000, function()
      return vim.fn.line(".") == move[2]
    end, 20),
    move[1]
  )
end

vim.cmd("normal gp")
local preview
for _, win in ipairs(api.nvim_list_wins()) do
  if api.nvim_win_get_config(win).relative ~= "" then
    preview = api.nvim_win_get_buf(win)
  end
end
local lines = api.nvim_buf_get_lines(assert(preview, "Missing hunk preview"), 0, -1, false)
assert(lines[2]:find("storm.wav", 1, true) and lines[3]:find("thunder.wav", 1, true))
local groups = {}
for _, mark in ipairs(api.nvim_buf_get_extmarks(preview, -1, 0, -1, { details = true })) do
  groups[mark[4].hl_group] = mark[2]
end
assert(groups.GitSignsDeletePreview == 1 and groups.GitSignsAddPreview == 2)
assert(groups.GitSignsDeleteInline == 1 and groups.GitSignsChangeInline == 2)
print("Gitsigns OK: temporary index, hunks, signs, colorscheme reload, toggles, navigation and preview")
