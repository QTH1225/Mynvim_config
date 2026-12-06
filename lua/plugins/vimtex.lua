return {
  "lervag/vimtex",
  ft = { "tex", "plaintex", "bib" },
  init = function()
    vim.g.tex_flavor = "latex"
    vim.g.tex_conceal = "abdmg"
    vim.g.vimtex_compiler_method = "latexmk"
    vim.g.vimtex_quickfix_mode = 0
    if vim.fn.has("win32") == 1 then
      local sumatra_candidates = {
        vim.fn.exepath("SumatraPDF.exe"),
        "D:/001Softwares/A99Tools/SumatraPDF/SumatraPDF.exe",
        vim.fn.expand("$LOCALAPPDATA/SumatraPDF/SumatraPDF.exe"),
        "C:/Program Files/SumatraPDF/SumatraPDF.exe",
      }
      local viewer = "SumatraPDF.exe"
      for _, candidate in ipairs(sumatra_candidates) do
        if candidate ~= "" and vim.fn.executable(candidate) == 1 then
          viewer = candidate
          break
        end
      end
      vim.g.vimtex_view_method = "general"
      vim.g.vimtex_view_general_viewer = viewer
      vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"
    elseif vim.fn.executable("zathura") == 1 then
      vim.g.vimtex_view_method = "zathura_simple"
      -- The per-user Zathura entry point is a shell wrapper around the binary.
      vim.g.vimtex_view_zathura_check_libsynctex = 0
    else
      vim.g.vimtex_view_method = "general"
    end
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
