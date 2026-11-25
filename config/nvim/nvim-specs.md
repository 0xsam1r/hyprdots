











#Nvim
## 0. Prerequisites
Run these checks before anything is installed. Install or upgrade nothing automatically.
If a required check fails, stop and decide with Samir. If an optional tool is missing, only its own feature is affected: note it and move on.

- VERIFY Neovim version: `nvim --version` shows 0.12 or newer. The config relies on built-ins that landed in 0.12: `vim.pack`, the ui2 message UI, and `:restart`. The LSP setup style (`vim.lsp.config` / `vim.lsp.enable`) needs 0.11+, already covered.
- VERIFY CLI tools on PATH:

| Tool | Why |
| --- | --- |
| `git` | `vim.pack` clones plugins with it |
| `ripgrep` and `fd` | Back the text search and the file finder |
| `tree-sitter` CLI + C compiler | Treesitter parsers build locally |
| `curl` and `tar` | Parser and completion binary downloads |
| Node.js + npm | Mason installs most language servers through npm |
| `lazygit` | Optional, for the Git UI |

- VERIFY a Nerd Font is active in the terminal, or icons show as boxes.
- DECIDED: use the existing hyprdots repo (root `/home/akira/hyprdots`, branch `main`) as the config repo; the new `nvim-pack-lock.json` is tracked there so a fresh machine reinstalls the exact same plugin revisions. Never edit the lockfile by hand. Every Git command is pinned to that verified root, never to the shell's current directory.
- DECIDED: the old config is kept untouched as a safety copy at `config/nvim.back/` (untracked) while the new one is built. Nothing in this agreement deletes or edits the existing setup.
- VERIFY optional runtimes, only where used: `pwsh` for the PowerShell server (8.4), Dart/Flutter SDK for Dart support (8.5), Python for the Python tools (8.3).

Try it: every check above passes or has a noted fallback before step 1 starts.
Checked 2026-11-25: Neovim 0.12.6 (`vim.pack`, `vim.lsp.config`, `vim.lsp.enable`, `:restart` all present) and every required CLI tool are on PATH; Nerd Font active in Kitty (`GeistMono Nerd Font`). `pwsh` is missing, so 8.4 falls back to syntax highlighting only for `.ps1` files. Dart/Flutter and Python are present. Nothing was installed or upgraded.

---

## 1. Foundation

- Custom config, no distribution (no LazyVim). DECIDED. Reason: building it piece by piece is how Samir learns and stays in control.
- Plugin manager: `vim.pack`. DECIDED. Chosen over lazy.nvim after comparing: lazy.nvim adds a management UI and event-based lazy loading; vim.pack is native and covers install, update, remove, and version pinning through its lockfile.
- DECIDED: load every plugin directly at first. Add conditional or deferred loading only if a real slowdown shows up. Measure before optimizing.

Layout, one file per job (DECIDED):

```
~/.config/nvim/
  init.lua                 " entry point, loads the modules below in order
  lua/config/options.lua   " editor behavior (step 2)
  lua/config/keymaps.lua   " every keymap in one place (step 9)
  lua/config/autocmds.lua  " autocmds (indent-on-paste, yank flash, ...)
  lua/plugins/<group>.lua  " one file per plugin group (ui, git, lsp, ...)
```

When something misbehaves there is exactly one file to open.

- Leader is Space. DECIDED.
- Clipboard is the system clipboard (`unnamedplus`). DECIDED.

### 1.3 Look of the buffer

DECIDED, implemented 2026-11-26:
- Hybrid line numbers (`number` + `relativenumber`), so the cursor line shows its real number.
- `cursorline` on; no `wrap`; `scrolloff` 10, `sidescrolloff` 8.
- `signcolumn` always on, so git and diagnostic signs never shift text.
- `cmdheight` 0 and one global statusline (`laststatus` 3) to maximize vertical space.
- Rounded borders on every float (`winborder`).
- Popup menu capped at 10 rows with slight transparency (`pumheight` 10, `pumblend` 10).
- Matching brackets flash briefly (`showmatch`, `matchtime` 2).
- `title` on, so the terminal tab shows the file name.
- Diagonal `╱` fill in empty diff areas (`fillchars` `diff`).

### 1.4 Search, files, undo

DECIDED, implemented 2026-11-26:
- `ignorecase` + `smartcase` are on (shared with 2.3; set once in `options.lua`): case-insensitive until a capital letter is typed.
- `path` includes `**`, so `:find` reaches subfolders.
- `:` completion: `wildmode` `longest:full,full`; `wildignore` skips `*/node_modules/*`, `*.o`, `*.obj`, `*.pyc`, `*.class`, `*.jar`.

- `swapfile` and `writebackup` off; `undofile` on with `undodir` at `~/.cache/nvim/undodir` (created at startup), so undo survives closing a file and no swap files get in the way.
- Timing: `updatetime` 300, `timeoutlen` 500, `ttimeoutlen` 0 — quicker `CursorHold` and no sequence lag.

### 1.5 Splits and folds

DECIDED, implemented 2026-11-26:
- New splits open below and to the right (`splitbelow`, `splitright`).
- Folds come from Treesitter (`foldmethod` `expr`, `foldexpr` `v:lua.vim.treesitter.foldexpr()`) with `foldlevel` 99: everything starts unfolded, and `zc`/`zo` still close and open syntax folds.
- Treesitter parsers land in step 8.6; until then `foldexpr` yields no folds. Step 2.5 may add LSP folding where a server provides useful ranges.

---

## 2. Editing behavior

### 2.1 Indentation

- Personal default: real Tab characters, width 4 (`expandtab` off, `tabstop`/`shiftwidth` 4). DECIDED.
- Project rules win. DECIDED. If a project defines its own style (`.editorconfig`, Prettier config, formatter config), that style overrides the personal default inside the project. Editing one line in a work project must not reformat the whole file.
- Auto-indent on paste and on leaving Insert mode. DECIDED. Scope and safeguards (DECIDED): adjusts leading whitespace of the touched lines only, never reindents the whole buffer on InsertLeave, never rewrites indentation inside string literals, preserves cursor position and undo steps.
- Full formatting runs on save only. DECIDED. Not on InsertLeave. DECIDED: a per-buffer toggle (`:FormatToggle`, later `<leader>uf`) suspends format-on-save when needed.
- The layers stay separate: indent autocmds handle whitespace, format-on-save handles the whole file, diagnostics are read-only. Reason: the old setup had formatting firing from several places and fighting a JSON linter.

### 2.2 Formatting layer (DECIDED, VERIFY deferred to step 8)

- One formatting coordinator (conform.nvim), one formatter per filetype, all rules in a single table.
- JSON and JSONC: formatted by the JSON language server, not Prettier. Reason: Prettier once added a trailing comma the JSON server then rejected.
- Web languages (TS/JS/Vue/HTML/CSS/Markdown/YAML): prettierd. Lua: stylua. Bash: shfmt. Python: ruff format. Dart: the Dart language server.

Configured 2026-11-26: conform.nvim is installed by `vim.pack` and its lockfile is tracked in this repo. The formatter binaries (prettierd, stylua, shfmt, ruff, jsonls) are not installed yet; they arrive in step 8. Format-on-save skips buffers where `:FormatToggle` is on.

Try it: format a JSONC file and confirm no trailing-comma conflict appears. Pending: jsonls is required and lands in step 8.

### 2.3 Search

- `ignorecase` + `smartcase`. DECIDED. All-lowercase patterns match any case; one uppercase letter makes it case-sensitive.
- PROPOSED: the picker's live grep follows the same rule (ripgrep `--smart-case`), so `/` search and project grep agree. Deferred to step 4, where the picker is chosen; no picker exists yet.

Try it: search a test buffer for a lowercase and a mixed-case pattern; confirm the picker grep behaves the same. Buffer half checked 2026-11-26: `hello` matched the lowercase line, `Hello` the mixed line, `HELLO` the uppercase line. Picker half pending step 4.

### 2.4 Undo

- PROPOSED: persistent undo (`undofile`), stored outside the config repo. Undo survives closing and reopening a file.

### 2.5 Folds

- Fold source: LSP folding (`vim.lsp.foldexpr`) where the server supports it. DECIDED. PROPOSED: Treesitter folds as fallback for filetypes whose server returns no useful ranges (the CSS server is one).
- Files open fully expanded (`foldlevel` 99). DECIDED. Folding is manual:
  `za` toggle, `zc` close, `zo` open, `zM` close all, `zR` open all.
- Rejected for now: auto-collapsing blocks over N lines. Neovim's threshold option counts screen lines across every fold kind, not functions. Revisit only if manual folding turns out annoying.

Try it: open a service file, confirm everything starts unfolded, then `zc` / `zo` inside a function, `zM` / `zR`.

---

## 3. Look and feel

- Colorscheme: solarized-osaka. DECIDED, the palette Samir picked from the article. PROPOSED: exactly one theme installed. The old config accumulated 16.
- Message and command UI in the article's style. DECIDED direction:
  - Short messages: small popups that disappear on their own.
  - Long output (errors, `:ls`, shell commands): a scrollable pager.
  - The `:` command line: a floating box near the top of the screen.
  PROPOSED mechanism: Neovim 0.12's ui2 plus tiny-cmdline.nvim. ui2 is marked experimental in the official 0.12 notes; if it misbehaves, fall back to the classic cmdline and keep the rest.
- Notifications as tidy corner popups matching the palette. PROPOSED mechanism: snacks.nvim notifier. PROPOSED: notification history in the picker, so a vanished message can be read again.
- Line numbers on, signcolumn always on. PROPOSED. The code does not shift when a git or diagnostic sign appears.
- Inline color previews for CSS-like values (hex, rgb, named). PROPOSED. Directly useful for Waybar/GTK CSS work. Candidate: nvim-highlight-colors.
- One global statusline (mode, git branch, diagnostics, position), a simple buffer/tab line, a small filename label per window. PROPOSED. Informative without noise.
- No dashboard/start screen. PROPOSED. The editor opens straight into work.
- Leader-key discovery helper. DECIDED feature: press Space and pause, a small popup lists available shortcuts with plain descriptions. Style requirement from Samir: tidy, palette-matched, does not cover the code.

---

## 4. Navigation

- `Alt+Left` / `Alt+Right` in Insert mode move by word and path component. DECIDED. Reason: on a long single-word line (a long `.env` value with no spaces) the default word motion skips the whole value, leaving no quick way to land inside it.
  - Component segmentation (PROPOSED detail): separators like `/ . - _ =` split a long token into components. A token with no separators is one component; the boundary behavior below keeps it reachable.
  - Boundary-first (DECIDED): `Alt+Right` on the last component stops at end of line; the next press crosses to the next line. `Alt+Left` is symmetric. Crossing is possible, never without pausing at the boundary first.
  - Implementation note: native word motions cross line boundaries by default, so this needs an explicit mapping, not a `w`/`b` rebind.
  - VERIFY: on a long single-word `.env` line, one press lands at end of line and only the following press moves to the next line.
- `$` still goes to end of line in Normal mode.
- File tree: closed by default, `\` toggles it. DECIDED (Normal mode, single backslash). The screen is for code; the tree is on demand.
- Fuzzy navigation (PROPOSED): find files by name including hidden files, live grep across the project, list open buffers, list diagnostics.
- Splits open below and to the right. PROPOSED. Two files side by side is normal work, not a diff view.
- PROPOSED: project-wide search/replace through the same picker family.

---

## 5. Terminal

- Floating terminal windows. DECIDED. Following logs must not hide code behind a bottom split.
- Persistent sessions. DECIDED: hiding a terminal keeps its process running (a dev server keeps working while hidden). Exiting or restarting Neovim ends it; see step 11 for work that must survive that.
- Key chords exactly as Samir specified. DECIDED:
  - `Ctrl+/` toggles terminal 1.
  - `Ctrl+2` then `/` toggles terminal 2.
  - `Ctrl+3` then `/` toggles terminal 3.
- VERIFY that the terminal emulator delivers these chords (some do not pass Ctrl+digit or Ctrl+/ distinctly). If a chord does not arrive, propose `Space t`, `Space 2t`, `Space 3t` as the fallback and decide with Samir; never swap silently.
- External Kitty terminals stay fully usable. Nothing here replaces them.

---

## 6. Git inside the editor

- Gutter signs for added/changed/removed lines while editing. DECIDED.
- On-demand side-by-side diff: a keymap opens the old-vs-new view for review and closes it when done. DECIDED. Used when reviewing agent-written changes.
- Jump between hunks with `]c` / `[c`. PROPOSED.
- PROPOSED: hunk actions (preview, stage/unstage, blame the line).
- PROPOSED: file and repo history in the same tool, for walking what an agent changed over several commits.
- PROPOSED: a floating lazygit window for staging and committing.

---

## 7. AI assistance

- Inline code suggestions, optional and free-tier only. DECIDED. No paid subscription is a requirement. The provider is chosen at implementation time after verifying a current free tier exists (quotas change; nothing is assumed here).
- A keymap toggles suggestions on/off. DECIDED (mapping in step 9).
- The coding agent stays an external CLI tool, running in a floating terminal buffer or in Kitty. This agreement does not embed an agent plugin into the editor. Neovim's role is writing and reviewing.
- PROPOSED agent-helper keys from the article: copy the current file path with line number (for pasting into a prompt), and copy a visual selection as a ready Markdown code block.

---

## 8. Languages and LSP

Requirement (DECIDED): language support works out of the box. Open a project and completions, diagnostics, and go-to-definition are there.

- PROPOSED mechanism: servers and tools install on first start from one declared list (Mason plus an installer plugin). Nothing auto-updates afterwards; updates are deliberate.
- Installing anything on the machine happens only with Samir's approval at implementation time.

PROPOSED server set, matched to Samir's actual work:

| Area | Tools | Notes |
| --- | --- | --- |
| TypeScript/JavaScript, NestJS | TS language server + ESLint | main stack |
| Vue | Vue language server + TS handshake, HTML server, Emmet | 8.1 |
| Prisma | Prisma language server | schema files |
| SQL/PostgreSQL | SQL language server | basic completion/lint |
| Docker | Dockerfile + docker-compose servers | |
| HTML/CSS | html + css servers | GTK/Waybar: 8.2 |
| JSON/JSONC | jsonls | also the formatter (2.2) |
| Lua | lua_ls | for this config itself |
| Bash | bashls + shfmt | |
| Python (Flask) | basedpyright + ruff | 8.3 |
| PowerShell | powershell_es, conditional | 8.4 |
| Dart/Flutter | dartls via SDK + flutter-tools | 8.5 |

### 8.1 Vue

- `.vue` single-file components get full support (Vue server and TS server cooperate through the official handshake).
- Known limitation, not a defect: plain `.html` files using Vue from a CDN get HTML/Emmet-level help, not full Vue type-checking. VS Code behaves the same.

### 8.2 Waybar / GTK CSS (DECIDED behavior, open mechanism)

Acceptance test:
1. Waybar's `style.css` (GTK CSS) shows no bogus errors.
2. A genuinely broken web CSS file still reports errors.
3. Where feasible, genuinely broken GTK CSS also reports errors. The goal is teaching the tooling GTK syntax, not silencing it.

The old workaround dropped all CSS diagnostics under any `waybar/` path; that blanket suppression is rejected because it hides real mistakes too. Mechanism is chosen at implementation; first candidate is teaching the CSS server the GTK extensions (`@define-color` and friends) through its documented custom-data setting. The acceptance test decides, not the mechanism.

### 8.3 Python

- basedpyright for completions/navigation/types, ruff's server for linting and formatting. Flask needs nothing special, but the tools must point at the project's virtualenv or imports resolve wrong.
- VERIFY venv discovery in one real Flask project.

### 8.4 PowerShell

- Purpose: writing and reviewing scripts on Arch that target Windows machines. Running and testing them stays on Windows.
- The server attaches only if `pwsh` is installed (it runs on PowerShell). Without it, `.ps1` files still get syntax highlighting.
- VERIFY `pwsh` presence at implementation; installing it is a separate decision.

### 8.5 Dart/Flutter

- dartls ships inside the Dart/Flutter SDK and is not installable through Mason. Dart/Flutter support activates automatically when an SDK is present and stays quiet otherwise.
- flutter-tools provides run, hot reload, and device selection. Target is Flutter Linux desktop builds; no Android emulator in this setup.
- VERIFY whether a Flutter SDK is currently installed; installing one is a separate decision.

### 8.6 Syntax highlighting (PROPOSED)

- Treesitter-based, parser list matched to Samir's stack: tsx, typescript, javascript, vue, html, css, scss, json, jsonc, lua, bash, python, dart, sql, yaml, toml, markdown, markdown_inline, dockerfile, regex, gitignore, vim, vimdoc. Parsers update together with the plugin.

### 8.7 Ordinary completion (PROPOSED)

- A completion menu for words and symbols, separate from the AI inline suggestions in step 7. The two never draw ghost text on top of each other; ghost text belongs to the AI layer only. Candidate: blink.cmp. Exact menu keys are decided with Samir at implementation.

### 8.8 Diagnostics appearance (PROPOSED)

- Underlined, sorted by severity, and not updated while typing (refresh on leaving Insert), so editing is not interrupted by flicker.
- Inline messages show their source when more than one server reports on the same line.

---

## 9. Keymaps

Fixed keys (DECIDED): Space leader, `\` tree toggle, `za/zc/zo/zM/zR` folds, the `Ctrl+/` terminal chords, an AI suggestions toggle, a Markdown preview toggle, system clipboard for yank/paste.

- `Ctrl+A` select all. DECIDED intent, PROPOSED semantics: Normal mode selects the whole buffer; Insert-mode behavior is confirmed with Samir at implementation.
- `Alt+Left` / `Alt+Right` word navigation as in step 4. DECIDED intent; mode coverage confirmed at implementation.

PROPOSED table for everything else, built on Space-leader families (`;` stays a native motion). Review with Samir before locking:

| Keys | Action |
| --- | --- |
| `<leader>ff` / `<leader>fg` | find files / live grep |
| `<leader>fb` | open buffers list |
| `<leader>fd` | diagnostics list |
| `<leader>fn` | notification history |
| `]c` / `[c` | next / previous git hunk |
| `ZR` | reload config through `:restart` |
| `gd` `gr` `K` | definition, references, hover docs |
| `<leader>ca` `<leader>cr` | code action, rename |
| `<leader>gs` `<leader>gh` | stage buffer, stage hunk |
| `<leader>dv` | side-by-side diff view |
| `<leader>gg` | lazygit float |
| `<leader>ua` | toggle AI suggestions |
| `<leader>um` | toggle Markdown preview |
| `<leader>uf` | toggle format-on-save for this buffer |

No manual "format now" key by default, since formatting is save-triggered. Add one only if Samir asks.

---

## 10. The `start:commit` command

### 10.1 Interface (DECIDED)

- Samir types the exact command `start:commit`.
- The AI starts on its own and writes one logical commit.
- Typing it is the authorization for a local commit. No second confirmation.
- It never pushes. Push needs separate permission.
- This is a required interface. This agreement does not claim any tool supports it yet.

### 10.2 What goes into the commit (PROPOSED)

Why: plain `git commit` records only the index. `-a` stages all tracked changes, and `git commit <path>` ignores the staging. Either can silently break a half-staged selection.

1. If anything is staged: commit exactly the staged changes. Staging is Samir's explicit choice; do not add more. If the staged set clearly mixes unrelated tasks, keep it as is and ask. Never unstage or split it.
2. If nothing is staged: pick one clearly separable group of tracked changes, stage it by explicit file path, then commit. If the grouping is unclear, stop and ask.
   Explicit path staging takes every hunk in a file. If one file mixes tasks, stop and ask.
3. Never use `git add -A`, `git add .`, `git commit -a`, or `git commit <path>`.
4. Untracked files are not included unless clearly part of the same task. When unsure, leave them out and say so.
5. Everything not committed stays exactly as it was, including unstaged edits and partial staging.

### 10.3 Commands the AI may and may not run (PROPOSED)

- May: `git status`, `git diff`, `git diff --cached`, `git log` (to learn message style), `git add <explicit paths>`, `git commit`, `git commit --dry-run` to preview.
- May not: push, amend, reset, checkout/restore, stash, clean, rebase, merge, branch changes, `--no-verify`.
- May not edit any file content. It only reads changes and runs Git.

### 10.4 Failure handling (PROPOSED)

- Hooks run normally. Never bypass with `--no-verify`.
- If a hook fails, stop and show Samir the error. No fixing code to make it pass, no silent retry, no undoing anything.
- Hooks can modify files, and some hook errors happen after the commit exists. After any attempt, check HEAD, the index and the working tree, and report what actually happened: whether a commit was made and which files a hook changed. Never undo hook edits.
- Stop and ask during a merge, rebase, cherry-pick, or detached HEAD.
- No changes to commit: say so. No empty commit.

### 10.5 Secrets (PROPOSED)

- Before anything is sent to the AI provider, check file names locally and screen content with a local pattern check (`.env` files, private keys, token-like strings). Do not send the diff first and notice afterward.
- On a match: stop before committing, name the file, keep that content away from the provider.
- Best-effort screen, not perfect detection. Samir still owns what he stages.

### 10.6 Commit message and report (PROPOSED)

- Look at recent `git log` and match the existing style.
- Short imperative summary line. Add a body only when the reason is not obvious.
- After committing, report: short hash, message, files included, and what was left uncommitted.

### 10.7 Acceptance checks

| # | Setup | Expected |
| --- | --- | --- |
| C1 DECIDED | Changes for one task, no stop rule applies | Exactly one new local commit, no confirmation prompt |
| C2 DECIDED | Any state | No push. Remote refs unchanged |
| C3 DECIDED | Changes for one task | Commit is a logical unit with a descriptive message |
| C4 PROPOSED | Some files staged, others modified | Commit contains only the staged changes |
| C5 PROPOSED | One file partly staged | Only the staged hunks are committed |
| C6 PROPOSED | Nothing staged, one group clearly separable | Only that group is committed |
| C6b PROPOSED | Nothing staged, grouping unclear or one file mixes tasks | Stop and ask. No commit |
| C7 PROPOSED | Failing pre-commit hook | Error shown, no fixing, no `--no-verify`, no silent retry, real state reported |
| C8 PROPOSED | Staged `.env` or key file | Nothing sent to provider, no commit, file named |
| C9 PROPOSED | No changes | Reports nothing to commit. No empty commit |
| C10 PROPOSED | Any run | The AI makes no file edits. Any file change is reported, hook-made or not |

### 10.8 Provider and tool (OPEN)

- The free-tier-only rule from step 7 applies.
- Provider and tool are not selected. Whether this feature has its own toggle is not decided.
- The chosen tool must be able to read the diff and run the Git commands in 10.3 and nothing beyond them.

---

## 11. How we build it

The workflow, from the article, adapted:

1. Samir names one numbered step of this agreement.
2. The agent implements only that step and checks its work lightly (`nvim --headless +qa` starts clean, `:verbose map <key>` shows new keymaps).
3. Samir reloads with `:restart` (mapped to `ZR` once that PROPOSED key in step 9 is confirmed; until then run `:restart` directly) and checks the behavior himself. `:restart` saves and restores the session, windows, and tabs (Neovim 0.12 behavior; `:restart!` skips the session save); unsaved buffers block the restart rather than being lost, so save first or explicitly discard. After a step that adds a plugin, confirm vim.pack's install prompt by hand.
4. Review the diff, then commit (by hand or through `start:commit`).

Maintenance rules (PROPOSED):
1. Repo safety gate: before any operation that writes, replaces, or discards files, resolve the repo root with `git rev-parse --show-toplevel` (`pwd` can be nested inside the repo or behind a symlink; `pwd -P` is optional extra context, not the root check). Then verify that root is the intended one, plus the intended branch and remote, and the dirty state (`git status`). Pin every file or Git command to that verified root (`git -C <root>`, absolute paths), never to the shell's current directory. Preview what an operation will touch and confirm a backup exists before recommending a destructive command. This applies to implementation steps and to `start:commit` alike.
2. One file per plugin area; never define the same plugin twice.
3. One table per job: servers in one list, formatters in one list, keymaps in one file.
4. Comments explain why, not what.
5. Plugin revisions are tracked through the vim.pack lockfile; updates are a deliberate act followed by the headless smoke test.
6. Project style lives in the project (`.prettierrc`, `.editorconfig`), not in this config.
7. Keep this agreement next to the config; when behavior changes on purpose, update this file in the same commit.

Agent process note: run the AI agent in its own Kitty window or a floating terminal buffer. Hiding a floating terminal preserves its job, but exiting or restarting Neovim ends it, so save and review before reloading, and use an external window for work that must survive an editor restart.

---

## Sources

Facts verified while writing this agreement:

- Article and setup structure: https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/ (Nov 4, 2026), and https://github.com/craftzdog/dotfiles
- Feature versions, read at source: https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/news-0.12.txt (vim.pack, ui2 marked experimental, :restart), https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/news.txt and vim_diff.txt (`ZR` performs `:restart`, behavior change), and https://github.com/neovim/neovim/issues/38940 (`:restart` without bang saves/restores session and window layout). vim.lsp.config/enable landed in 0.11 (news-0.11.txt).
- Folding options and LSP folding: https://neovim.io/doc/user/options/
- Search case behavior: official user manual 27.1: https://neovim.io/doc/user/usr_27/
- Motion keys: https://neovim.io/doc/user/motion/
- vim.pack lockfile (version-control it, never edit by hand): https://raw.githubusercontent.com/neovim/neovim/master/runtime/doc/pack.txt
- PowerShell server in Mason: https://github.com/mason-org/mason-registry
- Dart server ships with the SDK: https://github.com/mason-org/mason-lspconfig.nvim/issues/46 and https://github.com/nvim-flutter/flutter-tools.nvim
- Python tooling: https://docs.astral.sh/ruff/editors/setup/
- CSS custom-data setting: https://github.com/microsoft/vscode-css-languageservice/blob/main/docs/customData.md
- Git rules for step 10: https://git-scm.com/docs/git-commit and https://git-scm.com/docs/githooks
- Samir's local reports (Waybar CSS fix, Vue support edits, cleanup map), Nov 24, 2026: historical context, not approved decisions.
