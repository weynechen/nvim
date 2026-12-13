local M = {}
function M.check()
  local health = vim.health
  local features = require("config.features")
  health.start("Neovim configuration")
  health.ok("Neovim " .. tostring(vim.version()))
  for _, name in ipairs(vim.tbl_keys(features)) do
    health.info(("%s = %s"):format(name, features[name]))
  end
  if not features.plugins then
    health.info("Native-only mode. vim.pack was skipped.")
    return
  end
  health.start("External tools for enabled features")
  for feature, commands in pairs({
    plugins = { "git", "rg", "tree-sitter" },
    git = { "lazygit", "gh" },
    remote = { "distant" },
    ai = { "opencode" },
    lint = { "shellcheck" },
    debug = { "codelldb", "dlv", "debugpy-adapter" },
    formatters = { "stylua", "shfmt", "ruff", "gofmt" },
  }) do
    if features[feature] then
      for _, cmd in ipairs(commands) do
        if vim.fn.executable(cmd) == 1 then
          health.ok(vim.fn.exepath(cmd))
        else
          health.warn(cmd .. " is absent", { "Install it if needed for " .. feature })
        end
      end
    end
  end
  health.start("Package revisions")
  local path = vim.fn.stdpath("config") .. "/nvim-pack-lock.json"
  local lock = vim.json.decode(table.concat(vim.fn.readfile(path), "\n")).plugins
  for _, p in ipairs(vim.pack.get()) do
    local name = p.spec.name
    if lock[name] and lock[name].rev == p.rev then
      health.ok(name)
    else
      health.warn("Revision differs from lock: " .. name)
    end
    lock[name] = nil
  end
  for name in pairs(lock) do
    health.error("Missing package: " .. name)
  end
end
return M
