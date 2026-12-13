local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
local root = require("core.root")
local picker = require("features.picker")
local explorer = require("features.explorer")
-- === NAVIGATION (Ctrl+) ===
map("n", "<C-p>", picker.files, { desc = "Quick open file" })
map("n", "<C-S-p>", picker.commands, { desc = "Command palette" })
map("n", "<C-S-f>", picker.grep, { desc = "Search in files" })
map("n", "<C-S-e>", explorer.edit, { desc = "File explorer" })
-- === GO TO (Ctrl+G) ===
map("n", "<C-g>", function()
  picker.open("lsp_symbols")
end, { desc = "Go to symbol" })
map("n", "|", explorer.cwd, { desc = "Toggle sidebar" })
map("n", "<leader>sf", function()
  picker.replace({ prefills = { search = vim.fn.expand("<cword>"), paths = vim.fn.expand("%:p") } })
end, { desc = "Replace in file" })
map("n", "<leader>sw", function()
  picker.replace({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Replace word" })
leader("e", explorer.project, "Explorer (root)")
leader("E", explorer.cwd, "Explorer (cwd)")
leader("fe", explorer.project, "Explorer (root)")
leader("fE", explorer.cwd, "Explorer (cwd)")
leader("sr", function()
  picker.replace()
end, "Replace", { "n", "x" })
for key, source in pairs({
  [","] = "buffers",
  [":"] = "command_history",
  n = "notifications",
  fb = "buffers",
  fF = "files",
  fr = "recent",
  fp = "projects",
  sb = "lines",
  sB = "grep_buffers",
  sG = "grep",
  sW = "grep_word",
  ['s"'] = "registers",
  ["s/"] = "search_history",
  sa = "autocmds",
  sc = "command_history",
  sC = "commands",
  sd = "diagnostics",
  sD = "diagnostics_buffer",
  sh = "help",
  sH = "highlights",
  si = "icons",
  sj = "jumps",
  sk = "keymaps",
  sl = "loclist",
  sM = "man",
  sm = "marks",
  sR = "resume",
  sq = "qflist",
  su = "undo",
  uC = "colorschemes",
  ss = "lsp_symbols",
  sS = "lsp_workspace_symbols",
  st = "todo_comments",
  sp = "packages",
}) do
  leader(key, function()
    if source == "packages" then
      vim.cmd.Packages()
    else
      picker.open(source)
    end
  end, source)
end
for key, source in pairs({ ["<space>"] = "files", ff = "files", ["/"] = "grep", sg = "grep" }) do
  leader(key, function()
    picker.open(source, { cwd = root() })
  end, source .. " (root)")
end
leader("fc", function()
  picker.open("files", { cwd = vim.fn.stdpath("config") })
end, "Config")
leader("fB", function()
  picker.open("buffers", { hidden = true, nofile = true })
end, "All buffers")
leader("fR", function()
  picker.open("recent", { filter = { cwd = true } })
end, "Recent (cwd)")
leader("sw", function()
  picker.open("grep_word", { cwd = root() })
end, "Search selection", "x")
leader("ha", function()
  require("harpoon"):list():add()
end, "Harpoon add")
leader("hh", function()
  local h = require("harpoon")
  h.ui:toggle_quick_menu(h:list())
end, "Harpoon menu")
leader("hp", function()
  require("harpoon"):list():prev()
end, "Harpoon prev")
leader("hn", function()
  require("harpoon"):list():next()
end, "Harpoon next")
for i = 1, 4 do
  leader("h" .. i, function()
    require("harpoon"):list():select(i)
  end, "Harpoon " .. i)
end
map({ "n", "x", "o" }, "s", function()
  require("flash").jump()
end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function()
  require("flash").treesitter()
end, { desc = "Flash Treesitter" })
map("o", "r", function()
  require("flash").remote()
end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function()
  require("flash").treesitter_search()
end, { desc = "Treesitter search" })
map("c", "<C-s>", function()
  require("flash").toggle()
end, { desc = "Toggle Flash" })
if vim.fn.executable("fd") == 1 or vim.fn.executable("fdfind") == 1 then
  leader("cv", "<cmd>VenvSelect<cr>", "Select virtualenv")
end
