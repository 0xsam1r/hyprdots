local parsers = {
  "bash", "css", "scss", "diff", "dockerfile", "dart", "gitignore", "html", "http",
  "javascript", "jsdoc", "json", "lua", "luadoc", "markdown", "markdown_inline",
  "powershell", "prisma", "python", "query", "regex", "sql", "toml", "tsx",
  "typescript", "vim", "vimdoc", "vue", "xml", "yaml",
}

local ts = require("nvim-treesitter")
ts.setup({})

-- Skip parsers that do not exist and say which
local ok, available = pcall(function()
  return require("nvim-treesitter.config").get_available()
end)
local wanted, missing = {}, {}
if ok then
  local set = {}
  for _, name in ipairs(available) do
    set[name] = true
  end
  for _, name in ipairs(parsers) do
    table.insert(set[name] and wanted or missing, name)
  end
else
  wanted = parsers
end
if #missing > 0 then
  vim.schedule(function()
    vim.notify("Treesitter parsers not found: " .. table.concat(missing, ", "), vim.log.levels.WARN)
  end)
end

local task = ts.install(wanted)
if vim.env.NVIM_BOOTSTRAP and task and task.wait then
  task:wait(300000)
end

-- Highlighting and Treesitter indent whenever a parser exists
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if lang and pcall(vim.treesitter.start, args.buf, lang) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
