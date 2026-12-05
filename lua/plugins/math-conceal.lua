local filetypes = { "markdown" }

local function align_inline_math(doc)
  local typeset = doc.transforms.latex
  doc.transforms.latex = function(image, context)
    if image.ext ~= "math.tex" then
      return typeset(image, context)
    end

    local source = vim.trim(image.content)
    local node_type = context.pos.node:type()
    if node_type == "inline_formula" then
      local formula = source:match("^%$`?(.-)`?%$$") or source:match("^\\%((.-)\\%)$")
      if formula then
        -- Reserve the same height and baseline for inline expressions with and without scripts.
        image.content = ([[\begin{math}\rule[-5pt]{0pt}{16pt}%s\end{math}]]):format(formula)
        typeset(image, context)
        image.ext = "mathinline.tex"
        return
      end
    else
      local formula
      if node_type == "displayed_equation" then
        formula = source:match("^%$%$(.-)%$%$$") or source:match("^\\%[(.-)\\%]$")
      elseif node_type == "fenced_code_block" and source:match("^\\begin%s*{[pbBvV]?matrix%*?}") then
        formula = source
      end
      if formula then
        image.content = "\\[\n" .. vim.trim(formula) .. "\n\\]"
      end
    end
    typeset(image, context)
  end
end

local function keep_source_editable(placement)
  local new = placement.new
  placement.new = function(buf, src, opts)
    if opts and opts.inline and opts.type == "math" and opts.range then
      -- Conversion can finish while the cursor is already inside the formula.
      opts.on_update_pre = function(preview)
        if vim.api.nvim_get_current_buf() == buf then
          local first, last = vim.fn.line("v"), vim.fn.line(".")
          local range = preview.opts.range
          preview.hidden = range[1] <= math.max(first, last) and range[3] >= math.min(first, last)
        end
      end
    end
    return new(buf, src, opts)
  end

  local render_grid = placement.render_grid
  placement.render_grid = function(preview, location)
    if preview.hidden and preview.opts.type == "math" and preview.opts.range then
      -- An undecorated range keeps the whole source visible while it is being edited.
      local first, start, last, finish = unpack(preview.opts.range)
      preview:_render({ { row = first - 1, col = start, end_row = last - 1, end_col = finish } })
    else
      render_grid(preview, location)
    end
  end
end

return {
  "folke/snacks.nvim",
  commit = "882c996cf28183f4d63640de0b4c02ec886d01f2",
  lazy = false,
  opts = {
    image = {
      formats = {},
      doc = { enabled = false, float = false, max_width = 100 },
      convert = { magick = { mathinline = { "-density", 192, "{src}[{page}]" } } },
      math = {
        latex = {
          font_size = "normalsize",
          packages = { "amsmath", "amssymb", "amsfonts", "amscd", "mathtools", "mathrsfs" },
        },
      },
    },
  },
  config = function(_, opts)
    local snacks = require("snacks")
    snacks.setup(opts)
    align_inline_math(snacks.image.doc)
    keep_source_editable(snacks.image.placement)

    -- Only typeset formulas in these documents. Leave ordinary images and charts alone.
    vim.treesitter.query.set("markdown_inline", "images", "")
    vim.treesitter.query.set("markdown", "images", [[
      ((fenced_code_block
        (info_string (language) @lang)
        (code_fence_content) @image.content) @image
        (#eq? @lang "math")
        (#set! injection.language "latex")
        (#set! image.ext "math.tex"))
    ]])
    vim.treesitter.query.set("latex", "images", [[
      ((inline_formula) @image.content @image
        (#set! image.ext "math.tex"))
      ((displayed_equation) @image.content @image
        (#set! image.ext "math.tex"))
      ((math_environment) @image.content @image
        (#set! image.ext "math.tex")
        (#not-has-ancestor? @image "displayed_equation" "math_environment"))
    ]])

    local group = vim.api.nvim_create_augroup("MathPreview", { clear = true })
    local function set_color()
      vim.api.nvim_set_hl(0, "SnacksImageMath", { link = "CursorLineDim" })
    end
    set_color()
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_color })

    local function attach(buf)
      local terminal = snacks.image.terminal
      terminal.detect(function()
        if not vim.api.nvim_buf_is_valid(buf)
          or not vim.tbl_contains(filetypes, vim.bo[buf].filetype)
          or not terminal.env().placeholders
        then
          return
        end
        local windows = vim.fn.win_findbuf(buf)
        if #windows == 0 then
          return
        end
        for _, win in ipairs(windows) do
          vim.wo[win][0].conceallevel = 3
          vim.wo[win][0].concealcursor = ""
        end
        if not vim.b[buf].math_preview_attached then
          vim.b[buf].math_preview_attached = true
          local preview = snacks.image.inline.new(buf)
          vim.api.nvim_create_autocmd({ "CursorMovedI", "WinEnter" }, {
            group = group,
            buffer = buf,
            callback = function()
              preview:conceal()
            end,
          })
        end
      end)
    end
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = filetypes,
      callback = function(ev)
        attach(ev.buf)
      end,
    })
    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = group,
      callback = function(ev)
        if vim.tbl_contains(filetypes, vim.bo[ev.buf].filetype) then
          attach(ev.buf)
        end
      end,
    })
  end,
}
