-- Foundation options. Editing behavior (tabs, search, folds) is added in step 2.

vim.g.mapleader = " "
vim.opt.clipboard = "unnamedplus"

-- Buffer appearance (step 1.3): keep context visible without shifting text.
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.cmdheight = 0
vim.opt.laststatus = 3
vim.opt.winborder = "rounded"
vim.opt.pumheight = 10
vim.opt.pumblend = 10
vim.opt.showmatch = true
vim.opt.matchtime = 2
vim.opt.title = true
vim.opt.fillchars:append({ diff = "╱" })

-- Search paths, completion, and undo (step 1.4).
vim.opt.path:append("**")
vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore:append({
  "*/node_modules/*",
  "*.o",
  "*.obj",
  "*.pyc",
  "*.class",
  "*.jar",
})
vim.opt.swapfile = false
vim.opt.writebackup = false

-- Undo files stay outside the config repo so closing a file doesn't lose history.
local undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.fn.mkdir(undodir, "p")
vim.opt.undofile = true
vim.opt.undodir = undodir

vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.ttimeoutlen = 0

-- Splits and folds (step 1.5): syntax folds exist but start fully open.
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

-- Personal indent default; project rules override these per buffer (2.1).
vim.opt.expandtab = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- Lowercase patterns match any case; a capital letter makes them exact.
vim.opt.ignorecase = true
vim.opt.smartcase = true
