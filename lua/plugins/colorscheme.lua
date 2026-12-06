return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  opts = {
    flavour = "mocha",
    color_overrides = {
      mocha = {
        base = "#000000",
        mantle = "#000000",
        crust = "#000000",
      },
    },
    custom_highlights = function()
      return {
        Normal = { bg = "#000000" },
        NormalNC = { bg = "#000000" },
        NormalFloat = { bg = "#000000" },
        SignColumn = { bg = "#000000" },
        NvimTreeNormal = { bg = "#000000" },
        NvimTreeNormalNC = { bg = "#000000" },
        WinSeparator = { fg = "#262626", bg = "#000000" },
        NvimTreeWinSeparator = { fg = "#262626", bg = "#000000" },
      }
    end,
    integrations = {
      cmp = true,
      gitsigns = true,
      mason = true,
      nvimtree = true,
      rainbow_delimiters = true,
      snacks = true,
      telescope = { enabled = true },
      treesitter = true,
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin-mocha")
  end,
}
