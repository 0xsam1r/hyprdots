local M = {}

local function root_name()
  local root = util.editor.root()
  local cwd = vim.uv.cwd()
  if root ~= cwd then
    return vim.fs.basename(root)
  end
  return ""
end

local function icon()
  local ok, MiniIcons = pcall(require, "mini.icons")
  if not ok then
    return ""
  end
  local name = vim.api.nvim_buf_get_name(0)
  local i = MiniIcons.get("file", name ~= "" and name or "x." .. vim.bo.filetype)
  return i
end

local function recording()
  local reg = vim.fn.reg_recording()
  return reg ~= "" and ("recording @" .. reg) or ""
end

local function git_diff()
  local d = vim.b.gitsigns_status_dict
  if d then
    return { added = d.added, modified = d.changed, removed = d.removed }
  end
end

function M.opts()
  return {
    options = {
      theme = "auto",
      globalstatus = true,
      component_separators = "",
      section_separators = "",
      refresh = { statusline = 100 },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch" },
      lualine_c = {
        { root_name, cond = function() return root_name() ~= "" end },
        { icon, padding = { left = 1, right = 0 } },
        { function() return util.editor.pretty_path() end },
      },
      lualine_x = {
        { recording },
        { "diagnostics" },
        { "diff", source = git_diff },
      },
      lualine_y = { "progress" },
      lualine_z = { "%l:%c" },
    },
  }
end

function M.setup()
  require("lualine").setup(M.opts())
  -- Refresh when a macro starts/stops: the recording indicator replaces the hidden cmdline
  vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
    callback = function()
      vim.schedule(function()
        require("lualine").refresh()
      end)
    end,
  })
end

return M
