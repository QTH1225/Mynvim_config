return {
  "neovim/nvim-lspconfig",
  lazy = false,
  dependencies = { "hrsh7th/cmp-nvim-lsp" },
  config = function()
    local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
    local stable_lua_ls = vim.fn.stdpath("data")
      .. "/tools/lua-language-server-3.18.2/bin/lua-language-server"
    local lua_ls_cmd = vim.fn.executable(stable_lua_ls) == 1
        and stable_lua_ls
      or mason_bin .. "/lua-language-server"

    if not vim.env.PATH:find(mason_bin, 1, true) then
      vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
    end

    vim.lsp.config("lua_ls", {
      cmd = { lua_ls_cmd },
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
      workspace_required = false,
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
          runtime = { version = "LuaJIT" },
          workspace = {
            checkThirdParty = false,
            library = { vim.env.VIMRUNTIME },
          },
        },
      },
    })
    vim.lsp.enable("lua_ls")

    vim.lsp.config("texlab", {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
      filetypes = { "tex", "plaintex", "bib" },
    })
    vim.lsp.enable("texlab")

    vim.lsp.config("marksman", {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
      filetypes = { "markdown" },
    })
    vim.lsp.enable("marksman")
  end,
}
