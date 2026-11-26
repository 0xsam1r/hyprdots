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

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.path:append("**")

vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore:append({
  "*/node_modules/*",
  "*.o",
  "*.obj",
  "*.pyc",
  "*.class",
  "*.jar",
  "*.dll",
})

vim.opt.swapfile = true
vim.opt.writebackup = true

vim.opt.undofile = true
local undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir

vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.ttimeoutlen = 0

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    cmd = { height = 0.5 },
    dialog = { height = 0.5 },
    msg = { height = 0.3, timeout = 5000 },
    pager = { height = 0.5 },
  },
})
