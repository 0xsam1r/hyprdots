-- One coordinator, one formatter per filetype. All rules live in this table.
vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    -- JSON/JSONC are owned by jsonls: Prettier once added a trailing comma it rejected.
    json = { lsp_format = "prefer" },
    jsonc = { lsp_format = "prefer" },

    typescript = { "prettierd" },
    typescriptreact = { "prettierd" },
    javascript = { "prettierd" },
    javascriptreact = { "prettierd" },
    vue = { "prettierd" },
    html = { "prettierd" },
    css = { "prettierd" },
    markdown = { "prettierd" },
    yaml = { "prettierd" },

    lua = { "stylua" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    python = { "ruff_format" },
    dart = { lsp_format = "prefer" },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then return end
    return { timeout_ms = 1000 }
  end,
  -- Binaries arrive in step 8; avoid noise for filetypes without a formatter.
  notify_no_formatters = false,
})

vim.api.nvim_create_user_command("FormatToggle", function()
  vim.b.disable_autoformat = not vim.b.disable_autoformat
  vim.notify("format-on-save " .. (vim.b.disable_autoformat and "off" or "on") .. " for this buffer")
end, { desc = "Toggle format-on-save for this buffer" })
