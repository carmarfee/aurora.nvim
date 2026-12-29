-- Run with: nvim --clean --headless -l tests/config.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.o.termguicolors = true
local function get(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false, create = false })
end

vim.cmd("colorscheme habamax")
local before = get("Normal")
local aurora = require("aurora")
local opts = { variant = "deep", italic_comments = false, palette = { line = "#424268" } }
local original = vim.deepcopy(opts)
aurora.setup(opts)
assert(vim.deep_equal(original, opts))
opts.palette.line = "#FFFFFF"
assert(vim.g.colors_name == "habamax" and vim.deep_equal(before, get("Normal")))
assert(vim.fn.exists(":AuroraVariant") == 0)

local function check_custom()
  vim.cmd("colorscheme aurora")
  assert(get("Normal").bg == 0x1A1633 and get("StatusLine").bg == 0x2A234E)
  assert(get("CursorLine").bg == 0x424268 and not get("CursorLine").fg)
  assert(not get("Comment").italic and get("Comment").fg == 0xA59CCB)
  assert(get("@variable.parameter").italic and get("String").fg == 0x77F2BE)
end
check_custom()
vim.cmd("colorscheme habamax")
check_custom()

-- A rejected setup must leave both current highlights and saved options intact.
for _, bad in ipairs({
  false,
  { variant = "dusk" },
  { variant = false },
  { italic_comments = "no" },
  { typo = 1 },
  { palette = false },
  { palette = { typo = "#010203" } },
  { palette = { bg = "#223" } },
  { palette = { line = "#GG0011" } },
}) do
  assert(not pcall(aurora.setup, bad), vim.inspect(bad))
  assert(get("CursorLine").bg == 0x424268)
  check_custom()
end

-- Sharing an RGB value must not conflate the two roles' 256-color indexes.
aurora.setup({ palette = { func = "#77F2BE", error = "#FEA1BC" } })
vim.cmd("colorscheme aurora")
assert(get("Normal").bg == 0x201F37 and get("Comment").italic)
assert(get("Function").fg == get("String").fg)
assert(get("@function").bold and get("@function.call").fg == 0x77F2BE)
assert(get("@lsp.typemod.variable.signature.go").fg == 0x77F2BE)
assert(get("DiagnosticUnderlineError").sp == 0xFEA1BC and not get("DiagnosticUnderlineError").fg)
assert(get("Function").ctermfg == 81 and get("String").ctermfg == 121)
local function check_defaults()
  vim.cmd("colorscheme aurora")
  assert(get("Function").fg == 0x62E6FA and get("Comment").italic)
end
aurora.setup({})
check_defaults()
aurora.setup({ italic_comments = false, palette = { func = "#FFFFFF" } })
aurora.setup()
check_defaults()

dofile("examples/variants.lua")
assert(vim.deep_equal(vim.fn.getcompletion("AuroraVariant m", "cmdline"), { "mist" }))

-- Relative luminance of a packed sRGB color. Type hints should remain legible
-- both on the canvas and when the cursor moves onto their line.
local function luminance(rgb)
  local function channel(shift)
    local c = math.floor(rgb / 2 ^ shift) % 256 / 255
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0)
end

for _, v in ipairs({
  { "deep", 0x1A1633, 0x342963, 0x2A234E, 0xA59CCB },
  { "mist", 0x26283B, 0x353950, 0x2E3147, 0xB1ADD3 },
  { "night", 0x201F37, 0x35315A, 0x2C2A4B, 0xABA5CF },
}) do
  vim.cmd("AuroraVariant " .. v[1])
  assert(get("Normal").bg == v[2] and get("CursorLine").bg == v[3] and get("StatusLine").bg == v[4])
  assert(get("Comment").fg == v[5] and get("LineNr").fg == v[5])
  assert(get("Function").fg == 0x62E6FA and get("String").fg == 0x77F2BE)
  local hint = luminance(get("LspInlayHint").fg)
  for _, background in ipairs({ "Normal", "CursorLine" }) do
    local bg = luminance(get(background).bg)
    assert((hint + 0.05) / (bg + 0.05) >= 4.5, v[1] .. ": low hint contrast on " .. background)
  end
end
aurora.setup({ variant = "mist", palette = { inlay = "#D7CCEE", diff_add = "#164236" } })
vim.cmd("colorscheme aurora")
vim.o.background = "light"
vim.o.background = "dark"
assert(get("Normal").bg == 0x26283B and get("LspInlayHint").fg == 0xD7CCEE)
assert(get("DiffAdd").bg == 0x164236 and get("DiffAdd").ctermbg == 23)
print("Aurora config OK: setup, merge, validation, links, reset and variants")
