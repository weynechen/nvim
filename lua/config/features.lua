-- Local overrides are evaluated once, before vim.pack touches the network.
local features = {
  plugins = true,
  completion = true,
  terminal = true,
  git = true,
  remote = true,
  animations = true,
  entertainment = false,
  formatters = true,
  lint = true,
  snippets = true,
  parsers = true,
  usage = true,
  markdown_preview = false,
}
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/config/local.lua") then
  local overrides = require("config.local")
  -- Older local.lua files only set vim.g and vim.env.
  features.entertainment = vim.g.enable_fun == true
  if overrides ~= true then
    assert(type(overrides) == "table", "config.local must return a table")
    for key, value in pairs(overrides) do
      assert(features[key] ~= nil and type(value) == "boolean", "Invalid local feature: " .. tostring(key))
      features[key] = value
    end
  end
  -- Proxy variables set in local.lua leak into every child process. Keep
  -- loopback traffic direct, otherwise local servers spawned by plugins fail
  -- (for example Bun-based tools reject socks5 with UnsupportedProxyProtocol).
  local env = vim.env
  if (env.http_proxy or env.https_proxy or env.ALL_PROXY or env.all_proxy) and not (env.no_proxy or env.NO_PROXY) then
    env.no_proxy = "localhost,127.0.0.1,::1"
    env.NO_PROXY = env.no_proxy
  end
end
if vim.env.NVIM_NO_PLUGINS == "1" then
  features.plugins = false
end
if not features.plugins then
  for key in pairs(features) do
    if key ~= "completion" and key ~= "terminal" then
      features[key] = false
    end
  end
end
if not features.completion then
  features.snippets = false
end
return features
