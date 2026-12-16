local map = require("core.keys").map
for prefix, direction in pairs({ ["["] = "previous", ["]"] = "next" }) do
  for key, query in pairs({ f = "@function.outer", c = "@class.outer", a = "@parameter.inner" }) do
    for letter, edge in pairs({ [key] = "start", [key:upper()] = "end" }) do
      local action = "goto_" .. direction .. "_" .. edge
      local lhs = prefix .. letter
      map({ "n", "x", "o" }, lhs, function()
        if vim.wo.diff and key == "c" then
          vim.cmd.normal({ args = { lhs }, bang = true })
          return
        end
        require("nvim-treesitter-textobjects.move")[action](query, "textobjects")
      end, { desc = direction .. " " .. query .. " " .. edge })
    end
  end
end
