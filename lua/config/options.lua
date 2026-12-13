-- Editor options. Settings shared by ThePrimeagen, TJ DeVries and Josean Martinez
-- configs are marked [common].
local opt = vim.opt

-- Line numbers [common]
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"      -- [common] stop text shifting when diagnostics appear
opt.cursorline = true

-- Search
opt.ignorecase = true       -- [common] case-insensitive...
opt.smartcase = true        -- [common] ...unless the pattern has a capital letter
opt.inccommand = "split"    -- live preview of :s substitutions

-- Keep the cursor away from the edges; jumps are centered via keymaps (see keymaps.lua).
opt.scrolloff = 8           -- [common]
opt.scrolloffpad = 1        -- 0.13: allow centering even at end of file

-- Indentation (4 spaces; ftplugins override per language, e.g. Lua uses its own)
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true        -- [common]
opt.smartindent = true

-- Files
opt.swapfile = false        -- [common]
opt.undofile = true         -- [common] persistent undo (stored in stdpath("state"))
opt.autoread = true         -- 0.13 uses file watchers

-- Windows
opt.splitright = true       -- [common]
opt.splitbelow = true       -- [common]
opt.wrap = false
opt.termguicolors = true

-- Display
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.updatetime = 250
opt.timeoutlen = 400
opt.mouse = "a"
opt.showmode = false        -- mode is shown in the statusline (lualine)
opt.laststatus = 3          -- one global statusline across all splits
opt.cmdheight = 0           -- hide the command line until it is used (ui2 overlays it)
opt.winborder = "rounded"   -- borders on floating windows (hover, signature, etc.)

-- Completion: native insert-mode autocompletion (0.12+), no plugin needed.
opt.autocomplete = true
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
opt.pumheight = 12

-- Clipboard: sync with the system clipboard.
-- WSL: use Windows' built-in clip.exe / PowerShell (no third-party binary; :h clipboard-wsl).
-- macOS: pbcopy/pbpaste are detected automatically.
if vim.fn.has("wsl") == 1 then
  local paste = 'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))'
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = { ["+"] = "clip.exe", ["*"] = "clip.exe" },
    paste = { ["+"] = paste, ["*"] = paste },
    cache_enabled = 0,
  }
end
-- Scheduled because provider detection can slow startup.
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)

-- Disable remote-plugin providers. Nothing in this config uses them, and each
-- would need an extra package (npm neovim, pynvim, Neovim::Ext, neovim gem).
-- Removes the vim.provider warnings in :checkhealth.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
