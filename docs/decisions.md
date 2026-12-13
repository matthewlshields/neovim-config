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
