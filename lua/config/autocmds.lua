local group = vim.api.nvim_create_augroup("user_config", { clear = true })
local au = vim.api.nvim_create_autocmd

-- Briefly highlight yanked and pasted text (vim.hl.hl_op replaces the
-- deprecated vim.hl.on_yank in 0.13)
au({ "TextYankPost", "TextPutPost" }, {
  group = group,
  callback = function() vim.hl.hl_op({ timeout = 200 }) end,
})

-- Return to last edit position when reopening a file, centered
au("BufReadPost", {
  group = group,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= lines and vim.bo[args.buf].filetype ~= "gitcommit" then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
      vim.cmd("normal! zz")
    end
  end,
})

-- Equalize splits when the terminal is resized
au("VimResized", { group = group, command = "wincmd =" })

-- Treesitter highlighting/folding/indent for any filetype with an installed parser
au("FileType", {
  group = group,
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then return end
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldlevel = 99 -- start with folds open
  end,
})
