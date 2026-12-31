local group = vim.api.nvim_create_augroup("UserConfig", { clear = true })
local features = require("config.features")
-- 终端窗口尺寸变化时实时更新限制
-- (已渲染的图片会在下次滚动/重绘/悬停时自动套用新尺寸)
vim.api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    local ok, snacks = pcall(require, "snacks")
    if ok and snacks and snacks.image and snacks.image.config and snacks.image.config.doc then
      local limits = require("config.image_limits")()
      snacks.image.config.doc.max_width = limits.max_width
      snacks.image.config.doc.max_height = limits.max_height
    end
  end,
})
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    local buf = event.buf
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
    if features.completion and client:supports_method("textDocument/completion", buf) then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
      vim.bo[buf].complete = "o,.^10,w^5,b^5"
    end
    require("config.keymaps.lsp")(buf)
  end,
})
vim.api.nvim_create_autocmd("LspDetach", {
  group = group,
  callback = function(ev)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) and #vim.lsp.get_clients({ bufnr = ev.buf }) == 0 then
        require("core.keys").clear("lsp", ev.buf)
        if features.completion then
          vim.bo[ev.buf].complete = vim.go.complete
        end
      end
    end)
  end,
})
if features.completion then
  -- Native cmdline autocompletion (:help cmdline-autocompletion).
  vim.api.nvim_create_autocmd("CmdlineChanged", {
    group = group,
    pattern = { ":", "/", "?" },
    callback = function()
      vim.fn.wildtrigger()
    end,
  })
  -- Picker and input prompts filter live; an insert-mode popup only hides results.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "snacks_picker_input", "snacks_input" },
    callback = function(ev)
      vim.bo[ev.buf].autocomplete = false
    end,
  })
end
-- Briefly flash the yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank({ timeout = 200 })
  end,
})
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    if require("features.format").enabled(ev.buf) then
      require("features.format").run(ev.buf, false)
    end
  end,
})
if features.lint then
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
    group = group,
    callback = function()
      if vim.fn.executable("shellcheck") == 1 then
        require("lint").try_lint()
      end
    end,
  })
end
