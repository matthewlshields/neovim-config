-- Herdr (terminal multiplexer, https://herdr.dev) integration.
-- Neovim -> Herdr: when a split move hits the edge, ask Herdr to focus the
-- neighbouring pane via its CLI. Herdr -> Neovim: use Herdr's own focus keys
-- (prefix+h/j/k/l, or ctrl+alt+h/j/k/l if configured; see README).
local M = {}

local directions = { h = "left", j = "down", k = "up", l = "right" }

-- Herdr sets HERDR_ENV=1 and HERDR_BIN_PATH inside its panes.
local function in_herdr()
  return vim.env.HERDR_ENV == "1"
end

---@param key "h"|"j"|"k"|"l"
function M.navigate(key)
  local before = vim.api.nvim_get_current_win()
  vim.cmd.wincmd(key)
  if vim.api.nvim_get_current_win() ~= before or not in_herdr() then
    return
  end
  local bin = vim.env.HERDR_BIN_PATH or "herdr"
  vim.system({ bin, "pane", "focus", "--direction", directions[key], "--current" })
end

return M
