local map = require("core.keys").map
-- Native completion menu, snippet jumps and documentation.
local function menu(key, visible, fallback)
  map("i", key, function()
    return vim.fn.pumvisible() == 1 and visible or fallback
  end, { expr = true })
end
menu("<C-j>", "<C-n>", "<C-j>")
-- Ctrl-E already cancels the native popup.
map("i", "<C-k>", function()
  if vim.fn.pumvisible() == 1 then
    return "<C-p>"
  end
  if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/signatureHelp" }) > 0 then
    return "<cmd>lua vim.lsp.buf.signature_help()<cr>"
  end
  return "<C-k>"
end, { expr = true })
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 0 then
    return MiniPairs and MiniPairs.cr() or vim.keycode("<CR>")
  end
  return vim.keycode(vim.fn.complete_info().selected < 0 and "<C-n><C-y>" or "<C-y>")
end, { expr = true, replace_keycodes = false })
map("i", "<C-Space>", function()
  if #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/completion" }) > 0 then
    return "<cmd>lua vim.lsp.completion.get()<cr>"
  end
  return "<C-n>"
end, { expr = true })
for _, dir in ipairs({ 1, -1 }) do
  map({ "i", "s" }, dir == 1 and "<Tab>" or "<S-Tab>", function()
    if vim.snippet.active({ direction = dir }) then
      return "<cmd>lua vim.snippet.jump(" .. dir .. ")<cr>"
    end
    if vim.fn.pumvisible() == 1 then
      return dir == 1 and "<C-n>" or "<C-p>"
    end
    return dir == 1 and "<Tab>" or "<C-d>"
  end, { expr = true })
end
for key, delta in pairs({ ["<C-b>"] = -4, ["<C-f>"] = 4 }) do
  map("i", key, function()
    local win = vim.fn.complete_info().preview_winid
    if not win or not vim.api.nvim_win_is_valid(win) or win == 0 then
      return key
    end
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_call(win, function()
          vim.cmd.normal({ args = { delta < 0 and "4\25" or "4\5" }, bang = true })
        end)
      end
    end)
    return ""
  end, { expr = true })
end
-- Keep <Up>/<Down> as history navigation while the cmdline menu is open.
for _, key in ipairs({ "<Up>", "<Down>" }) do
  map("c", key, function()
    return vim.fn.wildmenumode() == 1 and "<C-e>" .. key or key
  end, { expr = true })
end
if require("config.features").snippets then
  require("core.keys").leader("is", function()
    require("features.snippets").select()
  end, "Insert snippet")
end
