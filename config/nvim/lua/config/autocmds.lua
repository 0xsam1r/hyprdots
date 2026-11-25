local indent = require("config.indent")

local group = vim.api.nvim_create_augroup("config-indent", { clear = true })

-- Project style is applied once per buffer; personal defaults are the fallback.
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = group,
  callback = function(args) indent.apply(args.buf) end,
})

vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  callback = function(args) vim.b[args.buf].indent_start_line = vim.fn.line(".") end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = group,
  callback = function(args)
    local start = vim.b[args.buf].indent_start_line or vim.fn.line(".")
    vim.b[args.buf].indent_start_line = nil
    indent.reindent(args.buf, start, vim.fn.line("."))
  end,
})

-- TextChanged also fires on paste; only the last changed range is touched.
vim.api.nvim_create_autocmd("TextChanged", {
  group = group,
  callback = function(args)
    if vim.fn.mode() ~= "n" then return end
    indent.reindent(args.buf, vim.fn.getpos("'[")[2], vim.fn.getpos("']")[2])
  end,
})
