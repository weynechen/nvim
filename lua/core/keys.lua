-- Track config-owned mappings, separately from Neovim and plugin defaults.
local M = {}
local global, buffers = {}, {}
local usage = require("config.features").usage and require("core.usage")
local function id(mode, lhs)
  return mode .. ":" .. vim.keycode(lhs)
end
function M.map(mode, lhs, rhs, opts)
  for _, m in ipairs(type(mode) == "table" and mode or { mode }) do
    for _, actual in ipairs(m == "v" and { "x", "s" } or { m }) do
      local key = id(actual, lhs)
      assert(
        not global[key],
        "Duplicate shortcut " .. actual .. " " .. lhs .. " (first: " .. (global[key] or "") .. ")"
      )
      global[key] = (opts and opts.desc) or lhs
    end
  end
  if usage then
    rhs = usage.wrap(rhs, (opts and opts.desc) or lhs)
  end
  vim.keymap.set(mode, lhs, rhs, opts)
end
function M.leader(key, rhs, desc, mode)
  M.map(mode or "n", "<leader>" .. key, rhs, { desc = desc, silent = true })
end
function M.buffer(scope, buf, lhs, rhs, desc)
  buffers[buf] = buffers[buf] or {}
  local k = id("n", lhs)
  local old = buffers[buf][k]
  if old then
    -- A second LSP client can attach to the same buffer.
    if old.scope == scope and old.desc == desc then
      return
    end
    error("Duplicate buffer shortcut " .. lhs .. " (" .. old.desc .. " / " .. desc .. ")")
  end
  if usage then
    rhs = usage.wrap(rhs, desc)
  end
  vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
  buffers[buf][k] = { scope = scope, lhs = lhs, desc = desc }
end
function M.clear(scope, buf)
  for key, entry in pairs(buffers[buf] or {}) do
    if entry.scope == scope then
      pcall(vim.keymap.del, "n", entry.lhs, { buffer = buf })
      buffers[buf][key] = nil
    end
  end
end
vim.api.nvim_create_autocmd("BufWipeout", {
  callback = function(ev)
    buffers[ev.buf] = nil
  end,
})
return M
