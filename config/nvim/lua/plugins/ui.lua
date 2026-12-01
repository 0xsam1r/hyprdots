require("solarized-osaka").setup({
  style = "vivid",
  transparent = true,
})

vim.cmd.colorscheme("solarized-osaka")

require("tiny-cmdline").setup({
  position = {
    y = "20%",
  },
})
