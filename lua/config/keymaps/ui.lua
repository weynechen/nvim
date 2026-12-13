local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
map("n", "<C-1>", ":BufferLineGoToBuffer 1<CR>", { silent = true })
map("n", "<C-2>", ":BufferLineGoToBuffer 2<CR>", { silent = true })
map("n", "<C-3>", ":BufferLineGoToBuffer 3<CR>", { silent = true })
map("n", "<C-4>", ":BufferLineGoToBuffer 4<CR>", { silent = true })
map("n", "<C-5>", ":BufferLineGoToBuffer 5<CR>", { silent = true })
map("n", "<leader>h", function()
  Snacks.dashboard()
end, { desc = "Dashboard" })
map("n", "<leader>z", function()
  Snacks.zen()
end, { desc = "Zen mode" })
map("n", "<leader>Z", function()
  Snacks.zen.zoom()
end, { desc = "Zoom" })
map("n", "<leader>cR", function()
  Snacks.rename.rename_file()
end, { desc = "Rename file" })
leader("l", "<cmd>Packages<cr>", "Packages")
leader(".", function()
  Snacks.scratch()
end, "Scratch")
leader("S", function()
  Snacks.scratch.select()
end, "Select scratch")
leader("bd", function()
  Snacks.bufdelete()
end, "Delete buffer")
leader("bo", function()
  Snacks.bufdelete.other()
end, "Delete other buffers")
leader("?", function()
  require("which-key").show({ global = false })
end, "Buffer keys")
leader("qs", function()
  require("persistence").load()
end, "Restore session")
leader("ql", function()
  require("persistence").load({ last = true })
end, "Restore last session")
leader("qS", function()
  require("persistence").select()
end, "Choose session")
leader("qd", function()
  require("persistence").stop()
end, "Stop session")
leader("un", function()
  Snacks.notifier.hide()
end, "Dismiss notifications")
for key, cmd in pairs({
  bp = "BufferLineTogglePin",
  bP = "BufferLineGroupClose ungrouped",
  br = "BufferLineCloseRight",
  bl = "BufferLineCloseLeft",
  tw = "Twilight",
}) do
  leader(key, "<cmd>" .. cmd .. "<cr>", cmd)
end
map("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end)
map("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end)
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>")
map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>")
for key, option in pairs({ uw = "wrap", us = "spell", uL = "relativenumber", ul = "number", ub = "background" }) do
  if option == "background" then
    Snacks.toggle.option(option, { off = "light", on = "dark" }):map("<leader>" .. key)
  else
    Snacks.toggle.option(option):map("<leader>" .. key)
  end
end
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")
Snacks.toggle.treesitter():map("<leader>uT")
Snacks.toggle.indent():map("<leader>ug")
for key, action in pairs({ snl = "last", sna = "all", snh = "history", snd = "dismiss", snt = "pick" }) do
  leader(key, function()
    require("noice").cmd(action)
  end, "Noice " .. action)
end
