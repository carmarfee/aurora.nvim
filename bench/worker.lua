-- One isolated Neovim per case. Invoked with -c by bench/run.lua.
local mode = vim.env.AURORA_BENCH_CASE
local dir = vim.env.AURORA_BENCH_DIR
local api = vim.api
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.o.background = "dark"
vim.o.termguicolors = true
assert(not package.loaded.aurora and not vim.g.aurora_terminal_profile)

local results = {}
local now = vim.uv.hrtime
local function measure(label, fn)
  local start = now()
  fn()
  results[label] = (now() - start) / 1e6
end
local function load()
  vim.cmd("colorscheme aurora")
end

if mode == "hit" or mode == "miss" then
  vim.opt.runtimepath:prepend(dir)
  if mode == "miss" then
    vim.fn.delete(dir .. "/groups.mpack")
  end
  measure(mode, load)
  assert(_G.aurora_bench_hit == (mode == "hit"), mode)
elseif mode == "loader" then
  measure("enable", function()
    vim.loader.enable()
  end)
  measure("loader", load)
  results.loader_total = results.enable + results.loader
elseif mode == "split" then
  local aurora
  measure("require", function()
    aurora = require("aurora")
  end)
  measure("setup", aurora.setup)
  measure("paint", load)
  results.split = results.require + results.setup + results.paint
elseif mode == "base" then
  measure("base", load)
elseif mode == "bare" then
  measure("bare", function()
    require("aurora").setup({ integrations = { blink = false, gitsigns = false, snacks = false } })
    load()
  end)
else
  error("unknown benchmark case")
end
assert(vim.g.colors_name == "aurora" and api.nvim_get_hl(0, { name = "Normal" }).bg == 0x201F37)

if mode == "base" then
  -- Measure one warmed sample per process. Keep the same command and all
  -- nvim_set_hl calls for the in-memory version, including highlight clear.
  local theme = require("aurora")
  local hl = require("aurora.highlights")
  local original = hl.apply
  local file = assert(io.open(dir .. "/groups.mpack", "rb"))
  local groups = vim.mpack.decode(file:read("*a")).groups
  file:close()
  assert(groups[1][1] == "Normal")
  local function replay()
    for _, item in ipairs(groups) do
      api.nvim_set_hl(0, item[1], item[2])
    end
  end

  local function warm(label, fn)
    for _ = 1, 8 do
      fn()
    end
    measure(label, fn)
  end
  local function current()
    hl.apply = original
    warm("reload", load)
  end
  local function prepared()
    hl.apply = replay
    warm("memory", load)
  end
  if tonumber(vim.env.AURORA_BENCH_ROUND) % 2 == 0 then
    current()
    prepared()
  else
    prepared()
    current()
  end
  hl.apply = original
  vim.cmd("colorscheme habamax")
  measure("switch", load)

  local transparent = false
  warm("change", function()
    transparent = not transparent
    theme.setup({ transparent = transparent, highlights = { Comment = { fg = "#BEB6DE" } } })
    load()
  end)
  assert(not api.nvim_get_hl(0, { name = "Normal" }).bg)
  assert(api.nvim_get_hl(0, { name = "Comment" }).fg == 0xBEB6DE)
  warm("clear", function()
    vim.cmd("highlight clear")
  end)
  warm("replay", replay)
end

-- Check all links and resolved styles after timing, in the seed processes only.
if vim.env.AURORA_BENCH_ROUND == "0" and (mode == "hit" or mode == "miss") then
  local function snapshot()
    local groups = api.nvim_get_hl(0, {})
    local resolved = {}
    for name in pairs(groups) do
      resolved[name] = api.nvim_get_hl(0, { name = name, link = false, create = false })
    end
    return { groups, resolved }
  end
  local cached = snapshot()
  vim.opt.runtimepath:remove(dir)
  load()
  assert(vim.deep_equal(cached, snapshot()), "cached highlights differ from the theme")
end
io.stdout:write(vim.json.encode(results) .. "\n")
