local augroup = vim.api.nvim_create_augroup("UserConfig", {})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  pattern = "*",
  callback = function()
    vim.highlight.on_yank()
  end,
})

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
  group = augroup,
  pattern = "*",
  command = "setlocal cursorline",
})

vim.api.nvim_create_autocmd("WinLeave", {
  group = augroup,
  pattern = "*",
  command = "setlocal nocursorline",
})
