local features = require("config.features")
require("core.options")
if features.plugins then
  require("core.pack")
end
if features.usage then
  require("core.usage").setup()
end
require("core.autocmds")
require("config.keymaps")
