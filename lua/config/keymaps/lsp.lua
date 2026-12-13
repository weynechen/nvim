local keys = require("core.keys")
local leader = keys.leader
leader("ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
leader("cr", vim.lsp.buf.rename, "Rename symbol")
leader("cf", function()
  require("features.format").run(0, true)
end, "Format", { "n", "x" })
leader("cd", vim.diagnostic.open_float, "Line diagnostics")
leader("uf", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify("Format on save: " .. tostring(vim.g.autoformat))
end, "Toggle format on save")
leader("uF", function()
  vim.b.autoformat = not require("features.format").enabled(0)
  vim.notify("Buffer format on save: " .. tostring(vim.b.autoformat))
end, "Toggle buffer format on save")

return function(buf)
  local function bind(lhs, rhs, desc)
    keys.buffer("lsp", buf, lhs, rhs, desc)
  end
  local lsp = vim.lsp.buf
  bind("gd", lsp.definition, "Goto definition")
  bind("gD", lsp.declaration, "Goto declaration")
  bind("gr", lsp.references, "Goto references")
  bind("gi", lsp.implementation, "Implementation")
  bind("gI", lsp.implementation, "Implementation")
  bind("gy", lsp.type_definition, "Type definition")
  bind("K", lsp.hover, "Hover")
  bind("gK", lsp.signature_help, "Signature help")
  bind("<C-k>", lsp.signature_help, "Signature help")
  bind("<F2>", lsp.rename, "Rename")
  bind("<leader>rn", lsp.rename, "Rename")
  if vim.bo[buf].filetype == "python" then
    bind("<leader>rp", "<cmd>lsp restart ty<cr>", "Restart ty")
  end
end
