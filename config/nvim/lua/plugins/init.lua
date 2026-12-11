-- Run :TSUpdate whenever nvim-treesitter is installed or updated
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local data = ev.data
    if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
      if not data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      pcall(vim.cmd, "TSUpdate")
    end
  end,
})

vim.pack.add({
  "https://github.com/b0o/incline.nvim",
  "https://github.com/brenoprata10/nvim-highlight-colors",
  "https://github.com/craftzdog/solarized-osaka.nvim",
  { src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/folke/todo-comments.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/linrongbin16/gitlinker.nvim",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/nvim-lualine/lualine.nvim",
  "https://github.com/nvim-mini/mini.pairs",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/rachartier/tiny-cmdline.nvim",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/zbirenbaum/copilot.lua",
}, { confirm = vim.env.NVIM_BOOTSTRAP == nil })

require("plugins.ui")
require("plugins.editor")
require("plugins.treesitter")
require("plugins.lsp")
require("plugins.git")
require("plugins.ai")
require("plugins.keymaps")
