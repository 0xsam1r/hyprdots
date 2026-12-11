local o = vim.opt

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basics
o.mouse = ""
o.clipboard = "unnamedplus"
o.tabstop = 4
o.shiftwidth = 4
o.softtabstop = 4
o.expandtab = true
o.smartindent = true
o.iskeyword:append("-")

-- Look of the buffer
o.number = true
o.relativenumber = true
o.cursorline = true
o.wrap = false
o.scrolloff = 10
o.sidescrolloff = 15
o.signcolumn = "yes"
o.cmdheight = 0
o.laststatus = 3
o.winborder = "rounded"
o.pumheight = 10
o.pumblend = 10
o.showmatch = true
o.matchtime = 2
o.title = true
o.fillchars:append({ diff = "╱" })

-- Search, files, undo
o.ignorecase = true
o.smartcase = true
o.path:append("**")
o.wildmode = "longest:full,full"
o.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar", "*.dll" })
o.swapfile = true
o.writebackup = true
o.backup = false
o.undofile = true
local undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.fn.mkdir(undodir, "p")
o.undodir = undodir
o.updatetime = 300
o.timeoutlen = 500
o.ttimeoutlen = 0

-- Splits and folds
o.splitbelow = true
o.splitright = true
o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99
o.foldlevelstart = 99

-- Messages: experimental ui2 (Neovim 0.12)
require("vim._core.ui2").enable({
	msg = {
		target = "msg",
		targets = {
			default = "msg",
			emsg = "pager",
			-- these stay in the command line
			search_count = "cmd",
			search_cmd = "cmd",
			wildlist = "cmd",
			confirm = "cmd",
			confirm_sub = "cmd",
			-- output of a command I type stays in the command line, whatever its kind
			typed_cmd = "cmd",
		},
		msg = { height = 0.5, timeout = 5000 },
		pager = { height = 0.5 },
	},
})
