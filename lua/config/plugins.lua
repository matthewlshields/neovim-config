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
  -- Colour scheme (Neovim ships only basic built-in schemes)
  gh("gnfisher/tomorrow-night-blue.nvim"),
  -- Trial replacement: same palette via mini.base16 (colors/tnb-base16.lua)
  gh("nvim-mini/mini.base16"),
  -- Status line with git branch/diff/diagnostics sections; built-in 'statusline'
  -- can do this but needs hand-written expressions. Icons from devicons.
  gh("nvim-lualine/lualine.nvim"),
  gh("nvim-tree/nvim-web-devicons"),
  -- File tree sidebar with icons. Native 0.13 `dir` replaces the current window
  -- and has no icons, so it can't be a persistent left panel (docs/decisions.md).
  gh("nvim-tree/nvim-tree.lua"),
  -- Animated cursor trail when the cursor jumps (Windows Terminal has no native trail)
  gh("sphamba/smear-cursor.nvim"),
})

require("mason").setup()

-- Tools Mason keeps installed (audited in docs/decisions.md). Installs are async;
-- check progress with :Mason. Add a tool here only after evaluating it.
local mason_tools = { "lua-language-server", "basedpyright", "ruff", "tree-sitter-cli" }
local registry = require("mason-registry")
registry.refresh(function()
  for _, name in ipairs(mason_tools) do
    local ok_pkg, pkg = pcall(registry.get_package, name)
    if ok_pkg and not pkg:is_installed() and not pkg:is_installing() then
      pkg:install()
    end
  end
end)

-- Parsers compile locally: requires tree-sitter CLI (installed by Mason above)
-- and a C compiler (build-essential on WSL, Xcode CLT on macOS).
local ok, ts = pcall(require, "nvim-treesitter")
if ok then
  -- setup() puts the parser install dir on 'runtimepath' (fixes checkhealth error)
  ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })
  -- Skip until the CLI exists, so a fresh machine doesn't error on every start.
  if vim.fn.executable("tree-sitter") == 1 then
    ts.install({ "python", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "bash", "json", "toml", "yaml" })
  end
end

vim.cmd.colorscheme("tomorrow-night-blue")

require("lualine").setup({
  options = { theme = "OceanicNext" },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { "filename" },
    lualine_x = { "encoding", "fileformat", "filetype" },
    lualine_y = { "location" },
    lualine_z = { "progress" },
  },
})

require("smear_cursor").setup({
  smear_between_buffers = true,
  smear_between_neighbor_lines = true,
  smear_insert_mode = true,
  legacy_computing_symbols_support = false,
})

-- File explorer: left sidebar, open at startup, toggle with <leader>te.
require("nvim-tree").setup({
  view = { side = "left", width = 30 },
  renderer = { group_empty = true }, -- collapse single-child folders (a/b/c)
  update_focused_file = { enable = true }, -- highlight the current file in the tree
})

local tree = require("nvim-tree.api").tree
vim.api.nvim_create_autocmd("VimEnter", {
  desc = "Open file tree sidebar at startup without taking focus",
  callback = function()
    -- Skip short-lived editing sessions (git commit messages, etc.)
    if vim.bo.filetype == "gitcommit" or vim.bo.filetype == "gitrebase" then return end
    tree.open({ focus = false })
  end,
})
vim.keymap.set("n", "<leader>te", function() tree.toggle({ focus = false }) end,
  { desc = "Toggle file explorer" })
