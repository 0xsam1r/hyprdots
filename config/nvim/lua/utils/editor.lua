local M = {}

local root_markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

--- Project root: search upward from the current file (or cwd) for a marker.
function M.root(buf)
  buf = buf or 0
  local name = vim.api.nvim_buf_get_name(buf)
  local start = (name ~= "" and not name:match("^%a+://")) and vim.fs.dirname(name) or vim.uv.cwd()
  local found = vim.fs.find(root_markers, { path = start, upward = true })[1]
  return found and vim.fs.dirname(found) or vim.uv.cwd()
end

--- Path of the buffer relative to the project root (or ~-shortened).
function M.pretty_path(buf)
  buf = buf or 0
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return "[No Name]"
  end
  local root = M.root(buf)
  if name:sub(1, #root + 1) == root .. "/" then
    return name:sub(#root + 2)
  end
  return vim.fn.fnamemodify(name, ":~")
end

--- Close every hidden buffer except unsaved ones.
function M.close_hidden_buffers()
  local closed = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buflisted
      and vim.fn.bufwinid(buf) == -1
      and not vim.bo[buf].modified
      and vim.bo[buf].buftype == ""
    then
      pcall(vim.api.nvim_buf_delete, buf, {})
      closed = closed + 1
    end
  end
  vim.notify(("Closed %d hidden buffer(s)"):format(closed))
end

--- Insert mode: move by words and path segments.
--- At the end/start of a line the next press jumps to the next/previous line.
function M.word_move(dir)
  local win = vim.api.nvim_get_current_win()
  local row, col = unpack(vim.api.nvim_win_get_cursor(win))
  local line = vim.api.nvim_get_current_line()
  local wordc = "[%w_\128-\255]"
  if dir > 0 then
    if col >= #line then
      if row < vim.api.nvim_buf_line_count(0) then
        vim.api.nvim_win_set_cursor(win, { row + 1, 0 })
      end
      return
    end
    local i = col + 1
    while i <= #line and not line:sub(i, i):match(wordc) do
      i = i + 1
    end
    while i <= #line and line:sub(i, i):match(wordc) do
      i = i + 1
    end
    vim.api.nvim_win_set_cursor(win, { row, i - 1 })
  else
    if col <= 0 then
      if row > 1 then
        local prev = vim.api.nvim_buf_get_lines(0, row - 2, row - 1, false)[1] or ""
        vim.api.nvim_win_set_cursor(win, { row - 1, #prev })
      end
      return
    end
    local i = col
    while i >= 1 and not line:sub(i, i):match(wordc) do
      i = i - 1
    end
    while i >= 1 and line:sub(i, i):match(wordc) do
      i = i - 1
    end
    vim.api.nvim_win_set_cursor(win, { row, i })
  end
end

--- Copy the file path (relative to cwd, or absolute) with #L<line>.
function M.copy_path(absolute)
  local name = vim.api.nvim_buf_get_name(0)
  if name == "" then
    return vim.notify("Buffer has no file", vim.log.levels.WARN)
  end
  local path = absolute and vim.fn.fnamemodify(name, ":p") or vim.fn.fnamemodify(name, ":.")
  local text = ("%s#L%d"):format(path, vim.api.nvim_win_get_cursor(0)[1])
  vim.fn.setreg("+", text)
  vim.fn.setreg('"', text)
  vim.notify("Copied: " .. text)
end

--- Open the project's package.json in a centered 80% float.
function M.open_package_json()
  local file = M.root() .. "/package.json"
  if vim.fn.filereadable(file) == 0 then
    return vim.notify("No package.json in " .. M.root(), vim.log.levels.WARN)
  end
  local buf = vim.fn.bufadd(file)
  vim.fn.bufload(buf)
  vim.bo[buf].buflisted = false
  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor((vim.o.lines - vim.o.cmdheight) * 0.8)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    title = " package.json ",
    title_pos = "center",
  })
  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  vim.keymap.set("n", "q", close, { buffer = buf, nowait = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true })
end

--- Open the file as of the commit that last touched the current line, in a new tab.
function M.open_at_last_commit()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return
  end
  local lnum = vim.api.nvim_win_get_cursor(0)[1]
  local dir = vim.fs.dirname(file)
  local blame = vim.system(
    { "git", "blame", "--porcelain", "-L", lnum .. "," .. lnum, "--", file },
    { cwd = dir, text = true }
  ):wait()
  if blame.code ~= 0 then
    return vim.notify("git blame failed: " .. vim.trim(blame.stderr or ""), vim.log.levels.WARN)
  end
  local sha = blame.stdout:match("^(%x+)")
  local path = blame.stdout:match("\nfilename ([^\n]+)")
  if not sha or sha:match("^0+$") then
    return vim.notify("Line is not committed yet", vim.log.levels.INFO)
  end
  local show = vim.system({ "git", "show", sha .. ":" .. path }, { cwd = dir, text = true }):wait()
  if show.code ~= 0 then
    return vim.notify("git show failed: " .. vim.trim(show.stderr or ""), vim.log.levels.WARN)
  end
  local ft = vim.bo.filetype
  vim.cmd("tabnew")
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(show.stdout, "\n", { plain = true }))
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = ft
  vim.bo[buf].modifiable = false
  pcall(vim.api.nvim_buf_set_name, buf, ("%s @ %s"):format(path, sha:sub(1, 8)))
  pcall(vim.api.nvim_win_set_cursor, 0, { math.min(lnum, vim.api.nvim_buf_line_count(buf)), 0 })
end

--- Floating terminal number n (1-3). Hiding keeps the process running.
function M.toggle_terminal(n)
  Snacks.terminal.toggle(nil, {
    env = { NVIM_FLOAT_TERM = tostring(n) },
    win = { position = "float", width = 0.9, height = 0.85, border = "rounded" },
  })
end

return M
