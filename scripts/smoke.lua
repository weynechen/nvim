assert(vim.fn.has("nvim-0.12") == 1, "Neovim 0.12+ required")
local files = vim.fn.glob("lua/**/*.lua", false, true)
vim.list_extend(files, vim.fn.glob("scripts/*.lua", false, true))
vim.list_extend(files, vim.fn.glob("after/**/*.lua", false, true))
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
-- Use the actual native entrypoint. Fail if it ever tries to install packages.
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.pack.add = function()
  error("smoke test may not install plugins")
end
dofile("init.lua")
assert(not require("config.features").plugins and not package.loaded["core.pack"])
assert(vim.g.mapleader == " " and vim.o.autocomplete and vim.o.shiftwidth == 4)
assert(vim.fn.maparg("<C-h>", "n"):lower() == "<c-w>h")
assert(vim.fn.maparg(" aa", "n") == "")
assert(not pcall(require("core.keys").map, "n", "<C-h>", "x"), "duplicate mapping accepted")
assert(not pcall(require("core.keys").map, "x", "<A-Up>", "x"), "overlapping visual mapping accepted")
print(("Smoke OK (%d Lua files, no plugins)"):format(#files))
