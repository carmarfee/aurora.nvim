-- From the project root: nvim --clean -S examples/treesitter.lua
-- Only this demo opts into the lab parsers. The colorscheme never loads them.
local data = vim.fn.stdpath("data")
local lab = data .. "/aurora-lab"
vim.opt.runtimepath:prepend(vim.fn.getcwd())
if vim.fn.isdirectory(lab) == 1 then
  vim.opt.runtimepath:prepend(lab)
end

vim.cmd("colorscheme aurora")
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.showtabline = 2
vim.opt.laststatus = 2

local samples = {
  { lang = "go", file = "rain.go" },
  { lang = "dart", file = "rain.dart" },
  { lang = "kotlin", file = "rain.kt" },
  { lang = "lua", file = "rain.lua" },
}

local skipped = {}
local opened = 0
for _, sample in ipairs(samples) do
  local lang = sample.lang
  local ok, parser = pcall(vim.treesitter.language.add, lang)
  local query_ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
  if ok and parser and query_ok and query then
    local command = opened == 0 and "edit " or "tabedit "
    vim.cmd(command .. "examples/" .. sample.file)
    vim.opt_local.tabstop = 4
    vim.opt_local.statusline = "  %t  |  gt  :Inspect  :InspectTree  :AuroraCalls  %=  %l:%c  "
    vim.treesitter.start(0, lang)
    vim.fn.search([[\<track\>]], "w")
    opened = opened + 1
  else
    table.insert(skipped, lang)
  end
end

if opened == 0 then
  error("No matching Tree-sitter parsers and highlight queries. See README.md.")
end
vim.cmd("tabfirst")
if #skipped > 0 then
  vim.notify("Missing parser or highlight query: " .. table.concat(skipped, ", "), vim.log.levels.WARN)
end

-- Re-link calls only. Definitions and the underlying syntax tree stay intact.
vim.api.nvim_create_user_command("AuroraCalls", function()
  local group = vim.api.nvim_get_hl(0, { name = "@function.call", link = true })
  local target = group.link == "Number" and "Function" or "Number"
  vim.api.nvim_set_hl(0, "@function.call", { link = target })
  print("@function.call -> " .. target)
end, { desc = "Toggle function call colors in the Aurora lesson" })
