require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
require("plugins.theme")
local header = [[
 _._     _,-'""`-._
(,-.`._,'(       |\`-/|
    `-.-' \ )-`( , o o)
          `-    \`_`"'-

         Hi    Weyne
]]
local opts = {
  toggle = { map = require("core.keys").map },
  bigfile = { enabled = true, size = 5 * 1024 * 1024 },
  dashboard = {
    enabled = true,
    preset = {
      header = header,
      keys = require("config.keymaps.dashboard"),
    },
    sections = { { section = "header" }, { section = "keys", gap = 1, padding = 1 } },
  },
  picker = { enabled = true, sources = { explorer = { layout = { layout = { width = 30 } } } } },
  explorer = { enabled = true },
  input = { enabled = true },
  indent = { enabled = true },
  notifier = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = require("config.features").animations },
  animate = { enabled = require("config.features").animations },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  quickfile = { enabled = true },
  image = {
    enabled = true,
    doc = vim.tbl_extend("force", { inline = true, float = true }, require("config.image_limits")()),
    convert = { notify = true },
  },
}
require("snacks").setup(opts)
require("plugins.bufferline")
require("lualine").setup({
  options = {
    globalstatus = true,
    component_separators = "",
    section_separators = "",
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = require("config.features").git and { "branch" } or {},
    lualine_c = { "diagnostics", { "filetype", icon_only = true }, { "filename", path = 1 } },
    lualine_x = require("config.features").git and { "diff" } or {},
    lualine_y = { "progress", "location" },
    lualine_z = {
      function()
        return os.date(" %R")
      end,
    },
  },
})
if #vim.api.nvim_list_uis() > 0 then
  require("noice").setup({ presets = { bottom_search = true, command_palette = true, long_message_to_split = true } })
end
return opts
