-- Colorscheme
require("solarized-osaka").setup({
	style = "vivid",
	transparent = true,
})
vim.cmd.colorscheme("solarized-osaka")

-- Icons: one source for every plugin
require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Tabline (custom, no plugin)
util.tabline.setup()

-- Statusline
util.lualine.setup()

-- Window labels
require("incline").setup({
	window = {
		padding = 1,
		margin = { horizontal = 0, vertical = 0 },
	},
	hide = { cursorline = true },
	render = function(props)
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if name == "" then
			name = "[No Name]"
		end
		local icon, hl = require("mini.icons").get("file", name)
		local modified = vim.bo[props.buf].modified
		return {
			{ icon .. " ", group = hl },
			{ name },
			modified and { " [+]", group = "DiagnosticWarn" } or "",
		}
	end,
})

-- icons
local function ic(code)
	return vim.fn.nr2char(code) .. " "
end

-- random art choice from art dir
local art_dir = vim.fn.expand("~/.config/nvim/art")
local art_files = vim.fn.glob(art_dir .. "/*.txt", false, true)
table.sort(art_files)
local art = {}
if #art_files > 0 then
	local state = vim.fn.stdpath("cache") .. "/dashboard-art"
	local last = vim.fn.filereadable(state) == 1 and tonumber(vim.fn.readfile(state)[1]) or 0
	local idx = (last or 0) % #art_files + 1
	vim.fn.writefile({ tostring(idx) }, state)
	art = vim.fn.readfile(art_files[idx])
end
-- Snacks
if not vim.g.snacks_setup then -- prevent auto reload in edit
	vim.g.snacks_setup = true
	require("snacks").setup({
		dashboard = {
			enabled = true,
			preset = {
				header = table.concat(art, "\n"),
				keys = {
					{ icon = ic(0xf15b), key = "n", desc = "New File", action = ":ene | startinsert" },
					{
						icon = ic(0xf002),
						key = "f",
						desc = "Find File",
						action = ":lua Snacks.dashboard.pick('files')",
					},
					{
						icon = ic(0xf0cb),
						key = "g",
						desc = "Find Text",
						action = ":lua Snacks.dashboard.pick('live_grep')",
					},
					{ icon = ic(0xf07b), key = "p", desc = "Projects", action = ":lua Snacks.picker.projects()" },
					{
						icon = ic(0xf017),
						key = "r",
						desc = "Recent Files",
						action = ":lua Snacks.dashboard.pick('oldfiles')",
					},
					{
						icon = ic(0xf013),
						key = "c",
						desc = "Config",
						action = ":lua Snacks.dashboard.pick('files', { cwd = vim.fn.stdpath('config') })",
					},
					{ icon = ic(0xf426), key = "q", desc = "Quit", action = ":qa" },
				},
			},
			sections = {
				{ section = "header", pane = 1 },
				{ pane = 2, section = "keys", gap = 1, padding = 1 },
				{ pane = 2, icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
				{ pane = 2, icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1 },
			},
		},
		notifier = { enabled = true },
		indent = { enabled = true },
		statuscolumn = { enabled = true },
		words = { enabled = true },
		scroll = { enabled = false },
		picker = { enabled = true, jump = { reuse_win = true } },
		terminal = { enabled = true },
		lazygit = { enabled = true, configure = true },
		rename = { enabled = true },
	})
end

-- Which-key
require("which-key").setup({
	preset = "helix",
	delay = 300,
	win = { border = "rounded" },
})

-- `:` command line as a floating box near the top
require("tiny-cmdline").setup({})
