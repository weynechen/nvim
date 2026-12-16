local M = {}
function M.enabled(buf)
  local local_value = vim.b[buf].autoformat
  if local_value ~= nil then
    return local_value
  end
  return vim.g.autoformat
end
function M.run(buf, async)
  if require("config.features").formatters then
    return require("conform").format({ bufnr = buf, async = async, lsp_format = "fallback", timeout_ms = 2000 })
  end
  if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/formatting" }) > 0 then
    vim.lsp.buf.format({ bufnr = buf, async = async })
  end
end
return M
