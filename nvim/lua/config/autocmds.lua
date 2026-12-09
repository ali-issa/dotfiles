local augroup = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- Highlight yanked text briefly for visual feedback
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function()
    vim.hl.on_yank({ higroup = "Visual", timeout = 200 })
  end,
})

-- Remove 'o' from formatoptions so 'o'/'O' don't auto-continue comments
vim.api.nvim_create_autocmd("BufEnter", {
  group = augroup,
  callback = function()
    vim.opt.formatoptions:remove({ "o" })
  end,
})

-- Auto-rebalance splits on terminal resize
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  command = "wincmd =",
})

-- :Bdelete[!] [bufnr] — delete a buffer without disrupting window layout
vim.api.nvim_create_user_command("Bdelete", function(opts)
  local bufnr = tonumber(opts.args) or 0
  require("config.utils").bufdelete(bufnr, opts.bang)
end, { bang = true, nargs = "?", desc = "Delete buffer keeping window layout" })
