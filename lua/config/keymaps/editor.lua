local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
-- === FILE OPERATIONS (Ctrl+) ===
map("n", "<C-s>", ":w<CR>", { desc = "Save file" })
map("i", "<C-s>", "<Esc>:w<CR>a", { desc = "Save file" })
map("n", "<C-q>", ":q<CR>", { desc = "Quit" })
map("n", "<C-n>", ":enew<CR>", { desc = "New file" })

-- === EDITOR (Ctrl+) ===
map("n", "<C-f>", "/", { desc = "Find in file" })
map("n", "<C-z>", "u", { desc = "Undo" })
map("n", "<C-S-z>", "<C-r>", { desc = "Redo" })
map("n", "<C-/>", "gcc", { desc = "Toggle comment", remap = true })
map("v", "<C-/>", "gc", { desc = "Toggle comment", remap = true })
-- Legacy terminals encode Ctrl+/ as Ctrl+_.
map("n", "<C-_>", "gcc", { desc = "Toggle comment", remap = true })
map("v", "<C-_>", "gc", { desc = "Toggle comment", remap = true })
map("n", "<C-a>", "ggVG", { desc = "Select all" })
map("n", "<C-d>", "viw", { desc = "Select word" })

-- === LINE OPERATIONS (Alt+) ===
map("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up", silent = true })
map("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down", silent = true })
map("i", "<A-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up", silent = true })
map("i", "<A-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down", silent = true })
map("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move lines up", silent = true })
map("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move lines down", silent = true })
map("n", "<A-S-Up>", "yyP", { desc = "Duplicate line up" })
map("n", "<A-S-Down>", "yyp", { desc = "Duplicate line down" })

-- === MULTI-CURSOR (kind of) ===
map("n", "<C-S-l>", "viw:s/\\%V", { desc = "Change all occurrences" })

-- === SPLITS (like VS Code) ===
map("n", "<C-\\>", ":vsplit<CR>", { desc = "Split right" })
map("n", "<C-S-\\>", ":split<CR>", { desc = "Split down" })

-- === WINDOW NAVIGATION ===
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- === TAB/BUFFER NAVIGATION ===
map("n", "<C-Tab>", ":bnext<CR>", { desc = "Next buffer", silent = true })
map("n", "<C-S-Tab>", ":bprevious<CR>", { desc = "Prev buffer", silent = true })
-- === BETTER DEFAULTS ===
map("n", "<Esc>", ":nohlsearch<CR>", { silent = true })
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })
leader("L", "<cmd>help news<cr>", "Neovim news")
leader("u", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, "Undo tree")
for key, cmd in pairs({
  fn = "enew",
  qq = "qa",
  bb = "edit #",
  ["`"] = "edit #",
  bD = "bd",
  ["-"] = "split",
  ["|"] = "vsplit",
  wd = "close",
  ["<tab>l"] = "tablast",
  ["<tab>o"] = "tabonly",
  ["<tab>f"] = "tabfirst",
  ["<tab><tab>"] = "tabnew",
  ["<tab>]"] = "tabnext",
  ["<tab>d"] = "tabclose",
  ["<tab>["] = "tabprevious",
}) do
  leader(key, "<cmd>" .. cmd .. "<cr>", cmd)
end
for key, cmd in pairs({
  Up = "resize +2",
  Down = "resize -2",
  Left = "vertical resize -2",
  Right = "vertical resize +2",
}) do
  map("n", "<C-" .. key .. ">", "<cmd>" .. cmd .. "<cr>")
end
for _, mode in ipairs({ "n", "i", "x" }) do
  map(mode, "<A-j>", "<A-Down>", { remap = true })
  map(mode, "<A-k>", "<A-Up>", { remap = true })
end
leader("ui", vim.show_pos, "Inspect")
leader("uI", vim.treesitter.inspect_tree, "Inspect tree")
leader("K", "<cmd>norm! K<cr>", "Keyword lookup")
