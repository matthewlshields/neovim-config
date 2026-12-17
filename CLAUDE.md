# CLAUDE.md

Personal Neovim configuration. Owner is new to Neovim.

## Rules
- Target Neovim 0.13+. Use `vim.o`/`vim.opt`, `vim.keymap.set`, `vim.lsp.config`/`vim.lsp.enable`, `vim.pack`.
- Prefer native features over plugins. Add a plugin only when no native option exists; say why in a comment.
- Plugins are declared only in `lua/config/plugins.lua` via `vim.pack.add`. Commit `nvim-pack-lock.json`.
- Every keymap gets a `desc`. Leader is `<Space>`. Don't remap `Q` (0.13 multicursor).
- Comment non-obvious settings; mark settings shared by popular configs with `[common]`.
- Verify with `scripts/verify.sh` before committing (downloads Neovim nightly if needed; isolated dirs). It checks startup errors, the keymaps listed in `scripts/verify.lua`, and the file tree. Never commit unverified.

## Security and maintenance (required)
- Every open-source dependency (plugin, LSP server, CLI tool) must be evaluated for security before it is added. Record the evaluation in `docs/decisions.md`.
- Reject projects that are archived, deprecated, abandoned, or not receiving security updates. Flag single-maintainer or slow-moving projects and say why they are acceptable.
- Check: last commit/release, active maintainers, archived status, security advisories, and what the code executes or downloads.
- Prefer native Neovim features; they get security fixes with Neovim releases.
- Re-audit plugins periodically (`:packupdate`, review `nvim-pack-lock.json` diffs) and after Neovim/OS upgrades.
- Deprecations are tech debt to fix, not ignore: run `:checkhealth vim.deprecated` after upgrades and resolve every warning.

## Branches (enforced by `.claude/hooks/require-work-branch.sh`)
- One branch per feature, fix, or operational effort, started from the latest `origin/main`.
- Name: `feat/<slug>`, `fix/<slug>`, `ops/<slug>` (cloud sessions: `claude/<type>-<slug>`).
- No commits or pushes on/to `main`. Once a branch's PR is merged or closed, start a new branch; never force-push to reuse it.
- When asking the owner to test, give the branch name and `git fetch origin && git checkout <branch>`.

## Feature checklist
1. Native first: check `:h news`/0.13 features. If a plugin is needed, say why in `plugins.lua` and add the security evaluation to `docs/decisions.md`.
2. Keymaps: before choosing a key, check it is free in this config (`grep` `lua/`) and in Neovim's defaults (`nvim --clean`, `:verbose nmap <key>`). Note any default you override, and how its behaviour is kept.
3. Anything that must run before plugins load (e.g. disabling netrw) goes in `init.lua` before the `require`s.
4. Update the `README.md` key table and `docs/decisions.md`.
5. Add important new keymaps to `scripts/verify.lua`.
6. Run `scripts/verify.sh`; commit the updated `nvim-pack-lock.json` with the change.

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
- `scripts/verify.sh`, `scripts/verify.lua` – headless startup check
- `.claude/` – Claude Code hooks (branch rules)
- `docs/decisions.md` – kept/dropped features and why; update when adding or removing features

## Deprecation checks
`:checkhealth vim.deprecated` only reports deprecated functions after they have been called, so code that hasn't run yet (an autocmd waiting for its event, say) isn't reported. After upgrades, also read `:h deprecated` and the release's `news-*.txt`, and search this config for every function listed.
