local palette = require("aurora.palette")
local overrides = require("aurora.overrides")
local ui = require("aurora.ui")
local M = {}

-- Collect the theme's own styles first so a setup error never clears the screen.
function M.build(config)
  local groups = {}
  local function hl(name, style)
    if not config.bold then
      style.bold = nil
    end
    if not config.italic then
      style.italic = nil
    end
    groups[name] = style
  end

  ui.apply(hl)

  -- Syntax. Use links for groups that should keep changing together.
  hl("Comment", { fg = "comment", italic = config.italic_comments })
  hl("Identifier", { fg = "text" })
  hl("Function", { fg = "func" })
  hl("Statement", { fg = "keyword" })
  hl("Keyword", { link = "Statement" })
  hl("Operator", { link = "Statement" })
  hl("PreProc", { link = "Statement" })
  hl("Type", { fg = "type" })
  hl("String", { fg = "string" })
  hl("Character", { link = "String" })
  hl("Constant", { fg = "number" })
  hl("Number", { link = "Constant" })
  hl("Boolean", { link = "Constant" })
  hl("Special", { fg = "accent" })
  hl("Delimiter", { fg = "punctuation" })
  hl("Todo", { fg = "bg", bg = "number", bold = true })

  -- Tree-sitter. Keep declarations bold and ordinary calls at normal weight.
  -- Some queries (including Dart's) use method captures for top-level functions.
  hl("@variable", { link = "Identifier" })
  hl("@variable.parameter", { fg = "accent", italic = true })
  hl("@type.builtin", { link = "Type" })
  hl("@function", { fg = "func", bold = true })
  hl("@function.method", { link = "@function" })
  hl("@function.builtin", { link = "Function" })
  hl("@function.call", { link = "Function" })
  hl("@function.method.call", { link = "@function.call" })
  hl("goFunctionCall", { link = "Function" })
  -- Neovim restores these two styles on :highlight clear.
  hl("@markup.strong", { bold = true })
  hl("@markup.italic", { italic = true })

  -- Go semantic tokens. A reference to a function is not its definition.
  hl("@lsp.type.function.go", { link = "Function" })
  hl("@lsp.typemod.function.definition.go", { link = "@function" })
  hl("@lsp.typemod.variable.signature.go", { fg = "func", italic = true })

  -- Diagnostics. The underline can coexist with a token's own color.
  hl("DiagnosticError", { fg = "error" })
  hl("DiagnosticWarn", { fg = "number" })
  hl("DiagnosticInfo", { fg = "func" })
  hl("DiagnosticHint", { fg = "string" })
  hl("DiagnosticUnderlineError", { sp = "error", undercurl = true })
  hl("DiagnosticUnderlineWarn", { sp = "number", undercurl = true })
  hl("DiagnosticUnderlineInfo", { sp = "func", undercurl = true })
  hl("DiagnosticUnderlineHint", { sp = "string", undercurl = true })
  hl("ErrorMsg", { link = "DiagnosticError" })
  hl("WarningMsg", { link = "DiagnosticWarn" })

  -- These are Aurora modules. Never load a third-party plugin to style it.
  for name, enabled in pairs(config.integrations) do
    if enabled then
      require("aurora.integrations." .. name).apply(hl)
    end
  end

  if config.transparent then
    groups.Normal.bg = nil
    groups.TabLineFill.bg = nil
  end
  overrides.apply(groups, config.highlights)
  return { groups = groups, colors = config.palette }
end

function M.apply(scheme)
  local indexed = palette.indexed
  local backgrounds = indexed
  if vim.g.aurora_terminal_profile == true then
    -- The optional macOS profile paints the canvas and defines ANSI 0 and 8.
    backgrounds = vim.tbl_extend("force", indexed, { bar = 0, line = 8 })
    backgrounds.bg = nil
  end

  local function color(value, indexes)
    if not value or value == "NONE" then
      return nil
    end
    if scheme.colors[value] then
      return scheme.colors[value], indexes and indexes[value]
    end
    return value, indexes and palette.nearest(value)
  end

  -- Keep the saved roles intact across reloads and terminal profile changes.
  local function paint(name, source)
    if source.link then
      vim.api.nvim_set_hl(0, name, source)
      return
    end
    local style = vim.tbl_extend("force", {}, source)
    local fg, ctermfg = color(source.fg, indexed)
    local bg, ctermbg = color(source.bg, backgrounds)
    style.fg, style.bg, style.sp = fg, bg, color(source.sp)
    style.ctermfg = source.ctermfg or ctermfg
    style.ctermbg = source.ctermbg or ctermbg
    vim.api.nvim_set_hl(0, name, style)
  end

  paint("Normal", scheme.groups.Normal)
  for name, style in pairs(scheme.groups) do
    if name ~= "Normal" then
      paint(name, style)
    end
  end
end

return M
