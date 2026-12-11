-- Copilot, free tier only. Run :Copilot auth once.
require("copilot").setup({
  panel = { enabled = false },
  suggestion = {
    enabled = true,
    auto_trigger = true,
    keymap = {
      accept = "<C-l>",
      accept_word = "<M-l>",
      accept_line = "<M-L>",
      next = "<M-]>",
      prev = "<M-[>",
      dismiss = "<C-]>",
    },
  },
  filetypes = {
    markdown = true,
    help = true,
  },
})
