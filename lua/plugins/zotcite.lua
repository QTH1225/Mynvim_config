return {
  "jalvesaq/zotcite",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("zotcite").setup({
      -- Reads ~/Zotero/zotero.sqlite directly via sqlite3.
      -- Supports Markdown, LaTeX, Typst, Quarto, etc.
      zotero_sqlite_path = vim.fn.expand("~/Zotero/zotero.sqlite"),
      filetypes = { "markdown", "tex", "plaintex", "pandoc", "rmd", "quarto", "typst" },
    })
  end,
}
