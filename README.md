# neovim-config

Neovim 0.13 config, native-first. Runs on WSL (Ubuntu) under Windows Terminal.

## Install (WSL)

```sh
# Neovim 0.13
curl -LO https://github.com/neovim/neovim/releases/download/v0.13.0/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz && sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# Tools: ripgrep (pickers), C compiler (parsers), unzip (Mason). Mason installs LSP servers and tree-sitter CLI.
sudo apt install ripgrep build-essential unzip curl git

git clone https://github.com/matthewlshields/neovim-config ~/.config/nvim
nvim   # confirm plugin install on first launch; Mason then installs
       # lua-language-server, basedpyright, ruff, tree-sitter-cli (watch :Mason).
       # Restart once they finish so treesitter parsers build.
```

## Install (macOS)

```sh
brew install neovim ripgrep
xcode-select --install   # C compiler for treesitter parsers
git clone https://github.com/matthewlshields/neovim-config ~/.config/nvim
nvim   # Mason installs the same tools automatically; restart once done
```

Clipboard: WSL uses Windows' built-in `clip.exe`/PowerShell; macOS uses pbcopy/pbpaste (pbcopy/pbpaste). Mason installs servers per machine, so the config itself is identical on both.

Use a Nerd Font in Windows Terminal for icons (optional).

## Edge setup (test a branch before merging)

`NVIM_APPNAME` makes Neovim use a different config folder, with its own plugins,
undo history and state. Your `main` setup in `~/.config/nvim` is never touched.

```sh
# One time: second clone, named nvim-edge
git clone https://github.com/matthewlshields/neovim-config ~/.config/nvim-edge

# Check out the branch to test
cd ~/.config/nvim-edge
git fetch origin
git switch <branch-name>        # e.g. claude/cool-archimedes-a8wzw1

# Run it
NVIM_APPNAME=nvim-edge nvim
```

Add an alias to `~/.bashrc` (or `~/.zshrc` on the Mac):

```sh
alias nvim-edge='NVIM_APPNAME=nvim-edge nvim'
```

| | main | edge |
|---|---|---|
| Config | `~/.config/nvim` | `~/.config/nvim-edge` |
| Plugins, Mason servers, parsers | `~/.local/share/nvim` | `~/.local/share/nvim-edge` |
| Undo, shada, logs | `~/.local/state/nvim` | `~/.local/state/nvim-edge` |

First launch of edge installs its own plugins, so confirm the install and run `:Mason`
again there. To pick up new commits: `git -C ~/.config/nvim-edge pull`, then `:restart`
in Neovim. Checks worth running: `:checkhealth` and `:checkhealth vim.deprecated`.
After the branch is merged, update main with `git -C ~/.config/nvim pull`.

To reset edge completely: `rm -rf ~/.local/share/nvim-edge ~/.local/state/nvim-edge`.

## Keys (leader = Space)

| Keys | Action |
|---|---|
| `<leader>ff` | Find file (native fuzzy `:find`) |
| `<leader>fg` | Live grep (`:Grep`) |
| `<leader>fw` | Grep word under cursor → quickfix |
| `<leader>fb` / `fr` / `fh` | Buffers / recent files / help |
| `-` | Open parent directory |
| `n` `N` `*` `#` `<C-d>` `<C-u>` `<C-o>` `<C-i>` `G` `%` | Move and center |
| `<leader>k` / `:Cheatsheet` | Toggle cheatsheet: this config's keys and commands (`q` closes) |
| `<leader>te` | Toggle file explorer sidebar (nvim-tree; open at startup) |
| `<leader>tc` | Toggle always-centered cursor |
| `gd` `gy` `gD` | Definition / type definition / declaration (centered) |
| `K` `grn` `gra` `grr` `gri` `gO` | Native LSP: hover, rename, action, refs, impl, symbols |
| `<leader>cf` | Format |
| `<leader>e` / `<leader>q` | Diagnostic float / loclist |
| `[d` `]d` `[q` `]q` | Prev/next diagnostic, quickfix |
| `<C-h/j/k/l>` | Move between windows; at the edge, moves to the next Herdr pane |
| `<leader>sv` `sh` `sx` | Split vertical / horizontal / close |
| `J` `K` (visual) | Move selection |
| `<leader>d` | Delete without yanking |
| `<leader>rw` | Replace word under cursor in file (`grn` for LSP rename) |
| `<leader>u` | Undo tree |
| `<leader>X` | Make file executable |
| `<C-c>` | Clear search highlight (normal) / exit insert |
| `<leader>pu` | Update plugins |

In the picker popup: `<Tab>`/`<S-Tab>` move, `<CR>` opens (first match if none selected), `<Up>`/`<Down>` browse history.

## Herdr

Inside Herdr, `<C-h/j/k/l>` crosses from Neovim splits into Herdr panes. To come back
(from a shell pane into Neovim) use Herdr's keys. Prefix-free chords, in `~/.config/herdr/config.toml`:

```toml
[keys]
focus_pane_left = ["prefix+h", "ctrl+alt+h"]
focus_pane_down = ["prefix+j", "ctrl+alt+j"]
focus_pane_up = ["prefix+k", "ctrl+alt+k"]
focus_pane_right = ["prefix+l", "ctrl+alt+l"]
```

## Plugins (vim.pack)

| Plugin | Why not native |
|---|---|
| nvim-lspconfig | Server definitions (cmd, root markers) |
| mason.nvim | Installs language servers without system packages |
| nvim-treesitter (main) | Python parser; Neovim bundles only Lua/Vim/C/Markdown/query parsers |
| tomorrow-night-blue.nvim | Colour scheme |
| mini.base16 | Trial: same palette as `:colorscheme tnb-base16` (better maintained) |
| lualine.nvim + nvim-web-devicons | Status line with git/diagnostic sections and icons |
| smear-cursor.nvim | Cursor trail; Windows Terminal has no native cursor trail |

## Reference configs

Common settings were taken from:
- ThePrimeagen – https://github.com/ThePrimeagen/init.lua
- TJ DeVries – https://github.com/tjdevries/config.nvim
- Josean Martinez – https://github.com/josean-dev/dev-environment-files
