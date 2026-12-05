return {
  "lervag/vimtex",
  ft = { "tex", "plaintex", "bib" },
  init = function()
    vim.g.tex_flavor = "latex"
    vim.g.tex_conceal = "abdmg"
    vim.g.vimtex_compiler_method = "latexmk"
    vim.g.vimtex_quickfix_mode = 0
    vim.g.vimtex_view_method = "zathura_simple"
    -- The per-user Zathura entry point is a shell wrapper around the binary.
    vim.g.vimtex_view_zathura_check_libsynctex = 0
    vim.g.vimtex_syntax_conceal = { cites = 0, fancy = 0, texTabularChar = 0 }

    local group = vim.api.nvim_create_augroup("VimtexConceal", { clear = true })
    vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
      group = group,
      callback = function(ev)
        if vim.tbl_contains({ "tex", "plaintex" }, vim.bo[ev.buf].filetype) then
          for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
            vim.wo[win][0].conceallevel = 2
            vim.wo[win][0].concealcursor = ""
          end
        end
      end,
    })
  end,
}
