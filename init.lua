-- Neovim 0.13 configuration entry point.
-- Leader must be set before any mapping that uses <leader> is defined.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

if vim.fn.has("nvim-0.13") == 0 then
  vim.notify("This config targets Neovim 0.13+", vim.log.levels.WARN)
end

-- Experimental redesigned message/cmdline UI (0.12+). Remove this line if it misbehaves.
require("vim._core.ui2").enable({})

-- Snapshot keymaps/commands before the config runs, so the cheatsheet
-- (<leader>?) can show only this config's additions.
local cheatsheet = require("config.cheatsheet")
cheatsheet.snapshot("start")

-- nvim-tree requires netrw disabled before any plugin loads. [common]
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.picker")   -- native :find fuzzy file picker
cheatsheet.snapshot("plugins")      -- commands added by plugins are hidden
require("config.plugins")  -- vim.pack plugins
cheatsheet.snapshot("plugins_done")
require("config.lsp")
cheatsheet.setup()
