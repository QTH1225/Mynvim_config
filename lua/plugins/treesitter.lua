local languages = {
  "vim", "vimdoc", "bash", "c", "cpp", "javascript", "json", "lua",
  "python", "typescript", "tsx", "css", "rust", "latex", "markdown", "markdown_inline", "yaml",
}

local filetypes = {
  "vim", "help", "bash", "sh", "c", "cpp", "javascript", "javascriptreact",
  "json", "jsonc", "lua", "python", "typescript", "typescriptreact", "tsx",
  "css", "rust", "markdown",
  "tex", "plaintex", "bib",
}

return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    vim.api.nvim_create_user_command("TSInstallTutorial", function()
      require("nvim-treesitter").install(languages)
    end, { desc = "Install parsers used by this config" })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = filetypes,
      callback = function(args)
        local is_tex = args.match == "tex" or args.match == "plaintex"
        local lang = is_tex and "latex" or vim.treesitter.language.get_lang(args.match) or args.match
        if pcall(vim.treesitter.start, args.buf, lang) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        if is_tex then
          -- VimTeX needs Vim syntax enabled to provide its conceal rules.
          vim.bo[args.buf].syntax = "tex"
        end
      end,
    })
  end,
}
