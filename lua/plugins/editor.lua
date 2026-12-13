require("mini.ai").setup({ n_lines = 500 })
require("mini.pairs").setup({ modes = { insert = true, command = true } })
require("which-key").setup({ preset = "helix" })
require("flash").setup({})
require("trouble").setup({})
require("persistence").setup({})
require("todo-comments").setup({})
require("gitsigns").setup({})
require("harpoon"):setup({ settings = { save_on_toggle = true, sync_on_ui_close = true } })
vim.g.opencode_opts = { provider = { enabled = "snacks" } }

-- Use Neovim's highlighter with bundled or separately installed parsers.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "" and not vim.b[ev.buf].bigfile then
      pcall(vim.treesitter.start, ev.buf)
    end
  end,
})
