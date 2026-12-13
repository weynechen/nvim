local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
map("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>", { desc = "Location list" })
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })
for key, cmd in pairs({
  xx = "Trouble diagnostics toggle",
  xX = "Trouble diagnostics toggle filter.buf=0",
  xL = "Trouble loclist toggle",
  xQ = "Trouble qflist toggle",
  cS = "Trouble lsp toggle",
  xt = "Trouble todo toggle",
}) do
  leader(key, "<cmd>" .. cmd .. "<cr>", cmd)
end
leader("ch", "<cmd>ClangdSwitchSourceHeader<cr>", "Switch header/source")
