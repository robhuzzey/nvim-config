return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            { "K", false },
            { "gK", vim.lsp.buf.hover, desc = "Hover" },
          },
        },
      },
    },
  },
}
