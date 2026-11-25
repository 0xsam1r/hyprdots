-- Entry point. Editor behavior first, then every plugin group directly.
-- Deferred loading is only added if a measured slowdown calls for it.

require("config.options")
require("config.keymaps")
require("config.autocmds")

local plugin_dir = vim.fs.joinpath(vim.fn.stdpath("config"), "lua", "plugins")
if vim.fn.isdirectory(plugin_dir) == 1 then
  for file in vim.fs.dir(plugin_dir) do
    local group = file:match("^(.+)%.lua$")
    if group then
      require("plugins." .. group)
    end
  end
end
