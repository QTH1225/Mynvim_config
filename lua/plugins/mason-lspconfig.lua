return {
  "mason-org/mason-lspconfig.nvim",
  lazy = false,
  dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
  opts = {
    ensure_installed = { "lua_ls", "texlab", "marksman" },
    automatic_enable = false,
  },
}
