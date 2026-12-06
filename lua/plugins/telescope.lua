return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-bibtex.nvim",
  },
  cmd = "Telescope",
  keys = {
    { "<leader>bc", "<cmd>Telescope bibtex<cr>", desc = "Search BibTeX citations" },
    { "<leader>ft", "<cmd>Telescope colorscheme<cr>", desc = "Switch colorscheme (live preview)" },
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      pickers = {
        colorscheme = {
          enable_preview = true,
        },
      },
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
