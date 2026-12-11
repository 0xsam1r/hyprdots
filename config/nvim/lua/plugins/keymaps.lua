local map = vim.keymap.set

-- Picker
map("n", ";f", function() Snacks.picker.files({ hidden = true }) end, { desc = "Find files" })
map("n", ";r", function() Snacks.picker.grep({ hidden = true }) end, { desc = "Live grep" })
map("n", ";;", function() Snacks.picker.resume() end, { desc = "Reopen last picker" })
map("n", ";b", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", ";e", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", ";n", function() Snacks.picker.notifications() end, { desc = "Notification history" })
map("n", ";h", function() Snacks.picker.git_diff() end, { desc = "Git hunks" })
map("n", ";c", function() Snacks.picker.lsp_incoming_calls() end, { desc = "Incoming calls" })

-- Explorer
map("n", "\\", function()
  if vim.bo.filetype == "oil" then
    require("oil").close()
  else
    require("oil").open_float(nil, { preview = {} })
  end
end, { desc = "Toggle explorer" })

-- Words
map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Previous reference" })

-- LSP
map("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Definition" })
map("n", "gD", function() Snacks.picker.lsp_declarations() end, { desc = "Declaration" })
map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, { desc = "Type definition" })
map("n", "gr", function() Snacks.picker.lsp_references() end, { nowait = true, desc = "References" })
map("n", "gI", function()
  local ft = vim.bo.filetype
  local ts_fts = { typescript = true, typescriptreact = true, javascript = true, javascriptreact = true, vue = true }
  local client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
  if ts_fts[ft] and client then
    client:exec_cmd({
      command = "typescript.goToSourceDefinition",
      arguments = { vim.uri_from_bufnr(0), vim.lsp.util.make_position_params(0, client.offset_encoding).position },
    })
  else
    Snacks.picker.lsp_implementations()
  end
end, { desc = "Source definition / implementation" })
map("n", "K", function() vim.lsp.buf.hover() end, { desc = "Hover docs" })
map("n", "gK", function() vim.lsp.buf.signature_help() end, { desc = "Signature help" })
map("i", "<C-k>", function() vim.lsp.buf.signature_help() end, { desc = "Signature help" })
map("n", "<C-j>", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map({ "n", "x" }, "<leader>ca", function() vim.lsp.buf.code_action() end, { desc = "Code action" })
map("n", "<leader>cr", function() vim.lsp.buf.rename() end, { desc = "Rename symbol" })
map("n", "<leader>cR", function() Snacks.rename.rename_file() end, { desc = "Rename file" })
map({ "n", "x" }, "<leader>f", function() require("conform").format({ lsp_format = "fallback" }) end, { desc = "Format now" })
map("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "LSP info" })

-- Git
map("n", "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, { desc = "Blame line" })
map("n", "<leader>gB", function() require("gitsigns").blame() end, { desc = "Blame buffer" })
map("n", "<leader>go", function() util.editor.open_at_last_commit() end, { desc = "Open file at last commit" })
map("n", "<leader>gs", function()
  local gs = require("gitsigns")
  if #gs.get_hunks() > 0 then
    gs.stage_buffer()
  else
    gs.reset_buffer_index()
  end
end, { desc = "Stage / unstage buffer" })
map("n", "<leader>gh", function() require("gitsigns").stage_hunk() end, { desc = "Stage / unstage hunk" })
map("n", "<leader>gd", function() require("mini.diff").toggle_overlay(0) end, { desc = "Diff overlay" })
map("n", "]c", function() require("mini.diff").goto_hunk("next") end, { desc = "Next hunk" })
map("n", "[c", function() require("mini.diff").goto_hunk("prev") end, { desc = "Previous hunk" })
map("n", "<leader>dv", function()
  local tab = vim.api.nvim_get_current_tabpage()
  local ok, session = pcall(require, "codediff.ui.lifecycle.session")
  if ok and session.get_active_diffs()[tab] then
    require("codediff.ui.lifecycle.cleanup").close(tab)
  else
    vim.cmd("CodeDiff")
  end
end, { desc = "Toggle diff view" })
map("n", "<leader>dh", "<Cmd>CodeDiff history %<CR>", { desc = "File history" })
map("n", "<leader>dH", "<Cmd>CodeDiff history<CR>", { desc = "Repo history" })
map("n", ";g", function() Snacks.lazygit() end, { desc = "Lazygit" })

-- AI and terminal
map("n", "<leader>ua", function()
  require("copilot.command").toggle()
  vim.notify("Copilot toggled")
end, { desc = "Toggle Copilot" })
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "t" }, lhs, function() util.editor.toggle_terminal(1) end, { desc = "Terminal 1" })
end
for _, lhs in ipairs({ "<C-2>/", "<C-2>_" }) do
  map({ "n", "t" }, lhs, function() util.editor.toggle_terminal(2) end, { desc = "Terminal 2" })
end
for _, lhs in ipairs({ "<C-3>/", "<C-3>_" }) do
  map({ "n", "t" }, lhs, function() util.editor.toggle_terminal(3) end, { desc = "Terminal 3" })
end

-- Markdown preview
map("n", "<leader>um", function() require("render-markdown").toggle() end, { desc = "Toggle markdown preview" })

-- Agent helpers
map("n", "<leader>yf", function() util.editor.copy_path(false) end, { desc = "Copy relative path with line" })
map("n", "<leader>yp", function() util.editor.copy_path(true) end, { desc = "Copy absolute path with line" })
map("n", "<leader>j", function() util.editor.open_package_json() end, { desc = "Open package.json" })
