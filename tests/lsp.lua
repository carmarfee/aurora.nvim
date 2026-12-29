-- Optional integration test. Runs a real gopls against the two-file lab.
vim.cmd("filetype on")
dofile("examples/lsp.lua")

local api = vim.api
local buf = api.nvim_get_current_buf()
local function wait_for(description, condition)
  assert(vim.wait(15000, condition, 40), "Timed out: " .. description)
end

-- These positions precede ASCII identifiers, so byte and UTF-16 columns agree.
local function token(row, col)
  return (vim.lsp.semantic_tokens.get_at_pos(buf, row - 1, col - 1) or {})[1]
end
wait_for("semantic tokens in main.go", function()
  return token(7, 12) ~= nil
end)
local client = assert(vim.lsp.get_clients({ bufnr = buf, name = "gopls" })[1])

local function request(method, row, col)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    position = { line = row - 1, character = col - 1 },
  }
  local reply = assert(client:request_sync("textDocument/" .. method, params, 10000, buf))
  assert(not reply.err, vim.inspect(reply.err))
  return assert(reply.result)
end

local function hover(row, col)
  return request("hover", row, col).contents.value
end
local function definition(row, col, filename, lnum)
  local result = request("definition", row, col)
  local location = result[1] or result
  local path = vim.uri_to_fname(location.uri or location.targetUri)
  assert(vim.fs.basename(path) == filename)
  assert((location.range or location.targetSelectionRange).start.line + 1 == lnum)
end

assert(hover(7, 2):find("var choose func", 1, true))
assert(hover(8, 2):find("var file string", 1, true))
definition(7, 12, "track.go", 4)
definition(8, 10, "main.go", 7)
assert(token(7, 12).type == "function")
assert(token(8, 10).type == "variable" and token(8, 10).modifiers.signature)

-- Type hints come from gopls and can be toggled independently of tokens.
local hints = vim.lsp.inlay_hint
local filter = { bufnr = buf }
assert(not hints.is_enabled(filter))
vim.cmd("AuroraHints")
wait_for("type hints on the three assignments", function()
  local labels = {}
  for _, item in ipairs(hints.get(filter)) do
    local hint = item.inlay_hint
    local label = hint.label
    if type(label) == "table" then
      label = table.concat(vim.tbl_map(function(part)
        return part.value
      end, label))
    end
    labels[hint.position.line + 1] = label
  end
  return labels[6] == "int" and labels[7] and labels[7]:match("^func%(.+%) string$") and labels[8] == "string"
end)
vim.cmd("AuroraHints")
assert(not hints.is_enabled(filter) and token(7, 12).type == "function")
assert(not vim.bo[buf].modified)

vim.cmd("AuroraTokens")
wait_for("disable semantic tokens", function()
  return token(7, 12) == nil
end)
definition(7, 12, "track.go", 4)
vim.cmd("AuroraTokens")
wait_for("restore semantic tokens", function()
  return token(7, 12) ~= nil
end)

-- Edit the unsaved buffer only. The next line now tries to call a string.
local original = vim.fn.getline(7)
vim.cmd("7s/track$/track(level)/")
wait_for("type error on line 8", function()
  for _, diagnostic in ipairs(vim.diagnostic.get(buf, { lnum = 7 })) do
    if diagnostic.message:find("cannot call choose", 1, true) then
      return true
    end
  end
end)
assert(hover(7, 2):find("var choose string", 1, true))
vim.cmd("silent undo")
wait_for("clear diagnostics", function()
  return #vim.diagnostic.get(buf, { lnum = 7 }) == 0
end)
assert(vim.fn.getline(7) == original and not vim.bo[buf].modified)
print("gopls OK: hover, cross-file definition, variable binding, hints, tokens, unsaved edit and undo")
