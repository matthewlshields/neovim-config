-- Cheatsheet: a toggleable float listing this config's keymaps and commands.
-- Native: compares snapshots of the keymap/command tables taken during startup,
-- so Neovim's built-in defaults are hidden and only customizations are shown.
-- Toggle: <leader>k or :Cheatsheet. Close: q, <Esc>, or the toggle again.
local M = {}

local snaps = {}
local MODES = { "n", "i", "x", "s", "o", "t", "c" }
local MODE_NAMES = {
  n = "Normal", i = "Insert", v = "Visual", x = "Visual", s = "Select",
  o = "Operator-pending", t = "Terminal", c = "Command-line",
}
local MODE_ORDER = { n = 1, v = 2, x = 3, s = 4, o = 5, i = 6, t = 7, c = 8 }

local function map_id(m)
  -- rhs or callback identity; a changed definition of a default counts as custom
  return (m.rhs or "") .. tostring(m.callback or "")
end

local function keymaps(buf)
  local out = {}
  for _, mode in ipairs(MODES) do
    local list = buf and vim.api.nvim_buf_get_keymap(buf, mode) or vim.api.nvim_get_keymap(mode)
    for _, m in ipairs(list) do
      -- A map made for "v" is reported under both x and s; keep one.
      out[m.mode .. "\0" .. m.lhs] = m
    end
  end
  return out
end

--- Record the current keymaps and commands under `name`.
--- Called from init.lua: "start" (before config), "plugins" (before plugins.lua),
--- "plugins_done" (after plugins.lua); setup() records "done".
function M.snapshot(name)
  snaps[name] = { maps = keymaps(), cmds = vim.api.nvim_get_commands({}) }
end

-- lhs from the keymap API is already readable ("<C-C>"), except the leader,
-- which appears as the raw key (a space).
local function display_lhs(lhs)
  local leader = vim.g.mapleader or "\\"
  for _, p in ipairs({ leader, vim.fn.keytrans(leader) }) do
    if p ~= "" and lhs:sub(1, #p) == p then return "<leader>" .. lhs:sub(#p + 1) end
  end
  return lhs
end

local function collect()
  local start = snaps.start or { maps = {}, cmds = {} }
  local done = snaps.done or { maps = {}, cmds = {} }
  local rows = {}

  -- Global keymaps this config added or changed: present when init.lua finished
  -- and different from startup. Runtime plugins (loaded after init.lua) and
  -- <Plug> targets are excluded.
  for key, m in pairs(keymaps()) do
    local before = start.maps[key]
    if done.maps[key] and (not before or map_id(before) ~= map_id(m))
        and (m.desc or "") ~= "" and not m.lhs:find("^<Plug>") then
      table.insert(rows, { mode = m.mode, lhs = display_lhs(m.lhs), desc = m.desc })
    end
  end

  -- Buffer-local keymaps with a description (e.g. LSP keys set on LspAttach),
  -- only for normal file buffers: plugin windows (file tree) have their own help.
  local buf_rows = {}
  local file_buf = vim.api.nvim_buf_is_valid(M.source_buf) and vim.bo[M.source_buf].buftype == ""
  for _, m in pairs(file_buf and keymaps(M.source_buf) or {}) do
    if (m.desc or "") ~= "" then
      table.insert(buf_rows, { mode = m.mode, lhs = display_lhs(m.lhs), desc = m.desc })
    end
  end

  -- User commands defined by this config (not by plugins).
  local cmds = {}
  local pre, post = snaps.plugins, snaps.plugins_done
  for name, c in pairs(vim.api.nvim_get_commands({})) do
    local from_plugin = pre and post and post.cmds[name] and not pre.cmds[name]
    if done.cmds[name] and not start.cmds[name] and not from_plugin then
      local desc = c.desc or (c.definition ~= "" and c.definition) or "(no description)"
      table.insert(cmds, { lhs = ":" .. name, desc = desc })
    end
  end

  local function sort(t)
    table.sort(t, function(a, b)
      local ma, mb = MODE_ORDER[a.mode] or 0, MODE_ORDER[b.mode] or 0
      if ma ~= mb then return ma < mb end
      return a.lhs:lower() < b.lhs:lower()
    end)
  end
  sort(rows); sort(buf_rows); sort(cmds)
  return rows, buf_rows, cmds
end

local function render()
  local rows, buf_rows, cmds = collect()
  local lines, hls = {}, {}
  local width = 0
  for _, t in ipairs({ rows, buf_rows, cmds }) do
    for _, r in ipairs(t) do width = math.max(width, vim.fn.strdisplaywidth(r.lhs)) end
  end

  local function section(title, list, by_mode)
    if #list == 0 then return end
    if #lines > 0 then table.insert(lines, "") end
    local mode
    for _, r in ipairs(list) do
      local heading = by_mode and (title .. " · " .. (MODE_NAMES[r.mode] or r.mode)) or title
      if heading ~= mode then
        if mode then table.insert(lines, "") end
        mode = heading
        table.insert(lines, " " .. heading)
        table.insert(hls, { #lines - 1, 0, -1, "Title" })
      end
      local pad = string.rep(" ", width - vim.fn.strdisplaywidth(r.lhs))
      table.insert(lines, "   " .. r.lhs .. pad .. "  " .. r.desc)
      table.insert(hls, { #lines - 1, 3, 3 + #r.lhs, "Special" })
    end
  end

  section("Keys", rows, true)
  section("This buffer (LSP, filetype)", buf_rows, true)
  section("Commands", cmds, false)
  if #lines == 0 then lines = { " No customizations found." } end
  return lines, hls
end

local state = { win = nil }

function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  state.win = nil
end

function M.open()
  M.source_buf = vim.api.nvim_get_current_buf()
  local lines, hls = render()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local ns = vim.api.nvim_create_namespace("cheatsheet")
  for _, h in ipairs(hls) do
    vim.hl.range(buf, ns, h[4], { h[1], h[2] }, { h[1], h[3] })
  end
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "cheatsheet"

  local w = 0
  for _, l in ipairs(lines) do w = math.max(w, vim.fn.strdisplaywidth(l)) end
  w = math.min(w + 2, vim.o.columns - 4)
  local h = math.min(#lines, vim.o.lines - 6)
  state.win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = w,
    height = h,
    row = math.floor((vim.o.lines - h) / 2) - 1,
    col = math.floor((vim.o.columns - w) / 2),
    style = "minimal",
    border = "rounded",
    title = " Cheatsheet ",
    title_pos = "center",
    footer = " q close ",
    footer_pos = "right",
  })
  vim.wo[state.win].cursorline = true

  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, M.close, { buffer = buf, nowait = true, desc = "Close cheatsheet" })
  end
  -- Close if focus moves elsewhere, so the toggle state never goes stale.
  vim.api.nvim_create_autocmd("WinLeave", { buffer = buf, once = true, callback = M.close })
end

function M.toggle()
  if state.win and vim.api.nvim_win_is_valid(state.win) then M.close() else M.open() end
end

function M.setup()
  -- <leader>k ("keys"), not <leader>?: `?` needs Shift, which often misses the
  -- 400 ms 'timeoutlen' so `?` started a backward search instead.
  vim.keymap.set("n", "<leader>k", M.toggle, { desc = "Toggle cheatsheet (my keys and commands)" })
  vim.api.nvim_create_user_command("Cheatsheet", M.toggle, { desc = "Toggle cheatsheet" })
  M.snapshot("done") -- end of init.lua; anything later is a runtime plugin
end

return M
