-- Mason: install on start, never auto-update
require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = {
    -- servers
    "lua-language-server",
    "vtsls",
    "vue-language-server",
    "eslint-lsp",
    "css-lsp",
    "html-lsp",
    "json-lsp",
    "prisma-language-server",
    "dockerfile-language-server",
    "bash-language-server",
    "pyright",
    "ruff",
    "powershell-editor-services",
    "sqls",
    -- formatters
    "prettier",
    "prettierd",
    "stylua",
    "shfmt",
  },
  auto_update = false,
  run_on_start = true,
})

-- Every server gets blink.cmp capabilities and file-rename support
local capabilities = require("blink.cmp").get_lsp_capabilities({
  workspace = {
    fileOperations = { didRename = true, willRename = true },
  },
})
vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.enable({
  "lua_ls",
  "vtsls",
  "vue_ls",
  "eslint",
  "cssls",
  "html",
  "jsonls",
  "prismals",
  "dockerls",
  "bashls",
  "pyright",
  "ruff",
  "powershell_es",
  "sqls",
})

-- Dart uses the Flutter SDK's own server, not Mason
if vim.fn.executable("dart") == 1 then
  vim.lsp.enable("dartls")
end

-- Diagnostics look
local sev = vim.diagnostic.severity
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = { prefix = "●", source = "if_many" },
  signs = {
    text = {
      [sev.ERROR] = "",
      [sev.WARN] = "",
      [sev.INFO] = "",
      [sev.HINT] = "",
    },
  },
})

-- Completion
require("blink.cmp").setup({
  keymap = { preset = "enter" },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    ghost_text = { enabled = false }, -- Copilot shows inline suggestions
    menu = {
      draw = {
        treesitter = { "lsp" },
        components = {
          kind_icon = {
            text = function(ctx)
              local icon = require("mini.icons").get("lsp", ctx.kind)
              return icon
            end,
            highlight = function(ctx)
              local _, hl = require("mini.icons").get("lsp", ctx.kind)
              return hl
            end,
          },
        },
      },
    },
  },
  cmdline = {
    keymap = { preset = "cmdline" },
    completion = {
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
      list = { selection = { preselect = false } },
    },
  },
})

-- Formatting: on save only
require("conform").setup({
  formatters_by_ft = {
    javascript = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    vue = { "prettierd", "prettier", stop_after_first = true },
    json = { "prettierd", "prettier", stop_after_first = true },
    jsonc = { "prettierd", "prettier", stop_after_first = true },
    css = { "prettierd", "prettier", stop_after_first = true },
    scss = { "prettierd", "prettier", stop_after_first = true },
    html = { "prettierd", "prettier", stop_after_first = true },
    markdown = { "prettierd", "prettier", stop_after_first = true },
    yaml = { "prettierd", "prettier", stop_after_first = true },
    lua = { "stylua" },
    sh = { "shfmt" },
    python = { "ruff_format" },
  },
  format_on_save = function(bufnr)
    if vim.b[bufnr].disable_autoformat then
      return
    end
    return { timeout_ms = 1000, lsp_format = "fallback" }
  end,
})
