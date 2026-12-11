local group = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

-- Yanked text flashes briefly
vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.hl.on_yank({ timeout = 150 })
	end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
	group = vim.api.nvim_create_augroup("AutoReloadConfig", { clear = true }),
	pattern = "*/nvim/**/*.lua",
	callback = function()
		vim.cmd("ReloadConfig")
	end,
})

-- Only the active window shows the cursorline
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
	group = group,
	callback = function()
		if vim.wo.cursorline == false and vim.bo.buftype == "" then
			vim.wo.cursorline = true
		end
	end,
})
vim.api.nvim_create_autocmd("WinLeave", {
	group = group,
	callback = function()
		if vim.bo.buftype == "" then
			vim.wo.cursorline = false
		end
	end,
})
