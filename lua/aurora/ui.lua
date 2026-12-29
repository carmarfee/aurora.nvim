-- Native editor surfaces. The theme defines styles, the user enables the UI.
local M = {}

function M.apply(hl)
  -- Keep line/column highlights transparent to syntax foregrounds.
  hl("Normal", { fg = "text", bg = "bg" })
  hl("Cursor", { fg = "bg", bg = "accent" })
  hl("CursorLine", { bg = "line" })
  hl("CursorColumn", { link = "CursorLine" })
  hl("ColorColumn", { bg = "bar" })
  hl("LineNr", { fg = "comment" })
  hl("CursorLineNr", { fg = "accent", bold = true })
  hl("SignColumn", { fg = "comment" })
  hl("FoldColumn", { fg = "comment" })
  hl("CursorLineFold", { link = "CursorLineNr" })
  hl("CursorLineSign", { link = "SignColumn" })
  hl("Folded", { fg = "punctuation", bg = "bar" })
  hl("NonText", { fg = "selection" })
  hl("SpecialKey", { link = "NonText" })
  hl("LspInlayHint", { fg = "inlay", italic = true })

  -- Windows, tab pages and floating windows.
  hl("StatusLine", { fg = "text", bg = "bar" })
  hl("StatusLineNC", { fg = "comment", bg = "bar" })
  hl("WinSeparator", { fg = "border" })
  hl("WinBar", { fg = "func", bg = "bar", bold = true })
  hl("WinBarNC", { link = "StatusLineNC" })
  hl("TabLine", { link = "StatusLineNC" })
  hl("TabLineFill", { bg = "bg" })
  hl("TabLineSel", { fg = "bg", bg = "accent", bold = true })
  hl("NormalFloat", { fg = "text", bg = "bar" })
  hl("FloatBorder", { fg = "accent", bg = "bar" })
  hl("FloatTitle", { fg = "func", bg = "bar", bold = true })
  hl("FloatFooter", { fg = "comment", bg = "bar" })

  -- Popup menu. Matched text needs a different foreground on selection.
  hl("Pmenu", { link = "NormalFloat" })
  hl("PmenuSel", { fg = "bg", bg = "accent" })
  hl("PmenuKind", { fg = "type", bg = "bar" })
  hl("PmenuKindSel", { link = "PmenuSel" })
  hl("PmenuExtra", { fg = "comment", bg = "bar" })
  hl("PmenuExtraSel", { link = "PmenuSel" })
  hl("PmenuMatch", { fg = "func", bold = true })
  hl("PmenuMatchSel", { fg = "bg", bold = true, underline = true })
  hl("PmenuSbar", { bg = "selection" })
  hl("PmenuThumb", { bg = "comment" })
  hl("PmenuBorder", { link = "FloatBorder" })

  -- Diff mode uses filler rows on the side with missing text. The three
  -- past-tense groups are also used by syntax highlighting for patch files.
  hl("DiffAdd", { bg = "diff_add" })
  hl("DiffDelete", { fg = "error", bg = "diff_delete" })
  hl("DiffChange", { bg = "diff_change" })
  hl("DiffText", { bg = "diff_text", bold = true })
  hl("DiffTextAdd", { link = "DiffText" })
  hl("Added", { fg = "string" })
  hl("Changed", { fg = "func" })
  hl("Removed", { fg = "error" })

  -- Search, lists and messages.
  hl("Visual", { bg = "selection" })
  hl("Search", { fg = "bg", bg = "number" })
  hl("IncSearch", { fg = "bg", bg = "string", bold = true })
  hl("CurSearch", { link = "IncSearch" })
  hl("Substitute", { link = "IncSearch" })
  hl("MatchParen", { fg = "func", bold = true, underline = true })
  hl("QuickFixLine", { bg = "selection", bold = true })
  hl("Directory", { fg = "func" })
  hl("Title", { fg = "accent", bold = true })
  hl("ModeMsg", { fg = "string", bold = true })
  hl("Question", { fg = "func" })
  hl("MoreMsg", { fg = "string" })
  hl("WildMenu", { link = "PmenuSel" })

  -- Spell marks use the underline color without repainting the word.
  hl("SpellBad", { sp = "error", undercurl = true })
  hl("SpellCap", { sp = "number", undercurl = true })
  hl("SpellRare", { sp = "accent", undercurl = true })
  hl("SpellLocal", { sp = "func", undercurl = true })
end

return M
