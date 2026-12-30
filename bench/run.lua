-- From the plugin root: nvim --clean --headless -l bench/run.lua 30 [--json]
local count = tonumber(arg[1] or "30")
assert(count and count >= 1 and count % 1 == 0, "expected a positive sample count")
assert(vim.fn.filereadable("colors/aurora.lua") == 1, "run from the Aurora checkout")
local dir = vim.fn.tempname()
assert(vim.fn.mkdir(dir) == 1)
local samples = {}

local function run(mode, round)
  local result = vim
    .system({
      vim.v.progpath,
      "--clean",
      "--headless",
      "-n",
      "-i",
      "NONE",
      "-c",
      "luafile bench/worker.lua",
      "-c",
      "qa!",
    }, {
      env = {
        AURORA_BENCH_CASE = mode,
        AURORA_BENCH_DIR = dir,
        AURORA_BENCH_ROUND = tostring(round),
        XDG_CACHE_HOME = dir .. "/cache",
        XDG_STATE_HOME = dir .. "/state",
      },
      text = true,
    })
    :wait(15000)
  assert(result.code == 0 and result.stderr == "" and result.stdout ~= "", mode .. ": " .. result.stderr)
  if round > 0 then
    for label, ms in pairs(vim.json.decode(result.stdout)) do
      samples[label] = samples[label] or {}
      table.insert(samples[label], ms)
    end
  end
end

local function benchmark()
  assert(vim.fn.mkdir(dir .. "/colors") == 1)
  assert(vim.fn.writefile(vim.fn.readfile("bench/cache.lua"), dir .. "/colors/aurora.lua") == 0)
  -- Seed both caches and check equivalence outside the measured samples.
  local modes = { "miss", "hit", "base", "split", "loader", "bare" }
  for _, mode in ipairs(modes) do
    run(mode, 0)
  end
  for round = 1, count do
    for i = 1, #modes do
      run(modes[(round + i - 2) % #modes + 1], round)
    end
  end
  local file = assert(io.open(dir .. "/groups.mpack", "rb"))
  local bytes = file:read("*a")
  file:close()
  local groups = vim.mpack.decode(bytes).groups
  local links = 0
  for _, item in ipairs(groups) do
    if item[2].link then
      links = links + 1
    end
  end
  return {
    version = tostring(vim.version()),
    samples_ms = samples,
    groups = #groups,
    links = links,
    bytes = #bytes,
  }
end

local ok, data = pcall(benchmark)
vim.fn.delete(dir, "rf")
assert(ok, data)
if arg[2] == "--json" then
  io.stdout:write(vim.json.encode(data) .. "\n")
  return
end

local function line(s)
  io.stdout:write(s .. "\n")
end
line(
  ("Neovim %s, %d samples per case, %d groups (%d links), %d bytes"):format(
    data.version,
    count,
    data.groups,
    data.links,
    data.bytes
  )
)
line(("     %-38s %9s %9s"):format("Case", "p50 ms", "p95 ms"))
local cases = {
  { "base", "First :colorscheme aurora" },
  { "split", "First with explicit default setup" },
  { "bare", "First with integrations disabled" },
  { "require", "First require('aurora')" },
  { "setup", "First setup() after require" },
  { "paint", "First :colorscheme after setup" },
  { "enable", "Enable vim.loader" },
  { "loader", "First with primed vim.loader" },
  { "loader_total", "Enable loader + first theme load" },
  { "miss", "Disk prototype, miss + write" },
  { "hit", "Disk prototype, validated hit" },
  { "reload", "Repeat :colorscheme aurora" },
  { "memory", "Repeat with prepared styles" },
  { "switch", "Return from habamax" },
  { "change", "Change options + reload" },
  { "clear", "Only highlight clear" },
  { "replay", "Only replay prepared styles" },
}
for _, case in ipairs(cases) do
  local s = samples[case[1]]
  assert(#s == count)
  table.sort(s)
  local mid = (s[math.ceil(count / 2)] + s[math.floor(count / 2) + 1]) / 2
  line(("     %-38s %9.3f %9.3f"):format(case[2], mid, s[math.ceil(count * 0.95)]))
end
