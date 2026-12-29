local M = {}

function M.apply(hl)
  -- Picker windows remap built-in groups with 'winhighlight'. Their labels
  -- and match ranges are individual highlights inside the window.
  hl("SnacksPicker", { link = "NormalFloat" })
  hl("SnacksPickerBorder", { link = "FloatBorder" })
  hl("SnacksPickerTitle", { link = "FloatTitle" })
  hl("SnacksPickerFooter", { link = "FloatFooter" })
  hl("SnacksPickerPrompt", { link = "Title" })
  hl("SnacksPickerInputSearch", { link = "Identifier" })
  hl("SnacksPickerMatch", { link = "PmenuMatch" })
  hl("SnacksPickerListCursorLine", { link = "Visual" })
  hl("SnacksPickerPreviewCursorLine", { link = "CursorLine" })
  hl("SnacksPickerSelected", { link = "String" })
  -- NonText shares the current row's background color in Aurora.
  hl("SnacksPickerUnselected", { fg = "punctuation" })
  hl("SnacksPickerFile", { link = "Identifier" })
  hl("SnacksPickerDirectory", { link = "Directory" })
  hl("SnacksPickerDir", { fg = "punctuation" })
  hl("SnacksPickerTotals", { link = "LineNr" })
  hl("SnacksPickerGitStatusAdded", { link = "Added" })
  hl("SnacksPickerGitStatusModified", { link = "Changed" })
  hl("SnacksPickerGitStatusDeleted", { link = "Removed" })

  hl("SnacksDashboardHeader", { fg = "func", bold = true })
  hl("SnacksDashboardIcon", { link = "Special" })
  hl("SnacksDashboardKey", { fg = "number", bold = true })
  hl("SnacksDashboardDesc", { link = "Identifier" })
  hl("SnacksDashboardFile", { link = "String" })
  hl("SnacksDashboardDir", { link = "LineNr" })
  hl("SnacksDashboardFooter", { link = "Comment" })

  hl("SnacksIndent", { fg = "selection", nocombine = true })
  hl("SnacksIndentScope", { fg = "accent", nocombine = true })
  hl("SnacksInputNormal", { link = "NormalFloat" })
  hl("SnacksInputTitle", { link = "FloatTitle" })
  hl("SnacksInputBorder", { link = "FloatBorder" })
  hl("SnacksInputIcon", { link = "Function" })

  -- Notification windows use one set of groups per severity.
  local levels = { Error = "error", Warn = "number", Info = "func", Debug = "comment", Trace = "accent" }
  for level, role in pairs(levels) do
    hl("SnacksNotifier" .. level, { link = "NormalFloat" })
    hl("SnacksNotifierBorder" .. level, { fg = role, bg = "bar" })
    hl("SnacksNotifierTitle" .. level, { fg = role, bg = "bar", bold = true })
    hl("SnacksNotifierIcon" .. level, { fg = role })
  end
end

return M
