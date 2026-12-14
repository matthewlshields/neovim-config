# CLAUDE.md

Personal Neovim configuration. Owner is new to Neovim.

## Rules
- Target Neovim 0.13+. Use `vim.o`/`vim.opt`, `vim.keymap.set`, `vim.lsp.config`/`vim.lsp.enable`, `vim.pack`.
- Prefer native features over plugins. Add a plugin only when no native option exists; say why in a comment.
- Plugins are declared only in `lua/config/plugins.lua` via `vim.pack.add`. Commit `nvim-pack-lock.json`.
- Every keymap gets a `desc`. Leader is `<Space>`. Don't remap `Q` (0.13 multicursor).
- Comment non-obvious settings; mark settings shared by popular configs with `[common]`.
- Verify with `nvim --headless -c 'qa'` (no errors) before committing.

## Security and maintenance (required)
- Every open-source dependency (plugin, LSP server, CLI tool) must be evaluated for security before it is added. Record the evaluation in `docs/decisions.md`.
- Reject projects that are archived, deprecated, abandoned, or not receiving security updates. Flag single-maintainer or slow-moving projects and say why they are acceptable.
- Check: last commit/release, active maintainers, archived status, security advisories, and what the code executes or downloads.
- Prefer native Neovim features; they get security fixes with Neovim releases.
- Re-audit plugins periodically (`:packupdate`, review `nvim-pack-lock.json` diffs) and after Neovim/OS upgrades.
- Deprecations are tech debt to fix, not ignore: run `:checkhealth vim.deprecated` after upgrades and resolve every warning.

## Layout
- `init.lua` – leader, ui2, requires modules in order
- `lua/config/options.lua` – options
- `lua/config/keymaps.lua` – global keymaps
- `lua/config/autocmds.lua` – autocommands (yank highlight, treesitter start)
- `lua/config/picker.lua` – native `:find` / `:Grep` fuzzy pickers
- `lua/config/plugins.lua` – vim.pack plugins and their setup
- `lua/config/lsp.lua` – LSP servers, diagnostics, LspAttach keymaps
- `lua/config/herdr.lua` – Herdr multiplexer pane navigation
- `colors/` – local colour schemes (`tnb-base16.lua`)
- `docs/decisions.md` – kept/dropped features and why; update when adding or removing features

## Deprecation checks
`:checkhealth vim.deprecated` only reports deprecated functions after they have been called, so code that hasn't run yet (an autocmd waiting for its event, say) isn't reported. After upgrades, also read `:h deprecated` and the release's `news-*.txt`, and search this config for every function listed.
