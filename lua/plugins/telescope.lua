return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-bibtex.nvim",
  },
  cmd = "Telescope",
  keys = {
    { "<leader>bc", "<cmd>Telescope bibtex<cr>", desc = "Search BibTeX citations" },
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      extensions = {
        bibtex = {
          context = true,
          context_fallback = true,
          search_keys = { "author", "year", "title", "label" },
        },
      },
    })
    telescope.load_extension("bibtex")
  end,
}
