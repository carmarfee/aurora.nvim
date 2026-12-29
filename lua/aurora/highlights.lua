local indexed = require("aurora.palette").indexed
local ui = require("aurora.ui")
local M = {}

function M.apply(config)
  local colors = config.palette
  local backgrounds = indexed
  if vim.g.aurora_terminal_profile == true then
    -- The optional macOS profile paints the canvas and defines ANSI 0 and 8.
    backgrounds = vim.tbl_extend("force", indexed, { bar = 0, line = 8 })
    backgrounds.bg = nil
  end

  -- Resolve the same role for RGB and 256-color terminals before calling Nvim.
  local function hl(name, style)
    style.ctermfg = indexed[style.fg]
    style.ctermbg = backgrounds[style.bg]
    style.fg = colors[style.fg]
    style.bg = colors[style.bg]
    style.sp = colors[style.sp]
    vim.api.nvim_set_hl(0, name, style)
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
end

return M
