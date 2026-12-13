local features = require("config.features")
require("config.keymaps.editor")
require("config.keymaps.lsp")
if features.completion then
  require("config.keymaps.completion")
end
if features.terminal then
  require("config.keymaps.terminal")
end
if not features.plugins then
  return
end

require("config.keymaps.navigation")
require("config.keymaps.textobjects")
require("config.keymaps.ui")
require("config.keymaps.diagnostics")
for feature, module in pairs({
  git = "git",
  debug = "debug",
  ai = "ai",
  remote = "remote",
  obsidian = "notes",
  entertainment = "optional",
}) do
  if features[feature] then
    require("config.keymaps." .. module)
  end
end
