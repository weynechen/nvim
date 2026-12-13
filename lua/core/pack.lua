local features = require("config.features")
-- vim.pack installs locked revisions on first use. Activate the smaller
-- language-specific sets only when a matching file is actually opened.
local function add(repos)
  local specs = {}
  for _, repo in ipairs(repos) do
    local name, version = repo:match("^([^@]+)@?(.*)$")
    table.insert(specs, { src = "https://github.com/" .. name, version = version ~= "" and version or nil })
  end
  vim.pack.add(specs, { confirm = false })
end

add({
  "nvim-lua/plenary.nvim",
  "MunifTanjim/nui.nvim",
  "nvim-mini/mini.icons",
  "Mofiqul/vscode.nvim",
  "akinsho/bufferline.nvim",
  "nvim-lualine/lualine.nvim",
  "folke/snacks.nvim",
  "folke/noice.nvim",
  "folke/which-key.nvim",
  "folke/flash.nvim",
  "nvim-mini/mini.ai",
  "nvim-mini/mini.pairs",
  "folke/persistence.nvim",
  "folke/trouble.nvim",
  "nvim-treesitter/nvim-treesitter-textobjects@main",
  "windwp/nvim-ts-autotag",
  "kylechui/nvim-surround",
  "b0o/SchemaStore.nvim",
  "folke/lazydev.nvim",
  "folke/todo-comments.nvim",
  "MagicDuck/grug-far.nvim",
  "nvim-treesitter/nvim-treesitter@main",
  "neovim/nvim-lspconfig",
  "mason-org/mason.nvim",
  "ThePrimeagen/harpoon@harpoon2",
})
if features.ai then
  add({ "NickvanDyke/opencode.nvim" })
end
if features.git then
  add({ "lewis6991/gitsigns.nvim" })
end
if features.formatters then
  add({ "stevearc/conform.nvim" })
end
if features.lint then
  add({ "mfussenegger/nvim-lint" })
end
if features.snippets then
  add({ "rafamadriz/friendly-snippets" })
end
if features.markdown_preview then
  add({ "iamcco/markdown-preview.nvim" })
end
require("plugins.ui")
require("plugins.editor")
require("plugins.lsp")

local function on_file(pattern, repos, setup)
  vim.api.nvim_create_autocmd("FileType", {
    pattern = pattern,
    once = true,
    callback = function()
      add(repos)
      setup()
    end,
  })
end
on_file({ "c", "cpp", "cmake" }, { "p00f/clangd_extensions.nvim", "Civitasv/cmake-tools.nvim" }, function()
  require("cmake-tools").setup({})
end)
on_file("go", { "ray-x/guihua.lua", "ray-x/go.nvim" }, function()
  require("go").setup({ lsp_cfg = false })
end)
on_file({ "markdown", "markdown.mdx", "quarto", "rmd" }, { "MeanderingProgrammer/render-markdown.nvim" }, function()
  require("render-markdown").setup({ code = { disable_background = { "mermaid" } } })
end)
-- rustaceanvim supplies ftplugin/rust.lua, so it must be on rtp before FileType.
add({ "mrcjkb/rustaceanvim" })
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  pattern = "Cargo.toml",
  once = true,
  callback = function()
    add({ "Saecki/crates.nvim" })
    require("crates").setup({ lsp = { enabled = true, actions = true, completion = true, hover = true } })
  end,
})
if vim.fn.executable("fcitx5-remote") == 1 then
  add({ "keaising/im-select.nvim" })
  require("im_select").setup({ default_command = "fcitx5-remote", default_im_select = "keyboard-us" })
end
if vim.fn.executable("fd") == 1 or vim.fn.executable("fdfind") == 1 then
  add({ "linux-cultist/venv-selector.nvim" })
  require("venv-selector").setup({})
end

-- CmdUndefined lets Neovim retry the original Ex command with its arguments.
local function on_command(pattern, repos, setup)
  vim.api.nvim_create_autocmd("CmdUndefined", {
    pattern = pattern,
    once = true,
    callback = function()
      add(repos)
      setup()
    end,
  })
end
on_command("Oil", { "stevearc/oil.nvim" }, function()
  require("oil").setup({ default_file_explorer = false, keymaps = { ["<C-h>"] = false, ["<C-l>"] = false } })
end)
on_command("Twilight*", { "folke/twilight.nvim" }, function()
  require("twilight").setup({})
end)
if features.obsidian then
  on_command("Obsidian", { "obsidian-nvim/obsidian.nvim" }, function()
    require("plugins.notes")
  end)
end
if features.git then
  on_command("Diffview*", { "sindrets/diffview.nvim" }, function()
    require("plugins.git")
  end)
  on_command("Octo", { "pwntester/octo.nvim" }, function()
    require("octo").setup({ picker = "snacks", enable_builtin = true })
  end)
end
if features.remote then
  on_command(
    { "Neotree", "Distant*" },
    { "chipsenkbeil/distant.nvim@v0.3", "nvim-neo-tree/neo-tree.nvim@v3.x" },
    function()
      require("plugins.distant")
    end
  )
end
if features.debug then
  vim.api.nvim_create_autocmd("CmdUndefined", {
    pattern = "CMakeDebug*",
    once = true,
    callback = function()
      require("plugins.debug")
      require("cmake-tools").register_dap_function()
    end,
  })
end
if features.entertainment then
  add({ "tamton-aquib/duck.nvim", "eandrju/cellular-automaton.nvim", "tamton-aquib/zone.nvim" })
  require("zone").setup({ style = "dvd", after = 300 })
end

vim.api.nvim_create_user_command("Packages", function()
  local packages = vim.pack.get()
  vim.ui.select(packages, {
    prompt = "Installed packages",
    format_item = function(item)
      return item.spec.name .. "  " .. (item.rev or ""):sub(1, 8)
    end,
  }, function(item)
    if item then
      require("features.picker").open("files", { cwd = item.path })
    end
  end)
end, {})
