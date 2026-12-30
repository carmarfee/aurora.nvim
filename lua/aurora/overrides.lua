local roles = require("aurora.palette").base
local M = {}

local flags = {
  bold = true,
  italic = true,
  underline = true,
  undercurl = true,
  underdouble = true,
  underdotted = true,
  underdashed = true,
  strikethrough = true,
  reverse = true,
  standout = true,
  nocombine = true,
}

local function valid_name(name)
  return type(name) == "string" and #name <= 200 and name:match("^[%w_.@%-]+$")
end

local function validate(name, patch)
  local path = "aurora: highlights." .. tostring(name)
  assert(valid_name(name), path .. " is not a valid highlight name")
  assert(type(patch) == "table", path .. " must be a table")
  for key, value in pairs(patch) do
    local field = path .. "." .. tostring(key)
    if key == "link" then
      assert(valid_name(value), field .. " must be a highlight name")
      assert(vim.tbl_count(patch) == 1, path .. " cannot mix link with style attributes")
    elseif key == "fg" or key == "bg" or key == "sp" then
      assert(
        type(value) == "string" and (roles[value] or value == "NONE" or value:match("^#%x%x%x%x%x%x$")),
        field .. " must be a palette role, #RRGGBB or NONE"
      )
    elseif key == "ctermfg" or key == "ctermbg" then
      assert(
        type(value) == "number" and value % 1 == 0 and value >= 0 and value <= 255,
        field .. " must be an integer from 0 to 255"
      )
    elseif flags[key] then
      assert(type(value) == "boolean", field .. " must be a boolean")
    else
      error("aurora: unknown highlight attribute " .. field)
    end
  end
end

function M.apply(groups, overrides)
  if not next(overrides) then
    return
  end

  -- Neovim treats highlight names as case-insensitive. Keep the theme's spelling.
  local names, patches = {}, {}
  for name in pairs(groups) do
    names[name:lower()] = name
  end
  for name, patch in pairs(overrides) do
    validate(name, patch)
    local key = name:lower()
    local group = names[key] or name
    assert(not patches[group], "aurora: duplicate highlight " .. name)
    names[key] = group
    patches[group] = patch
  end

  -- Resolve targets before their dependents regardless of Lua table iteration order.
  -- Only a patched link becomes an independent style. Other links stay live.
  local visiting, resolved = {}, {}
  local function resolve(name)
    if resolved[name] then
      return resolved[name]
    end
    assert(not visiting[name], "aurora: circular highlight link at " .. name)
    visiting[name] = true
    local style = groups[name] or {}
    local patch = patches[name]
    if patch and (patch.link or not next(patch)) then
      -- Do not keep a reference to the caller's option table.
      style = vim.tbl_extend("force", {}, patch)
      patch = nil
    end
    local base = style
    if style.link then
      local target = names[style.link:lower()]
      base = target and resolve(target) or {}
    end
    if patch then
      style = vim.tbl_extend("force", base, patch)
      -- An inherited terminal index belongs to the previous color.
      if patch.fg then
        style.ctermfg = patch.ctermfg
      end
      if patch.bg then
        style.ctermbg = patch.ctermbg
      end
      base = style
    end
    groups[name] = style
    visiting[name] = nil
    resolved[name] = base
    return base
  end

  for name in pairs(patches) do
    resolve(name)
  end
end

return M
