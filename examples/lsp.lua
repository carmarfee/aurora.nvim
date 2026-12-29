-- From the project root: nvim --clean -S examples/lsp.lua
-- Only the two Go files in this lab use this client. Aurora itself needs no LSP.
local api = vim.api
local root = vim.fn.getcwd()
local module = root .. "/examples/lsp"
local lab = vim.fn.stdpath("data") .. "/aurora-lab"
local gopls = vim.fn.exepath("gopls")
if gopls == "" then
  gopls = vim.fn.expand("~/go/bin/gopls")
end
assert(vim.fn.executable(gopls) == 1, "This lab needs gopls on PATH or in ~/go/bin")
assert(vim.fn.executable("go") == 1, "This lab needs Go on PATH")
assert(vim.fn.filereadable(module .. "/go.mod") == 1, "Start the lab from the Aurora project root")

vim.opt.runtimepath:prepend(root)
if vim.fn.isdirectory(lab) == 1 then
  vim.opt.runtimepath:prepend(lab)
end
vim.cmd("colorscheme aurora")
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.laststatus = 2
vim.diagnostic.config({ virtual_text = false, underline = true, signs = true })

local function on_attach(client, buf)
  local function map(key, action, desc)
    vim.keymap.set("n", key, action, { buffer = buf, desc = desc })
  end
  map("K", vim.lsp.buf.hover, "Show inferred type or documentation")
  map("gd", vim.lsp.buf.definition, "Go to definition")
  map("grr", vim.lsp.buf.references, "List references")
  map("gl", vim.diagnostic.open_float, "Show the diagnostic on this line")

  local tokens = vim.lsp.semantic_tokens
  local enabled = true
  api.nvim_buf_create_user_command(buf, "AuroraTokens", function()
    if not client.server_capabilities.semanticTokensProvider then
      vim.notify("gopls did not advertise semantic tokens", vim.log.levels.WARN)
      return
    end
    enabled = not enabled
    if tokens.enable then
      tokens.enable(enabled, { bufnr = buf })
    elseif enabled then
      tokens.start(buf, client.id)
    else
      tokens.stop(buf, client.id)
    end
    print("Semantic tokens: " .. (enabled and "on" or "off"))
  end, { desc = "Toggle semantic highlighting in this buffer only" })
  api.nvim_buf_create_user_command(buf, "AuroraHints", function()
    if not client.server_capabilities.inlayHintProvider then
      vim.notify("gopls did not advertise inlay hints", vim.log.levels.WARN)
      return
    end
    local hints = vim.lsp.inlay_hint
    local filter = { bufnr = buf }
    hints.enable(not hints.is_enabled(filter), filter)
  end, { desc = "Toggle gopls type hints in this buffer only" })
  vim.wo.statusline = "  %t  |  gopls  |  K  gd  grr  gl  :AuroraTokens  :AuroraHints  %=  %l:%c  "
end

api.nvim_create_autocmd("FileType", {
  group = api.nvim_create_augroup("AuroraGoLab", { clear = true }),
  pattern = "go",
  callback = function(ev)
    if vim.fs.dirname(api.nvim_buf_get_name(ev.buf)) ~= module then
      return
    end
    vim.bo[ev.buf].tabstop = 4
    -- Optional: without the lesson 3 parser, keep the bundled Go syntax.
    local ok, query = pcall(vim.treesitter.query.get, "go", "highlights")
    if ok and query then
      vim.treesitter.start(ev.buf, "go")
    end
    vim.lsp.start({
      name = "gopls",
      cmd = { gopls },
      root_dir = module,
      cmd_cwd = module,
      -- Use the Go on PATH and keep the standard-library-only lab offline.
      cmd_env = { GOROOT = "", GOWORK = "off", GOPROXY = "off", GOTOOLCHAIN = "local" },
      init_options = { semanticTokens = true },
      settings = { gopls = { semanticTokens = true, hints = { assignVariableTypes = true } } },
      on_attach = on_attach,
    }, { bufnr = ev.buf })
  end,
})

vim.cmd("edit examples/lsp/main.go")
vim.fn.search([[\<track\>]], "w")
