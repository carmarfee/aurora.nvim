-- From the project root: nvim --clean -S examples/variants.lua
dofile("examples/preview.lua")

-- This command belongs to the demo. The theme itself installs no commands.
local names = vim.tbl_keys(require("aurora.palette").variants)
table.sort(names)
vim.api.nvim_create_user_command("AuroraVariant", function(cmd)
  require("aurora").setup({ variant = cmd.args })
  vim.cmd("colorscheme aurora")
  print("Aurora / " .. cmd.args)
end, {
  nargs = 1,
  desc = "Preview an Aurora variant with its default colors",
  complete = function(prefix)
    return vim.tbl_filter(function(name)
      return vim.startswith(name, prefix)
    end, names)
  end,
})

if vim.o.termguicolors then
  print("Aurora    :AuroraVariant <Tab>")
else
  print("Aurora / 256 colors    Use a true-color terminal to compare variants.")
end
