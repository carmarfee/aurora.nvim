local M = {}

function M.apply(hl)
  -- Signs and numbers use foregrounds. Whole lines need backgrounds instead.
  hl("GitSignsAdd", { link = "Added" })
  hl("GitSignsChange", { link = "Changed" })
  hl("GitSignsDelete", { link = "Removed" })
  hl("GitSignsTopdelete", { link = "GitSignsDelete" })
  hl("GitSignsChangedelete", { link = "GitSignsChange" })
  hl("GitSignsUntracked", { link = "GitSignsAdd" })
  hl("GitSignsAddNr", { link = "GitSignsAdd" })
  hl("GitSignsChangeNr", { link = "GitSignsChange" })
  hl("GitSignsDeleteNr", { link = "GitSignsDelete" })
  hl("GitSignsAddLn", { link = "DiffAdd" })
  hl("GitSignsChangeLn", { link = "DiffChange" })

  -- A deletion has no row of its own in the working buffer. Color the removed
  -- text in the preview without recoloring the surviving line above it.
  hl("GitSignsAddPreview", { link = "DiffAdd" })
  hl("GitSignsDeletePreview", { link = "DiffDelete" })
  hl("GitSignsDeleteVirtLn", { link = "DiffDelete" })
  hl("GitSignsAddInline", { link = "DiffText" })
  -- Override the red deletion foreground on the brighter inline patch.
  hl("GitSignsDeleteInline", { fg = "text", bg = "diff_text", bold = true })
  hl("GitSignsChangeInline", { link = "DiffText" })
  hl("GitSignsCurrentLineBlame", { link = "Comment" })
end

return M
