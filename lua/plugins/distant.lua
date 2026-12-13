require("distant"):setup({ manager = { user = true } })
require("neo-tree").setup({
  sources = { "distant" },
  default_source = "distant",
  filesystem = { hijack_netrw_behavior = "disabled" },
  window = { width = 30, mappings = { ["<space>"] = "none" } },
  distant = {
    window = {
      mappings = {
        ["<cr>"] = "open",
        ["o"] = "open",
        ["<2-LeftMouse>"] = "open",
        ["s"] = "open_split",
        ["v"] = "open_vsplit",
        ["R"] = "refresh",
        ["u"] = "navigate_up",
        ["."] = "set_root",
        ["H"] = "toggle_hidden",
        ["<bs>"] = "close_node",
        ["q"] = "close_window",
        ["?"] = "show_help",
      },
    },
  },
})
