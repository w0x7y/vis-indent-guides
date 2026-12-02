-- vis-indent-guides: a line at each indent level, like indent-blankline.nvim.
-- Draws a glyph with win:text_pos or shades the cell on stock vis.
local ui = vis.ui

local function define_style(win, id, spec)
  if ui.style_define then
    return ui:style_define(id, spec)
  end
  return win:style_define(id, spec)
end

local M = {}

M.char = "│"
M.style = "dim" -- the theme sets a color
M.background = nil -- stock vis: cell color, defaults to M.style's back/fore or "#404040"
M.opacity = 0.35 -- stock vis: how much of the color a shaded cell keeps over M.base, 0 to 1
M.base = nil -- stock vis: editor background to fade into, as #rrggbb (the theme sets it)
M.scan = 100 -- how far a blank line looks up and down for its neighbors' indent

local STYLE = ui.style_push and ui:style_push() or 61

local function hex(s)
  return type(s) == "string" and s:match("^#%x%x%x%x%x%x$") ~= nil
end

local function mix(a, b, t)
  local out = "#"
  for i = 2, 6, 2 do
    local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
    out = out .. string.format("%02x", math.floor(x + (y - x) * t + 0.5))
  end
  return out
end

-- A line's width in cells, tabs to the next stop, to follow wrapped lines
local function width(line, tabwidth)
  local col = 0
  for char in line:gmatch("[%z\1-\127\192-\255][\128-\191]*") do
    col = char == "\t" and col + tabwidth - col % tabwidth or col + 1
  end
  return col
end

-- The cells a line's leading whitespace takes, nil for a blank line
local function indent(line, tabwidth)
  if not line:find("[^ \t\r]") then
    return nil
  end
  return width(line:match("^[ \t]*"), tabwidth)
end

-- A blank line takes the smaller indent of the lines around it, so guides end with their block
local function blank_indent(lines, count, n, tabwidth)
  local function near(step)
    for i = n + step, n + step * M.scan, step do
      if i < 1 or i > count then
        return 0
      end
      local ind = indent(lines[i], tabwidth)
      if ind then
        return ind
      end
    end
    return 0
  end
  return math.min(near(-1), near(1))
end

local function draw(win)
  local viewport = win.viewport
  local vw = viewport.width
  local sidebar = win.width - vw
  local tabwidth = math.max(1, win.options.tabwidth or 8)
  local lines = win.file.lines
  local count = #lines
  local text_pos = win.text_pos
  local style = M.style
  if not text_pos then
    local opacity = math.max(0, math.min(1, M.opacity))
    if opacity == 0 then
      return
    end
    local color = M.background or style:match("back:([^,]+)") or style:match("fore:([^,]+)") or "#404040"
    local base = M.base
      or (vis.lexers and type(vis.lexers.STYLE_DEFAULT) == "string" and vis.lexers.STYLE_DEFAULT:match("back:(#%x%x%x%x%x%x)"))
    if hex(color) and hex(base) then
      color = mix(base, color, opacity)
    end
    style = "back:" .. color
  end
  define_style(win, STYLE, style)
  local row = 0
  for n = viewport.lines.start, math.min(viewport.lines.finish, count) do
    if row >= viewport.height then
      break
    end
    local line = lines[n] or ""
    local ind = indent(line, tabwidth) or blank_indent(lines, count, n, tabwidth)
    for col = 0, math.min(ind, vw) - 1, tabwidth do
      if text_pos then
        text_pos(win, STYLE, sidebar + col, row, M.char)
      else
        win:style_pos(STYLE, sidebar + col, row)
      end
    end
    row = row + 1 + math.floor(width(line, tabwidth) / vw)
  end
end

vis.events.subscribe(vis.events.UI_DRAW, function()
  for win in vis:windows() do
    if win.viewport.width > 0 then
      draw(win)
    end
  end
end)

return M
