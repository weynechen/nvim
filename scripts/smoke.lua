assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12+ required")
local files = vim.fn.glob("lua/**/*.lua", false, true)
vim.list_extend(files, vim.fn.glob("scripts/*.lua", false, true))
vim.list_extend(files, { "init.lua", "lua/config/local.lua.example" })
for _, file in ipairs(files) do
  assert(loadfile(file))
end
local function json(file)
  return vim.json.decode(table.concat(vim.fn.readfile(file), "\n"))
end
local lock = json("nvim-pack-lock.json").plugins
for name, spec in pairs(lock) do
  assert(spec.src:match("^https://github.com/") and #spec.rev == 40 and spec.rev:match("^%x+$"), name)
end
assert(lock["snacks.nvim"] and lock["vscode.nvim"] and not lock["lazy.nvim"] and not lock.LazyVim)
-- Exercise startup order without touching the native package manager or network.
vim.opt.rtp:prepend(vim.fn.getcwd())
package.preload["config.pack"] = function()
  assert(vim.g.mapleader == " " and vim.o.autocomplete and vim.o.shiftwidth == 4)
end
package.preload["config.keymaps"] = function()
  assert(package.loaded["config.autocmds"])
end
dofile("init.lua")
assert(package.loaded["config.pack"] and package.loaded["config.keymaps"])
print(("Smoke OK (%d Lua files)"):format(#files))
