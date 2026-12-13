-- VS Code / Cursor style keymaps
local map = vim.keymap.set
local function root()
  return vim.fs.root(0, { ".git", "pyproject.toml", "package.json", "Cargo.toml", "go.mod" }) or vim.fn.getcwd()
end

-- === FILE OPERATIONS (Ctrl+) ===
map("n", "<C-s>", ":w<CR>", { desc = "Save file" })
map("i", "<C-s>", "<Esc>:w<CR>a", { desc = "Save file" })
map("n", "<C-q>", ":q<CR>", { desc = "Quit" })
map("n", "<C-n>", ":enew<CR>", { desc = "New file" })

-- === NAVIGATION (Ctrl+) ===
map("n", "<C-p>", function()
  Snacks.picker.files()
end, { desc = "Quick open file" })
map("n", "<C-S-p>", function()
  Snacks.picker.commands()
end, { desc = "Command palette" })
map("n", "<C-S-f>", function()
  Snacks.picker.grep()
end, { desc = "Search in files" })
map("n", "<C-S-e>", ":Oil<CR>", { desc = "File explorer" })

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
map("n", "<C-1>", ":BufferLineGoToBuffer 1<CR>", { silent = true })
map("n", "<C-2>", ":BufferLineGoToBuffer 2<CR>", { silent = true })
map("n", "<C-3>", ":BufferLineGoToBuffer 3<CR>", { silent = true })
map("n", "<C-4>", ":BufferLineGoToBuffer 4<CR>", { silent = true })
map("n", "<C-5>", ":BufferLineGoToBuffer 5<CR>", { silent = true })

-- === GO TO (Ctrl+G) ===
map("n", "<C-g>", function()
  Snacks.picker.lsp_symbols()
end, { desc = "Go to symbol" })

-- === BETTER DEFAULTS ===
map("n", "<Esc>", ":nohlsearch<CR>", { silent = true })
map("v", "<", "<gv", { desc = "Indent left" })
map("v", ">", ">gv", { desc = "Indent right" })
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })

map("n", "<leader>h", function()
  Snacks.dashboard()
end, { desc = "Dashboard" })
map("n", "|", function()
  Snacks.explorer()
end, { desc = "Toggle sidebar" })
for _, key in ipairs({ "<C-`>", "<leader>tt" }) do
  map({ "n", "t" }, key, function()
    require("config.terminal")(root())
  end, { desc = "Toggle terminal" })
end
map("n", "<leader>gb", function()
  require("gitsigns").toggle_current_line_blame()
end, { desc = "Toggle line blame" })
map("n", "<leader>gf", function()
  Snacks.lazygit.log_file()
end, { desc = "LazyGit file history" })
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
map("n", "<leader>sf", function()
  require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>"), paths = vim.fn.expand("%:p") } })
end, { desc = "Replace in file" })
map("n", "<leader>sw", function()
  require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Replace word" })
require("which-key").add({
  { "<leader>a", group = "AI" },
  { "<leader>D", group = "Distant" },
  { "<leader>o", group = "Obsidian" },
})

map("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>", { desc = "Location list" })
map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })
for key, path in pairs({
  op = "personal/plan.md",
  owp = "work/plan.md",
  ok = "kanban.md",
  opk = "personal/kanban.md",
  owk = "work/kanban.md",
}) do
  map("n", "<leader>" .. key, function()
    local file = vim.fs.joinpath(vim.fn.expand(vim.g.obsidian_vault or "~/vault"), path)
    vim.fn.mkdir(vim.fs.dirname(file), "p")
    vim.cmd.edit(file)
  end, { desc = path })
end
map("n", "<leader>z", function()
  Snacks.zen()
end, { desc = "Zen mode" })
map("n", "<leader>Z", function()
  Snacks.zen.zoom()
end, { desc = "Zoom" })
map("n", "<leader>cR", function()
  Snacks.rename.rename_file()
end, { desc = "Rename file" })

require("config.completion")

local function leader(key, rhs, desc, mode)
  map(mode or "n", "<leader>" .. key, rhs, { desc = desc, silent = true })
end
leader("l", "<cmd>Packages<cr>", "Packages")
leader("L", "<cmd>help news<cr>", "Neovim news")
leader("u", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, "Undo tree")
leader("e", function()
  Snacks.explorer({ cwd = root() })
end, "Explorer (root)")
leader("E", function()
  Snacks.explorer()
end, "Explorer (cwd)")
leader("fe", function()
  Snacks.explorer({ cwd = root() })
end, "Explorer (root)")
leader("fE", function()
  Snacks.explorer()
end, "Explorer (cwd)")
leader("ft", function()
  require("config.terminal")(root())
end, "Terminal (root)")
leader("fT", function()
  require("config.terminal")()
end, "Terminal (cwd)")
leader("gg", function()
  Snacks.lazygit({ cwd = root() })
end, "LazyGit")
leader("gG", function()
  Snacks.lazygit()
end, "LazyGit (cwd)")
leader("gB", function()
  Snacks.gitbrowse()
end, "Git browse", { "n", "x" })
leader("gY", function()
  Snacks.gitbrowse({
    open = function(url)
      vim.fn.setreg("+", url)
    end,
  })
end, "Copy Git URL", { "n", "x" })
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
leader("sr", function()
  require("grug-far").open()
end, "Replace", { "n", "x" })
leader("ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
leader("cr", vim.lsp.buf.rename, "Rename symbol")
leader("cf", function()
  vim.lsp.buf.format({ async = true })
end, "Format", { "n", "x" })
leader("cd", vim.diagnostic.open_float, "Line diagnostics")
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
for key, source in pairs({
  [","] = "buffers",
  [":"] = "command_history",
  n = "notifications",
  fb = "buffers",
  fF = "files",
  fg = "git_files",
  fr = "recent",
  fp = "projects",
  gs = "git_status",
  gS = "git_stash",
  gL = "git_log",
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
      Snacks.picker[source]()
    end
  end, source)
end
for key, source in pairs({ ["<space>"] = "files", ff = "files", ["/"] = "grep", sg = "grep", gl = "git_log" }) do
  leader(key, function()
    Snacks.picker[source]({ cwd = root() })
  end, source .. " (root)")
end
leader("fc", function()
  Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, "Config")
leader("fB", function()
  Snacks.picker.buffers({ hidden = true, nofile = true })
end, "All buffers")
leader("fR", function()
  Snacks.picker.recent({ filter = { cwd = true } })
end, "Recent (cwd)")
leader("sw", function()
  Snacks.picker.grep_word({ cwd = root() })
end, "Search selection", "x")
for key, cmd in pairs({
  fn = "enew",
  qq = "qa",
  bb = "edit #",
  ["`"] = "edit #",
  bD = "bd",
  ["-"] = "split",
  ["|"] = "vsplit",
  wd = "close",
  bp = "BufferLineTogglePin",
  bP = "BufferLineGroupClose ungrouped",
  br = "BufferLineCloseRight",
  bl = "BufferLineCloseLeft",
  xx = "Trouble diagnostics toggle",
  xX = "Trouble diagnostics toggle filter.buf=0",
  xL = "Trouble loclist toggle",
  xQ = "Trouble qflist toggle",
  cS = "Trouble lsp toggle",
  xt = "Trouble todo toggle",
  tw = "Twilight",
  gd = "DiffviewOpen",
  gh = "DiffviewFileHistory %",
  gH = "DiffviewFileHistory",
  gq = "DiffviewClose",
  gpr = "Octo pr list",
  gpc = "Octo pr create",
  gis = "Octo issue list",
  gic = "Octo issue create",
  gi = "Octo issue list",
  gp = "Octo pr list",
  gI = "Octo issue search",
  gP = "Octo pr search",
  Do = "DistantOpen",
  Ds = "DistantShell",
  Db = "Neotree source=distant position=left",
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
  ov = "workspace",
  od = "toggle_checkbox",
  ol = "links",
  ob = "backlinks",
  oy = "yesterday",
  oo = "open",
  oq = "quick_switch",
  on = "new",
  os = "search",
  ot = "today",
}) do
  leader(key, "<cmd>Obsidian " .. cmd .. "<cr>", "Obsidian " .. cmd)
end
local function prompt(command, label, default)
  return function()
    vim.ui.input({ prompt = label, default = default }, function(value)
      if value and value ~= "" then
        vim.api.nvim_cmd({ cmd = command, args = { value } }, {})
      end
    end)
  end
end

leader("Dc", prompt("DistantConnect", "Address: ", vim.g.distant_address), "Distant connect")
leader("Dl", prompt("DistantLaunch", "SSH address: ", vim.g.distant_address), "Distant launch")
leader("Dw", prompt("DistantOpen", "Remote directory: ", vim.g.distant_root or "/"), "Distant workspace")

leader("aa", function()
  require("opencode").ask("@this: ", { submit = true })
end, "Ask opencode", { "n", "x" })
leader("as", function()
  require("opencode").select()
end, "Opencode actions", { "n", "x" })
leader("at", function()
  require("opencode").toggle()
end, "Toggle opencode", { "n", "t" })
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
for key, action in pairs({
  ["<F5>"] = "continue",
  ["<F10>"] = "step_over",
  ["<F11>"] = "step_into",
  ["<F12>"] = "step_out",
  ["<leader>db"] = "toggle_breakpoint",
  ["<leader>dC"] = "run_to_cursor",
  ["<leader>dc"] = "run_to_cursor",
  ["<leader>dq"] = "terminate",
  ["<leader>dt"] = "terminate",
  ["<leader>di"] = "step_into",
  ["<leader>do"] = "step_out",
  ["<leader>dO"] = "step_over",
  ["<leader>dP"] = "pause",
  ["<leader>dg"] = "goto_",
  ["<leader>dj"] = "down",
  ["<leader>dk"] = "up",
}) do
  map("n", key, function()
    require("plugins.debug")[action]()
  end, { desc = "Debug " .. action })
end
leader("dB", function()
  require("plugins.debug").set_breakpoint(vim.fn.input("Condition: "))
end, "Conditional breakpoint")
leader("dl", function()
  require("plugins.debug").set_breakpoint(nil, nil, vim.fn.input("Log point: "))
end, "Log point")
leader("dr", function()
  require("plugins.debug").repl.open()
end, "Debug REPL")
leader("du", function()
  require("plugins.debug")
  require("dapui").toggle()
end, "Debug UI")
leader("de", function()
  require("plugins.debug")
  require("dapui").eval()
end, "Evaluate", { "n", "x" })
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
map("n", "]]", function()
  Snacks.words.jump(vim.v.count1)
end)
map("n", "[[", function()
  Snacks.words.jump(-vim.v.count1)
end)
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>")
map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>")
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
if vim.g.enable_fun then
  require("plugins.optional")
end
for key, action in pairs({
  ghs = "stage_hunk",
  ghr = "reset_hunk",
  ghS = "stage_buffer",
  ghR = "reset_buffer",
  ghp = "preview_hunk_inline",
  ghb = "blame_line",
  ghB = "blame",
  ghd = "diffthis",
  ghu = "undo_stage_hunk",
}) do
  leader(key, function()
    require("gitsigns")[action]()
  end, action)
end
leader("ghD", function()
  require("gitsigns").diffthis("~")
end, "Diff previous")
leader("ch", "<cmd>ClangdSwitchSourceHeader<cr>", "Switch header/source")
leader("ui", vim.show_pos, "Inspect")
leader("uI", vim.treesitter.inspect_tree, "Inspect tree")
leader("K", "<cmd>norm! K<cr>", "Keyword lookup")
leader("uf", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify("Format on save: " .. tostring(vim.g.autoformat))
end, "Toggle format on save")
leader("uF", function()
  vim.b.autoformat = not vim.F.if_nil(vim.b.autoformat, vim.g.autoformat)
  vim.notify("Buffer format on save: " .. tostring(vim.b.autoformat))
end, "Toggle buffer format on save")
