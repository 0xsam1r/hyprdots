-- Pairs
require("mini.pairs").setup({ modes = { insert = true, command = true } })

-- TODO comments
require("todo-comments").setup()

-- Inline colors (hex, rgb, hsl, css variables). Tailwind off.
require("nvim-highlight-colors").setup({
  render = "background",
  enable_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_var_usage = true,
  enable_named_colors = false,
  enable_tailwind = false,
})
-- Do not paint colors twice
if vim.lsp.document_color then
  vim.lsp.document_color.enable(false)
end

-- File explorer
require("oil").setup({
  default_file_explorer = true,
  columns = { "icon", "permissions", "size", "mtime" },
  view_options = { show_hidden = true },
  float = {
    max_width = 200,
    border = "rounded",
    preview_split = "right",
  },
  preview_win = { update_on_cursor_moved = true },
  keymaps = {
    ["h"] = "actions.parent",
    ["q"] = "actions.close",
  },
})

-- Renaming a file in oil updates imports through the LSP and saves the edits
vim.api.nvim_create_autocmd("User", {
  pattern = "OilActionsPost",
  callback = function(ev)
    local actions = ev.data and ev.data.actions or {}
    local renamed = false
    for _, action in ipairs(actions) do
      if action.type == "move" then
        local from = action.src_url:gsub("^oil://", "")
        local to = action.dest_url:gsub("^oil://", "")
        Snacks.rename.on_rename_file(from, to)
        renamed = true
      end
    end
    if renamed then
      vim.defer_fn(function()
        vim.cmd("silent! wall")
      end, 500)
    end
  end,
})

-- Markdown preview inside the editor
require("render-markdown").setup({})
