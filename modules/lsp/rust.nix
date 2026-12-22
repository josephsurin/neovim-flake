{ pkgs, ... }:

/* lua */ ''
local rust_folding_group = vim.api.nvim_create_augroup("RustLspFolding", { clear = true })

vim.g.rustaceanvim = {
  server = {
    on_attach = function(client, bufnr)
      default_on_attach(client, bufnr)
      if not client:supports_method("textDocument/foldingRange") then
        return
      end

      local function enable_folding(win)
        local opts = vim.wo[win][0]
        if opts.diff or opts.foldexpr == "v:lua.vim.lsp.foldexpr()" then
          return
        end
        opts.foldmethod = "expr"
        opts.foldexpr = "v:lua.vim.lsp.foldexpr()"
        opts.foldlevel = 99
        opts.foldenable = true
      end

      for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
        enable_folding(win)
      end
      vim.api.nvim_clear_autocmds({ group = rust_folding_group, buffer = bufnr })
      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = rust_folding_group,
        buffer = bufnr,
        callback = function()
          enable_folding(vim.api.nvim_get_current_win())
        end,
      })
    end,
    cmd = function()
      if vim.fn.executable("rustup") == 1 then
        local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
        local result = vim.system({ "rustup", "which", "rust-analyzer" }, { cwd = dir, text = true }):wait()
        if result.code == 0 then
          return { vim.trim(result.stdout) }
        end
      end
      return { "${pkgs.rust-analyzer}/bin/rust-analyzer" }
    end,
    default_settings = {
      ["rust-analyzer"] = {
        experimental = {
          -- procAttrMacros = true,
        },
        lru = {capacity = 32}, -- decrease memory usage
      },
    }
  },
}

require('crates').setup()
''
