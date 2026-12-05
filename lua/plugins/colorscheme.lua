-- Pywal's base16-nord palette, used by Gilles Castel's published Vim setup.
local palette = {
  [0] = "#2e3440", "#88c0d0", "#bf616a", "#5e81ac", "#ebcb8b", "#a3be8c", "#d08770", "#e5e9f0",
  "#4c566a", "#88c0d0", "#bf616a", "#5e81ac", "#ebcb8b", "#a3be8c", "#d08770", "#8fbcbb",
}

local function apply_truecolor()
  for name, highlight in pairs(vim.api.nvim_get_hl(0, { link = true })) do
    local fg, bg = palette[highlight.ctermfg], palette[highlight.ctermbg]
    if not highlight.link and (fg or bg) then
      local rgb = vim.tbl_extend("force", highlight.cterm or {}, { fg = fg, bg = bg })
      vim.api.nvim_set_hl(0, name, rgb)
    end
  end

  -- Keep the same palette in terminals launched from Neovim.
  for index, color in pairs(palette) do
    vim.g["terminal_color_" .. index] = color
  end

  vim.api.nvim_set_hl(0, "Normal", { fg = palette[7], bg = palette[0] })
  vim.api.nvim_set_hl(0, "CursorLine", { bg = palette[8] })
  vim.api.nvim_set_hl(0, "CursorLineNr", { fg = palette[7], bg = palette[8], bold = true })
  vim.api.nvim_set_hl(0, "Conceal", { fg = palette[7] })
end

return {
  "dylanaraps/wal",
  commit = "a9ec79d7b7ed1ad6c5c6fa5196140e553a5c13f6",
  lazy = false,
  priority = 1000,
  config = function()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("WalTruecolor", { clear = true }),
      pattern = "wal",
      callback = apply_truecolor,
    })
    vim.cmd.colorscheme("wal")
  end,
}
