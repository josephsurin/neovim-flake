{ pkgs, ... }:

/* lua */ ''
local rust_folding_group = vim.api.nvim_create_augroup("RustLspFolding", { clear = true })

vim.api.nvim_create_autocmd({ "LspAttach", "BufWinEnter", "WinEnter" }, {
  group = rust_folding_group,
  callback = function(event)
    local bufnr = event.buf
    if vim.bo[bufnr].filetype ~= "rust" then
      return
    end
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      if vim.bo[bufnr].filetype ~= "rust"
          or #vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/foldingRange" }) == 0 then
        return
      end

      for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
        local opts = vim.wo[win][0]
        if not opts.diff
            and (opts.foldmethod ~= "expr" or opts.foldexpr ~= "v:lua.vim.lsp.foldexpr()") then
          opts.foldexpr = "v:lua.vim.lsp.foldexpr()"
          opts.foldmethod = "expr"
          opts.foldlevel = 99
          opts.foldenable = true
        end
      end
    end)
  end,
})

vim.g.rustaceanvim = {
  server = {
    on_attach = default_on_attach,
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
