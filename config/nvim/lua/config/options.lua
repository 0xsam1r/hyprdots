vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.mouse = ""
vim.opt.clipboard = "unnamedplus"

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.iskeyword:append("-")

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 15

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
