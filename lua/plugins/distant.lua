require("distant"):setup({ manager = { user = true } })
require("neo-tree").setup({
  sources = { "distant" },
  default_source = "distant",
  filesystem = { hijack_netrw_behavior = "disabled" },
  window = { width = 30, mappings = { ["<space>"] = "none" } },
  distant = {
    window = {
      mappings = require("config.keymaps.remote_tree"),
    },
  },
})
