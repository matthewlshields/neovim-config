# Decisions

Record of features considered and kept or dropped. Revisit when needs change.

## Dropped: nvim-tree.lua (file tree sidebar) — 2026-12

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

Neovim 0.13 itself: current stable; `:checkhealth vim.deprecated` reports no warnings for this config.

## Trial: tnb-base16 vs tomorrow-night-blue — 2026-12

`colors/tnb-base16.lua` renders the identical Tomorrow Night Blue palette through
mini.base16 (actively maintained, part of mini.nvim). Default remains
tomorrow-night-blue. Compare with `:colorscheme tnb-base16` /
`:colorscheme tomorrow-night-blue`. Expected differences: operator/punctuation
colours, diff backgrounds, float backgrounds.

**If adopted:** set `vim.cmd.colorscheme("tnb-base16")` in `lua/config/plugins.lua`,
remove tomorrow-night-blue.nvim from `vim.pack.add` and run `:packdel tomorrow-night-blue.nvim`.
**If rejected:** delete `colors/tnb-base16.lua`, remove mini.base16, `:packdel mini.base16`.
