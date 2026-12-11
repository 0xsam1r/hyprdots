-- Turn format-on-save off or on for the current buffer
vim.api.nvim_create_user_command("ToggleFormatter", function()
	local buf = vim.api.nvim_get_current_buf()
	vim.b[buf].disable_autoformat = not vim.b[buf].disable_autoformat
	vim.notify("Format on save: " .. (vim.b[buf].disable_autoformat and "off" or "on"))
end, { desc = "Toggle format on save for this buffer" })

-- reload config with notify
vim.api.nvim_create_user_command("ReloadConfig", function()
	for name in pairs(package.loaded) do
		if name:match("^plugins") or name:match("^util") or name:match("^config") then
			package.loaded[name] = nil
		end
	end
	local ok, err = pcall(dofile, vim.env.MYVIMRC)
	if ok then
		vim.notify("Config reloaded")
	else
		vim.notify("Reload failed:\n" .. tostring(err), vim.log.levels.ERROR)
	end
end, {})
