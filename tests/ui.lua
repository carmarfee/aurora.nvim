-- Run with: nvim --clean --headless -l tests/ui.lua
local api = vim.api
local rain = vim.fn.readfile("examples/rain.go")
dofile("examples/ui.lua")

local function check_scratch()
  assert(vim.bo.buftype == "nofile" and not vim.bo.swapfile and not vim.bo.modified)
  assert(vim.bo.filetype == "go" and vim.wo.number and vim.wo.winbar ~= "")
end

local editor = api.nvim_get_current_buf()
check_scratch()
assert(#api.nvim_list_tabpages() == 2 and not vim.wo.diff)
assert(vim.fn.line(".") == 6 and vim.fn.foldclosedend(6) == 11)
vim.cmd("normal! za")
assert(vim.fn.foldclosed(6) == -1)
vim.cmd("normal! za")
assert(vim.fn.foldclosed(6) == 6)

-- Exercise the built-in keyword menu and cancel without changing the sample.
local menu
api.nvim_create_autocmd("CompleteChanged", {
  buffer = editor,
  once = true,
  callback = function()
    menu = vim.fn.complete_info()
  end,
})
api.nvim_feedkeys(vim.keycode("12Gi<C-n><C-e><Esc>"), "nx", false)
assert(menu and menu.mode == "keyword" and menu.pum_visible == 1 and #menu.items > 1)
assert(vim.deep_equal(vim.fn.getline(1, "$"), rain))

vim.cmd("normal! gt")
assert(#api.nvim_tabpage_list_wins(0) == 2)
local function diff_group(row, col)
  return vim.fn.synIDattr(vim.fn.diff_hlID(row, col), "name")
end
check_scratch()
assert(vim.wo.diff and vim.deep_equal(vim.fn.getline(1, "$"), rain))
vim.cmd("normal! ]c")
assert(vim.fn.line(".") == 5 and diff_group(5, 1) == "DiffAdd")
vim.cmd("normal! ]c")
assert(vim.fn.line(".") == 8 and diff_group(8, 1) == "DiffChange")
assert(diff_group(8, 12) == "DiffText" and vim.fn.diff_filler(15) == 1)
vim.cmd("wincmd w")
check_scratch()
assert(vim.wo.diff and vim.fn.diff_filler(5) == 1)
assert(vim.fn.getline(7):find("thunder.wav", 1, true) and diff_group(14, 1) == "DiffAdd")

vim.cmd("colorscheme habamax")
vim.cmd("colorscheme aurora")
vim.cmd("normal! gT")
assert(api.nvim_get_current_buf() == editor and vim.fn.foldclosed(6) == 6)
local call = vim.fn.synID(15, 10, 1) -- track(level)
assert(vim.fn.synIDattr(vim.fn.synIDtrans(call), "name") == "Function")
local ns = api.nvim_get_namespaces()["aurora.ui.hints"]
local marks = api.nvim_buf_get_extmarks(editor, ns, 0, -1, { details = true })
assert(#marks == 2)
for i, kind in ipairs({ "int", "string" }) do
  local mark = marks[i]
  assert(mark[2] == 12 + i and mark[4].virt_text_pos == "inline")
  assert(vim.deep_equal(mark[4].virt_text, { { ": " .. kind, "LspInlayHint" } }))
end
assert(vim.deep_equal(vim.fn.readfile("examples/rain.go"), rain))
print("Aurora UI OK: folds, completion, diff, inline hints and theme reload")
