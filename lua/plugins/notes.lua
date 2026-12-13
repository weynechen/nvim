local vault = vim.fn.expand(vim.g.obsidian_vault or "~/vault")
if not vim.g.obsidian_vault then
  vim.fn.mkdir(vault, "p")
end
require("obsidian").setup({
  legacy_commands = false,
  workspaces = { { name = "notes", path = vault } },
  picker = { name = "snacks.picker" },
  ui = { enable = false },
})
