local api = vim.api
local namespace = api.nvim_create_namespace("cursor_line_focus")
local highlight = "CursorLineDim"
local priority = vim.hl.priorities.semantic_tokens + 10

local function blend(foreground, background, amount)
  local color = 0
  for shift = 16, 0, -8 do
    local fg = bit.band(bit.rshift(foreground, shift), 255)
    local bg = bit.band(bit.rshift(background, shift), 255)
    local channel = math.floor(bg + (fg - bg) * amount + 0.5)
    color = color + bit.lshift(channel, shift)
  end
  return color
end

local function update_highlight()
  local normal = api.nvim_get_hl(0, { name = "Normal", link = false })
  if not normal.fg or not normal.bg then
    local comment = api.nvim_get_hl(0, { name = "Comment", link = false })
    api.nvim_set_hl(0, highlight, { fg = comment.fg })
    return
  end

  api.nvim_set_hl(0, highlight, { fg = blend(normal.fg, normal.bg, 0.59) })

  local accent = api.nvim_get_hl(0, { name = "Title", link = false }).fg or normal.fg
  local themed_cursor = api.nvim_get_hl(0, { name = "CursorLine", link = false }).bg
  local cursor_background = (vim.g.colors_name == "wal" and themed_cursor) or blend(accent, normal.bg, 0.30)
  api.nvim_set_hl(0, "CursorLine", { bg = cursor_background, update = true })
  api.nvim_set_hl(0, "CursorLineNr", { bg = cursor_background, update = true })
end

local function dim_lines(buf, first, last)
  if first < last then
    api.nvim_buf_set_extmark(buf, namespace, first, 0, {
      end_row = last,
      end_col = 0,
      hl_group = highlight,
      priority = priority,
      ephemeral = true,
    })
  end
end

api.nvim_create_autocmd("ColorScheme", {
  group = api.nvim_create_augroup("CursorLineFocus", { clear = true }),
  callback = update_highlight,
})
update_highlight()

api.nvim_set_decoration_provider(namespace, {
  on_win = function(_, win, buf, top)
    if win ~= api.nvim_get_current_win() or vim.bo[buf].buftype ~= "" or not vim.wo[win].cursorline then
      return false
    end

    local cursor = api.nvim_win_get_cursor(win)[1] - 1
    dim_lines(buf, top, cursor)
    dim_lines(buf, math.max(top, cursor + 1), api.nvim_buf_line_count(buf))
    return false
  end,
})
