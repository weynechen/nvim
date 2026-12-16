require("mini.ai").setup({ n_lines = 500 })
require("mini.pairs").setup({ modes = { insert = true, command = true } })
require("which-key").setup({ preset = "helix" })
require("flash").setup({})
require("trouble").setup({})
require("persistence").setup({})
require("todo-comments").setup({})
local features = require("config.features")
if features.git then
  require("gitsigns").setup({})
end
require("nvim-surround").setup({ keymaps = { visual = false } })
require("nvim-ts-autotag").setup({})
require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
require("lazydev").setup({})
if features.formatters then
  require("conform").setup({
    formatters_by_ft = {
      lua = { "stylua" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      python = { "ruff_format" },
      go = { "gofmt" },
    },
  })
end
if features.lint then
  require("lint").linters_by_ft = { sh = { "shellcheck" }, bash = { "shellcheck" } }
end

-- Use Neovim's highlighter with bundled or separately installed parsers.
local function highlight(buf)
  if vim.bo[buf].buftype == "" and not vim.b[buf].bigfile then
    pcall(vim.treesitter.start, buf)
  end
end
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    highlight(ev.buf)
  end,
})

-- Install parsers for everyday languages once, in the background.
if features.parsers then
  local wanted = {
    "bash", "c", "cmake", "cpp", "css", "diff", "go", "gomod", "gosum", "gowork",
    "html", "javascript", "jsdoc", "json", "lua", "luadoc", "luap", "markdown",
    "markdown_inline", "printf", "python", "query", "regex", "rust", "toml", "tsx",
    "typescript", "vim", "vimdoc", "yaml",
  }
  local ts = require("nvim-treesitter")
  local installed = ts.get_installed("parsers")
  local queries = require("nvim-treesitter.config").get_install_dir("queries")
  -- Query dirs are symlinks into the plugin checkout; they dangle when the
  -- parsers were installed by another NVIM_APPNAME, which leaves no highlights.
  local missing = vim.tbl_filter(function(lang)
    return not vim.tbl_contains(installed, lang) or not vim.uv.fs_stat(queries .. "/" .. lang)
  end, wanted)
  if #missing > 0 then
    local cc = vim.iter({ "cc", "gcc", "clang" }):any(function(c)
      return vim.fn.executable(c) == 1
    end)
    if vim.fn.executable("tree-sitter") == 1 and cc then
      ts.install(missing, { force = true }):await(vim.schedule_wrap(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) then
            highlight(buf)
          end
        end
      end))
    else
      vim.notify("Tree-sitter parsers need the tree-sitter CLI and a C compiler", vim.log.levels.WARN)
    end
  end
end
