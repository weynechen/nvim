local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
local root = require("core.root")
for _, key in ipairs({ "<C-`>", "<leader>tt" }) do
  map({ "n", "t" }, key, function()
    require("features.terminal")(root())
  end, { desc = "Toggle terminal" })
end
leader("ft", function()
  require("features.terminal")(root())
end, "Terminal (root)")
leader("fT", function()
  require("features.terminal")()
end, "Terminal (cwd)")
