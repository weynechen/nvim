local opts = {
  style = "dark",
  transparent = false,
  italic_comments = true,
  italic_inlayhints = true,
  underline_links = true,
  terminal_colors = true,
}

opts.group_overrides = {
  -- Disable spell check highlights
  SpellBad = { fg = "NONE", bg = "NONE", sp = "NONE", underline = false },
  SpellCap = { fg = "NONE", bg = "NONE", sp = "NONE", underline = false },
  SpellRare = { fg = "NONE", bg = "NONE", sp = "NONE", underline = false },
  SpellLocal = { fg = "NONE", bg = "NONE", sp = "NONE", underline = false },
}
require("vscode").setup(opts)
require("vscode").load()
vim.api.nvim_set_hl(0, "CursorLine", { bg = "#282A36" }) -- Restore CursorLine for general use

-- Bufferline highlights moved to lua/plugins/bufferline.lua

-- Flash.nvim colors with high contrast
vim.api.nvim_set_hl(0, "FlashLabel", { bg = "#FF007C", fg = "#000000", bold = true })
vim.api.nvim_set_hl(0, "FlashMatch", { bg = "#3E68D7", fg = "#FFFFFF" })
vim.api.nvim_set_hl(0, "FlashCurrent", { bg = "#FF9E64", fg = "#000000" })
vim.api.nvim_set_hl(0, "FlashBackdrop", { fg = "#545C7E" })
