-- LazyVim entrypoint. Keep user-specific settings in lua/config/local.lua.
pcall(require, "config.local")
require("config.lazy")
