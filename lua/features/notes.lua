local M = {}
function M.vault()
  return vim.fn.expand(vim.g.obsidian_vault or "~/vault")
end
function M.edit(path)
  local file = vim.fs.joinpath(M.vault(), path)
  vim.fn.mkdir(vim.fs.dirname(file), "p")
  vim.cmd.edit(file)
end
function M.run(command)
  vim.cmd("Obsidian " .. command)
end
return M
