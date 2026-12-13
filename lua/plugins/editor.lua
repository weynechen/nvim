require("mini.ai").setup({ n_lines = 500 })
require("mini.pairs").setup({ modes = { insert = true, command = true } })
require("which-key").setup({ preset = "helix" })
require("flash").setup({})
require("trouble").setup({})
require("persistence").setup({})
require("todo-comments").setup({})
local features = require("config.features")
if features.git then
  require("gitsigns").setup({})
end
require("nvim-surround").setup({ keymaps = { visual = false } })
require("nvim-ts-autotag").setup({})
require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
require("lazydev").setup({})
if features.formatters then
  require("conform").setup({
    formatters_by_ft = {
      lua = { "stylua" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      python = { "ruff_format" },
      go = { "gofmt" },
    },
  })
end
if features.lint then
  require("lint").linters_by_ft = { sh = { "shellcheck" }, bash = { "shellcheck" } }
end
require("harpoon"):setup({ settings = { save_on_toggle = true, sync_on_ui_close = true } })
if features.ai then
  vim.g.opencode_opts = { provider = { enabled = "snacks" } }
end

-- Use Neovim's highlighter with bundled or separately installed parsers.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "" and not vim.b[ev.buf].bigfile then
      pcall(vim.treesitter.start, ev.buf)
    end
  end,
})
