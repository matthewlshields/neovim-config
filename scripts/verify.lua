-- Run by scripts/verify.sh after startup. Prints VERIFY PASS or VERIFY FAIL lines.
-- Add an entry to `keymaps` when you add a keymap that must not silently break.
local keymaps = {
  { "n", "<leader>te" }, -- toggle file explorer
  { "n", "<leader>k" }, -- toggle cheatsheet
  { "n", "<leader>ff" }, -- find file
  { "n", "<Esc>" }, -- clear highlight + multicursor
  { "n", "<C-l>" }, -- Herdr pane right
}

-- Wait for VimEnter autocmds (file tree opens there) before checking.
vim.defer_fn(function()
  local fails = {}

  -- v:errmsg is not checked: plugins set it with `silent!` commands that are
  -- expected to fail (e.g. nvim-tree clearing netrw's FileExplorer group).
  -- Real startup errors are caught by verify.sh from stderr.
  local msgs = vim.api.nvim_exec2("messages", { output = true }).output
  for line in msgs:gmatch("[^\n]+") do
    if line:match("^E%d+:") or line:match("Error") then
      table.insert(fails, "message: " .. line)
    end
  end

  for _, km in ipairs(keymaps) do
    if vim.fn.maparg(km[2], km[1]) == "" then
      table.insert(fails, ("keymap missing: %s %s"):format(km[1], km[2]))
    end
  end

  local tree_open = false
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "NvimTree" then tree_open = true end
  end
  if not tree_open then table.insert(fails, "file tree not open at startup") end

  if #fails == 0 then
    print("VERIFY PASS")
  else
    for _, f in ipairs(fails) do print("VERIFY FAIL " .. f) end
  end
  io.stdout:write("\n")
  vim.cmd("qa!")
end, 2000)
