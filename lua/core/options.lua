vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = false
-- No remote plugins use these hosts; disabling them avoids startup probes.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
local features = require("config.features")
if features.plugins then
  vim.g.loaded_netrwPlugin = 1
  vim.g.loaded_netrw = 1
end
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true
opt.scrolloff = 8
opt.splitbelow = true
opt.splitright = true
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true
opt.undofile = true
opt.updatetime = 200
opt.timeoutlen = 300
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.termguicolors = true
-- Terminal title "project · file [+] - nvim" tells multiple windows apart.
opt.title = true
opt.titlestring = "%{fnamemodify(getcwd(), ':t')} · %t%( %M%) - nvim"
opt.background = "dark"
opt.cursorline = true
opt.signcolumn = "yes"
opt.conceallevel = 2
opt.laststatus = 3
opt.showmode = not features.plugins
opt.spell = false
opt.autoread = true
opt.confirm = true
opt.pumheight = 10
opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }
opt.autocomplete = features.completion
opt.autocompletedelay = 100
opt.complete = { ".^10", "w^5", "b^5" }
-- With cmdline autocompletion the menu opens while typing, so do not
-- auto-insert the longest match; <Tab> picks the first item instead.
opt.wildmode = features.completion and "noselect:lastused,full" or "longest:full,full"
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "folds", "globals", "localoptions" }
opt.list = true
opt.foldlevel = 99
opt.foldmethod = "indent"
opt.foldtext = ""
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.pumblend = 10
opt.shortmess:append({ W = true, I = true, c = true, C = true })
opt.virtualedit = "block"
opt.splitkeep = "screen"
opt.shiftround = true
opt.autowrite = true
if vim.env.SSH_CONNECTION then
  opt.clipboard = ""
end
if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep"
  opt.grepformat = "%f:%l:%c:%m"
end
