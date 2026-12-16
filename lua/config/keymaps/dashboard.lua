return {
  {
    icon = " ",
    key = "f",
    desc = "Find File",
    action = function()
      require("features.picker").files()
    end,
  },
  { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
  {
    icon = " ",
    key = "g",
    desc = "Find Text",
    action = function()
      require("features.picker").grep()
    end,
  },
  {
    icon = " ",
    key = "r",
    desc = "Recent Files",
    action = function()
      require("features.picker").open("recent")
    end,
  },
  {
    icon = " ",
    key = "c",
    desc = "Config",
    action = function()
      require("features.picker").open("files", { cwd = vim.fn.stdpath("config") })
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
}
