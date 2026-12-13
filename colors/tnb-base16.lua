-- Tomorrow Night Blue palette rendered by mini.base16 (well-maintained alternative
-- to tomorrow-night-blue.nvim). Activate with :colorscheme tnb-base16
-- Palette taken from gnfisher/tomorrow-night-blue.nvim.
require("mini.base16").setup({
  palette = {
    base00 = "#002451", -- background
    base01 = "#00346e", -- statusline, cursorline
    base02 = "#003f8e", -- selection
    base03 = "#7285b7", -- comments, line numbers
    base04 = "#bbdaff", -- dim foreground
    base05 = "#ffffff", -- foreground
    base06 = "#ffffff",
    base07 = "#ffffff",
    base08 = "#ff9da4", -- variables, errors
    base09 = "#ffc58f", -- numbers, constants
    base0A = "#ffeead", -- types
    base0B = "#d1f1a9", -- strings
    base0C = "#99ffff", -- special characters
    base0D = "#bbdaff", -- functions
    base0E = "#ebbbff", -- keywords
    base0F = "#ff9da4", -- deprecated, embedded
  },
})
vim.g.colors_name = "tnb-base16"
