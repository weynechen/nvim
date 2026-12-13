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
  bigfile = { enabled = true, size = 5 * 1024 * 1024 },
  dashboard = {
    enabled = true,
    preset = {
      header = header,
      keys = {
        {
          icon = " ",
          key = "f",
          desc = "Find File",
          action = function()
            Snacks.picker.files()
          end,
        },
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        {
          icon = " ",
          key = "g",
          desc = "Find Text",
          action = function()
            Snacks.picker.grep()
          end,
        },
        {
          icon = " ",
          key = "r",
          desc = "Recent Files",
          action = function()
            Snacks.picker.recent()
          end,
        },
        {
          icon = " ",
          key = "c",
          desc = "Config",
          action = function()
            Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
          end,
        },
        {
          icon = " ",
          key = "s",
          desc = "Restore Session",
          action = function()
            require("persistence").load()
          end,
        },
        { icon = " ", key = "x", desc = "Tools", action = ":Mason" },
        { icon = "󰒲 ", key = "l", desc = "Packages", action = ":Packages" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = { { section = "header" }, { section = "keys", gap = 1, padding = 1 } },
  },
  picker = { enabled = true, sources = { explorer = { layout = { layout = { width = 30 } } } } },
  explorer = { enabled = true },
  input = { enabled = true },
  indent = { enabled = true },
  notifier = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = true },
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
    lualine_b = { "branch" },
    lualine_c = { "diagnostics", { "filetype", icon_only = true }, { "filename", path = 1 } },
    lualine_x = { "diff" },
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
