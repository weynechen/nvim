-- Mason supplies binaries. nvim-lspconfig supplies lsp/*.lua defaults.
require("mason").setup({})
vim.diagnostic.config({ severity_sort = true, virtual_text = { spacing = 4, prefix = "●" }, underline = true })
local servers =
  { "ty", "ruff", "marksman", "lua_ls", "clangd", "vtsls", "gopls", "jsonls", "yamlls", "html", "cssls", "tailwindcss" }
local function enable()
  for _, server in ipairs(servers) do
    local config = vim.lsp.config[server]
    if config and type(config.cmd) == "table" and vim.fn.executable(config.cmd[1]) == 1 then
      vim.lsp.enable(server)
    end
  end
end
enable()
require("mason-registry"):on("package:install:success", vim.schedule_wrap(enable))
