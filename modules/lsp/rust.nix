{ pkgs, ... }:

/* lua */ ''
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