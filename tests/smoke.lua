-- Run with: nvim --clean --headless -l tests/smoke.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.opt.termguicolors = true

local function get(name, link)
  return vim.api.nvim_get_hl(0, { name = name, link = link or false, create = false })
end

local function check_aurora()
  assert(vim.g.colors_name == "aurora" and vim.o.background == "dark")
  assert(get("Normal").bg == 0x201F37)
  assert(get("StatusLine").bg == 0x2C2A4B)
  assert(get("Visual").bg == 0x4B4673)
  assert(get("String").fg == 0x77F2BE)
  assert(get("CursorLine").bg == 0x35315A and not get("CursorLine").fg)
  assert(get("Comment").italic and get("Comment").fg == 0xABA5CF)
  assert(get("LineNr").fg == get("Comment").fg)
  assert(get("LspInlayHint").italic and get("LspInlayHint").fg ~= get("NonText").fg)
  assert(get("WinBarNC", true).link == "StatusLineNC" and get("WinBar").fg ~= get("WinBarNC").fg)
  assert(get("TabLineSel").bg ~= get("TabLine").bg and get("TabLineSel").bold)
  assert(get("Folded").bg == get("StatusLine").bg and get("FoldColumn").fg)
  assert(get("CursorColumn", true).link == "CursorLine" and get("ColorColumn").bg)
  assert(get("PmenuMatchSel").fg == get("PmenuSel").fg and get("PmenuMatchSel").underline)
  assert(get("PmenuSbar").bg ~= get("PmenuThumb").bg)
  assert(get("QuickFixLine").bg == get("Visual").bg and not get("QuickFixLine").fg)
  assert(get("SpellBad").sp == get("DiagnosticError").fg and not get("SpellBad").fg)
  assert(get("DiffAdd").bg ~= get("DiffDelete").bg and not get("DiffAdd").fg)
  assert(get("DiffChange").bg ~= get("DiffText").bg and not get("DiffText").fg)
  assert(get("Function").fg == 0x62E6FA)
  assert(get("@function").bold and get("@function.method").bold)
  assert(not get("@function.call").bold and not get("@function.method.call").bold)
  assert(get("@variable.parameter").italic and get("@variable.parameter").fg == 0xB19BFF)
  assert(get("goFunctionCall", true).link == "Function")
  assert(get("@function.call").fg == get("Function").fg)
  assert(get("@lsp.type.function").fg == get("Function").fg)
  assert(not get("@lsp.type.function.go").bold)
  assert(get("@lsp.typemod.function.definition.go").bold)
  assert(get("@lsp.typemod.variable.signature.go").italic)
  assert(get("@lsp.typemod.variable.signature.go").fg == get("Function").fg)
end

vim.o.background = "light"
vim.cmd("colorscheme aurora")
check_aurora()

-- Changing the background reloads the current scheme. It must survive both
-- transitions, even though Aurora itself only offers dark palettes.
vim.o.background = "light"
assert(vim.o.background == "light" and vim.g.colors_name == "aurora")
assert(get("Normal").bg == 0x201F37)
vim.o.background = "dark"
check_aurora()

-- A link follows changes to its target. A fresh load must restore the palette.
vim.api.nvim_set_hl(0, "Function", { fg = "#FFFFFF" })
assert(get("goFunctionCall").fg == 0xFFFFFF)
vim.cmd("colorscheme aurora")
check_aurora()

vim.cmd("colorscheme habamax")
assert(vim.g.colors_name == "habamax")
vim.cmd("colorscheme aurora")
check_aurora()

vim.o.termguicolors = false
vim.cmd("colorscheme aurora")
assert(not vim.o.termguicolors)
assert(get("Normal").ctermbg == 235 and get("Normal").ctermfg == 189)
assert(get("CursorLine").ctermbg == 238 and not get("CursorLine").ctermfg)
assert(get("StatusLine").ctermbg == 236)
assert(get("String").ctermfg == 121 and get("goFunctionCall").ctermfg == 81)
assert(get("@variable.parameter").ctermfg == 141)
assert(get("@lsp.typemod.variable.signature.go").ctermfg == 81)
assert(get("LspInlayHint").ctermfg == 153 and get("PmenuThumb").ctermbg == 146)
assert(get("DiffAdd").ctermbg == 23 and get("DiffDelete").ctermbg == 52)
assert(get("DiffChange").ctermbg == 17 and get("DiffText").ctermbg == 60)
check_aurora()

vim.g.aurora_terminal_profile = true
vim.cmd("colorscheme aurora")
assert(get("Normal").ctermbg == nil and get("Normal").ctermfg == 189)
assert(get("CursorLine").ctermbg == 8 and not get("CursorLine").ctermfg)
assert(get("StatusLine").ctermbg == 0 and get("NormalFloat").ctermbg == 0)
assert(get("WinBar").ctermbg == 0 and get("TabLineFill").ctermbg == nil)
assert(get("Search").ctermfg == 235)
check_aurora()

vim.g.aurora_terminal_profile = nil
vim.cmd("colorscheme aurora")
assert(get("Normal").ctermbg == 235 and get("CursorLine").ctermbg == 238)
print("Aurora OK: load, links, reload, switch back, 256 colors and Terminal profile")
