-- Native fuzzy pickers built on command-line autocompletion (:h cmdline-autocompletion).
-- No plugin: typing after `:find ` or `:Grep ` shows a live, fuzzy-filtered popup.
--   <Tab>/<S-Tab> or arrows move, <CR> opens (first match if nothing selected).

local group = vim.api.nvim_create_augroup("user_picker", { clear = true })

-- Show completion popup as you type on the : / ? command lines
vim.o.wildmode = "noselect:lastused,full"
vim.o.wildoptions = "pum,fuzzy"
vim.api.nvim_create_autocmd("CmdlineChanged", {
  group = group,
  pattern = { ":", "/", "?" },
  callback = function() vim.fn.wildtrigger() end,
})
-- Keep <Up>/<Down> for command history when the popup is open
vim.keymap.set("c", "<Up>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>"
end, { expr = true })
vim.keymap.set("c", "<Down>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>"
end, { expr = true })

-- :find -> fuzzy file picker. Uses ripgrep (respects .gitignore) when available.
local files_cache = nil
local function list_files()
  if files_cache then return files_cache end
  if vim.fn.executable("rg") == 1 then
    files_cache = vim.fn.systemlist({ "rg", "--files", "--hidden", "--glob", "!.git" })
  else
    files_cache = vim.tbl_filter(function(f)
      return vim.fn.isdirectory(f) == 0
    end, vim.fn.globpath(".", "**", true, true))
    files_cache = vim.tbl_map(function(f) return vim.fn.fnamemodify(f, ":.") end, files_cache)
  end
  return files_cache
end

vim.o.findfunc = function(arg, _)
  local files = list_files()
  if arg == "" then return files end
  return vim.fn.matchfuzzy(files, arg)
end
-- Refresh the file list each time the command line opens
vim.api.nvim_create_autocmd("CmdlineEnter", {
  group = group,
  pattern = ":",
  callback = function() files_cache = nil end,
})

-- :Grep -> live grep. Results update after 2 characters.
local grep_selected = nil
vim.api.nvim_create_user_command("Grep", function()
  if not grep_selected then return end
  local item = vim.fn.getqflist({ lines = { grep_selected } }).items[1]
  if not item or item.bufnr == 0 then return end
  vim.bo[item.bufnr].buflisted = true
  vim.api.nvim_set_current_buf(item.bufnr)
  vim.api.nvim_win_set_cursor(0, { item.lnum, math.max(item.col - 1, 0) })
  vim.cmd("normal! zz")
end, {
  desc = "Live grep (rg); pick a match to jump to it",
  nargs = "+",
  complete = function(arglead)
    if #arglead < 2 then return {} end
    return vim.fn.systemlist({ "rg", "--vimgrep", "--smart-case", "--max-count=50", "--", arglead })
  end,
})

-- When <CR> is pressed with nothing selected, take the first match.
vim.api.nvim_create_autocmd("CmdlineLeavePre", {
  group = group,
  pattern = ":",
  callback = function()
    local info = vim.fn.cmdcomplete_info()
    if vim.tbl_isempty(info.matches or {}) then return end
    local line = vim.fn.getcmdline()
    if line:match("^%s*fin?d?%s") and info.selected == -1 then
      vim.fn.setcmdline("find " .. info.matches[1])
    elseif line:match("^%s*Grep%s") then
      grep_selected = info.matches[info.selected ~= -1 and info.selected + 1 or 1]
      vim.fn.setcmdline(info.cmdline_orig)
    end
  end,
})
