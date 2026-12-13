-- Plugins via the built-in manager vim.pack (0.12+).
-- First launch asks to confirm installation. Update with :packupdate,
-- remove with :packdel <name>. Versions are pinned in nvim-pack-lock.json.
local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  -- Default server configs for vim.lsp.enable() (cmd, filetypes, root markers)
  gh("neovim/nvim-lspconfig"),
  -- Installs LSP servers into Neovim's data dir (no system packages needed)
  gh("mason-org/mason.nvim"),
  -- Treesitter parsers (Lua/Vim parsers ship with Neovim; Python needs this)
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  -- Animated cursor trail when the cursor jumps (Windows Terminal has no native trail)
  gh("sphamba/smear-cursor.nvim"),
})

require("mason").setup()

-- Parsers compile locally: requires tree-sitter CLI and a C compiler (see README).
local ok, ts = pcall(require, "nvim-treesitter")
if ok then
  ts.install({ "python", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "bash", "json", "toml", "yaml" })
end

require("smear_cursor").setup({
  smear_between_buffers = true,
  smear_between_neighbor_lines = true,
  smear_insert_mode = true,
  legacy_computing_symbols_support = false,
})
