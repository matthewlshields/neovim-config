require("vim._core.ui2").enable({})
require("options")
require("keymaps")
require("pack")

vim.cmd.colorscheme("tomorrow-night-blue")

require("nvim-tree").setup()

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.termguicolors = true
