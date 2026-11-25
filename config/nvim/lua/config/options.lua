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

-- Personal indent default; project rules override these per buffer (2.1).
vim.opt.expandtab = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4

-- Lowercase patterns match any case; a capital letter makes them exact.
vim.opt.ignorecase = true
vim.opt.smartcase = true
