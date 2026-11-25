local M = {}

-- Personal default: real tabs, width 4. Project files override this per buffer.
local defaults = { expandtab = false, tabstop = 4, shiftwidth = 4 }
local magic = "^$()%.[]*+-?"

local function find_upwards(start_dir, name)
  local dir = start_dir
  while dir do
    local candidate = vim.fs.joinpath(dir, name)
    if vim.fn.filereadable(candidate) == 1 then return candidate, dir end
    local parent = vim.fs.dirname(dir)
    if parent == dir then break end
    dir = parent
  end
end

local function expand_braces(glob)
  local patterns = { glob }
  for _ = 1, 8 do
    local expanded, next_patterns = false, {}
    for _, pattern in ipairs(patterns) do
      local open = pattern:find("{", 1, true)
      local close = open and pattern:find("}", open, true)
      if close then
        for choice in pattern:sub(open + 1, close - 1):gmatch("[^,]+") do
          next_patterns[#next_patterns + 1] = pattern:sub(1, open - 1) .. choice .. pattern:sub(close + 1)
        end
        expanded = true
      else
        next_patterns[#next_patterns + 1] = pattern
      end
    end
    patterns = next_patterns
    if not expanded then break end
  end
  return patterns
end

local function glob_pattern(glob)
  local out, i = {}, 1
  while i <= #glob do
    local c = glob:sub(i, i)
    if c == "*" then
      if glob:sub(i + 1, i + 1) == "*" then
        out[#out + 1], i = ".*", i + 2
      else
        out[#out + 1], i = "[^/]*", i + 1
      end
    elseif c == "?" then
      out[#out + 1], i = ".", i + 1
    elseif c == "[" and glob:find("]", i, true) then
      local close = glob:find("]", i, true)
      out[#out + 1], i = glob:sub(i, close), close + 1
    else
      out[#out + 1] = magic:find(c, 1, true) and "%" .. c or c
      i = i + 1
    end
  end
  return table.concat(out)
end

local function matches_glob(glob, name, rel)
  local target = glob:find("/", 1, true) and rel or name
  for _, expanded in ipairs(expand_braces(glob)) do
    if target:match("^" .. glob_pattern(expanded) .. "$") then return true end
  end
  return false
end

local function read_editorconfig(path, dir, buf_path, values)
  local active, is_root, props = false, false, {}
  local name = vim.fs.basename(buf_path)
  local rel = buf_path:sub(#dir + 2)
  for _, raw in ipairs(vim.fn.readfile(path)) do
    local line = raw:match("^%s*(.-)%s*$")
    if line == "" or line:sub(1, 1) == "#" or line:sub(1, 1) == ";" then
      -- Comment or blank line.
    elseif line:sub(1, 1) == "[" and line:sub(-1) == "]" then
      active = matches_glob(line:sub(2, -2), name, rel)
    else
      local key, value = line:match("^([%w_]+)%s*=%s*(.-)$")
      if key then
        if not active and key == "root" and value == "true" then is_root = true end
        if active then props[key] = value end
      end
    end
  end
  if props.indent_style == "space" then values.expandtab = true
  elseif props.indent_style == "tab" then values.expandtab = false end
  local width = tonumber(props.tab_width)
  if width then values.tabstop = width end
  local size = props.indent_size
  if size and size ~= "tab" then
    local number = tonumber(size)
    if number then values.tabstop, values.shiftwidth = number, number end
  elseif size == "tab" then
    values.shiftwidth = values.tabstop
  end
  return is_root
end

local function read_prettier(path, values)
  local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  if not ok or type(data) ~= "table" then return end
  if type(data.useTabs) == "boolean" then values.expandtab = not data.useTabs end
  local width = tonumber(data.tabWidth)
  if width then values.tabstop, values.shiftwidth = width, width end
end

function M.apply(bufnr)
  bufnr = bufnr or 0
  local values = vim.tbl_deep_extend("force", {}, defaults)
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path ~= "" then
    local dir = vim.fs.dirname(path)
    local prettier = find_upwards(dir, ".prettierrc")
      or find_upwards(dir, ".prettierrc.json")
      or find_upwards(dir, "prettier.config.json")
    if prettier then read_prettier(prettier, values) end
    repeat
      local config, config_dir = find_upwards(dir, ".editorconfig")
      if not config then break end
      local is_root = read_editorconfig(config, config_dir, path, values)
      dir = vim.fs.dirname(config_dir)
      if is_root or dir == config_dir then break end
    until not dir
  end
  vim.bo[bufnr].expandtab = values.expandtab
  vim.bo[bufnr].tabstop = values.tabstop
  vim.bo[bufnr].shiftwidth = values.shiftwidth
end

local function inside_string(bufnr, lineno, col)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if ok and parser then
    local node = vim.treesitter.get_node({ bufnr = bufnr, pos = { lineno - 1, col } })
    while node do
      if node:type():lower():find("string", 1, true) then return true end
      node = node:parent()
    end
    return false
  end
  -- No parser yet: conservative quote scan, so string content is never reindented.
  local quote
  for line_nr = 1, lineno do
    local line = vim.api.nvim_buf_get_lines(bufnr, line_nr - 1, line_nr, false)[1] or ""
    local limit = line_nr == lineno and col or #line
    local i = 1
    while i <= limit do
      local c = line:sub(i, i)
      if quote then
        if c == "\\" then i = i + 2
        elseif c == quote then quote, i = nil, i + 1
        else i = i + 1 end
      else
        if c == '"' or c == "'" or c == "`" then quote = c
        elseif c == "/" and line:sub(i + 1, i + 1) == "/" then break
        elseif c == "-" and line:sub(i + 1, i + 1) == "-" then break
        elseif c == "#" then break end
        i = i + 1
      end
    end
  end
  return quote ~= nil
end

function M.reindent(bufnr, from, to)
  bufnr = bufnr or 0
  if vim.b[bufnr].indent_busy or not vim.bo[bufnr].modifiable then return end
  local last = vim.api.nvim_buf_line_count(bufnr)
  from = math.max(1, math.min(from or 1, last))
  to = math.max(from, math.min(to or from, last))
  local cursor = vim.fn.getpos(".")
  vim.b[bufnr].indent_busy = true
  -- Join the indent fix to the edit that triggered it, keeping undo steps intact.
  vim.cmd("silent! undojoin")
  for lineno = from, to do
    local line = vim.api.nvim_buf_get_lines(bufnr, lineno - 1, lineno, false)[1] or ""
    local first = line:find("%S")
    if first and not inside_string(bufnr, lineno, first - 1) then
      vim.cmd(("%d,%dnormal! =="):format(lineno, lineno))
    end
  end
  vim.fn.setpos(".", cursor)
  vim.b[bufnr].indent_busy = false
end

return M
