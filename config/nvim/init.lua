vim.loader.enable()

_G.util = require("utils")

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.commands")
require("config.workarounds")

require("plugins")
