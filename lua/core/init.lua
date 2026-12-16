local features = require("config.features")
require("core.options")
if features.plugins then
  require("core.pack")
end
require("core.autocmds")
require("config.keymaps")
