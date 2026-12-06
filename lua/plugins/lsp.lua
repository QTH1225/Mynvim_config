return {
  "neovim/nvim-lspconfig",
  lazy = false,
  dependencies = { "hrsh7th/cmp-nvim-lsp" },
  config = function()
    local is_win = vim.fn.has("win32") == 1
    local sep = is_win and "\\" or "/"
    local path_sep = is_win and ";" or ":"
    local mason_bin = vim.fn.stdpath("data") .. sep .. "mason" .. sep .. "bin"
    local stable_lua_ls = vim.fn.stdpath("data")
      .. sep
      .. "tools"
      .. sep
      .. "lua-language-server-3.18.2"
      .. sep
      .. "bin"
      .. sep
      .. (is_win and "lua-language-server.exe" or "lua-language-server")
    local mason_lua_ls = mason_bin .. sep .. (is_win and "lua-language-server.cmd" or "lua-language-server")
    local lua_ls_cmd = vim.fn.executable(stable_lua_ls) == 1 and stable_lua_ls
      or (vim.fn.executable(mason_lua_ls) == 1 and mason_lua_ls or "lua-language-server")

    if not vim.env.PATH:find(mason_bin, 1, true) then
      vim.env.PATH = mason_bin .. path_sep .. vim.env.PATH
    end

    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    vim.lsp.config("lua_ls", {
      cmd = { lua_ls_cmd },
      capabilities = capabilities,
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
      capabilities = capabilities,
      filetypes = { "tex", "plaintex", "bib" },
    })
    vim.lsp.enable("texlab")

    vim.lsp.config("marksman", {
      capabilities = capabilities,
      filetypes = { "markdown" },
    })
    vim.lsp.enable("marksman")
  end,
}
