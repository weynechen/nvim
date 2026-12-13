require("diffview").setup({
  enhanced_diff_hl = true,
  view = { default = { layout = "diff2_horizontal" }, merge_tool = { layout = "diff3_horizontal" } },
  file_panel = { listing_style = "tree", win_config = { width = 35 } },
})
