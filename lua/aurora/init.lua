local palette = require("aurora.palette")
local highlights = require("aurora.highlights")
local M = {}

local defaults = {
  variant = "night",
  transparent = false,
  bold = true,
  italic = true,
  italic_comments = true,
  palette = palette.base,
  integrations = { blink = true, gitsigns = true, snacks = true },
  highlights = {},
}
local scheme

-- Build a fresh configuration. Only :colorscheme aurora changes the screen.
function M.setup(opts)
  if opts == nil then
    opts = {}
  end
  vim.validate("opts", opts, "table")
  for key in pairs(opts) do
    assert(defaults[key] ~= nil, "aurora: unknown option " .. tostring(key))
  end

  vim.validate("variant", opts.variant, "string", true)
  for _, key in ipairs({ "transparent", "bold", "italic", "italic_comments" }) do
    vim.validate(key, opts[key], "boolean", true)
  end
  vim.validate("highlights", opts.highlights, "table", true)
  vim.validate("palette", opts.palette, "table", true)
  vim.validate("integrations", opts.integrations, "table", true)
  for name, enabled in pairs(opts.integrations or {}) do
    assert(defaults.integrations[name] ~= nil, "aurora: unknown integration " .. tostring(name))
    vim.validate("integrations." .. name, enabled, "boolean")
  end
  local variant = palette.variants[opts.variant or defaults.variant]
  assert(variant, "aurora: unknown variant " .. tostring(opts.variant))
  for role, color in pairs(opts.palette or {}) do
    assert(palette.base[role], "aurora: unknown palette role " .. tostring(role))
    assert(
      type(color) == "string" and color:match("^#%x%x%x%x%x%x$"),
      "aurora: palette." .. role .. " must be #RRGGBB"
    )
  end

  local config = vim.tbl_deep_extend("force", defaults, { palette = variant }, opts)
  -- Compile before replacing the last good settings. No editor state changes here.
  scheme = highlights.build(config)
end

function M.load()
  if not scheme then
    M.setup()
  end
  -- Nvim reloads the active scheme when 'background' changes. Forcing it
  -- back during that reload makes Nvim discard the scheme.
  if vim.g.colors_name ~= "aurora" then
    vim.o.background = "dark"
  end
  vim.cmd("highlight clear")
  vim.g.colors_name = "aurora"
  highlights.apply(scheme)
end

return M
