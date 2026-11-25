# Nvim

## Workflow

Read the spec and implement only the step I name. Add nothing beyond it.
Check your work lightly:

- Neovim starts without errors: nvim --headless +qa

- New keymaps exist: :verbose map <key>

Don't build test projects or drive the UI. I check the behavior myself after the restart.  

## 1 . Start

### 1.1 Layout

`~/.config/nvim`: the config root folder

- `init.lua`: enables `vim.loader` for faster startup, then requires these files directly, in order:
  1. `utils`, assigned to the global `util`
  2. `config.options`, `.keymaps`, `.autocmds`, `.commands`, `.workarounds`
  3. `plugins`
- `lua/`: my config lives here
  - `utils/`: shared helpers
    - `init.lua`: returns a table of helper modules, empty for now.
      - Later steps add modules like `utils/editor.lua`, exposed as `editor`.
  - `config/`: plain Neovim settings, one file per name above
  - `plugins/`
    - `init.lua`: installs every plugin in one `vim.pack.add` call, then requires each group file
    - Each plugin group gets its own file next to it (e.g. `ui.lua`), which configures its plugins with `require("<plugin>").setup({ ... })`.
    - `keymaps.lua`: every keymap that uses a plugin, required last so all plugins are set up first. Group files hold no keymaps

### 1.2 Leader and basics

- Leader and local leader are **Space**.
- Mouse is **off**. Keyboard-only.
- Clipboard is `unnamedplus`, so yank and paste go through the system clipboard.
- Indent is **4 spaces**:
  - `tabstop`, `shiftwidth`, and `softtabstop` are all **4**
  - `expandtab` and `smartindent` are **on**
- `-` counts as part of a word, so `foo-bar` is one word.
  - Fits CSS classes and kebab-case names.
