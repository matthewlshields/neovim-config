-- Key mappings. <leader> is <Space> (set in init.lua).
local map = vim.keymap.set

-- Save Neovim's default <C-l> (redraw, clear search highlight, clear multicursor
-- selections) before <C-l> is remapped for Herdr pane navigation below.
local default_ctrl_l = vim.fn.maparg("<C-l>", "n", false, true)

-- Run the saved default <C-l>. Falls back to the built-in redraw if no
-- default mapping exists.
local function run_default_ctrl_l()
  if default_ctrl_l.callback then
    default_ctrl_l.callback()
  elseif default_ctrl_l.rhs and default_ctrl_l.rhs ~= "" then
    vim.api.nvim_feedkeys(vim.keycode(default_ctrl_l.rhs), "n", false)
  else
    vim.cmd("normal! \12")
  end
end

-- <Esc> takes over <C-l>'s job: clears search highlight and multicursor selections
map("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  run_default_ctrl_l()
end, { desc = "Clear search highlight and multicursor selections" })
map("n", "<C-c>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- <C-c> in insert mode skips InsertLeave autocmds; map it to a real <Esc>
map("i", "<C-c>", "<Esc>", { desc = "Exit insert mode" })

-- Center the cursor line after jumping to a new location [common: ThePrimeagen]
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })
map("n", "*", "*zzzv", { desc = "Search word forward (centered)" })
map("n", "#", "#zzzv", { desc = "Search word backward (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "<C-o>", "<C-o>zz", { desc = "Jump back (centered)" })
map("n", "<C-i>", "<C-i>zz", { desc = "Jump forward (centered)" })
map("n", "G", "Gzz", { desc = "Go to line/end (centered)" })
map("n", "%", "%zz", { desc = "Matching pair (centered)" })
map("n", "J", "mzJ`z", { desc = "Join lines, keep cursor" })

-- Toggle "always centered" mode: cursor line stays in the middle while moving.
map("n", "<leader>tc", function()
  vim.o.scrolloff = vim.o.scrolloff >= 999 and 8 or 999
  vim.notify("scrolloff=" .. vim.o.scrolloff)
end, { desc = "Toggle always-centered cursor" })

-- Move selected lines up/down [common: ThePrimeagen]
map("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down", silent = true })
map("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up", silent = true })

-- Stay in visual mode after indenting
map("x", "<", "<gv")
map("x", ">", ">gv")

-- Paste over selection without losing the yanked text
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- Delete into the black-hole register, keeping the last yank intact
map({ "n", "x" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

-- Replace the word under the cursor throughout the file (for code symbols prefer LSP rename: grn)
map("n", "<leader>rw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word in file" })

-- Built-in undo tree (0.12+): browse every branch of the undo history
map("n", "<leader>u", function()
  vim.cmd.packadd("nvim.undotree")
  require("undotree").open()
end, { desc = "Toggle undo tree" })

-- Make the current file executable (scripts)
map("n", "<leader>X", "<cmd>!chmod +x %<CR>", { desc = "Make file executable", silent = true })

-- Windows [common: Josean]
-- <C-h/j/k/l> move between Neovim splits; at the edge, hand off to the
-- surrounding Herdr pane (see lua/config/herdr.lua). Outside Herdr: splits only.
local nav = require("config.herdr").navigate
map("n", "<C-h>", function() nav("h") end, { desc = "Window/pane left" })
map("n", "<C-j>", function() nav("j") end, { desc = "Window/pane down" })
map("n", "<C-k>", function() nav("k") end, { desc = "Window/pane up" })
map("n", "<C-l>", function() nav("l") end, { desc = "Window/pane right" })
map("n", "<leader>sv", "<C-w>v", { desc = "Split vertical" })
map("n", "<leader>sh", "<C-w>s", { desc = "Split horizontal" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

-- File explorer: 0.13 shows a directory listing buffer (filetype=directory).
map("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })

-- Pickers (native; see lua/config/picker.lua)
map("n", "<leader>ff", ":find ", { desc = "Find file" })
map("n", "<leader>fb", ":buffer ", { desc = "Find buffer" })
map("n", "<leader>fr", "<cmd>browse oldfiles<CR>", { desc = "Recent files" })
map("n", "<leader>fg", ":Grep ", { desc = "Live grep" })
map("n", "<leader>fw", function()
  vim.cmd.grep({ args = { "-w", vim.fn.expand("<cword>") }, bang = true })
  vim.cmd.copen()
end, { desc = "Grep word under cursor" })
map("n", "<leader>fh", ":help ", { desc = "Find help" })

-- Quickfix navigation (centered)
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Prev quickfix" })

-- Diagnostics
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })

-- Terminal: <Esc><Esc> leaves terminal mode
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Plugins
map("n", "<leader>pu", "<cmd>packupdate<CR>", { desc = "Update plugins" })
