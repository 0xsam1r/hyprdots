local map = vim.keymap.set

-- Delete without copying
map({ "n", "x" }, "x", '"_x', { desc = "Delete char (no yank)" })
map("n", "dw", 'vb"_d', { desc = "Delete word backwards (no yank)" })

-- Keep the yank register safe
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete (no yank)" })
map({ "n", "x" }, "<leader>c", '"_c', { desc = "Change (no yank)" })
map("x", "<leader>p", '"_dP', { desc = "Paste (keep yank)" })
map("n", "<leader>p", '"0p', { desc = "Paste last yank" })

-- Numbers
map("n", "+", "<C-a>", { desc = "Increment" })
map("n", "-", "<C-x>", { desc = "Decrement" })

-- Select all
map("n", "<C-a>", "ggVG", { desc = "Select all" })

-- Tabs
map("n", "tt", "<Cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<Tab>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Windows
map("n", "ss", "<Cmd>split<CR>", { desc = "Split horizontally" })
map("n", "sv", "<Cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window down" })
map("n", "sk", "<C-w>k", { desc = "Window up" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

-- Close hidden buffers (unsaved ones stay)
map("n", "<leader>bd", function()
	util.editor.close_hidden_buffers()
end, { desc = "Close hidden buffers" })

-- Restart
map("n", "ZR", "<Cmd>restart<CR>", { desc = "Restart Neovim" })
vim.keymap.set("n", "<leader>rr", "<cmd>ReloadConfig<cr>", { desc = "Reload config" })

-- Insert mode: move by words and path segments
map("i", "<M-Right>", function()
	util.editor.word_move(1)
end, { desc = "Next word / segment" })
map("i", "<M-Left>", function()
	util.editor.word_move(-1)
end, { desc = "Previous word / segment" })
