# Decisions

Record of features considered and kept or dropped. Revisit when needs change.

## Added: cheatsheet (native) — 2026-12-17

Toggleable float listing this config's keymaps and user commands with their
descriptions (`<leader>k` or `:Cheatsheet`). No plugin (which-key etc.): Neovim's keymap
and command APIs already expose `desc`, and a float is a few lines of Lua.

How it tells custom from built-in: `init.lua` snapshots keymaps/commands before the
config runs, before/after `plugins.lua`, and at the end. Shown: global maps added or
changed by the config, commands the config defined (plugin commands hidden), and the
current file buffer's maps (LSP and filetype keys). Runtime plugins and `<Plug>` maps
are hidden. Every keymap already needs a `desc` (CLAUDE.md), so the list stays complete.

## Re-added: nvim-tree.lua (file tree sidebar) — 2026-12-16

Wanted a persistent left sidebar with icons, toggleable. Native 0.13 `dir` can't do
either (table below), so the plugin comes back. Opens at startup without focus;
`<leader>te` toggles. Icons come from nvim-web-devicons (already installed).

Security evaluation (from git history; GitHub archived status and advisories not
checkable from this environment, verify on GitHub):
- Last commit 2026-12-16; latest release v1.20 on 2026-11-27. Not archived.
- Maintainers: one lead (Alexander Courtis, 67 of ~110 commits since 2025-06) plus
  several regular contributors and dependabot. Flag: lead-maintainer-heavy;
  acceptable because the project is long-lived, widely used, and releases regularly.
- Executes: pure Lua. Runs `git status`/`git rev-parse` for git signs, and performs
  file create/rename/delete/trash only on user action. Downloads nothing.
- Verdict: Keep; watch.

## Earlier: Dropped nvim-tree.lua (file tree sidebar) — 2026-12

**Was in:** previous laptop config (with nvim-web-devicons).

**Replaced by:** Neovim 0.13 built-in directory view (`:h dir`) plus the native `:find` picker.

| | Built-in `dir` (0.13) | nvim-tree |
|---|---|---|
| Browse, open (`<CR>`), split (`a`/`o`), parent (`-`), reload (`R`) | Yes | Yes |
| Persistent sidebar tree | No (replaces current window) | Yes |
| Create / rename / delete / move files | No (read-only) | Yes |
| Icons, git status | No | Yes |

**Workflow without it:** `<leader>ff` find file, `-` browse, `:e path/new` create,
`:!mv` / `:!rm` or the shell for rename/delete.

**Bring back if:** a sidebar or in-editor file operations are missed. Add
`gh("nvim-tree/nvim-tree.lua")` to `lua/config/plugins.lua`, call
`require("nvim-tree").setup()`, and set `vim.g.loaded_netrw = 1` and
`vim.g.loaded_netrwPlugin = 1` **before** plugins load (the old config set them
after setup, so they had no effect). Alternative to evaluate: oil.nvim (edit a
directory like a buffer).

## Dropped from previous config — 2026-12

| Setting | Reason |
|---|---|
| `isfname:append("@-@")` | Only helps `gf` on JS `@scope/pkg` paths; not used (Lua/Python) |
| `undodir = stdpath("data") .. "/undodir"` | Neovim already stores undo in `stdpath("state")/undo` |
| `netrw_banner = 0`, netrw disabling | Built-in `dir` plugin replaces netrw for directory browsing |
| `<leader>re` (`:restart`) | `ZR` / `:restart` are built in |
| `x p` black-hole paste | Kept `<leader>p` instead; plain `p` behaves normally |
| `guicursor = ""` | Prefer thin cursor in insert mode (default) |
| lazy.nvim bootstrap, vendored luarocks, `lua/init.lua` | Never loaded; leftovers. Plugins use `vim.pack` |

## Kept from previous config — 2026-12

tomorrow-night-blue, lualine (OceanicNext), `cmdheight=0`, `laststatus=3`,
`<leader>d`, `<C-c>` (insert: Esc; normal: clear highlight), `<leader>X`,
`<leader>u` undo tree, word replace moved from `<leader>s` to `<leader>rw`.

## Shell: fzf

fzf shell keys (`Ctrl-T`, `Alt-C`, `Ctrl-R`, `**<Tab>`) are enabled in
`~/.bashrc` on WSL via `~/.fzf.bash`. Mac: not yet verified. Not part of this repo.

## Dropped: win32yank — 2026-12

Third-party clipboard binary on WSL. Replaced by Windows' built-in `clip.exe` (copy)
and PowerShell `Get-Clipboard` (paste), per `:h clipboard-wsl`. No extra dependency.
Trade-off: paste via PowerShell is slightly slower.

## Dependency security audit — 2026-12-13

Method: git history of each repo (last commit, 2026 activity, unique committers in the
last 12 months), code review for what it executes/downloads. Archived status and
GitHub security advisories were not checkable from the audit environment; verify on
GitHub when reviewing.

| Plugin | Last commit | Commits 2026 | Committers (12 mo) | Executes / downloads | Verdict |
|---|---|---|---|---|---|
| neovim/nvim-lspconfig | 2026-12-13 | 522 | 199 | Config data only; Neovim runs the servers | Keep |
| nvim-treesitter/nvim-treesitter (main) | 2026-12-12 | 203 | 46 | Downloads and compiles parser sources | Keep |
| nvim-tree/nvim-web-devicons | 2026-12-08 | 36 | 22 | Icon data only | Keep |
| mason-org/mason.nvim | 2026-06-11 (v2.3.1) | 23 | 6 | Downloads LSP binaries per registry | Keep; watch. Plugin is mature/slow-moving; mason-registry is very active (last commit 2026-12-13). Highest supply-chain surface: only install servers you need. |
| sphamba/smear-cursor.nvim | 2026-10-04 | 16 | 5 | Rendering only | Keep; watch (small team) |
| nvim-lualine/lualine.nvim | 2026-05-31 | 11 | 8 | Statusline rendering; runs git for branch | Keep; watch (slow-moving but stable) |
| gnfisher/tomorrow-night-blue.nvim | 2026-02-06 | 1 | 2 | None (highlight definitions only; no system/io/os calls found) | Accepted risk: single maintainer, ~1 year old. Low impact because it executes nothing. Replace if it goes stale or breaks on a Neovim upgrade. |

| nvim-mini/mini.base16 | 2026-11-20 (mini.nvim: 361 commits 2026, last 2026-12-11) | — | 8 (mini.nvim) | None (highlight definitions only; no system/io/os calls found) | Trial (see below) |

Neovim 0.13 itself: current stable. `vim.hl.on_yank()` (deprecated in 0.13) was replaced with `vim.hl.hl_op()` on 2026-12-14; no other deprecated functions in use.

## Trial: tnb-base16 vs tomorrow-night-blue — 2026-12

`colors/tnb-base16.lua` renders the identical Tomorrow Night Blue palette through
mini.base16 (actively maintained, part of mini.nvim). Default remains
tomorrow-night-blue. Compare with `:colorscheme tnb-base16` /
`:colorscheme tomorrow-night-blue`. Expected differences: operator/punctuation
colours, diff backgrounds, float backgrounds.

**If adopted:** set `vim.cmd.colorscheme("tnb-base16")` in `lua/config/plugins.lua`,
remove tomorrow-night-blue.nvim from `vim.pack.add` and run `:packdel tomorrow-night-blue.nvim`.
**If rejected:** delete `colors/tnb-base16.lua`, remove mini.base16, `:packdel mini.base16`.

## Mason-managed tools — 2026-12-13

`lua/config/plugins.lua` keeps an explicit list installed via Mason (no
mason-lspconfig). Only audited tools go in the list.

| Tool | Upstream | Last commit | Commits 2026 | Committers (12 mo) | Verdict |
|---|---|---|---|---|---|
| lua-language-server | LuaLS/lua-language-server | 2026-12-13 (3.19.4) | 154 | 24 | Keep |
| basedpyright | DetachHead/basedpyright | 2026-11-25 (v1.40.1) | 365 | 56 | Keep |
| ruff | astral-sh/ruff | 2026-12-12 (0.17.7) | 5527 | 363 | Keep |
| tree-sitter-cli | tree-sitter/tree-sitter | 2026-12-12 | 732 | 64 | Keep (needed to build parsers) |

## Checkhealth review — 2026-12-13 (WSL, edge)

| Finding | Action |
|---|---|
| LSP servers not executable | Auto-installed by Mason on start |
| nvim-treesitter: tree-sitter-cli missing | Auto-installed by Mason; parsers install on the next start |
| nvim-treesitter: install dir not in runtimepath | Fixed: call `require("nvim-treesitter").setup()` |
| Node/Perl/Python/Ruby provider warnings | Providers disabled; unused by this config |
| Terminal: graphics protocol not supported | Ignore. Windows Terminal lacks the kitty graphics protocol; nothing here uses images |
| Mason: cargo, luarocks, ruby, php, julia, pip missing | Ignore. Only needed for packages built with those languages; none in the list |
