-- Marksman indexes every Markdown file in the workspace. Skip it in
-- doc-heavy repos; keep it for ordinary projects. `.marksman.toml` at
-- the root force-enables, `.nomarksman` force-disables.
local MARKSMAN_MD_LIMIT = 200
local marksman_root_ok = {}

---@param root string
---@return boolean
local function marksman_should_start(root)
  local cached = marksman_root_ok[root]
  if cached ~= nil then
    return cached
  end

  if vim.uv.fs_stat(vim.fs.joinpath(root, ".nomarksman")) then
    marksman_root_ok[root] = false
    return false
  end
  if vim.uv.fs_stat(vim.fs.joinpath(root, ".marksman.toml")) then
    marksman_root_ok[root] = true
    return true
  end

  local result = vim.system({ "git", "-C", root, "ls-files", "-z", "--", "*.md", "*.mdx" }, { text = true }):wait()
  local count = 0
  if result.code == 0 and result.stdout ~= "" then
    for _ in result.stdout:gmatch("%z") do
      count = count + 1
    end
  end

  local ok = count <= MARKSMAN_MD_LIMIT
  marksman_root_ok[root] = ok
  if not ok then
    vim.notify(
      string.format(
        "Marksman skipped: %d markdown files in %s (limit %d). Add .marksman.toml to force-enable.",
        count,
        root,
        MARKSMAN_MD_LIMIT
      ),
      vim.log.levels.INFO
    )
  end
  return ok
end
-- Mason supplies binaries. nvim-lspconfig supplies lsp/*.lua defaults.
-- Neovim owns client activation, completion, diagnostics and snippets.
require("mason").setup({})
vim.lsp.config("ty", { settings = { ty = { diagnosticMode = "workspace" } } })
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim", "Snacks", "MiniIcons" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})
vim.lsp.config("marksman", {
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, { ".nomarksman", ".marksman.toml", ".git" })
    if root and marksman_should_start(root) then
      on_dir(root)
    end
  end,
})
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
