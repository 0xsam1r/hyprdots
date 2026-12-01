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

### 1.3 Look of the buffer

- **Hybrid** line numbers: `number` + `relativenumber` **on**, so the cursor line shows its real number.
- `cursorline` **on**. No wrap, `scrolloff` **10**, `sidescrolloff` **8**.
- `signcolumn` **always on**.
  - Text doesn't jump when git or diagnostic marks appear.
- `cmdheight` **0** and one global statusline (`laststatus` **3**).
  - Maximizes vertical space.
- **Rounded** borders on every float (`winborder`).
- Popup menu: at most **10** rows, slightly see-through (`pumheight` **10**, `pumblend` **10**).
- Matching brackets flash briefly (`showmatch` **on**, `matchtime` **2**).
- `title` **on**, so the terminal tab shows the file name.
- Diagonal `╱` fill in empty diff areas.

### 1.4 Search, files, undo

- `ignorecase` + `smartcase` **on**: case-insensitive until a capital letter is typed.
- `path` adds `**`, so `:find` searches subfolders.
- `:` completion:
  - `wildmode` is `longest:full,full`
  - `wildignore` skips `*/node_modules/*`, `*.o`, `*.obj`, `*.pyc`, `*.class`, `*.jar`,`*.dll`
- `swapfile` and `writebackup` **on**.
- Persistent undo (`undofile` **on**) lives in `~/.cache/nvim/undodir`.
  - Undo survives closing the file. Swap files only get in the way.
- Snappier timing: `updatetime` **300**, `timeoutlen` **500**, `ttimeoutlen` **0**.
  - Faster CursorHold events, and key sequences resolve without lag.

### 1.5 Splits and folds

- New splits open **below** and to the **right**.
- Folds come from **Treesitter**, with `foldlevel` **99**.
  - Everything starts unfolded, and folds can still be closed by syntax.

### 1.6 Messages

Neovim 0.12's experimental **ui2** handles messages. It's turned on at the end of `config/options.lua`.

- Short messages: corner popup up to **30%** of the screen tall, gone after **5 seconds**.
- Long output (errors, `:ls`, `:verbose`, shell commands, progress): a scrollable pager up to **half** the screen.
- Search count, search pattern, completion, `:` completion list, and confirm prompts stay in the command line.
- Output of a command I type goes to the command line too, whatever its kind.
  - It expands over the bottom of the screen until the next key.
  - `Enter` moves it into the pager.

[tiny-cmdline.nvim](https://github.com/rachartier/tiny-cmdline.nvim?ref=devas.life) shows the `:` command line as a floating box, centered left to right, **20%** from the top. It's set up in `plugins/ui.lua`.

- With `cmdheight` 0, the command line needs somewhere to appear, and near the top is where the eyes already are.

### 1.7 Autocmds

- Yanked text flashes briefly.
- Only the active window shows the cursorline.

### 1.8 Core keymaps

| Keys                                  | Action                                                       | Notes                                               |
| ------------------------------------- | ------------------------------------------------------------ | --------------------------------------------------- |
| `x`                                   | Deletes without copying                                      |                                                     |
| `<leader>d`, `<leader>c`, `<leader>p` | Delete, change, and paste without touching the yank register | The yanked text stays safe while editing around it. |
| `dw`                                  | Deletes the word backwards without copying                   |                                                     |
| `+` / `-`                             | Increment and decrement numbers                              |                                                     |
| `<C-a>`                               | Selects all                                                  |                                                     |
| `tt`                                  | Opens a new tab                                              |                                                     |
| `Tab` / `Shift-Tab`                   | Cycle tabs                                                   |                                                     |
| `ss` / `sv`                           | Split                                                        | Short, home-row window control.                     |
| `sh` `sj` `sk` `sl`                   | Move between windows                                         | Short, home-row window control.                     |

### 1.9 Close hidden buffers

- `<leader>bd` closes every hidden buffer, except unsaved ones.

## 2. Look & feel

### 2.1 Colorscheme

- [solarized-osaka](https://github.com/craftzdog/solarized-osaka.nvim?ref=devas.life), `vivid` style, **transparent** background.
  - 
