require("vim._core.ui2").enable({})
require("options")
require("keymaps")
require("pack")

vim.cmd.colorscheme("tomorrow-night-blue")

require("nvim-tree").setup()

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require('lualine').setup {
    options = { theme = "OceanicNext" },
    sections = {
        lualine_a = {'mode'},
        lualine_b = {'branch', 'diff', 'diagnostics'},
        lualine_c = {'filename'},
        lualine_x = {'encoding', 'fileformat', 'filetype'},
        lualine_y = {'location'},
        lualine_z = {'progress'}
    }
}

