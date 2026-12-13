-- Native LSP (vim.lsp.config / vim.lsp.enable). Server defaults come from
-- nvim-lspconfig; overrides live here or in lsp/<name>.lua.
-- Install servers with :Mason (lua-language-server, basedpyright, ruff).

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
      diagnostics = { globals = { "vim" } },
    },
  },
})

vim.lsp.enable({ "lua_ls", "basedpyright", "ruff" })

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, source = "if_many" },
  float = { source = "if_many" },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    local buf = args.buf
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end

    -- Neovim already maps: K (hover), grn (rename), gra (code action),
    -- grr (references), gri (implementation), gO (symbols), <C-s> (signature, insert)
    -- Jump, then center the target line. Multiple results go to quickfix.
    local function centered(fn)
      return function()
        fn({
          on_list = function(res)
            vim.fn.setqflist({}, " ", res)
            if #res.items == 1 then
              vim.cmd("cfirst")
              vim.cmd("normal! zz")
            else
              vim.cmd("copen")
            end
          end,
        })
      end
    end
    map("gd", centered(vim.lsp.buf.definition), "Go to definition")
    map("gy", centered(vim.lsp.buf.type_definition), "Go to type definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
    map("<leader>ih", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
    end, "Toggle inlay hints")

    -- LSP completion feeds the native popup (autotrigger as you type)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    -- Ruff handles linting/formatting; let basedpyright do hover/types
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
  end,
})
