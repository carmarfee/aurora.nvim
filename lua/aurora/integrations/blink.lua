local M = {}

function M.apply(hl)
  hl("BlinkCmpMenu", { link = "Pmenu" })
  hl("BlinkCmpMenuBorder", { link = "FloatBorder" })
  -- Blink draws matches and kinds on top of its selected row. Keep their ink.
  hl("BlinkCmpMenuSelection", { link = "Visual" })
  hl("BlinkCmpLabel", { link = "Identifier" })
  hl("BlinkCmpLabelMatch", { link = "PmenuMatch" })
  hl("BlinkCmpLabelDeprecated", { fg = "comment", strikethrough = true })
  hl("BlinkCmpLabelDetail", { fg = "punctuation" })
  hl("BlinkCmpLabelDescription", { fg = "punctuation" })
  hl("BlinkCmpSource", { fg = "punctuation" })
  hl("BlinkCmpGhostText", { link = "LspInlayHint" })

  hl("BlinkCmpDoc", { link = "NormalFloat" })
  hl("BlinkCmpDocBorder", { link = "FloatBorder" })
  hl("BlinkCmpDocSeparator", { link = "FloatBorder" })
  hl("BlinkCmpSignatureHelp", { link = "NormalFloat" })
  hl("BlinkCmpSignatureHelpBorder", { link = "FloatBorder" })
  hl("BlinkCmpSignatureHelpActiveParameter", { fg = "func", bold = true, underline = true })

  -- Kind names come from the completion item, not the buffer's syntax.
  hl("BlinkCmpKind", { link = "Type" })
  hl("BlinkCmpKindText", { link = "String" })
  hl("BlinkCmpKindFunction", { link = "Function" })
  hl("BlinkCmpKindMethod", { link = "Function" })
  hl("BlinkCmpKindConstructor", { link = "Function" })
  hl("BlinkCmpKindKeyword", { link = "Keyword" })
  hl("BlinkCmpKindVariable", { link = "Identifier" })
  hl("BlinkCmpKindField", { link = "Identifier" })
  hl("BlinkCmpKindProperty", { link = "Identifier" })
  hl("BlinkCmpKindConstant", { link = "Constant" })
  hl("BlinkCmpKindEnumMember", { link = "Constant" })
  hl("BlinkCmpKindSnippet", { link = "Special" })
  hl("BlinkCmpKindFolder", { link = "Directory" })
  hl("BlinkCmpKindFile", { link = "String" })
end

return M
