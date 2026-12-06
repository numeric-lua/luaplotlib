--
-- Grid subplots built as independent figure axes embedded in a parent SVG.
--
-- This keeps the existing single-axes renderer unchanged: each cell is a
-- full Figure, and the parent composes the child SVGs into a grid.
--
local Figure = require("luaplotlib.figure")
local util = require("luaplotlib.util")

local SubplotFigure = {}
SubplotFigure.__index = SubplotFigure

local DEFAULT_WIDTH = 900
local DEFAULT_HEIGHT = 600
local DEFAULT_GAP = 14
local DEFAULT_MARGIN = 10
local TITLE_SPACE = 42

local function check_count(value, name)
  if type(value) ~= "number" or value % 1 ~= 0 or value < 1 then
    util.fail(name .. " must be a positive integer", 3)
  end
  return value
end

function SubplotFigure.new(rows, cols, opts)
  opts = util.check_options(opts, {
    width = true, height = true, dpi = true, title = true,
    gap = true, margin = true, wspace = true, hspace = true,
    left = true, right = true, top = true, bottom = true,
    xscale = true, yscale = true,
    sharex = true, sharey = true, width_ratios = true, height_ratios = true,
  }, "subplots")

  rows = check_count(rows, "subplots rows")
  cols = check_count(cols, "subplots cols")

  local width = opts.width or DEFAULT_WIDTH
  local height = opts.height or DEFAULT_HEIGHT
  local dpi = opts.dpi or 100
  local gap = opts.gap or DEFAULT_GAP
  local margin = opts.margin or DEFAULT_MARGIN
  if type(width) ~= "number" or width < 1 then
    util.fail("subplots width must be positive", 3)
  end
  if type(height) ~= "number" or height < 1 then
    util.fail("subplots height must be positive", 3)
  end
  if type(dpi) ~= "number" or dpi < 1 then
    util.fail("subplots dpi must be positive", 3)
  end
  if type(gap) ~= "number" or gap < 0 then
    util.fail("subplots gap must be non-negative", 3)
  end
  if type(margin) ~= "number" or margin < 0 then
    util.fail("subplots margin must be non-negative", 3)
  end
  local wspace = opts.wspace or 0
  local hspace = opts.hspace or 0
  local left = opts.left or margin
  local right = opts.right or margin
  local top_margin = opts.top or margin
  local bottom = opts.bottom or margin
  for name, value in pairs({ wspace = wspace, hspace = hspace, left = left,
      right = right, top = top_margin, bottom = bottom }) do
    if type(value) ~= "number" or value < 0 then
      util.fail("subplots " .. name .. " must be non-negative", 3)
    end
  end

  local title = opts.title
  if title ~= nil then util.check_string(title, "subplots title", true) end
  local top = top_margin + (title ~= nil and TITLE_SPACE or 0)
  local function ratios(name, count)
    local list = opts[name]
    if list == nil then
      list = {}
      for index = 1, count do list[index] = 1 end
    end
    if type(list) ~= "table" or #list ~= count then
      util.fail("subplots " .. name .. " must have one entry per row/column", 3)
    end
    local total = 0
    for index = 1, count do
      if type(list[index]) ~= "number" or list[index] <= 0 then
        util.fail("subplots " .. name .. " must be positive", 3)
      end
      total = total + list[index]
    end
    return list, total
  end
  local col_ratios, col_total = ratios("width_ratios", cols)
  local row_ratios, row_total = ratios("height_ratios", rows)
  local hstep = gap + wspace
  local vstep = gap + hspace
  local available_width = width - left - right - (cols - 1) * hstep
  local available_height = height - top - bottom - (rows - 1) * vstep
  local col_widths, x_positions = {}, {}
  local x = left
  for col = 1, cols do
    col_widths[col] = available_width * col_ratios[col] / col_total
    x_positions[col] = x
    x = x + col_widths[col] + hstep
  end
  local row_heights, y_positions = {}, {}
  local y = top
  for row = 1, rows do
    row_heights[row] = available_height * row_ratios[row] / row_total
    y_positions[row] = y
    y = y + row_heights[row] + vstep
  end
  for row = 1, rows do
    for col = 1, cols do
      if col_widths[col] < 40 or row_heights[row] < 40 then
        util.fail("subplots canvas is too small for the requested grid", 3)
      end
    end
  end

  local axes = {}
  for row = 1, rows do
    axes[row] = {}
    for col = 1, cols do
      axes[row][col] = Figure.new({
        width = col_widths[col], height = row_heights[row], dpi = dpi,
        xscale = opts.xscale, yscale = opts.yscale,
      })
    end
  end

  return setmetatable({
    width = width, height = height, dpi = dpi,
    rows = rows, cols = cols,
    axes = axes,
    _title = title,
    _title_loc = "center",
    _title_fontsize = 20,
    _title_color = "#222222",
    _title_fontweight = "normal",
    _title_fontstyle = "normal",
    _title_alpha = 1,
    _xlabel = nil, _ylabel = nil,
    _xlabel_fontsize = 13, _ylabel_fontsize = 13,
    _xlabel_color = "#222222", _ylabel_color = "#222222",
    _xlabel_fontweight = "normal", _ylabel_fontweight = "normal",
    _xlabel_fontstyle = "normal", _ylabel_fontstyle = "normal",
    _xlabel_alpha = 1, _ylabel_alpha = 1,
    _gap = gap, _margin = margin, _top = top,
    _wspace = wspace, _hspace = hspace,
    _left = left, _right = right, _bottom = bottom,
    _cell_width = col_widths[1], _cell_height = row_heights[1],
    _x_positions = x_positions, _y_positions = y_positions,
    _col_widths = col_widths, _row_heights = row_heights,
    _facecolor = "#ffffff", _sharex = opts.sharex == true,
    _sharey = opts.sharey == true,
  }, SubplotFigure)
end

function SubplotFigure:title(text, opts)
  if text ~= nil then util.check_string(text, "subplots title", false) end
  local loc = self._title_loc or "center"
  local fontsize = self._title_fontsize or 20
  local color = self._title_color or "#222222"
  local fontweight = self._title_fontweight or "normal"
  local fontstyle = self._title_fontstyle or "normal"
  local alpha = self._title_alpha or 1
  if opts ~= nil then
    opts = util.check_options(opts,
      { loc = true, fontsize = true, color = true, fontweight = true,
        fontstyle = true, alpha = true },
      "subplots title")
    if opts.loc ~= nil then
      if opts.loc ~= "left" and opts.loc ~= "center" and
          opts.loc ~= "right" then
        error("luaplotlib: subplots title loc must be left, center, or right",
          3)
      end
      loc = opts.loc
    end
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize,
        "subplots title fontsize", 0.1)
    end
    if opts.color ~= nil then
      color = util.check_color(opts.color, "subplots title color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        error("luaplotlib: subplots title fontweight must be normal or bold",
          3)
      end
      fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        error("luaplotlib: subplots title fontstyle must be normal or italic",
          3)
      end
      fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      alpha = util.check_alpha(opts.alpha, "subplots title alpha")
    end
  end
  self._title = text
  self._title_loc = loc
  self._title_fontsize = fontsize
  self._title_color = color
  self._title_fontweight = fontweight
  self._title_fontstyle = fontstyle
  self._title_alpha = alpha
  return self
end

SubplotFigure.suptitle = SubplotFigure.title

local function subplot_label(self, axis, text, opts)
  if text ~= nil then
    util.check_string(text, "subplots " .. axis .. "label", false)
  end
  local prefix = "_" .. axis .. "label"
  local pad = self[prefix .. "_pad"] or 4
  local fontsize = self[prefix .. "_fontsize"] or 13
  local color = self[prefix .. "_color"] or "#222222"
  local fontweight = self[prefix .. "_fontweight"] or "normal"
  local fontstyle = self[prefix .. "_fontstyle"] or "normal"
  local alpha = self[prefix .. "_alpha"] or 1
  if opts ~= nil then
    opts = util.check_options(opts,
      { labelpad = true, fontsize = true, color = true,
        fontweight = true, fontstyle = true, alpha = true },
      "subplots " .. axis .. "label")
    if opts.labelpad ~= nil then
      pad = util.check_number(opts.labelpad,
        "subplots " .. axis .. "label labelpad", 0)
    end
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize,
        "subplots " .. axis .. "label fontsize", 0.1)
    end
    if opts.color ~= nil then
      color = util.check_color(opts.color,
        "subplots " .. axis .. "label color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        error("luaplotlib: subplots " .. axis ..
          "label fontweight must be normal or bold", 3)
      end
      fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        error("luaplotlib: subplots " .. axis ..
          "label fontstyle must be normal or italic", 3)
      end
      fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      alpha = util.check_alpha(opts.alpha,
        "subplots " .. axis .. "label alpha")
    end
  end
  self[prefix] = text
  self[prefix .. "_pad"] = pad
  self[prefix .. "_fontsize"] = fontsize
  self[prefix .. "_color"] = color
  self[prefix .. "_fontweight"] = fontweight
  self[prefix .. "_fontstyle"] = fontstyle
  self[prefix .. "_alpha"] = alpha
  return self
end

function SubplotFigure:xlabel(text, opts)
  return subplot_label(self, "x", text, opts)
end

function SubplotFigure:ylabel(text, opts)
  return subplot_label(self, "y", text, opts)
end

function SubplotFigure:axis_label_style(opts)
  opts = util.check_options(opts, {
    fontsize = true, color = true, fontweight = true,
    fontstyle = true, alpha = true,
  }, "subplots axis_label_style")
  local fontsize = self._xlabel_fontsize or 13
  if opts.fontsize ~= nil then
    fontsize = util.check_number(opts.fontsize,
      "subplots axis_label_style fontsize", 0.1)
  end
  local color = self._xlabel_color or "#222222"
  if opts.color ~= nil then
    color = util.check_color(opts.color,
      "subplots axis_label_style color")
  end
  local fontweight = self._xlabel_fontweight or "normal"
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      error("luaplotlib: subplots axis_label_style fontweight must be normal or bold", 3)
    end
    fontweight = opts.fontweight
  end
  local fontstyle = self._xlabel_fontstyle or "normal"
  if opts.fontstyle ~= nil then
    if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
      error("luaplotlib: subplots axis_label_style fontstyle must be normal or italic", 3)
    end
    fontstyle = opts.fontstyle
  end
  local alpha = self._xlabel_alpha or 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha,
      "subplots axis_label_style alpha")
  end
  for _, axis in ipairs({ "x", "y" }) do
    local prefix = "_" .. axis .. "label"
    self[prefix .. "_fontsize"] = fontsize
    self[prefix .. "_color"] = color
    self[prefix .. "_fontweight"] = fontweight
    self[prefix .. "_fontstyle"] = fontstyle
    self[prefix .. "_alpha"] = alpha
  end
  return self
end

function SubplotFigure:grid(enabled, opts)
  for row = 1, self.rows do
    for col = 1, self.cols do self.axes[row][col]:grid(enabled, opts) end
  end
  return self
end

function SubplotFigure:facecolor(color)
  self._facecolor = util.check_color(color, "subplots facecolor")
  for row = 1, self.rows do
    for col = 1, self.cols do self.axes[row][col]:facecolor(color) end
  end
  return self
end

function SubplotFigure:plot(...)
  self.axes[1][1]:plot(...)
  return self
end

function SubplotFigure:scatter(...)
  self.axes[1][1]:scatter(...)
  return self
end

function SubplotFigure:axes_at(row, col)
  row = check_count(row, "subplot row")
  col = check_count(col, "subplot column")
  if row > self.rows or col > self.cols then
    util.fail("subplot index is outside the grid", 3)
  end
  return self.axes[row][col]
end

-- Align the x/y limits of a row or column explicitly.  This is opt-in because
-- the individual figures infer limits independently.
function SubplotFigure:share_limits(axis, index)
  axis = axis or "x"
  if axis ~= "x" and axis ~= "y" then
    util.fail("share_limits axis must be 'x' or 'y'", 3)
  end
  local values = {}
  local function collect(figure)
    local limit = axis == "x" and figure._xlim or figure._ylim
    if limit ~= nil then values[#values + 1] = limit end
  end
  if index ~= nil then
    index = check_count(index, "share_limits index")
    for row = 1, self.rows do
      if axis == "x" then collect(self.axes[row][index])
      else collect(self.axes[index][row]) end
    end
  else
    for row = 1, self.rows do
      for col = 1, self.cols do collect(self.axes[row][col]) end
    end
  end
  if #values == 0 then return self end
  local lo, hi = values[1][1], values[1][2]
  for _, limit in ipairs(values) do
    lo = math.min(lo, limit[1])
    hi = math.max(hi, limit[2])
  end
  for row = 1, self.rows do
    for col = 1, self.cols do
      if index == nil or (axis == "x" and col == index) or
          (axis == "y" and row == index) then
        local figure = self.axes[row][col]
        if axis == "x" then figure._xlim = { lo, hi }
        else figure._ylim = { lo, hi } end
      end
    end
  end
  return self
end

local function apply_shared_limits(self)
  if not self._sharex and not self._sharey then return end
  local render = require("luaplotlib.render")
  local xmin, xmax, ymin, ymax
  for row = 1, self.rows do
    for col = 1, self.cols do
      local child = self.axes[row][col]
      local extents = render.data_extents(child, child._xscale or "linear",
        child._yscale or "linear")
      if extents ~= nil then
        if self._sharex and extents.has_x then
          if xmin == nil or extents.min_x < xmin then xmin = extents.min_x end
          if xmax == nil or extents.max_x > xmax then xmax = extents.max_x end
        end
        if self._sharey and extents.has_y then
          if ymin == nil or extents.min_y < ymin then ymin = extents.min_y end
          if ymax == nil or extents.max_y > ymax then ymax = extents.max_y end
        end
      end
    end
  end
  for row = 1, self.rows do
    for col = 1, self.cols do
      local child = self.axes[row][col]
      if xmin ~= nil and xmin < xmax and child._xlim == nil then
        child._xlim = { xmin, xmax }
      end
      if ymin ~= nil and ymin < ymax and child._ylim == nil then
        child._ylim = { ymin, ymax }
      end
    end
  end
end

function SubplotFigure:to_svg()
  apply_shared_limits(self)
  local buffers = {}
  buffers[#buffers + 1] = '<?xml version="1.0" encoding="UTF-8"?>'
  buffers[#buffers + 1] = string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" ' ..
    'viewBox="0 0 %s %s" version="1.1" data-dpi="%s" data-subplots="%dx%d">',
    util.fmt(self.width), util.fmt(self.height), util.fmt(self.width),
    util.fmt(self.height), util.fmt(self.dpi), self.rows, self.cols)
  buffers[#buffers + 1] = string.format(
    ' <rect class="figure-background" width="%s" height="%s" fill="%s"/>',
    util.fmt(self.width), util.fmt(self.height), self._facecolor or "#ffffff")
  if self._title ~= nil then
    local title_x, title_anchor = self.width / 2, "middle"
    if self._title_loc == "left" then
      title_x, title_anchor = self._margin, "start"
    elseif self._title_loc == "right" then
      title_x, title_anchor = self.width - self._margin, "end"
    end
    local weight = self._title_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (self._title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', self._title_fontstyle) or ""
    local alpha_attr = (self._title_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(self._title_alpha)) or ""
    buffers[#buffers + 1] = string.format(
      ' <text class="suptitle" x="%s" y="%s" font-size="%s" fill="%s"' ..
      ' text-anchor="%s"%s%s%s>%s</text>', util.fmt(title_x),
      util.fmt(self._margin + 26), util.fmt(self._title_fontsize or 20),
      self._title_color or "#222222", title_anchor, weight_attr, style_attr,
      alpha_attr, util.escape_xml(self._title))
  end
  for row = 1, self.rows do
    for col = 1, self.cols do
      local x = self._x_positions[col]
      local y = self._y_positions[row]
      local child = self.axes[row][col]:to_svg()
      child = child:gsub("^<%?xml[^>]*%>%s*", "")
      buffers[#buffers + 1] = string.format(
        ' <g class="subplot" data-row="%d" data-col="%d" ' ..
        'transform="translate(%s %s)">', row, col, util.fmt(x), util.fmt(y))
      buffers[#buffers + 1] = child
      buffers[#buffers + 1] = ' </g>'
    end
  end
  if self._xlabel ~= nil then
    local weight = self._xlabel_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (self._xlabel_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', self._xlabel_fontstyle) or ""
    local alpha_attr = (self._xlabel_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(self._xlabel_alpha)) or ""
    buffers[#buffers + 1] = string.format(
      ' <text class="subplots-xlabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s%s%s>%s</text>',
      util.fmt(self.width / 2),
      util.fmt(self.height - (self._xlabel_pad or 4) - 3),
      util.fmt(self._xlabel_fontsize or 13),
      self._xlabel_color or "#222222", weight_attr, style_attr, alpha_attr,
      util.escape_xml(self._xlabel))
  end
  if self._ylabel ~= nil then
    local weight = self._ylabel_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (self._ylabel_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', self._ylabel_fontstyle) or ""
    local alpha_attr = (self._ylabel_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(self._ylabel_alpha)) or ""
    local x = math.max(10, (self._left or 0) / 2) +
      (self._ylabel_pad or 4) - 4
    local y = self.height / 2
    buffers[#buffers + 1] = string.format(
      ' <text class="subplots-ylabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle" transform="rotate(-90 %s %s)"%s%s%s>%s</text>',
      util.fmt(x), util.fmt(y), util.fmt(self._ylabel_fontsize or 13),
      self._ylabel_color or "#222222", util.fmt(x), util.fmt(y),
      weight_attr, style_attr, alpha_attr, util.escape_xml(self._ylabel))
  end
  buffers[#buffers + 1] = '</svg>'
  return table.concat(buffers, "\n") .. "\n"
end

function SubplotFigure:save_png(path)
  return require("luaplotlib.export").png(self:to_svg(), path)
end

function SubplotFigure:save_pdf(path)
  return require("luaplotlib.export").pdf(self:to_svg(), path)
end

function SubplotFigure:savefig(path)
  util.check_string(path, "savefig path", false)
  local lower = path:lower()
  if lower:sub(-4) == ".png" then return self:save_png(path) end
  if lower:sub(-4) == ".pdf" then return self:save_pdf(path) end
  if lower:sub(-4) ~= ".svg" then
    util.fail("savefig supports .svg, .png, and .pdf paths", 3)
  end
  local svg = self:to_svg()
  local handle, err = io.open(path, "wb")
  if handle == nil then
    util.fail("could not open " .. string.format("%q", path) .. ": " ..
      tostring(err), 3)
  end
  local ok, write_err = handle:write(svg)
  local closed, close_err = handle:close()
  if not ok then util.fail("could not write SVG: " .. tostring(write_err), 3) end
  if not closed then util.fail("could not close SVG: " .. tostring(close_err), 3) end
  return path
end

function SubplotFigure:to_scene()
  local axes = {}
  for row = 1, self.rows do
    for col = 1, self.cols do
      axes[#axes + 1] = {
        row = row, col = col, scene = self.axes[row][col]:to_scene(),
      }
    end
  end
  return {
    version = 1, type = "luaplotlib.subplots", width = self.width,
    height = self.height, dpi = self.dpi, title = self._title,
    title_align = self._title_loc or "center",
    title_fontsize = self._title_fontsize or 20,
    title_color = self._title_color or "#222222",
    title_fontweight = self._title_fontweight or "normal",
    title_fontstyle = self._title_fontstyle or "normal",
    title_alpha = self._title_alpha or 1,
    xlabel = self._xlabel, ylabel = self._ylabel,
    xlabel_fontsize = self._xlabel_fontsize or 13,
    ylabel_fontsize = self._ylabel_fontsize or 13,
    xlabel_color = self._xlabel_color or "#222222",
    ylabel_color = self._ylabel_color or "#222222",
    xlabel_fontweight = self._xlabel_fontweight or "normal",
    ylabel_fontweight = self._ylabel_fontweight or "normal",
    xlabel_fontstyle = self._xlabel_fontstyle or "normal",
    ylabel_fontstyle = self._ylabel_fontstyle or "normal",
    xlabel_alpha = self._xlabel_alpha or 1,
    ylabel_alpha = self._ylabel_alpha or 1,
    wspace = self._wspace or 0, hspace = self._hspace or 0,
    left = self._left or 0, right = self._right or 0,
    top = self._top or 0, bottom = self._bottom or 0, axes = axes,
  }
end

return SubplotFigure
