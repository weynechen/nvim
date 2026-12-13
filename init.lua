assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12+ required")
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/config/local.lua") then
  require("config.local")
end
require("config.options")
require("config.pack")
require("config.autocmds")
require("config.keymaps")
