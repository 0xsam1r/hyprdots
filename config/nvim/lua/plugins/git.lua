-- Signs and blame
require("gitsigns").setup()

-- Diff overlay
require("mini.diff").setup({
  view = { style = "number" },
})

-- Side-by-side diff view and history
require("codediff").setup({
  explorer = {
    view_mode = "tree",
    width = 50,
    auto_open_on_cursor = true,
    line_stats = { enabled = true },
  },
  diff = {
    compact = true,
    compact_context_lines = 8,
  },
})

-- :GitLink copies a GitHub URL for the current line or range
require("gitlinker").setup()
