-- Benchmark fixture, copied into a private temporary runtimepath by run.lua.
-- Only valid for the unmodified default configuration in a clean child process.
local api = vim.api
local path = vim.env.AURORA_BENCH_DIR .. "/groups.mpack"
local function stamp(name)
  local stat = vim.uv.fs_stat(name)
  return stat and { stat.size, stat.mtime.sec, stat.mtime.nsec }
end

-- Check the recorded inputs instead of walking the checkout on every hit.
-- A fixed default-only experiment, not a key for arbitrary user settings.
local function valid(data)
  if type(data) ~= "table" or data.format ~= 1 or data.nvim ~= vim.v.progpath then
    return false
  end
  for name, previous in pairs(data.files) do
    if not vim.deep_equal(previous, stamp(name)) then
      return false
    end
  end
  return true
end

local file = io.open(path, "rb")
if file then
  local bytes = file:read("*a")
  file:close()
  local ok, data = pcall(vim.mpack.decode, bytes)
  if ok and valid(data) then
    vim.cmd("highlight clear")
    vim.g.colors_name = "aurora"
    for _, item in ipairs(data.groups) do
      api.nvim_set_hl(0, item[1], item[2])
    end
    _G.aurora_bench_hit = true
    return
  end
end

-- Include the cost of recording, serializing and saving on a miss. Only the
-- benchmark process intercepts calls, and restores the API even on failure.
local groups, set_hl = {}, api.nvim_set_hl
api.nvim_set_hl = function(ns, name, style)
  assert(ns == 0)
  groups[#groups + 1] = { name, style }
  return set_hl(ns, name, style)
end
local ok, err = pcall(function()
  require("aurora").load()
end)
api.nvim_set_hl = set_hl
assert(ok, err)
local files = vim.fn.glob("lua/aurora/**/*.lua", true, true)
files[#files + 1] = "colors/aurora.lua"
files[#files + 1] = vim.v.progpath
local data = { format = 1, nvim = vim.v.progpath, files = {}, groups = groups }
for _, name in ipairs(files) do
  data.files[name] = assert(stamp(name))
end
local out = assert(io.open(path, "wb"))
assert(out:write(vim.mpack.encode(data)))
assert(out:close())
_G.aurora_bench_hit = false
