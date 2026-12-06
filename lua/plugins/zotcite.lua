return {
  "jalvesaq/zotcite",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    local python_cmd
    if vim.fn.has("win32") == 1 then
      python_cmd = vim.fn.executable("python") == 1 and "python" or "python3"
    else
      python_cmd = vim.fn.executable("python3") == 1 and "python3" or "python"
    end

    require("zotcite").setup({
      -- Reads ~/Zotero/zotero.sqlite directly via sqlite3.
      -- Supports Markdown, LaTeX, Typst, Quarto, etc.
      zotero_sqlite_path = vim.fn.expand("~/Zotero/zotero.sqlite"),
      python_path = python_cmd,
      filetypes = { "markdown", "tex", "plaintex", "pandoc", "rmd", "quarto", "typst" },
    })
  end,
}
