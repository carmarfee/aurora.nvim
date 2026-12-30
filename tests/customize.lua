-- Run with: nvim --clean --headless -l tests/customize.lua
local api = vim.api
vim.opt.runtimepath:prepend(vim.fn.getcwd())
local aurora = require("aurora")
local function get(name, link)
  return api.nvim_get_hl(0, { name = name, link = link or false, create = false })
end
local function apply(opts)
  aurora.setup(opts)
  vim.cmd("colorscheme aurora")
end

-- Transparent means the terminal supplies the canvas. Preserve other surfaces
-- and the dark foreground used on selected items, including in indexed mode.
for _, rgb in ipairs({ true, false }) do
  vim.o.termguicolors = rgb
  for _, variant in ipairs({ "night", "mist", "deep" }) do
    apply({ variant = variant })
    local normal = get("Normal")
    local keep = {}
    for _, name in ipairs({ "CursorLine", "NormalFloat", "StatusLine", "Visual", "DiffAdd", "Search" }) do
      keep[name] = get(name)
    end
    apply({ variant = variant, transparent = true })
    assert(not get("Normal").bg and not get("Normal").ctermbg and get("Normal").fg == normal.fg)
    assert(get("Normal").ctermfg == normal.ctermfg and vim.o.termguicolors == rgb)
    for _, name in ipairs({ "TabLineFill", "NormalNC", "LineNr", "SignColumn", "EndOfBuffer" }) do
      assert(not get(name).bg and not get(name).ctermbg, name)
    end
    for name, expected in pairs(keep) do
      assert(vim.deep_equal(get(name), expected), name)
    end
    apply({ variant = variant })
    assert(vim.deep_equal(get("Normal"), normal))
  end
end

-- Gates are independent and apply to native, syntax and integration styles.
for _, bold in ipairs({ true, false }) do
  for _, italic in ipairs({ true, false }) do
    apply({ bold = bold, italic = italic })
    for _, name in ipairs({
      "WinBar",
      "@function",
      "@markup.strong",
      "BlinkCmpLabelMatch",
      "GitSignsDeleteInline",
      "SnacksNotifierTitleError",
    }) do
      local style = get(name)
      assert((style.bold or false) == bold and ((style.cterm or {}).bold or false) == bold, name)
    end
    for _, name in ipairs({
      "Comment",
      "@markup.italic",
      "@variable.parameter",
      "@lsp.typemod.variable.signature.go",
      "BlinkCmpGhostText",
    }) do
      local style = get(name)
      assert((style.italic or false) == italic and ((style.cterm or {}).italic or false) == italic, name)
    end
    assert(not get("String").bold and not get("Function").italic)
    assert(get("MatchParen").underline and get("DiagnosticUnderlineError").undercurl)
  end
end
apply({ italic_comments = false })
assert(not get("Comment").italic and get("LspInlayHint").italic)

-- No state changes during setup. Mutating the caller's table must not affect a reload.
local opts = {
  variant = "mist",
  transparent = true,
  bold = false,
  italic = false,
  palette = { func = "#ABCDEF" },
  highlights = {
    Normal = { bg = "#121212" },
    comment = { italic = true },
    ["@function"] = { bold = true },
    PmenuMatch = { fg = "number", bold = true, ctermfg = 12 },
    BlinkCmpLabelMatch = { underline = true },
    AuroraBadge = { link = "BlinkCmpLabelMatch" },
    AuroraAlert = { fg = "#FF0000", bg = "bar", sp = "#DD1155", undercurl = true },
    CursorLine = { bg = "NONE" },
    DiffText = { bold = false, bg = "#FFFFFF", ctermbg = 0 },
    FloatTitle = {},
  },
}
local original = vim.deepcopy(opts)
aurora.setup(opts)
assert(vim.deep_equal(original, opts) and get("Normal").bg == 0x201F37 and not get("Comment").italic)
opts.highlights.AuroraBadge.link = "String"
opts.highlights.FloatTitle.fg = "error"
opts.highlights.PmenuMatch.fg = "error"
opts.palette.func = "#FFFFFF"

local function check_custom()
  vim.cmd("colorscheme aurora")
  assert(get("Normal").bg == 0x121212 and get("Normal").ctermbg == 233)
  assert(get("Comment").fg == 0xB1ADD3 and get("Comment").italic and not get("LspInlayHint").italic)
  assert(get("@function").bold and get("@function").fg == 0xABCDEF and not get("WinBar").bold)
  assert(get("SnacksPickerMatch", true).link == "PmenuMatch")
  local blink = get("BlinkCmpLabelMatch", true)
  assert(not blink.link and blink.fg == 0xFFC079 and blink.ctermfg == 12 and blink.underline and blink.bold)
  assert(get("AuroraBadge", true).link == "BlinkCmpLabelMatch" and get("AuroraBadge").underline)
  local alert = get("AuroraAlert")
  assert(alert.fg == 0xFF0000 and alert.ctermfg == 196 and alert.sp == 0xDD1155 and alert.undercurl)
  assert(alert.bg == 0x2E3147 and alert.ctermbg == 236)
  assert(not get("CursorLine").bg and not get("CursorLine").ctermbg)
  assert(not get("DiffText").bold and get("DiffText").bg == 0xFFFFFF and get("DiffText").ctermbg == 0)
  assert(vim.tbl_isempty(get("FloatTitle")))
end
check_custom()
api.nvim_set_hl(0, "PmenuMatch", { fg = "#009977" })
assert(get("SnacksPickerMatch").fg == 0x009977 and get("BlinkCmpLabelMatch").fg == 0xFFC079)
vim.cmd("colorscheme habamax")
check_custom()

for _, bad in ipairs({
  { transparent = 1 },
  { bold = "yes" },
  { italic = 0 },
  { highlights = false },
  { highlights = { ["bad name"] = {} } },
  { highlights = { [string.rep("a", 201)] = {} } },
  { highlights = { Comment = "red" } },
  { highlights = { Comment = { fg = "invalid" } } },
  { highlights = { Comment = { bg = "#abc" } } },
  { highlights = { Comment = { ctermfg = 256 } } },
  { highlights = { Comment = { ctermbg = 1.5 } } },
  { highlights = { Comment = { italic = 1 } } },
  { highlights = { Comment = { blod = true } } },
  { highlights = { Comment = { link = "" } } },
  { highlights = { Comment = { link = "String", bold = true } } },
  { highlights = { Foo = {}, foo = {} } },
  { highlights = { Foo = { link = "Bar" }, Bar = { link = "foo" } } },
  { highlights = { PmenuMatch = { link = "SnacksPickerMatch" } } },
}) do
  assert(not pcall(aurora.setup, bad), vim.inspect(bad))
  assert(get("AuroraBadge").underline)
end
check_custom()

apply({
  highlights = {
    Function = { ctermfg = 34 },
    ["@function.call"] = { fg = "#00FFFF" },
    ["@function.method.call"] = { italic = true },
    AuroraWarning = { link = "ExternalPluginGroup" },
  },
})
assert(get("@function.method.call").ctermfg == 51 and get("@function.method.call").italic)
assert(get("Function").ctermfg == 34 and get("AuroraWarning", true).link == "ExternalPluginGroup")
assert(vim.tbl_isempty(get("AuroraBadge")))

vim.g.aurora_terminal_profile = true
apply({ transparent = true, highlights = { AuroraBadge = { fg = "bg", bg = "bar" } } })
assert(get("AuroraBadge").ctermfg == 235 and get("AuroraBadge").ctermbg == 0 and not get("Normal").bg)
vim.g.aurora_terminal_profile = nil
vim.cmd("colorscheme aurora")
assert(get("AuroraBadge").ctermbg == 236)
apply()
assert(
  get("Normal").bg == 0x201F37
    and get("Comment").italic
    and get("BlinkCmpLabelMatch", true).link == "PmenuMatch"
)

-- Exercise actual buffer-local mappings and keep the scratch text unchanged.
dofile("examples/customize.lua")
local lines = vim.fn.readfile("examples/rain.go")
vim.cmd("normal o")
assert(get("Comment").italic and get("Comment").fg == 0x77F2BE)
assert(get("BlinkCmpLabelMatch").underline and get("BlinkCmpLabelMatch").fg == 0xFFA5D9)
assert(get("SnacksPickerMatch").fg == 0xFFC079 and get("@function.call").underline)
vim.cmd("normal tbi")
assert(not get("Normal").bg and not get("Comment").italic and not get("PmenuMatch").bold)
assert(get("AuroraBadge").bold and get("AuroraBadge").bg == 0x77F2BE)
vim.cmd("normal r")
assert(get("Normal").bg == 0x201F37 and get("Comment").italic and get("PmenuMatch").bold)
assert(vim.tbl_isempty(get("AuroraBadge")) and get("@function.call", true).link == "Function")
assert(vim.bo.buftype == "nofile" and not vim.bo.modifiable and vim.deep_equal(lines, vim.fn.getline(1, "$")))
print(
  "Aurora customization OK: background, typography, overrides, validation, links, reload and interactive demo"
)
