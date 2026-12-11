local M = {}

local SEP_LEFT = "\u{e0ba}"
local SEP_RIGHT = "\u{e0b8}"

function M.setup_highlights()
  local ok, colors = pcall(function()
    return require("solarized-osaka.colors").setup()
  end)
  if not ok then
    return
  end
  local set = vim.api.nvim_set_hl
  set(0, "TabLineSel", { fg = colors.base4, bg = colors.yellow, bold = true })
  set(0, "TabLine", { fg = colors.base0, bg = colors.base02 })
  set(0, "TabLineFill", { bg = "NONE" })
  set(0, "TabLineSelSep", { fg = colors.yellow, bg = "NONE" })
  set(0, "TabLineSep", { fg = colors.base02, bg = "NONE" })
end

local function tab_name(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local bt = vim.bo[buf].buftype
  if bt == "terminal" then
    return "[Terminal]", false
  end
  if vim.bo[buf].filetype == "oil" or name:match("^oil://") then
    local dir = name:gsub("^oil://", "")
    dir = vim.fn.fnamemodify(dir, ":~"):gsub("/$", "")
    if vim.fn.strchars(dir) > 20 then
      dir = "…" .. vim.fn.strcharpart(dir, vim.fn.strchars(dir) - 17)
    end
    return dir, false
  end
  if name == "" then
    return "[No Name]", false
  end
  local base = vim.fn.fnamemodify(name, ":t")
  if vim.fn.strchars(base) > 20 then
    base = vim.fn.strcharpart(base, 0, 17) .. "…"
  end
  return base, true
end

function M.render()
  local s = {}
  local current = vim.fn.tabpagenr()
  for i = 1, vim.fn.tabpagenr("$") do
    local buflist = vim.fn.tabpagebuflist(i)
    local winnr = vim.fn.tabpagewinnr(i)
    local buf = buflist[winnr]
    local active = i == current
    local hl = active and "TabLineSel" or "TabLine"
    local sep = active and "TabLineSelSep" or "TabLineSep"

    local modified = false
    for _, b in ipairs(buflist) do
      if vim.bo[b].modified then
        modified = true
      end
    end

    local name, with_icon = tab_name(buf)
    local icon = ""
    if with_icon then
      local ok, MiniIcons = pcall(require, "mini.icons")
      if ok then
        icon = (MiniIcons.get("file", vim.api.nvim_buf_get_name(buf))) .. " "
      end
    end

    s[#s + 1] = "%" .. i .. "T"
    s[#s + 1] = "%#" .. sep .. "#" .. SEP_LEFT
    s[#s + 1] = "%#" .. hl .. "#"
    s[#s + 1] = "   " .. (modified and "[+] " or "") .. icon .. name:gsub("%%", "%%%%") .. "   "
    s[#s + 1] = "%#" .. sep .. "#" .. SEP_RIGHT
  end
  s[#s + 1] = "%T%#TabLineFill#"
  return table.concat(s)
end

function M.setup()
  M.setup_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = M.setup_highlights })
  vim.o.showtabline = 1 -- only when there are 2 or more tabs
  vim.o.tabline = "%!v:lua.util.tabline.render()"
end

return M
