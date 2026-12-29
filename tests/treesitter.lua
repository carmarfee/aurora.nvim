-- Optional integration test. Requires the parsers and queries in README.md.
dofile("examples/treesitter.lua")

local api = vim.api
local tabs = api.nvim_list_tabpages()
assert(#tabs == 4, "Expected Go, Dart, Kotlin and Lua. Check the lab installation.")

local function has_capture(row, token, name)
  local col = assert(vim.fn.getline(row):find(token, 1, true))
  for _, capture in ipairs(vim.treesitter.get_captures_at_pos(0, row - 1, col - 1)) do
    if capture.capture == name then
      return true
    end
  end
  return false
end

for index, lang in ipairs({ "go", "dart", "kotlin", "lua" }) do
  api.nvim_set_current_tabpage(tabs[index])
  local parser = assert(vim.treesitter.get_parser(0, lang))
  assert(not parser:parse()[1]:root():has_error(), lang .. ": parse error")
  local definition = lang == "go" and 6 or 2
  local call = ({ 15, 11, 11, 10 })[index]
  local group = lang == "dart" and "function.method" or "function"
  assert(has_capture(definition, "track", group), lang .. ": definition")
  assert(has_capture(definition, "level", "variable.parameter"), lang .. ": parameter")
  assert(has_capture(call, "track", "function.call"), lang .. ": call")
end

api.nvim_set_current_tabpage(tabs[1])
local parser = assert(vim.treesitter.get_parser(0, "go"))
assert(has_capture(16, "Println", "function.method.call"))
local query = vim.treesitter.query.parse("go", table.concat(vim.fn.readfile("examples/track.scm"), "\n"))
local function track_matches()
  local matches = {}
  for id, node in query:iter_captures(parser:parse()[1]:root(), 0) do
    matches[node:start() + 1] = query.captures[id]
  end
  return matches
end
assert(vim.deep_equal(track_matches(), { [6] = "function", [15] = "function.call" }))
local function fg(name)
  return api.nvim_get_hl(0, { name = name, link = false }).fg
end
vim.cmd("AuroraCalls")
assert(fg("@function") == 0x62E6FA and fg("@function.call") == 0xFFC079)
assert(fg("@function.method.call") == fg("@function.call"))
vim.cmd("AuroraCalls")
assert(fg("@function.call") == 0x62E6FA)

-- Keep the name, remove the arguments, and reparse the same in-memory buffer.
local original = vim.fn.getline(15)
local first, last = original:find("(level)", 1, true)
api.nvim_buf_set_text(0, 14, first - 1, 14, last, {})
parser:parse()
assert(has_capture(15, "track", "variable"))
assert(not has_capture(15, "track", "function.call"))
assert(vim.deep_equal(track_matches(), { [6] = "function" }))
vim.cmd("silent undo")
parser:parse()
assert(vim.fn.getline(15) == original and has_capture(15, "track", "function.call"))
print("Tree-sitter OK: four languages, capture links and incremental edit")
