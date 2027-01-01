-- Polar axes and series rendering for the SVG backend.
--
-- A figure enters polar mode through `fig:polar` or `plt.polar`.  Polar
-- figures use their own renderer instead of the Cartesian one: the axes are a
-- circle, the grid is made of concentric circles and angular spokes, and the
-- theta tick labels sit outside the circle.
--
-- Data theta values are radians.  The renderer converts each (theta, r) point
-- with
--
--   x = cx + scale * r * cos(theta_display)
--   y = cy - scale * r * sin(theta_display)
--
-- where theta_display accounts for the configured zero location and direction.
-- Negative r values therefore plot on the opposite side of the origin, which
-- matches matplotlib's polar convention.

local colors = require("luaplotlib.colors")
local markers = require("luaplotlib.markers")
local text = require("luaplotlib.text")
local ticks = require("luaplotlib.ticks")
local util = require("luaplotlib.util")

local M = {}

local DEGREE = "\194\176" -- UTF-8 degree sign
local GRID_COLOR = "#d9d9d9"
local AXIS_COLOR = "#333333"
local TEXT_COLOR = "#222222"

local HATCH_PATTERNS = {
  ["/"] = { transform = "rotate(45)", body = '<line x1="0" y1="0" x2="0" y2="6" stroke="#333" stroke-width="1"/>' },
  ["\\"] = { transform = "rotate(-45)", body = '<line x1="0" y1="0" x2="0" y2="6" stroke="#333" stroke-width="1"/>' },
  ["|"] = { body = '<line x1="0" y1="0" x2="0" y2="6" stroke="#333" stroke-width="1"/>' },
  ["-"] = { body = '<line x1="0" y1="3" x2="6" y2="3" stroke="#333" stroke-width="1"/>' },
  ["+"] = { body = '<line x1="0" y1="3" x2="6" y2="3" stroke="#333" stroke-width="1"/><line x1="3" y1="0" x2="3" y2="6" stroke="#333" stroke-width="1"/>' },
  x = { body = '<path d="M0,0 L6,6 M6,0 L0,6" stroke="#333" stroke-width="1"/>' },
  ["."] = { body = '<circle cx="3" cy="3" r="1" fill="#333"/>' },
  o = { body = '<circle cx="3" cy="3" r="2" fill="none" stroke="#333" stroke-width="1"/>' },
}

local function hatch_id(hatch, color)
  local token = hatch:gsub(".", function(character)
    return string.format("%02x", string.byte(character))
  end)
  return "polar-hatch-" .. token .. "-" .. color:gsub("[^%w]", "")
end

local FONT_FAMILY = "Helvetica, Arial, sans-serif"

local DEFAULT_THETA_DEGREES = { 0, 45, 90, 135, 180, 225, 270, 315 }

local ZERO_OFFSETS = {
  E = 0,
  N = math.pi / 2,
  W = math.pi,
  S = -math.pi / 2,
}

local DIRECTIONS = {
  counterclockwise = 1,
  ccw = 1,
  clockwise = -1,
  cw = -1,
}

local CONFIG_OPTIONS = {
  theta_zero = true,
  theta_direction = true,
  rmax = true,
  thetagrids = true,
  thetagrid_labels = true,
  rgrids = true,
  rgrid_labels = true,
}

local function fail(message)
  util.fail(message, 3)
end

-- Fresh polar state, attached to a Figure as `_polar`.
function M.new_state()
  return {
    series = {},
    heatmaps = {},
    contours = {},
    annotations = {},
    theta_zero = 0,
    theta_direction = 1,
    rmax = nil,
    thetagrids = nil,
    thetagrid_labels = nil,
    rgrids = nil,
    rgrid_labels = nil,
  }
end

function M.ensure(figure)
  if figure._polar == nil then
    figure._polar = M.new_state()
  end
  return figure._polar
end

-- Convert a data angle in radians to the display angle used by the SVG
-- conversion (radians from east, counterclockwise positive).
function M.theta_to_display(figure, theta)
  local state = figure._polar or M.new_state()
  return (state.theta_zero or 0) + (state.theta_direction or 1) * theta
end

local function observed_radius(figure)
  local maximum = 0
  for _, series in ipairs(figure._polar.series) do
    if series.r ~= nil then
      for index = 1, #series.r do
        local value = math.abs(series.r[index])
        if series.rerr ~= nil then
          value = value + series.rerr[index]
        end
        if value > maximum then maximum = value end
      end
    end
  end
  return maximum
end

-- Annotation targets are data positions and must stay inside the radial
-- frame.  Their text positions are layout coordinates, so `xytext` does not
-- extend the radial limit; the renderer keeps that text on the canvas.
local function annotation_radius(figure)
  local maximum = 0
  for _, annotation in ipairs(figure._polar.annotations or {}) do
    local value = math.abs(annotation.r)
    if value > maximum then maximum = value end
  end
  return maximum
end

-- The effective outer radius of a heatmap.  An explicit `rmax` wins; a
-- configured polar `rmax` fills the frame when the caller did not pass one;
-- otherwise one radial band per matrix row is the implicit extent.
local function heatmap_rmax(state, heatmap)
  if heatmap.rmax ~= nil then return heatmap.rmax end
  if state.rmax ~= nil then return state.rmax end
  return heatmap.rows
end

-- Contours follow the same implicit extent rules as the heatmap they overlay.
local function contour_rmax(state, contour)
  if contour.rmax ~= nil then return contour.rmax end
  if state.rmax ~= nil then return state.rmax end
  return contour.rows
end

-- Radial extent that projected fields (heatmaps and contours) would like the
-- automatic limit to cover.
local function field_radius(figure)
  local maximum = 0
  for _, heatmap in ipairs(figure._polar.heatmaps or {}) do
    local value = heatmap_rmax(figure._polar, heatmap)
    if value > maximum then maximum = value end
  end
  for _, contour in ipairs(figure._polar.contours or {}) do
    local value = contour_rmax(figure._polar, contour)
    if value > maximum then maximum = value end
  end
  return maximum
end

-- Choose radial grid values for an automatic radius.  The outer radius is a
-- multiple of a "nice" step, so the outermost label normally coincides with
-- the polar frame.
local function automatic_rvalues(rmax)
  local step = ticks.nice_step(rmax / 5)
  local values = {}
  local count = math.floor(rmax / step + 1e-9)
  for index = 1, count do
    values[index] = index * step
  end
  if #values == 0 or rmax - values[#values] > step * 0.25 then
    values[#values + 1] = rmax
  end
  return values
end

local function checked_grid(value, name, allow_zero)
  if type(value) ~= "table" or #value == 0 then
    fail(name .. " must be a non-empty table")
  end
  local result = {}
  for index = 1, #value do
    local number = util.check_number(value[index],
      name .. "[" .. index .. "]")
    if allow_zero then
      if number < 0 then
        fail(name .. " values must be non-negative")
      end
    elseif number <= 0 then
      fail(name .. " values must be positive")
    end
    result[index] = number
  end
  return result
end

local function checked_labels(value, name, count)
  if type(value) ~= "table" or #value ~= count then
    fail(string.format("%s must have one entry per grid value (%d ~= %d)",
      name, type(value) == "table" and #value or 0, count))
  end
  local result = {}
  for index = 1, count do
    result[index] = util.check_string(value[index],
      name .. "[" .. index .. "]", true)
  end
  return result
end

-- Validate and apply `fig:polar_config` options.  Orientation values are
-- stored directly on the polar state; grid angles remain in degrees in data
-- theta coordinates, while theta_zero is a display offset in radians.
function M.configure(figure, opts)
  opts = util.check_options(opts, CONFIG_OPTIONS, "polar_config")
  local state = M.ensure(figure)

  if opts.theta_zero ~= nil then
    local value = opts.theta_zero
    if type(value) == "string" then
      local offset = ZERO_OFFSETS[string.upper(value)]
      if offset == nil then
        fail("polar_config theta_zero must be E, N, W, S, or a number in radians")
      end
      state.theta_zero = offset
    elseif type(value) == "number" then
      state.theta_zero = util.check_number(value,
        "polar_config theta_zero")
    else
      fail("polar_config theta_zero must be E, N, W, S, or a number in radians")
    end
  end

  if opts.theta_direction ~= nil then
    if type(opts.theta_direction) ~= "string" then
      fail("polar_config theta_direction must be 'counterclockwise' or 'clockwise'")
    end
    local direction = DIRECTIONS[string.lower(opts.theta_direction)]
    if direction == nil then
      fail("polar_config theta_direction must be 'counterclockwise' or 'clockwise'")
    end
    state.theta_direction = direction
  end

  if opts.rmax ~= nil then
    local rmax = util.check_number(opts.rmax, "polar_config rmax")
    if rmax <= 0 then
      fail("polar_config rmax must be positive")
    end
    state.rmax = rmax
  end

  if opts.thetagrids ~= nil then
    state.thetagrids = checked_grid(opts.thetagrids,
      "polar_config thetagrids", true)
    if opts.thetagrid_labels == nil then
      state.thetagrid_labels = nil
    end
  end
  if opts.thetagrid_labels ~= nil then
    if state.thetagrids == nil then
      fail("polar_config thetagrid_labels requires thetagrids")
    end
    state.thetagrid_labels = checked_labels(opts.thetagrid_labels,
      "polar_config thetagrid_labels", #state.thetagrids)
  end

  if opts.rgrids ~= nil then
    state.rgrids = checked_grid(opts.rgrids, "polar_config rgrids", false)
    if opts.rgrid_labels == nil then
      state.rgrid_labels = nil
    end
  end
  if opts.rgrid_labels ~= nil then
    if state.rgrids == nil then
      fail("polar_config rgrid_labels requires rgrids")
    end
    state.rgrid_labels = checked_labels(opts.rgrid_labels,
      "polar_config rgrid_labels", #state.rgrids)
  end

  return state
end

-- Resolve the radial limit, radial grid, and angular grid used by both the
-- SVG renderer and the scene exporter.
function M.resolve(figure)
  local state = figure._polar
  if state == nil then
    fail("figure has no polar axes")
  end

  local series_radius = observed_radius(figure)
  local target_radius = annotation_radius(figure)
  local heat_radius = field_radius(figure)
  local observed = math.max(series_radius, target_radius, heat_radius)
  local wanted = observed
  if state.rgrids ~= nil then
    for _, value in ipairs(state.rgrids) do
      if value > wanted then wanted = value end
    end
  end
  local rmax = state.rmax
  if rmax == nil then
    if heat_radius > 0 and wanted <= heat_radius * (1 + 1e-9) then
      -- A projected field defines a complete radial extent.  Without an
      -- explicit limit it fills the frame instead of leaving an outer gap.
      rmax = heat_radius
    else
      if wanted <= 0 then wanted = 1 end
      local target = wanted * 1.05
      local step = ticks.nice_step(target / 5)
      rmax = math.ceil(target / step - 1e-9) * step
    end
  else
    if series_radius > rmax * (1 + 1e-9) then
      fail(string.format(
        "polar r value %s exceeds the configured rmax %s",
        util.fmt_tick(series_radius), util.fmt_tick(rmax)))
    end
    if target_radius > rmax * (1 + 1e-9) then
      fail(string.format(
        "polar annotate r %s exceeds the configured rmax %s",
        util.fmt_tick(target_radius), util.fmt_tick(rmax)))
    end
    if heat_radius > rmax * (1 + 1e-9) then
      local heat_extent = 0
      for _, heatmap in ipairs(state.heatmaps) do
        local value = heatmap_rmax(state, heatmap)
        if value > heat_extent then heat_extent = value end
      end
      if heat_extent > rmax * (1 + 1e-9) then
        fail(string.format(
          "polar heatmap rmax %s exceeds the configured rmax %s",
          util.fmt_tick(heat_extent), util.fmt_tick(rmax)))
      end
      local contour_extent = 0
      for _, contour in ipairs(state.contours or {}) do
        local value = contour_rmax(state, contour)
        if value > contour_extent then contour_extent = value end
      end
      if contour_extent > rmax * (1 + 1e-9) then
        fail(string.format(
          "polar contour rmax %s exceeds the configured rmax %s",
          util.fmt_tick(contour_extent), util.fmt_tick(rmax)))
      end
    end
  end
  if not (rmax > 0) then
    fail("polar rmax must be positive")
  end

  for index, heatmap in ipairs(state.heatmaps or {}) do
    local outer = heatmap_rmax(state, heatmap)
    if heatmap.rmin >= outer - 1e-12 then
      fail(string.format(
        "polar heatmap %d rmin %s must be less than its rmax %s",
        index, util.fmt_tick(heatmap.rmin), util.fmt_tick(outer)))
    end
  end

  for index, contour in ipairs(state.contours or {}) do
    local outer = contour_rmax(state, contour)
    if contour.rmin >= outer - 1e-12 then
      fail(string.format(
        "polar contour %d rmin %s must be less than its rmax %s",
        index, util.fmt_tick(contour.rmin), util.fmt_tick(outer)))
    end
  end

  -- One vertical colorbar can annotate one heatmap per polar figure.  The
  -- layout and legend planner both reserve its canvas column.
  local colorbars = 0
  for _, heatmap in ipairs(state.heatmaps or {}) do
    if heatmap.colorbar then colorbars = colorbars + 1 end
  end
  if colorbars > 1 then
    fail("only one polar colorbar per figure is supported")
  end

  local rvalues, rlabels = {}, {}
  if state.rgrids ~= nil then
    for index, value in ipairs(state.rgrids) do
      if value > rmax * (1 + 1e-9) then
        fail(string.format(
          "polar rgrids value %s exceeds the configured rmax %s",
          util.fmt_tick(value), util.fmt_tick(rmax)))
      end
      rvalues[index] = value
      rlabels[index] = state.rgrid_labels and state.rgrid_labels[index] or
        util.fmt_tick(value)
    end
  else
    local values = automatic_rvalues(rmax)
    for index, value in ipairs(values) do
      rvalues[index] = value
      rlabels[index] = util.fmt_tick(value)
    end
  end

  local degrees = state.thetagrids or DEFAULT_THETA_DEGREES
  local angles, labels = {}, {}
  for index, value in ipairs(degrees) do
    angles[index] = value * math.pi / 180
    labels[index] = state.thetagrid_labels and state.thetagrid_labels[index] or
      (util.fmt_tick(value) .. DEGREE)
  end

  return {
    rmax = rmax,
    rticks = rvalues,
    rlabels = rlabels,
    theta_angles = angles,
    theta_labels = labels,
  }
end

-- Map a data (theta, r) pair to SVG user units.
function M.point(figure, cfg, geom, theta, r)
  local display = M.theta_to_display(figure, theta)
  local radial = r / cfg.rmax
  return geom.cx + geom.radius * radial * math.cos(display),
    geom.cy - geom.radius * radial * math.sin(display)
end

-- One vertical colorbar can annotate one heatmap per polar figure.
local function colorbar_heatmap(figure)
  local found
  for _, heatmap in ipairs(figure._polar.heatmaps or {}) do
    if heatmap.colorbar then
      if found ~= nil then
        fail("only one polar colorbar per figure is supported")
      end
      found = heatmap
    end
  end
  return found
end

local COLORBAR_WIDTH = 16
local COLORBAR_GAP = 16
local COLORBAR_MARGIN = 68

-- Canvas column reserved for the vertical colorbar and its labels.
local function colorbar_geometry(geom, width)
  local x = geom.cx + geom.radius + COLORBAR_GAP
  local height = geom.radius * 1.7
  local y = geom.cy - height / 2
  return x, y, width or COLORBAR_WIDTH, height
end

-- Compact three-significant-digit labels keep the colorbar column narrow and
-- readable; the scene keeps the exact numeric tick values.
local function colorbar_value(value)
  if value == 0 or math.abs(value) < 1e-12 then return "0" end
  local formatted = string.format("%.3g", value)
  return (formatted:gsub("e%+0*", "e"):gsub("e%-0*", "e-"))
end

local function colorbar_format(cb, value, tick_index)
  local formatter = cb.tickformats and tick_index and
    cb.tickformats[tick_index] or cb.tickformat
  if type(formatter) == "function" then
    local ok, text = pcall(formatter, value)
    if ok and text ~= nil then return tostring(text) end
  elseif type(formatter) == "string" then
    local ok, text = pcall(string.format, formatter, value)
    if ok then return text end
  end
  return colorbar_value(value)
end

-- Resolve the labelled colorbar ticks.  Explicit values let callers request
-- "nice" ticks (for example -1.2, -0.6, 0, 0.6, 1.2) instead of an even
-- subdivision of an arbitrary data range.
local function colorbar_ticks(heatmap)
  if heatmap.colorbar_tick_values ~= nil then
    return heatmap.colorbar_tick_values
  end
  local count = heatmap.colorbar_ticks or 3
  local values = {}
  for index = 1, count do
    values[index] = heatmap.vmin +
      (heatmap.vmax - heatmap.vmin) * (index - 1) / (count - 1)
  end
  return values
end

local function layout(figure)
  local width, height = figure.width, figure.height
  local top = 22
  if figure._title ~= nil then top = 52 end
  local bottom = 28
  local left, right = 44, 44
  if colorbar_heatmap(figure) ~= nil then
    local cb = figure._colorbar_style or { width = COLORBAR_WIDTH }
    right = right + 52 + (cb.width or COLORBAR_WIDTH)
  end
  local available_width = width - left - right
  local available_height = height - top - bottom
  local diameter = math.min(available_width, available_height)
  local radius = diameter / 2 - 18
  if radius < 24 then
    fail("figure is too small to render a polar plot")
  end
  return {
    width = width,
    height = height,
    cx = left + available_width / 2,
    cy = top + available_height / 2,
    radius = radius,
  }
end

local function render_line(series, figure, cfg, geom, buf)
  local style = series.style
  local line_alpha = style.linealpha or style.alpha
  local opacity = ""
  if line_alpha < 1 then
    opacity = string.format(' stroke-opacity="%s"', util.fmt(line_alpha))
  end
  local dash = ""
  if style.linestyle == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    dash = ' stroke-dasharray="1.5 3"'
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end

  buf[#buf + 1] = string.format('  <g class="series series-polar-line"%s>',
    label)
  local points = {}
  for index = 1, #series.theta do
    local x, y = M.point(figure, cfg, geom, series.theta[index], series.r[index])
    points[index] = util.fmt(x) .. "," .. util.fmt(y)
  end
  buf[#buf + 1] = string.format(
    '   <polyline class="polar-line" points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="%s" stroke-linejoin="%s"%s%s/>',
    table.concat(points, " "), style.color, util.fmt(style.linewidth),
    style.linecap or "round", style.linejoin or "round", dash, opacity)

  local draw_marker = style.marker ~= nil or
    (#series.theta == 1 and style.linestyle ~= "none")
  if draw_marker then
    for index = 1, #series.theta do
      local x, y = M.point(figure, cfg, geom, series.theta[index],
        series.r[index])
      local marker_size = style.markersizes and style.markersizes[index] or
        style.markersize or 4
      local marker_name = style.markers and style.markers[index] or
        style.marker or "circle"
      local marker_fill = style.markerfacecolors and
        style.markerfacecolors[index] or style.markerfacecolor or style.color
      local marker_hatch = style.markerhatches and
        style.markerhatches[index] or style.markerhatch
      if marker_hatch then
        marker_fill = "url(#" .. hatch_id(marker_hatch, marker_fill) .. ")"
      end
      local fill_alpha = style.markerfillalphas and
        style.markerfillalphas[index] or style.markerfillalpha or style.alpha
      local marker_opacity = fill_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
      local edge = style.markeredgecolors and style.markeredgecolors[index]
      local outline = ""
      local edge_style = style.markeredgelinestyles and
        style.markeredgelinestyles[index] or style.markeredgelinestyle or
        "solid"
      if edge ~= nil and edge_style ~= "none" then
        local edge_alpha = style.markeredgealphas and
          style.markeredgealphas[index] or style.markeredgealpha or style.alpha
        local stroke_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local join_style = style.markeredgejoins and
          style.markeredgejoins[index] or style.markeredgejoin
        local join = join_style ~= nil and join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', join_style) or ""
        local cap_style = style.markeredgecaps and
          style.markeredgecaps[index] or style.markeredgecap
        local cap = cap_style ~= nil and cap_style ~= "butt" and
          string.format(' stroke-linecap="%s"', cap_style) or ""
        local dash = ""
        if edge_style == "dashed" then
          dash = ' stroke-dasharray="6 4"'
        elseif edge_style == "dotted" then
          dash = ' stroke-dasharray="2 3"'
        end
        outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s', edge,
          util.fmt(style.markeredgewidths and style.markeredgewidths[index] or
            1), stroke_opacity, join, cap, dash)
      end
      local angle = style.markerangles and style.markerangles[index] or 0
      buf[#buf + 1] = markers.svg(marker_name, "marker", x, y,
        marker_size, marker_fill, marker_opacity, outline, angle)
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_scatter(series, figure, cfg, geom, buf)
  local style = series.style
  local outline = ""
  if style.edgecolor ~= nil then
    outline = string.format(' stroke="%s" stroke-width="%s"',
      style.edgecolor, util.fmt(style.linewidth))
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-scatter"%s>', label)
  for index = 1, #series.theta do
    local radius = style.radii and style.radii[index] or style.radius
    local color = style.colors and style.colors[index] or style.color
    local fill = color
    local hatch = style.hatches and style.hatches[index] or style.hatch
    if hatch then fill = "url(#" .. hatch_id(hatch, color) .. ")" end
    local x, y = M.point(figure, cfg, geom, series.theta[index],
      series.r[index])
    local marker = style.markers and style.markers[index] or style.marker
    local alpha = style.alphas and style.alphas[index] or style.alpha
    local edge = style.edgecolors and style.edgecolors[index] or style.edgecolor
    local width = style.linewidths and style.linewidths[index] or style.linewidth
    local point_outline = ""
    local edge_style = style.edgelinestyles and style.edgelinestyles[index] or
      style.edgelinestyle or "solid"
    if edge ~= nil and edge_style ~= "none" then
      local join_style = style.edgejoins and style.edgejoins[index] or
        style.edgejoin
      local join = join_style ~= nil and join_style ~= "miter" and
        string.format(' stroke-linejoin="%s"', join_style) or ""
      local cap_style = style.edgecaps and style.edgecaps[index] or
        style.edgecap
      local cap = cap_style ~= nil and cap_style ~= "butt" and
        string.format(' stroke-linecap="%s"', cap_style) or ""
      local dash = ""
      if edge_style == "dashed" then
        dash = ' stroke-dasharray="6 4"'
      elseif edge_style == "dotted" then
        dash = ' stroke-dasharray="2 3"'
      end
      point_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s',
        edge, util.fmt(width), join, cap, dash)
    end
    local fill_alpha = style.fillalphas and style.fillalphas[index] or
      style.fillalpha or alpha
    local edge_alpha = style.edgealphas and style.edgealphas[index] or
      style.edgealpha or alpha
    local fade = fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
    if point_outline ~= "" and edge_alpha < 1 then
      point_outline = point_outline ..
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha))
    end
    local angle = style.markerangles and style.markerangles[index] or 0
    buf[#buf + 1] = markers.svg(marker, "point", x, y, radius, fill,
      fade, point_outline, angle)
  end
  buf[#buf + 1] = '  </g>'
end

local function polar_bar_value_text(series, value)
  local formatter = series.valueformat
  if type(formatter) == "function" then
    local ok, text = pcall(formatter, value)
    if ok and text ~= nil then return tostring(text) end
  elseif type(formatter) == "string" then
    local ok, text = pcall(string.format, formatter, value)
    if ok then return text end
  end
  return util.fmt_tick(value)
end

local function render_bar(series, figure, cfg, geom, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    local alpha = util.fmt(style.alpha)
    opacity = string.format(' fill-opacity="%s" stroke-opacity="%s"',
      alpha, alpha)
  end
  local edge = style.edgecolor or "#ffffff"
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end
  local sweep = (figure._polar.theta_direction or 1) < 0 and 1 or 0

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-bar" data-edgecolors="%s" data-linewidths="%s" data-alphas="%s" data-show-values="%s"%s>',
    series.style.edgecolors and "true" or "false",
    series.style.linewidths and "true" or "false",
    series.style.alphas and "true" or "false",
    series.show_values and "true" or "false", label)
  for index = 1, #series.theta do
    local value = series.r[index]
    if value > 0 then
      local width = series.widths[index] or series.width or 0.8
      local color = series.colors and series.colors[index] or style.color
      local bar_edge = style.edgecolors and style.edgecolors[index] or edge
      local bar_width = style.linewidths and style.linewidths[index] or
        style.linewidth or 1
      local bar_fill = color
      local bar_hatch = style.hatches and style.hatches[index] or style.hatch
      if bar_hatch then
        bar_fill = "url(#" .. hatch_id(bar_hatch, color) .. ")"
      end
      local bar_alpha = style.alphas and style.alphas[index] or style.alpha
      local fill_opacity = bar_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(bar_alpha)) or ""
      local edge_alpha = style.edgealphas and style.edgealphas[index] or
        style.edgealpha or bar_alpha
      local line_alpha = style.linealphas and style.linealphas[index] or
        style.linealpha
      local stroke_alpha = line_alpha ~= nil and line_alpha or edge_alpha
      local stroke_opacity = stroke_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(stroke_alpha)) or ""
      local bar_style = style.linestyles and style.linestyles[index] or
        style.linestyle
      local dash = ""
      if bar_style == "dashed" then
        dash = ' stroke-dasharray="6 4"'
      elseif bar_style == "dotted" then
        dash = ' stroke-dasharray="2 3"'
      end
      local join_style = style.linejoins and style.linejoins[index] or
        style.linejoin
      local join = join_style ~= nil and join_style ~= "miter" and
        string.format(' stroke-linejoin="%s"', join_style) or ""
      local cap_style = style.linecaps and style.linecaps[index] or
        style.linecap
      local cap = cap_style ~= nil and cap_style ~= "butt" and
        string.format(' stroke-linecap="%s"', cap_style) or ""
      local radius = geom.radius * value / cfg.rmax
      if width >= 2 * math.pi - 1e-9 then
        buf[#buf + 1] = string.format(
          '   <circle class="polar-bar" cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s/>',
          util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(radius), bar_fill,
          bar_edge, util.fmt(bar_width), fill_opacity, stroke_opacity, dash,
          join, cap)
      else
        local x1, y1 = M.point(figure, cfg, geom, series.theta[index], value)
        local x2, y2 = M.point(figure, cfg, geom,
          series.theta[index] + width, value)
        local large = width > math.pi and 1 or 0
        buf[#buf + 1] = string.format(
          '   <path class="polar-bar" d="M %s %s L %s %s A %s %s 0 %d %d %s %s Z" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s/>',
          util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(x1), util.fmt(y1),
          util.fmt(radius), util.fmt(radius), large, sweep, util.fmt(x2),
          util.fmt(y2), bar_fill, bar_edge, util.fmt(bar_width), fill_opacity,
          stroke_opacity, dash, join, cap)
      end
      if series.show_values then
        local text_x, text_y
        if width >= 2 * math.pi - 1e-9 then
          text_x, text_y = geom.cx, geom.cy + 4
        else
          text_x, text_y = M.point(figure, cfg, geom,
            series.theta[index] + width / 2, value)
          text_y = text_y + 4
        end
        local offset = series.valueoffsets and series.valueoffsets[index] or
          series.valueoffset or 0
        if offset > 0 and width < 2 * math.pi - 1e-9 then
          local dx, dy = text_x - geom.cx, text_y - geom.cy
          local length = math.sqrt(dx * dx + dy * dy)
          if length > 1e-9 then
            text_x = text_x + dx / length * offset
            text_y = text_y + dy / length * offset
          end
        end
        local label_weight = series.valueweights and
          series.valueweights[index] or series.valueweight or "normal"
        local weight = label_weight ~= "normal" and
          string.format(' font-weight="%s"', label_weight) or ""
        local value_color = series.valuecolors and series.valuecolors[index] or
          series.valuecolor or TEXT_COLOR
        local value_alpha = series.valuealphas and
          series.valuealphas[index] or series.valuealpha or 1
        local value_opacity = value_alpha < 1 and
          string.format(' fill-opacity="%s"', util.fmt(value_alpha)) or ""
        local label_text = polar_bar_value_text(series, value)
        local fontsize = series.valuesizes and series.valuesizes[index] or
          series.valuesize or 10
        local value_rotation = series.valuerotations and
          series.valuerotations[index] or series.valuerotation or 0
        local transform = value_rotation ~= 0 and
          string.format(' transform="rotate(%s %s %s)"',
            util.fmt(value_rotation), util.fmt(text_x), util.fmt(text_y)) or ""
        local background_color = series.valuebackgroundcolors and
          series.valuebackgroundcolors[index] or series.valuebackgroundcolor
        if background_color ~= nil then
          local pad = series.valuebackgroundpads and
            series.valuebackgroundpads[index] or
            series.valuebackgroundpad or 3
          local box_width = #label_text * fontsize * 0.62
          local box_height = fontsize
          local edge_color = series.valuebackgroundedgecolors and
            series.valuebackgroundedgecolors[index] or
            series.valuebackgroundedgecolor
          local bg_edge = ""
          if edge_color ~= nil then
            local edge_width = series.valuebackgroundedgewidths and
              series.valuebackgroundedgewidths[index] or
              series.valuebackgroundedgewidth or 1
            local edge_alpha = series.valuebackgroundedgealphas and
              series.valuebackgroundedgealphas[index] or
              series.valuebackgroundedgealpha or 1
            local edge_opacity = edge_alpha < 1 and
              string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
            local edge_style = series.valuebackgroundlinestyles and
              series.valuebackgroundlinestyles[index] or
              series.valuebackgroundlinestyle
            local edge_dash = ""
            if edge_style == "dashed" then
              edge_dash = ' stroke-dasharray="6 4"'
            elseif edge_style == "dotted" then
              edge_dash = ' stroke-dasharray="2 3"'
            end
            local edge_join_style = series.valuebackgroundlinejoins and
              series.valuebackgroundlinejoins[index] or
              series.valuebackgroundlinejoin
            local edge_join = edge_join_style ~= nil and
              edge_join_style ~= "miter" and
              string.format(' stroke-linejoin="%s"', edge_join_style) or ""
            local edge_cap_style = series.valuebackgroundlinecaps and
              series.valuebackgroundlinecaps[index] or
              series.valuebackgroundlinecap
            local edge_cap = edge_cap_style ~= nil and
              edge_cap_style ~= "butt" and
              string.format(' stroke-linecap="%s"', edge_cap_style) or ""
            bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
              edge_color, util.fmt(edge_width), edge_opacity, edge_dash,
              edge_join, edge_cap)
          end
          buf[#buf + 1] = string.format(
            '   <rect class="polar-bar-value-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
            util.fmt(text_x - box_width / 2 - pad),
            util.fmt(text_y - box_height + 2 - pad),
            util.fmt(box_width + 2 * pad), util.fmt(box_height + 2 * pad),
            util.fmt(series.valuebackgroundcorners and
              series.valuebackgroundcorners[index] or
              series.valuebackgroundcorner or 3),
            background_color,
            util.fmt(series.valuebackgroundalphas and
              series.valuebackgroundalphas[index] or
              series.valuebackgroundalpha or 0.85), bg_edge)
        end
        local halo_color = series.valuehalocolors and
          series.valuehalocolors[index] or series.valuehalocolor
        local halo_width = series.valuehalowidths and
          series.valuehalowidths[index] or series.valuehalowidth or 2.5
        local halo_attr = ""
        if halo_color ~= nil and halo_width > 0 then
          local halo_alpha = series.valuehaloalphas and
            series.valuehaloalphas[index] or series.valuehaloalpha or 1
          local halo_opacity = halo_alpha < 1 and
            string.format(' stroke-opacity="%s"',
              util.fmt(halo_alpha)) or ""
          halo_attr = string.format(
            ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
            halo_color, util.fmt(halo_width), halo_opacity)
        end
        buf[#buf + 1] = string.format(
          '   <text class="polar-bar-value" x="%s" y="%s" font-size="%s" text-anchor="middle" fill="%s"%s%s%s%s>%s</text>',
          util.fmt(text_x), util.fmt(text_y), util.fmt(fontsize),
          value_color, value_opacity, weight, transform, halo_attr,
          util.escape_xml(label_text))
      end
    end
  end
  buf[#buf + 1] = '  </g>'
end

-- Arrow glyphs for polar vector fields.  `u` is the component toward
-- increasing data theta and `v` points outward along the radius.  The local
-- basis is orthonormal, so the screen-space direction is just the rotated
-- component pair.  Glyph lengths use SVG user units to stay legible when the
-- radial limit changes, and large fields are decimated before rendering.
local QUIVER_AUTO_LENGTH = 18
local QUIVER_PIVOTS = { tail = 0, middle = 0.5, tip = 1 }

local function quiver_magnitude(series, index)
  local u, v = series.u[index], series.v[index]
  local magnitude = math.sqrt(u * u + v * v)
  if series.normalize and magnitude > 0 then return 1 end
  return magnitude
end

local function quiver_scale(series)
  if series.scale ~= nil then
    return series.scale, false
  end
  local maximum = 0
  for index = 1, #series.theta do
    local magnitude = quiver_magnitude(series, index)
    if magnitude > maximum then maximum = magnitude end
  end
  if maximum <= 0 then return 1, true end
  return QUIVER_AUTO_LENGTH / maximum, true
end

local function quiver_indices(series)
  local stride = math.max(1,
    math.ceil(#series.theta / series.max_arrows))
  local indices = {}
  for index = 1, #series.theta, stride do
    indices[#indices + 1] = index
  end
  return indices, stride
end

local function quiver_drawn(series, indices)
  local drawn = 0
  for _, index in ipairs(indices) do
    if quiver_magnitude(series, index) > 1e-12 then
      drawn = drawn + 1
    end
  end
  return drawn
end

local function render_quiver(series, figure, cfg, geom, buf)
  local style = series.style
  local scale, automatic = quiver_scale(series)
  local indices, stride = quiver_indices(series)
  local drawn = quiver_drawn(series, indices)
  local direction = figure._polar.theta_direction or 1
  local pivot = QUIVER_PIVOTS[series.pivot] or 0
  local line_alpha = style.linealpha or style.alpha
  local stroke_opacity = line_alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(line_alpha)) or ""
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-quiver" data-count="%d" data-drawn="%d" data-stride="%d" data-max-arrows="%d" data-headwidth="%s" data-scale="%s" data-scale-mode="%s" data-pivot="%s" data-normalize="%s"%s>',
    #series.theta, drawn, stride, series.max_arrows,
    util.fmt(style.headwidth or 0.9), util.fmt(scale),
    automatic and "auto" or "explicit", series.pivot,
    series.normalize and "true" or "false", label)

  for _, index in ipairs(indices) do
    local entry_color = style.colors and style.colors[index] or style.color
    local shaft_color = style.shaftcolors and
      style.shaftcolors[index] or style.shaftcolor or entry_color
    local head_color = style.headcolors and
      style.headcolors[index] or style.headcolor or entry_color
    local entry_width = style.linewidths and style.linewidths[index] or
      style.linewidth
    local entry_alpha = style.alphas and style.alphas[index] or style.alpha
    local entry_stroke, entry_fill = "", ""
    if entry_alpha < 1 then
      local alpha = util.fmt(entry_alpha)
      entry_stroke = string.format(' stroke-opacity="%s"', alpha)
      entry_fill = string.format(' fill-opacity="%s"', alpha)
    end
    local shaft_alpha = style.shaftalphas and
      style.shaftalphas[index] or style.shaftalpha or entry_alpha
    local shaft_stroke = shaft_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(shaft_alpha)) or ""
    local head_alpha = style.headalphas and
      style.headalphas[index] or style.headalpha
    local head_fill_alpha = style.headfillalphas and
      style.headfillalphas[index] or style.headfillalpha or
      head_alpha or entry_alpha
    local head_edge_alpha = style.headedgealphas and
      style.headedgealphas[index] or style.headedgealpha or
      head_alpha or entry_alpha
    local head_fill = head_fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(head_fill_alpha)) or ""
    local head_edge_opacity = head_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(head_edge_alpha)) or ""
    local head_paint = head_color
    local entry_head_hatch = style.headhatches and
      style.headhatches[index] or style.headhatch
    if entry_head_hatch then
      head_paint = "url(#" .. hatch_id(entry_head_hatch, head_color) .. ")"
    end
    local u, v = series.u[index], series.v[index]
    local raw = math.sqrt(u * u + v * v)
    if raw > 1e-12 then
      local magnitude = quiver_magnitude(series, index)
      local theta, r = series.theta[index], series.r[index]
      local display = M.theta_to_display(figure, theta)
      local cosine, sine = math.cos(display), math.sin(display)
      -- Local basis in SVG user space (y grows downward).  Increasing data
      -- theta is counterclockwise unless the figure is configured clockwise.
      local dx = v * cosine - direction * u * sine
      local dy = -v * sine - direction * u * cosine
      local ux, uy = dx / raw, dy / raw
      local entry_scale = series.scales and series.scales[index] or 1
      local length = magnitude * scale * entry_scale
      local x, y = M.point(figure, cfg, geom, theta, r)
      local entry_pivot = QUIVER_PIVOTS[
        series.pivots and series.pivots[index] or series.pivot] or 0
      local tail_x = x - ux * length * entry_pivot
      local tail_y = y - uy * length * entry_pivot
      local tip_x = tail_x + ux * length
      local tip_y = tail_y + uy * length
      local entry_head = style.heads and style.heads[index] or style.head
      local head = math.min(entry_head or 0, length)
      local entry_headwidth = style.headwidths and
        style.headwidths[index] or style.headwidth
      local neck_x = tip_x - ux * head
      local neck_y = tip_y - uy * head
      local angle = math.deg(math.atan2(dy, dx))
      local entry_style = style.linestyles and style.linestyles[index] or
        style.linestyle or "solid"
      local shaft_dash = ""
      if entry_style == "dashed" then
        shaft_dash = ' stroke-dasharray="6 4"'
      elseif entry_style == "dotted" then
        shaft_dash = ' stroke-dasharray="2 3"'
      end

      buf[#buf + 1] = string.format(
        '   <g class="polar-quiver-arrow" data-index="%d" data-magnitude="%s" data-theta="%s" data-r="%s" data-angle="%s">',
        index, util.fmt(magnitude), util.fmt(theta), util.fmt(r),
        util.fmt(angle))
      if entry_width > 0 and length - head > 1e-9 and
          entry_style ~= "none" then
        buf[#buf + 1] = string.format(
          '    <line class="polar-quiver-shaft" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="%s"%s%s/>',
          util.fmt(tail_x), util.fmt(tail_y), util.fmt(neck_x),
          util.fmt(neck_y), shaft_color, util.fmt(entry_width),
          style.capstyles and style.capstyles[index] or style.capstyle or "round",
          shaft_stroke, shaft_dash)
      end
      if head > 1e-9 then
        local half = head * (entry_headwidth or 0.9) / 2
        local px, py = -uy * half, ux * half
        local head_edge = style.headedgecolors and
          style.headedgecolors[index] or style.headedgecolor
        local head_outline = ""
        local head_style = style.headlinestyles and
          style.headlinestyles[index] or style.headlinestyle or "solid"
        if head_edge ~= nil and head_style ~= "none" then
          local head_width = style.headedgewidths and
            style.headedgewidths[index] or style.headedgewidth or 1
          local head_join_style = style.headlinejoins and
            style.headlinejoins[index] or style.headlinejoin
          local head_join = head_join_style ~= nil and
            head_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', head_join_style) or ""
          local head_dash = ""
          if head_style == "dashed" then
            head_dash = ' stroke-dasharray="6 4"'
          elseif head_style == "dotted" then
            head_dash = ' stroke-dasharray="2 3"'
          end
          head_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s',
            head_edge, util.fmt(head_width), head_edge_opacity, head_join,
            head_dash)
        end
        buf[#buf + 1] = string.format(
          '    <polygon class="polar-quiver-head" points="%s,%s %s,%s %s,%s" fill="%s"%s%s/>',
          util.fmt(tip_x), util.fmt(tip_y),
          util.fmt(neck_x + px), util.fmt(neck_y + py),
          util.fmt(neck_x - px), util.fmt(neck_y - py),
          head_paint, head_fill, head_outline)
      end
      buf[#buf + 1] = '   </g>'
    end
  end
  buf[#buf + 1] = '  </g>'
end

-- Streamlines for polar vector fields.  `u` and `v` are sampled at every
-- (theta, r) grid node in the same local tangential/radial basis as
-- polar_quiver.  Integration happens in the physical plane
-- (x = r*cos(phi), y = r*sin(phi)) so a fixed step stays isotropic even when
-- the angular and radial grid spacings differ.  Seeding is deterministic and
-- both line and point counts are capped so SVG output stays bounded.
local STREAM_WRAP = 2 * math.pi
local STREAM_SEED_ANGULAR = 9
local STREAM_SEED_RADIAL = 5
local STREAM_BINS_COLS = 24
local STREAM_BINS_ROWS = 12
-- A candidate that retraces an earlier line this much is dropped.  The seed
-- bin can be empty while the rest of a closed orbit is already covered.
local STREAM_MAX_OVERLAP = 0.5

local function streamplot_periodic(series)
  return series.theta[#series.theta] - series.theta[1] >=
    STREAM_WRAP - 1e-9
end

local function streamplot_step(series)
  if series.step ~= nil then return series.step, false end
  local span = series.r[#series.r] - series.r[1]
  if span <= 0 then span = series.r[#series.r] end
  return span / 25, true
end

-- Bilinear lookup of (u, v) at a data-space (theta, r) position.  Angles are
-- wrapped into one turn so a full-circle grid is periodic even though its
-- endpoint column duplicates the first ray.  Returns nil outside the grid.
local function stream_sample(series, theta, radial)
  local theta_count = #series.theta
  local radial_count = #series.r
  local theta0, theta1 = series.theta[1], series.theta[theta_count]
  local radial0, radial1 = series.r[1], series.r[radial_count]
  if radial < radial0 - 1e-9 or radial > radial1 + 1e-9 then
    return nil
  end
  theta = theta0 + ((theta - theta0) % STREAM_WRAP)
  if theta > theta1 + 1e-9 then
    return nil
  end

  local column = (theta - theta0) /
    ((theta1 - theta0) / (theta_count - 1))
  local row = (radial - radial0) /
    ((radial1 - radial0) / (radial_count - 1))
  column = math.max(0, math.min(theta_count - 1, column))
  row = math.max(0, math.min(radial_count - 1, row))
  local c0 = math.min(math.floor(column), theta_count - 2)
  local r0 = math.min(math.floor(row), radial_count - 2)
  local cf = column - c0
  local rf = row - r0

  local function at(radial_index, theta_index)
    return series.u[radial_index][theta_index]
  end
  local function blend(a, b, c, d)
    local bottom = a + (b - a) * cf
    local top = c + (d - c) * cf
    return bottom + (top - bottom) * rf
  end
  return blend(at(r0 + 1, c0 + 1), at(r0 + 1, c0 + 2),
      at(r0 + 2, c0 + 1), at(r0 + 2, c0 + 2)),
    blend(series.v[r0 + 1][c0 + 1], series.v[r0 + 1][c0 + 2],
      series.v[r0 + 2][c0 + 1], series.v[r0 + 2][c0 + 2])
end

-- Unit direction in the physical plane.  The local basis is orthonormal, so
-- the component pair rotates directly into (dx, dy); theta_zero and
-- theta_direction change the orientation but not the streamline shape.
local function stream_direction(series, figure, x, y)
  local radial = math.sqrt(x * x + y * y)
  if radial < 1e-12 then return nil end
  local state = figure._polar
  local zero = state and state.theta_zero or 0
  local direction = state and state.theta_direction or 1
  local theta = (math.atan2(y, x) - zero) / direction
  local u, v = stream_sample(series, theta, radial)
  if u == nil then return nil end
  local magnitude = math.sqrt(u * u + v * v)
  if magnitude < 1e-12 then return nil end
  local cosine, sine = x / radial, y / radial
  return (v * cosine - direction * u * sine) / magnitude,
    (v * sine + direction * u * cosine) / magnitude
end

-- One fourth-order Runge-Kutta step.  If an intermediate stage leaves the
-- sampled field, fall back to a first-order step so a line still reaches the
-- boundary instead of stopping half a step early.
local function stream_advance(series, figure, x, y, step)
  local k1x, k1y = stream_direction(series, figure, x, y)
  if k1x == nil then return nil end
  local k2x, k2y = stream_direction(series, figure,
    x + step * 0.5 * k1x, y + step * 0.5 * k1y)
  if k2x == nil then return x + step * k1x, y + step * k1y end
  local k3x, k3y = stream_direction(series, figure,
    x + step * 0.5 * k2x, y + step * 0.5 * k2y)
  if k3x == nil then return x + step * k1x, y + step * k1y end
  local k4x, k4y = stream_direction(series, figure,
    x + step * k3x, y + step * k3y)
  if k4x == nil then return x + step * k1x, y + step * k1y end
  return x + step / 6 * (k1x + 2 * k2x + 2 * k3x + k4x),
    y + step / 6 * (k1y + 2 * k2y + 2 * k3y + k4y)
end

-- Integrate one direction from a seed.  The returned points carry continuous
-- data theta so a full-turn field can wrap across the +/-pi seam without a
-- visual chord; the renderer's trigonometric projection handles any offset.
local function stream_trace(series, figure, seed_theta, seed_radial, step,
    limit, max_steps)
  local state = figure._polar
  local zero = state and state.theta_zero or 0
  local direction = state and state.theta_direction or 1
  local display = M.theta_to_display(figure, seed_theta)
  local x = seed_radial * math.cos(display)
  local y = seed_radial * math.sin(display)
  local seed_x, seed_y = x, y
  local closed = false
  local points = { { theta = seed_theta, r = seed_radial } }
  for _ = 1, max_steps do
    local next_x, next_y = stream_advance(series, figure, x, y, step)
    if next_x == nil then break end
    local radial = math.sqrt(next_x * next_x + next_y * next_y)
    if radial > limit + 1e-9 or radial < 1e-12 then break end
    -- A closed orbit through the seed would otherwise trace the same ring for
    -- the whole step budget.  Stop once the line comes back to its start.
    if #points >= 8 then
      local close_x, close_y = next_x - seed_x, next_y - seed_y
      local tolerance = step * 1.05
      if close_x * close_x + close_y * close_y <
          tolerance * tolerance then
        closed = true
        break
      end
    end
    local current = math.atan2(next_y, next_x)
    while current - display > math.pi do current = current - STREAM_WRAP end
    while current - display < -math.pi do current = current + STREAM_WRAP end
    display = current
    local theta = (current - zero) / direction
    local u, v = stream_sample(series, theta, radial)
    if u == nil or u * u + v * v < 1e-24 then break end
    x, y = next_x, next_y
    points[#points + 1] = { theta = theta, r = radial }
  end
  return points, closed
end

local function stream_canonical_point(figure, point)
  local display = M.theta_to_display(figure, point.theta)
  return point.r * math.cos(display), -point.r * math.sin(display)
end

-- Polyline length in data-radius units.  Theta values are continuous for a
-- wrapped line, so the physical-plane distance needs no seam correction and
-- is unchanged by theta_zero/theta_direction or by the uniform SVG scale.
local function stream_arc_metrics(figure, points)
  local distances = { 0 }
  local total = 0
  local previous_x, previous_y = stream_canonical_point(figure, points[1])
  for index = 2, #points do
    local x, y = stream_canonical_point(figure, points[index])
    local dx, dy = x - previous_x, y - previous_y
    total = total + math.sqrt(dx * dx + dy * dy)
    distances[index] = total
    previous_x, previous_y = x, y
  end
  return distances, total
end

-- One arrow per streamline.  The anchor is selected by arc length rather than
-- by point index, so uneven spacing, a trimmed tail, or a closing segment
-- cannot pull the glyph away from the requested fraction of the line.  The
-- angle comes from canonical screen coordinates and is canvas-independent.
local function stream_arrows(figure, points, distances, total, fraction)
  local arrows = {}
  if #points < 3 or total <= 1e-12 then return arrows end
  fraction = math.max(0, math.min(1, fraction or 0.5))
  local target = total * fraction
  local index, best_delta = nil, nil
  for candidate = 1, #points - 1 do
    local midpoint = (distances[candidate] + distances[candidate + 1]) * 0.5
    local delta = math.abs(midpoint - target)
    if best_delta == nil or delta < best_delta then
      index, best_delta = candidate, delta
    end
  end
  local x1, y1 = stream_canonical_point(figure, points[index])
  local x2, y2 = stream_canonical_point(figure, points[index + 1])
  local dx, dy = x2 - x1, y2 - y1
  if dx * dx + dy * dy < 1e-18 then return arrows end
  arrows[1] = {
    index = index,
    fraction = distances[index] / total,
    theta = points[index].theta,
    r = points[index].r,
    angle = math.deg(math.atan2(dy, dx)),
  }
  return arrows
end

-- Coarse occupancy bins stop nearby seeds from retracing a line the field
-- already covered.  The grid is deterministic, so the same field always
-- produces the same streamlines.  Fractions are quantized before binning so
-- tiny integration drift cannot push a line into the neighbouring bin.
local function stream_quantize(value)
  return math.floor(value * 1000000 + 0.5) / 1000000
end

local function stream_bin(series, theta, radial)
  local theta0 = series.theta[1]
  local theta_span = series.theta[#series.theta] - theta0
  local radial0 = series.r[1]
  local radial_span = series.r[#series.r] - radial0
  local theta_fraction = ((theta - theta0) % STREAM_WRAP) / theta_span
  if streamplot_periodic(series) then
    theta_fraction = theta_fraction % 1
  else
    theta_fraction = math.max(0, math.min(1, theta_fraction))
  end
  local radial_fraction = 0
  if radial_span > 0 then
    radial_fraction = (radial - radial0) / radial_span
  end
  radial_fraction = math.max(0, math.min(1, radial_fraction))
  theta_fraction = math.min(1 - 1e-6, stream_quantize(theta_fraction))
  radial_fraction = math.min(1 - 1e-6, stream_quantize(radial_fraction))
  local column = math.floor(theta_fraction * STREAM_BINS_COLS) + 1
  local row = math.floor(radial_fraction * STREAM_BINS_ROWS) + 1
  return row * STREAM_BINS_COLS + column
end

-- Fraction of a candidate line that falls in already-covered bins.  Closed
-- orbits can be re-seeded at a new phase whose own bin is empty; without this
-- check the whole loop would be drawn again a fraction of a turn later.
local function stream_overlap(series, points, occupied)
  local covered = 0
  for _, point in ipairs(points) do
    if occupied[stream_bin(series, point.theta, point.r)] then
      covered = covered + 1
    end
  end
  return covered / #points
end

local function build_streamplot(series, figure, cfg)
  local periodic = streamplot_periodic(series)
  local step, automatic = streamplot_step(series)
  local theta0 = series.theta[1]
  local theta_span = series.theta[#series.theta] - theta0
  local radial0 = series.r[1]
  local radial1 = series.r[#series.r]
  local limit = math.min(cfg.rmax, radial1)
  local seed_columns = math.max(2, math.ceil(
    STREAM_SEED_ANGULAR * series.density * theta_span / STREAM_WRAP))
  local seed_rows = math.max(2, math.ceil(
    STREAM_SEED_RADIAL * series.density))
  local occupied = {}
  local lines = {}
  local point_count = 0
  local closed_count = 0
  local truncated = false

  for row = 1, seed_rows do
    if #lines >= series.max_lines or point_count >= series.max_points then
      truncated = true
      break
    end
    local radial = radial0 + (limit - radial0) * row / (seed_rows + 1)
    for column = 1, seed_columns do
      if #lines >= series.max_lines or point_count >= series.max_points then
        truncated = true
        break
      end
      local stagger = (row % 2 == 0) and 0.25 or -0.25
      local fraction = (column - 0.5 + stagger) / seed_columns
      if periodic then
        fraction = fraction % 1
      else
        fraction = math.max(0, math.min(1, fraction))
      end
      local seed_theta = theta0 + theta_span * fraction
      local u, v = stream_sample(series, seed_theta, radial)
      if u ~= nil and u * u + v * v > 1e-24 then
        local bin = stream_bin(series, seed_theta, radial)
        if not occupied[bin] then
          local forward, closed = stream_trace(series, figure, seed_theta,
            radial, step, limit, series.max_steps)
          local combined = {}
          if closed then
            -- A closed orbit only needs one direction; joining the endpoint
            -- back to the seed closes the ring without drawing it twice.
            for index = 1, #forward do
              combined[index] = forward[index]
            end
            combined[#combined + 1] = {
              theta = seed_theta,
              r = radial,
            }
          else
            local backward = stream_trace(series, figure, seed_theta,
              radial, -step, limit, series.max_steps)
            for index = #backward, 2, -1 do
              combined[#combined + 1] = backward[index]
            end
            for index = 1, #forward do
              combined[#combined + 1] = forward[index]
            end
          end
          local remaining = series.max_points - point_count
          local line_closed = closed
          if #combined > remaining then
            local trimmed = {}
            for index = 1, remaining do
              trimmed[index] = combined[index]
            end
            combined = trimmed
            line_closed = false
            truncated = true
          end
          if #combined >= 3 and
              stream_overlap(series, combined, occupied) <=
              STREAM_MAX_OVERLAP then
            for _, point in ipairs(combined) do
              occupied[stream_bin(series, point.theta, point.r)] = true
            end
            local distances, arc_length = stream_arc_metrics(figure, combined)
            combined.arc_length = arc_length
            combined.seed_theta = seed_theta
            combined.seed_r = radial
            combined.closed = line_closed
            if series.arrows and series.style.head > 0 then
              combined.arrows = stream_arrows(figure, combined, distances,
                arc_length, series.arrow_fraction)
            else
              combined.arrows = {}
            end
            if line_closed then closed_count = closed_count + 1 end
            lines[#lines + 1] = combined
            point_count = point_count + #combined
          end
        end
      end
    end
  end

  return {
    lines = lines,
    points = point_count,
    step = step,
    automatic = automatic,
    periodic = periodic,
    closed_count = closed_count,
    truncated = truncated,
  }
end

-- The series layer clips streamplot paths and glyphs to the polar circle.
-- Arrow triangles are built in screen space, so a large `head` can put a
-- vertex outside that circle even when the anchor is inside.  Project such
-- vertices back onto the circle: every rendered vertex then lies inside the
-- frame, and the scene export can report the same clipping flags without
-- relying on SVG's clip path.
local function stream_clip_vertex(geom, x, y)
  local dx, dy = x - geom.cx, y - geom.cy
  local distance = math.sqrt(dx * dx + dy * dy)
  -- Coordinates are formatted to three decimals; keep a small inward margin
  -- so rounding cannot push a clipped vertex back over the frame circle.
  local limit = geom.radius - 0.001
  if distance <= limit or distance < 1e-12 then
    return x, y, false
  end
  local scale = limit / distance
  return geom.cx + dx * scale, geom.cy + dy * scale, true
end

-- One arrow triangle in SVG user units.  Returns the three vertices and
-- whether any of them had to be pulled back to the clip circle.
local function stream_arrow_geometry(figure, cfg, geom, arrow, head, headwidth)
  local x, y = M.point(figure, cfg, geom, arrow.theta, arrow.r)
  local radians = math.rad(arrow.angle)
  local ux, uy = math.cos(radians), math.sin(radians)
  local half = head * (headwidth or 0.45)
  local px, py = -uy * half, ux * half
  local tip_x = x + ux * head * 0.5
  local tip_y = y + uy * head * 0.5
  local neck_x = x - ux * head * 0.5
  local neck_y = y - uy * head * 0.5
  local left_x, left_y = neck_x + px, neck_y + py
  local right_x, right_y = neck_x - px, neck_y - py
  local clipped = false
  local outside
  tip_x, tip_y, outside = stream_clip_vertex(geom, tip_x, tip_y)
  clipped = clipped or outside
  left_x, left_y, outside = stream_clip_vertex(geom, left_x, left_y)
  clipped = clipped or outside
  right_x, right_y, outside = stream_clip_vertex(geom, right_x, right_y)
  clipped = clipped or outside
  return tip_x, tip_y, left_x, left_y, right_x, right_y, clipped
end

local function render_streamplot(series, figure, cfg, geom, buf)
  local built = build_streamplot(series, figure, cfg)
  local style = series.style
  local line_alpha = style.linealpha or style.alpha
  local stroke_opacity = line_alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(line_alpha)) or ""
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end
  local arrow_count = 0
  local clipped_arrow_count = 0
  local arrow_geometry = {}
  for line_index, points in ipairs(built.lines) do
    local line_geometry = {}
    for arrow_index, arrow in ipairs(points.arrows or {}) do
      local tip_x, tip_y, left_x, left_y, right_x, right_y, clipped =
        stream_arrow_geometry(figure, cfg, geom, arrow, style.head,
          style.headwidth)
      line_geometry[arrow_index] = {
        tip_x = tip_x, tip_y = tip_y,
        left_x = left_x, left_y = left_y,
        right_x = right_x, right_y = right_y,
        clipped = clipped,
      }
      arrow_count = arrow_count + 1
      if clipped then clipped_arrow_count = clipped_arrow_count + 1 end
    end
    arrow_geometry[line_index] = line_geometry
  end
  local dash = ""
  if style.linestyle == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    dash = ' stroke-dasharray="1.5 3"'
  end

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-streamplot" data-cols="%d" data-rows="%d" data-lines="%d" data-points="%d" data-arrow-count="%d" data-clipped-arrow-count="%d" data-step="%s" data-step-mode="%s" data-density="%s" data-max-steps="%d" data-max-lines="%d" data-max-points="%d" data-arrows="%s" data-head="%s" data-linestyle="%s" data-arrow-fraction="%s" data-closed-lines="%d" data-arc-length-unit="data_radius_units" data-clip="polar-circle" data-periodic="%s" data-truncated="%s"%s>',
    #series.theta, #series.r, #built.lines, built.points, arrow_count,
    clipped_arrow_count, util.fmt(built.step),
    built.automatic and "auto" or "explicit",
    util.fmt(series.density), series.max_steps, series.max_lines,
    series.max_points, series.arrows and "true" or "false",
    util.fmt(style.head), style.linestyle, util.fmt(series.arrow_fraction),
    built.closed_count, built.periodic and "true" or "false",
    built.truncated and "true" or "false", label)

  for line_index, points in ipairs(built.lines) do
    local arrows = points.arrows or {}
    local geometries = arrow_geometry[line_index] or {}
    local line_clipped = 0
    for _, geometry in ipairs(geometries) do
      if geometry.clipped then line_clipped = line_clipped + 1 end
    end
    buf[#buf + 1] = string.format(
      '   <g class="polar-streamline" data-index="%d" data-points="%d" data-arrows="%d" data-clipped-arrows="%d" data-closed="%s" data-seed-theta="%s" data-seed-r="%s" data-arc-length="%s">',
      line_index, #points, #arrows, line_clipped,
      points.closed and "true" or "false",
      util.fmt(points.seed_theta), util.fmt(points.seed_r),
      util.fmt(points.arc_length))
    if style.linewidth > 0 and style.linestyle ~= "none" then
      local commands = {}
      for point_index, point in ipairs(points) do
        local x, y = M.point(figure, cfg, geom, point.theta, point.r)
        commands[point_index] = string.format("%s %s %s",
          point_index == 1 and "M" or "L", util.fmt(x), util.fmt(y))
      end
      buf[#buf + 1] = string.format(
        '    <path class="polar-streamline-path" d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="%s" stroke-linejoin="%s"%s%s/>',
        table.concat(commands, " "), style.color,
        util.fmt(style.linewidth), style.linecap or "round",
        style.linejoin or "round", dash, stroke_opacity)
    end
    local arrow_alpha = style.arrowalpha or style.alpha or 1
    local arrow_fill = arrow_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(arrow_alpha)) or ""
    local arrow_outline = ""
    if style.headedgecolor ~= nil and (style.headedgewidth or 1) > 0 then
      local edge_alpha = style.headedgealpha or arrow_alpha
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local head_join = style.headlinejoin ~= nil and
        style.headlinejoin ~= "miter" and
        string.format(' stroke-linejoin="%s"', style.headlinejoin) or ""
      local head_dash = ""
      if style.headlinestyle == "dashed" then
        head_dash = ' stroke-dasharray="6 4"'
      elseif style.headlinestyle == "dotted" then
        head_dash = ' stroke-dasharray="2 3"'
      end
      arrow_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s',
        style.headedgecolor, util.fmt(style.headedgewidth or 1), edge_opacity,
        head_join, head_dash)
    end
    for arrow_index, arrow in ipairs(arrows) do
      local geometry = geometries[arrow_index]
      buf[#buf + 1] = string.format(
        '    <polygon class="polar-stream-arrow" data-index="%d" data-fraction="%s" data-theta="%s" data-r="%s" data-angle="%s" data-clipped="%s" points="%s,%s %s,%s %s,%s" fill="%s"%s%s/>',
        arrow.index, util.fmt(arrow.fraction),
        util.fmt(arrow.theta), util.fmt(arrow.r),
        util.fmt(arrow.angle),
        geometry.clipped and "true" or "false",
        util.fmt(geometry.tip_x), util.fmt(geometry.tip_y),
        util.fmt(geometry.left_x), util.fmt(geometry.left_y),
        util.fmt(geometry.right_x), util.fmt(geometry.right_y),
        style.arrowcolor or style.color, arrow_fill, arrow_outline)
    end
    buf[#buf + 1] = '   </g>'
  end
  buf[#buf + 1] = '  </g>'
end

local function render_heatmap(heatmap, figure, cfg, geom, buf)
  local state = figure._polar
  local outer_value = heatmap_rmax(state, heatmap)
  local outer = geom.radius * outer_value / cfg.rmax
  local inner = geom.radius * heatmap.rmin / cfg.rmax
  local span = heatmap.theta_max - heatmap.theta_min
  local full_turn = span >= 2 * math.pi - 1e-9
  local sweep = (state.theta_direction or 1) < 0 and 1 or 0
  local opacity = ""
  if heatmap.alpha < 1 then
    opacity = string.format(' fill-opacity="%s"', util.fmt(heatmap.alpha))
  end
  local dash = ""
  if heatmap.linestyle == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif heatmap.linestyle == "dotted" then
    dash = ' stroke-dasharray="2 3"'
  end
  local join = heatmap.linejoin ~= nil and heatmap.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', heatmap.linejoin) or ""
  local label = ""
  if heatmap.label ~= nil then
    label = string.format(' data-label="%s"',
      util.escape_xml(heatmap.label))
  end

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-heatmap" data-rows="%d" data-cols="%d" data-vmin="%s" data-vmax="%s" data-rmin="%s" data-rmax="%s" data-theta-min="%s" data-theta-max="%s"%s>',
    heatmap.rows, heatmap.cols, util.fmt(heatmap.vmin),
    util.fmt(heatmap.vmax), util.fmt(heatmap.rmin),
    util.fmt(outer_value), util.fmt(heatmap.theta_min),
    util.fmt(heatmap.theta_max), label)

  local function point_at(theta, radius)
    local display = M.theta_to_display(figure, theta)
    return geom.cx + radius * math.cos(display),
      geom.cy - radius * math.sin(display)
  end

  for row = 1, heatmap.rows do
    local inner_radius = inner + (outer - inner) * (row - 1) / heatmap.rows
    local outer_radius = inner + (outer - inner) * row / heatmap.rows
    for col = 1, heatmap.cols do
      local theta0 = heatmap.theta_min +
        span * (col - 1) / heatmap.cols
      local theta1 = heatmap.theta_min + span * col / heatmap.cols
      local color = colors.heat(heatmap.values[row][col], heatmap.vmin,
        heatmap.vmax)
      local cell_hatch = heatmap.hatches and heatmap.hatches[row][col] or
        heatmap.hatch
      local cell_fill = color
      if cell_hatch then
        cell_fill = "url(#" .. hatch_id(cell_hatch, color) .. ")"
      end
      local edge_color = heatmap.edgecolors and
        heatmap.edgecolors[row][col] or heatmap.edgecolor or color
      local edge_alpha = heatmap.edgealphas and
        heatmap.edgealphas[row][col] or
        (heatmap.edgealpha ~= nil and heatmap.edgealpha or heatmap.alpha)
      local cell_alpha = heatmap.alphas and heatmap.alphas[row][col] or
        heatmap.alpha
      local cell_opacity = cell_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(cell_alpha)) or ""
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local cell_width = heatmap.linewidths and
        heatmap.linewidths[row][col] or heatmap.linewidth or 0.35
      local cell_dash = dash
      if heatmap.linestyles ~= nil then
        local cell_style = heatmap.linestyles[row][col]
        if cell_style == "dashed" then
          cell_dash = ' stroke-dasharray="6 4"'
        elseif cell_style == "dotted" then
          cell_dash = ' stroke-dasharray="2 3"'
        else
          cell_dash = ""
        end
      end
      local cell_stroke = string.format(
        ' stroke="%s" stroke-width="%s"%s%s%s', edge_color,
        util.fmt(cell_width), edge_opacity, cell_dash, join)
      local shape
      if full_turn then
        if inner_radius <= 0.0005 then
          shape = string.format(
            '<circle class="polar-heatmap-cell" data-row="%d" data-col="%d" cx="%s" cy="%s" r="%s" fill="%s"%s%s/>',
            row, col, util.fmt(geom.cx), util.fmt(geom.cy),
            util.fmt(outer_radius), cell_fill, cell_opacity, cell_stroke)
        else
          shape = string.format(
            '<path class="polar-heatmap-cell" data-row="%d" data-col="%d" fill-rule="evenodd" d="M %s %s A %s %s 0 1 1 %s %s A %s %s 0 1 1 %s %s M %s %s A %s %s 0 1 0 %s %s A %s %s 0 1 0 %s %s Z" fill="%s"%s%s/>',
            row, col,
            util.fmt(geom.cx + outer_radius), util.fmt(geom.cy),
            util.fmt(outer_radius), util.fmt(outer_radius),
            util.fmt(geom.cx - outer_radius), util.fmt(geom.cy),
            util.fmt(outer_radius), util.fmt(outer_radius),
            util.fmt(geom.cx + outer_radius), util.fmt(geom.cy),
            util.fmt(geom.cx + inner_radius), util.fmt(geom.cy),
            util.fmt(inner_radius), util.fmt(inner_radius),
            util.fmt(geom.cx - inner_radius), util.fmt(geom.cy),
            util.fmt(inner_radius), util.fmt(inner_radius),
            util.fmt(geom.cx + inner_radius), util.fmt(geom.cy),
            cell_fill, cell_opacity, cell_stroke)
        end
      else
        local cell_span = theta1 - theta0
        local large = cell_span > math.pi and 1 or 0
        local ox0, oy0 = point_at(theta0, outer_radius)
        local ox1, oy1 = point_at(theta1, outer_radius)
        if inner_radius <= 0.0005 then
          shape = string.format(
            '<path class="polar-heatmap-cell" data-row="%d" data-col="%d" d="M %s %s L %s %s A %s %s 0 %d %d %s %s Z" fill="%s"%s%s/>',
            row, col, util.fmt(geom.cx), util.fmt(geom.cy),
            util.fmt(ox0), util.fmt(oy0), util.fmt(outer_radius),
            util.fmt(outer_radius), large, sweep, util.fmt(ox1),
            util.fmt(oy1), cell_fill, cell_opacity, cell_stroke)
        else
          local ix0, iy0 = point_at(theta0, inner_radius)
          local ix1, iy1 = point_at(theta1, inner_radius)
          shape = string.format(
            '<path class="polar-heatmap-cell" data-row="%d" data-col="%d" d="M %s %s A %s %s 0 %d %d %s %s L %s %s A %s %s 0 %d %d %s %s Z" fill="%s"%s%s/>',
            row, col, util.fmt(ox0), util.fmt(oy0), util.fmt(outer_radius),
            util.fmt(outer_radius), large, sweep, util.fmt(ox1),
            util.fmt(oy1), util.fmt(ix1), util.fmt(iy1),
            util.fmt(inner_radius), util.fmt(inner_radius), large,
            1 - sweep, util.fmt(ix0), util.fmt(iy0), cell_fill, cell_opacity,
            cell_stroke)
        end
      end
      buf[#buf + 1] = '   ' .. shape
    end
  end
  buf[#buf + 1] = '  </g>'
end

-- Project one normalized contour position onto the canvas.  `u` and `v` are
-- fractions of the field width and height, so both the renderer and the scene
-- exporter can resolve them against the effective radial extent.
local function contour_position(figure, cfg, geom, contour, u, v)
  local outer = contour_rmax(figure._polar, contour)
  local theta = contour.theta_min +
    (contour.theta_max - contour.theta_min) * u
  local radius = contour.rmin + (outer - contour.rmin) * v
  local x, y = M.point(figure, cfg, geom, theta, radius)
  return x, y, theta, radius
end

-- Forward declaration: the contour label planner is defined before the
-- shared geometry helpers, but uses the same overlap test as the legend.
local overlap_area

-- Direction of a contour segment in SVG user space, in degrees.  The polar
-- projection scales theta and r uniformly, so the tangent direction is
-- independent of the canvas geometry; the scene exporter relies on that.
local function contour_segment_angle(figure, cfg, geom, contour, segment)
  local u0, v0 = segment[1], segment[2]
  local du = segment[3] - segment[1]
  local dv = segment[4] - segment[2]
  local x0, y0 = contour_position(figure, cfg, geom, contour,
    u0 + du * 0.4, v0 + dv * 0.4)
  local x1, y1 = contour_position(figure, cfg, geom, contour,
    u0 + du * 0.6, v0 + dv * 0.6)
  local angle = math.deg(math.atan2(y1 - y0, x1 - x0))
  -- Keep labels upright: rotate by the equivalent angle in (-90, 90].
  if angle > 90 then
    angle = angle - 180
  elseif angle <= -90 then
    angle = angle + 180
  end
  return angle
end

-- Axis-aligned bounds of a rotated label, used for collision checks and for
-- keeping the whole label inside the circular clip.  The half height covers
-- the cap height of the 10 px label font plus the white contrast halo.
local function contour_label_box(x, y, value, angle, fontsize)
  local half_width = text.measure(value, fontsize or 10) / 2
  local half_height = (fontsize or 10) * 0.6
  local radians = math.rad(angle)
  local cosine = math.abs(math.cos(radians))
  local sine = math.abs(math.sin(radians))
  local extent_x = half_width * cosine + half_height * sine + 2
  local extent_y = half_width * sine + half_height * cosine + 2
  return {
    x = x - extent_x,
    y = y - extent_y,
    width = extent_x * 2,
    height = extent_y * 2,
  }, extent_x, extent_y
end

-- Pick a label anchor for one contour level.  Candidates are the midpoints of
-- every marching-squares segment; the farthest candidate that stays inside the
-- circle and clear of already placed labels, radial ticks, and annotations
-- wins.  Skipping a label is preferable to drawing unreadable overlapping
-- text.
local function contour_label_plan(figure, cfg, geom, contour, level_data,
    occupied)
  if not contour.labels or #level_data.segments == 0 then return nil end
  local value
  if contour.label_format ~= nil then
    local ok, formatted = pcall(string.format, contour.label_format,
      level_data.level)
    value = ok and formatted or util.fmt_tick(level_data.level)
  else
    value = util.fmt_tick(level_data.level)
  end
  local label_fontsize = contour.label_fontsize or 10
  local outer = contour_rmax(figure._polar, contour)
  local radial = outer - contour.rmin
  local best = nil

  for _, segment in ipairs(level_data.segments) do
    local u = (segment[1] + segment[3]) / 2
    local v = (segment[2] + segment[4]) / 2
    local x, y = contour_position(figure, cfg, geom, contour, u, v)
    local angle = contour_segment_angle(figure, cfg, geom, contour, segment)
    local box, extent_x, extent_y = contour_label_box(x, y, value, angle,
      label_fontsize)

    local dx, dy = x - geom.cx, y - geom.cy
    local distance = math.sqrt(dx * dx + dy * dy)
    local fits = true
    if distance > 0 then
      -- Shrink the anchor radially by the rotated box extent along that
      -- direction so the label never crosses the frame.
      local phi = math.atan2(dy, dx)
      local radial_extent = math.abs(extent_x * math.cos(phi)) +
        math.abs(extent_y * math.sin(phi))
      local limit = geom.radius - radial_extent - 1
      if limit <= 0 then
        fits = false
      elseif distance > limit then
        x = geom.cx + dx / distance * limit
        y = geom.cy + dy / distance * limit
        box = contour_label_box(x, y, value, angle, label_fontsize)
      end
    end

    if fits then
      for _, other in ipairs(occupied) do
        if overlap_area(box, other) > 0 then
          fits = false
          break
        end
      end
    end

    if fits then
      local radius = math.abs(contour.rmin + radial * v)
      if best == nil or radius > best.radius then
        best = {
          level = level_data.level,
          text = value,
          x = x,
          y = y,
          angle = angle,
          box = box,
          u = u,
          v = v,
          radius = radius,
        }
      end
    end
  end

  return best
end

local function render_contour(contour, figure, cfg, geom, buf, occupied)
  local style = contour.style
  local plans = {}
  local opacity = style.alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(style.alpha)) or ""
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"',
      util.escape_xml(style.label))
  end
  local outer = contour_rmax(figure._polar, contour)

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-contour" data-rows="%d" data-cols="%d" data-levels="%d" data-vmin="%s" data-vmax="%s" data-rmin="%s" data-rmax="%s" data-theta-min="%s" data-theta-max="%s"%s>',
    contour.rows, contour.cols, #contour.levels, util.fmt(contour.vmin),
    util.fmt(contour.vmax), util.fmt(contour.rmin), util.fmt(outer),
    util.fmt(contour.theta_min), util.fmt(contour.theta_max), label)

  for level_index, level_data in ipairs(contour.levels) do
    local level_style = level_data.linestyle or style.linestyle
    local dash = ""
    if level_style == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif level_style == "dotted" then
      dash = ' stroke-dasharray="1.5 3"'
    end
    local level_width = level_data.linewidth or style.linewidth
    local level_color = level_data.color or style.color
    local level_alpha = level_data.alpha or style.alpha
    local level_opacity = level_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(level_alpha)) or ""
    buf[#buf + 1] = string.format(
      '   <g class="polar-contour-level" data-level="%s">',
      util.fmt(level_data.level))
    for _, segment in ipairs(level_data.segments) do
      local theta0 = contour.theta_min +
        (contour.theta_max - contour.theta_min) * segment[1]
      local theta1 = contour.theta_min +
        (contour.theta_max - contour.theta_min) * segment[3]
      local radius0 = contour.rmin + (outer - contour.rmin) * segment[2]
      local radius1 = contour.rmin + (outer - contour.rmin) * segment[4]
      -- A straight line in (theta, r) space is a spiral in the projected
      -- frame.  Subdivide each marching-squares edge so long contours stay
      -- visually curved instead of becoming coarse chords.
      local angular = math.abs(theta1 - theta0)
      local radial = math.abs(radius1 - radius0) / cfg.rmax
      local steps = math.max(2, math.ceil(angular / (math.pi / 48)),
        math.ceil(radial * geom.radius / 5))
      if steps > 64 then steps = 64 end
      local points = {}
      for step = 0, steps do
        local t = step / steps
        local u = segment[1] + (segment[3] - segment[1]) * t
        local v = segment[2] + (segment[4] - segment[2]) * t
        local x, y = contour_position(figure, cfg, geom, contour, u, v)
        points[#points + 1] = util.fmt(x) .. " " .. util.fmt(y)
      end
      local level_cap = style.linecaps and style.linecaps[level_index] or
        style.linecap or "round"
      local level_join = style.linejoins and style.linejoins[level_index] or
        style.linejoin or "round"
      buf[#buf + 1] = string.format(
        '    <path class="polar-contour-line" d="M %s L %s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="%s" stroke-linejoin="%s"%s%s/>',
        points[1], table.concat(points, " L ", 2), level_color,
        util.fmt(level_width), level_cap, level_join, dash, level_opacity)
    end
    local plan = contour_label_plan(figure, cfg, geom, contour, level_data,
      occupied)
    if plan ~= nil then
      occupied[#occupied + 1] = plan.box
      plans[#plans + 1] = plan
      local baseline = plan.y + 3
      local fontsize = contour.label_fontsize or 10
      local background_color = contour.label_backgroundcolors and
        contour.label_backgroundcolors[level_index] or
        contour.label_backgroundcolor
      if background_color ~= nil then
        local pad = contour.label_backgroundpads and
          contour.label_backgroundpads[level_index] or
          contour.label_backgroundpad or 2
        local background_alpha = contour.label_backgroundalphas and
          contour.label_backgroundalphas[level_index] or
          contour.label_backgroundalpha or 1
        local background_corner = contour.label_backgroundcorners and
          contour.label_backgroundcorners[level_index] or
          contour.label_backgroundcorner or 2
        local background_edge = contour.label_backgroundedgecolors and
          contour.label_backgroundedgecolors[level_index] or
          contour.label_backgroundedgecolor
        local background_edge_width = contour.label_backgroundedgewidths and
          contour.label_backgroundedgewidths[level_index] or
          contour.label_backgroundedgewidth or 0
        local width = #plan.text * fontsize * 0.62
        local height = fontsize
        local border = ""
        if background_edge_width > 0 and background_edge ~= nil then
          local edge_alpha = contour.label_backgroundedgealphas and
            contour.label_backgroundedgealphas[level_index] or
            contour.label_backgroundedgealpha or 1
          local edge_opacity = edge_alpha < 1 and
            string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
          local bg_style = contour.label_backgroundlinestyles and
            contour.label_backgroundlinestyles[level_index] or
            contour.label_backgroundlinestyle or "solid"
          local bg_dash = ""
          if bg_style == "dashed" then
            bg_dash = ' stroke-dasharray="6 4"'
          elseif bg_style == "dotted" then
            bg_dash = ' stroke-dasharray="2 3"'
          end
          local bg_join_style = contour.label_backgroundlinejoins and
            contour.label_backgroundlinejoins[level_index] or
            contour.label_backgroundlinejoin
          local bg_join = bg_join_style ~= nil and
            bg_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', bg_join_style) or ""
          local bg_cap_style = contour.label_backgroundlinecaps and
            contour.label_backgroundlinecaps[level_index] or
            contour.label_backgroundlinecap
          local bg_cap = bg_cap_style ~= nil and bg_cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', bg_cap_style) or ""
          border = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
            background_edge, util.fmt(background_edge_width), edge_opacity,
            bg_dash, bg_join, bg_cap)
        end
        buf[#buf + 1] = string.format(
          '    <rect class="polar-contour-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s transform="rotate(%s %s %s)"/>',
          util.fmt(plan.x - width / 2 - pad),
          util.fmt(baseline - height + 2 - pad),
          util.fmt(width + 2 * pad), util.fmt(height + 2 * pad),
          util.fmt(background_corner), background_color,
          util.fmt(background_alpha), border,
          util.fmt(plan.angle), util.fmt(plan.x), util.fmt(baseline))
      end
      local weight = (contour.label_weight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', contour.label_weight) or ""
      local fontstyle = (contour.label_fontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', contour.label_fontstyle) or ""
      local label_alpha = contour.labelalphas and
        contour.labelalphas[level_index] or contour.labelalpha or 1
      local fill_alpha = label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(label_alpha)) or ""
      local halo_alpha = contour.label_halo_alphas and
        contour.label_halo_alphas[level_index] or
        contour.label_halo_alpha or 1
      local halo_opacity = halo_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
      local label_color = contour.label_colors and
        contour.label_colors[level_index] or
        contour.label_color or style.color
      local halo_color = contour.label_halo_colors and
        contour.label_halo_colors[level_index] or
        contour.label_halo_color or "#ffffff"
      local halo_width = contour.label_halo_widths and
        contour.label_halo_widths[level_index] or
        contour.label_halo_width or 2.5
      buf[#buf + 1] = string.format(
        '    <text class="polar-contour-label" data-level="%s" data-angle="%s" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle" paint-order="stroke" stroke="%s" stroke-width="%s" stroke-linejoin="round"%s%s transform="rotate(%s %s %s)"%s%s>%s</text>',
        util.fmt(plan.level), util.fmt(plan.angle), util.fmt(plan.x),
        util.fmt(baseline), util.fmt(fontsize),
        label_color, halo_color, util.fmt(halo_width), fill_alpha,
        halo_opacity, util.fmt(plan.angle), util.fmt(plan.x),
        util.fmt(baseline), weight, fontstyle, util.escape_xml(plan.text))
    end
    buf[#buf + 1] = '   </g>'
  end
  buf[#buf + 1] = '  </g>'
  return plans
end

local function render_errorbar(series, figure, cfg, geom, buf)
  local style = series.style
  local base_cap = style.capsize or 4
  local base_width = style.elinewidth or 1
  local base_color = style.ecolor or style.color
  local line_alpha = style.linealpha or style.alpha
  local opacity = ""
  if line_alpha < 1 then
    opacity = string.format(' stroke-opacity="%s"', util.fmt(line_alpha))
  end
  local error_dash = ""
  if style.elinestyle == "dashed" then
    error_dash = ' stroke-dasharray="6 4"'
  elseif style.elinestyle == "dotted" then
    error_dash = ' stroke-dasharray="2 3"'
  end
  local error_opacity = ""
  if (style.erroralpha or 1) < 1 then
    error_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(style.erroralpha))
  end
  local error_cap = string.format(' stroke-linecap="%s"',
    style.errorcapstyle or "round")
  local line_join = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local main_attrs = error_opacity .. error_dash .. error_cap .. line_join
  local cap_attrs = error_opacity .. error_cap
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', util.escape_xml(style.label))
  end
  local sweep = (figure._polar.theta_direction or 1) < 0 and 1 or 0

  buf[#buf + 1] = string.format(
    '  <g class="series series-polar-errorbar"%s>', label)
  for index = 1, #series.theta do
    local width = style.elinewidths and style.elinewidths[index] or base_width
    local cap = style.capsizes and style.capsizes[index] or base_cap
    local color = style.ecolors and style.ecolors[index] or base_color
    local err_alpha = style.erroralphas and style.erroralphas[index] or
      style.erroralpha or 1
    local err_style = style.elinestyles and style.elinestyles[index] or
      style.elinestyle
    local err_capstyle = style.errorcapstyles and style.errorcapstyles[index] or
      style.errorcapstyle or "round"
    local err_dash = ""
    if err_style == "dashed" then
      err_dash = ' stroke-dasharray="6 4"'
    elseif err_style == "dotted" then
      err_dash = ' stroke-dasharray="2 3"'
    end
    local err_opacity = err_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(err_alpha)) or ""
    local main_attrs = err_opacity .. err_dash ..
      string.format(' stroke-linecap="%s"', err_capstyle) .. line_join
    local cap_alpha = style.caplinealphas and style.caplinealphas[index] or
      style.caplinealpha or err_alpha
    local cap_opacity = cap_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(cap_alpha)) or ""
    local cap_capstyle = style.caplinecapstyles and
      style.caplinecapstyles[index] or style.caplinecapstyle or err_capstyle
    local cap_linestyle = style.caplinelestyles and
      style.caplinelestyles[index] or style.caplinelestyle or "solid"
    local cap_dash = ""
    if cap_linestyle == "dashed" then
      cap_dash = ' stroke-dasharray="6 4"'
    elseif cap_linestyle == "dotted" then
      cap_dash = ' stroke-dasharray="2 3"'
    end
    local cap_attrs = cap_opacity ..
      string.format(' stroke-linecap="%s"', cap_capstyle) .. cap_dash
    local cap_color = style.caplinecolors and style.caplinecolors[index] or
      style.caplinecolor or color
    local cap_width = style.caplinewidths and style.caplinewidths[index] or
      style.caplinewidth or width
    local theta = series.theta[index]
    local value = series.r[index]
    local radial = series.rerr and series.rerr[index] or 0
    if radial > 0 then
      local x0, y0 = M.point(figure, cfg, geom, theta, value - radial)
      local x1, y1 = M.point(figure, cfg, geom, theta, value + radial)
      buf[#buf + 1] = string.format(
        '   <line class="polar-errorbar polar-errorbar-r" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(x0), util.fmt(y0), util.fmt(x1), util.fmt(y1), color,
        util.fmt(width), main_attrs)
      if cap > 0 then
        local dx, dy = x1 - x0, y1 - y0
        local length = math.sqrt(dx * dx + dy * dy)
        if length > 1e-9 then
          local px, py = -dy / length * cap, dx / length * cap
          for _, endpoint in ipairs({ { x0, y0 }, { x1, y1 } }) do
            buf[#buf + 1] = string.format(
              '   <line class="polar-errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
              util.fmt(endpoint[1] - px), util.fmt(endpoint[2] - py),
              util.fmt(endpoint[1] + px), util.fmt(endpoint[2] + py),
              cap_color, util.fmt(cap_width), cap_attrs)
          end
        end
      end
    end

    local angular = series.thetaerr and series.thetaerr[index] or 0
    local radius = math.abs(value) / cfg.rmax * geom.radius
    if angular > 0 and radius > 1e-9 then
      if angular >= math.pi - 1e-12 then
        buf[#buf + 1] = string.format(
          '   <circle class="polar-errorbar polar-errorbar-theta" cx="%s" cy="%s" r="%s" fill="none" stroke="%s" stroke-width="%s"%s/>',
          util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(radius), color,
          util.fmt(width), main_attrs)
      else
        local x0, y0 = M.point(figure, cfg, geom, theta - angular, value)
        local x1, y1 = M.point(figure, cfg, geom, theta + angular, value)
        local large = angular * 2 > math.pi and 1 or 0
        buf[#buf + 1] = string.format(
          '   <path class="polar-errorbar polar-errorbar-theta" d="M %s %s A %s %s 0 %d %d %s %s" fill="none" stroke="%s" stroke-width="%s"%s/>',
          util.fmt(x0), util.fmt(y0), util.fmt(radius), util.fmt(radius),
          large, sweep, util.fmt(x1), util.fmt(y1), color, util.fmt(width),
          main_attrs)
        if cap > 0 then
          for _, point in ipairs({ { x0, y0 }, { x1, y1 } }) do
            local ux = (point[1] - geom.cx) / radius
            local uy = (point[2] - geom.cy) / radius
            buf[#buf + 1] = string.format(
              '   <line class="polar-errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
              util.fmt(point[1] - ux * cap), util.fmt(point[2] - uy * cap),
              util.fmt(point[1] + ux * cap), util.fmt(point[2] + uy * cap),
              cap_color, util.fmt(cap_width), cap_attrs)
          end
        end
      end
    end
  end

  local dash = ""
  if style.linestyle == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    dash = ' stroke-dasharray="1.5 3"'
  end
  if style.linestyle ~= "none" and #series.theta > 1 then
    local points = {}
    for index = 1, #series.theta do
      local x, y = M.point(figure, cfg, geom, series.theta[index],
        series.r[index])
      points[index] = util.fmt(x) .. "," .. util.fmt(y)
    end
    buf[#buf + 1] = string.format(
      '   <polyline class="polar-errorbar-line" points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="%s" stroke-linejoin="%s"%s%s/>',
      table.concat(points, " "), style.color, util.fmt(style.linewidth),
      style.linecap or "round", style.linejoin or "round", dash, opacity)
  end

  if style.marker ~= nil then
    for index = 1, #series.theta do
      local x, y = M.point(figure, cfg, geom, series.theta[index],
        series.r[index])
      local fill_alpha = style.markerfillalphas and
        style.markerfillalphas[index] or style.markerfillalpha or style.alpha
      local edge_alpha = style.markeredgealphas and
        style.markeredgealphas[index] or style.markeredgealpha or style.alpha
      local marker_opacity = fill_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
      local marker_stroke_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local marker_size = style.markersizes and style.markersizes[index] or
        style.markersize or 4
      local marker_fill = style.markerfacecolors and
        style.markerfacecolors[index] or style.markerfacecolor or style.color
      local marker_hatch = style.markerhatches and
        style.markerhatches[index] or style.markerhatch
      if marker_hatch then
        marker_fill = "url(#" .. hatch_id(marker_hatch, marker_fill) .. ")"
      end
      local marker_edge = style.markeredgecolors and
        style.markeredgecolors[index] or style.markeredgecolor
      local marker_outline = ""
      local edge_style = style.markeredgelinestyles and
        style.markeredgelinestyles[index] or style.markeredgelinestyle or
        "solid"
      if marker_edge ~= nil and edge_style ~= "none" then
        local edge_width = style.markeredgewidths and
          style.markeredgewidths[index] or style.markeredgewidth or 1
        local join_style = style.markeredgejoins and
          style.markeredgejoins[index] or style.markeredgejoin
        local join = join_style ~= nil and join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', join_style) or ""
        local cap_style = style.markeredgecaps and
          style.markeredgecaps[index] or style.markeredgecap
        local cap = cap_style ~= nil and cap_style ~= "butt" and
          string.format(' stroke-linecap="%s"', cap_style) or ""
        local dash = ""
        if edge_style == "dashed" then
          dash = ' stroke-dasharray="6 4"'
        elseif edge_style == "dotted" then
          dash = ' stroke-dasharray="2 3"'
        end
        marker_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          marker_edge, util.fmt(edge_width), marker_stroke_opacity, join, cap,
          dash)
      end
      local marker_angle = style.markerangles and
        style.markerangles[index] or 0
      local marker_name = style.markers and style.markers[index] or
        style.marker
      buf[#buf + 1] = markers.svg(marker_name, "marker", x, y,
        marker_size, marker_fill, marker_opacity, marker_outline,
        marker_angle)
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_grid(figure, cfg, geom, buf)
  local state = figure._polar
  local axes_style = figure._polar_axes_style or {}
  local grid_dash = ""
  if axes_style.grid_linestyle == "dashed" then
    grid_dash = ' stroke-dasharray="6 4"'
  elseif axes_style.grid_linestyle == "dotted" then
    grid_dash = ' stroke-dasharray="2 3"'
  end
  local grid_opacity = ""
  if (axes_style.grid_alpha or 1) < 1 then
    grid_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(axes_style.grid_alpha))
  end
  local grid_cap = axes_style.grid_capstyle ~= nil and
    string.format(' stroke-linecap="%s"', axes_style.grid_capstyle) or ""
  local function grid_override(color_key, alpha_key, width_key, style_key,
      cap_key)
    local attrs = ""
    if axes_style[color_key] ~= nil then
      attrs = attrs .. string.format(' stroke="%s"', axes_style[color_key])
    end
    if axes_style[alpha_key] ~= nil then
      attrs = attrs .. string.format(' stroke-opacity="%s"',
        util.fmt(axes_style[alpha_key]))
    end
    if axes_style[width_key] ~= nil then
      attrs = attrs .. string.format(' stroke-width="%s"',
        util.fmt(axes_style[width_key]))
    end
    local style = axes_style[style_key]
    if style == "dashed" then
      attrs = attrs .. ' stroke-dasharray="6 4"'
    elseif style == "dotted" then
      attrs = attrs .. ' stroke-dasharray="2 3"'
    end
    local cap = axes_style[cap_key]
    if cap ~= nil and cap ~= "butt" then
      attrs = attrs .. string.format(' stroke-linecap="%s"', cap)
    end
    return attrs
  end
  local theta_override = grid_override("theta_grid_color", "theta_grid_alpha",
    "theta_grid_width", "theta_grid_linestyle", "theta_grid_capstyle")
  local r_override = grid_override("r_grid_color", "r_grid_alpha",
    "r_grid_width", "r_grid_linestyle", "r_grid_capstyle")
  buf[#buf + 1] = string.format(
    '  <g class="polar-grid" stroke="%s" stroke-width="%s"%s%s%s>',
    axes_style.grid_color or GRID_COLOR,
    util.fmt(axes_style.grid_width or 1), grid_dash, grid_opacity, grid_cap)
  for _, angle in ipairs(cfg.theta_angles) do
    local display = state.theta_zero + state.theta_direction * angle
    local x = geom.cx + geom.radius * math.cos(display)
    local y = geom.cy - geom.radius * math.sin(display)
    buf[#buf + 1] = string.format(
      '   <line class="polar-spoke" x1="%s" y1="%s" x2="%s" y2="%s"%s/>',
      util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(x), util.fmt(y),
      theta_override)
  end
  for _, value in ipairs(cfg.rticks) do
    if value < cfg.rmax * (1 - 1e-9) then
      buf[#buf + 1] = string.format(
        '   <circle class="polar-circle" cx="%s" cy="%s" r="%s" fill="none"%s/>',
        util.fmt(geom.cx), util.fmt(geom.cy),
        util.fmt(geom.radius * value / cfg.rmax), r_override)
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_theta_labels(figure, cfg, geom, buf)
  local state = figure._polar
  buf[#buf + 1] = '  <g class="theta-ticks">'
  for index, angle in ipairs(cfg.theta_angles) do
    local display = state.theta_zero + state.theta_direction * angle
    local cosine, sine = math.cos(display), math.sin(display)
    local x = geom.cx + (geom.radius + 16) * cosine
    local y = geom.cy - (geom.radius + 16) * sine + 4
    local anchor = "middle"
    if cosine > 0.25 then
      anchor = "start"
    elseif cosine < -0.25 then
      anchor = "end"
    end
    local axes_style = figure._polar_axes_style or {}
    local tick_weight = axes_style.theta_tick_weight or
      axes_style.tick_weight or "normal"
    local weight = tick_weight ~= "normal" and
      string.format(' font-weight="%s"', tick_weight) or ""
    local style_attr = (axes_style.tick_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', axes_style.tick_fontstyle) or ""
    local tick_color = axes_style.theta_tick_color or
      axes_style.tick_color or TEXT_COLOR
    local tick_alpha = axes_style.theta_tick_alpha or
      axes_style.tick_alpha or 1
    local alpha_attr = tick_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(tick_alpha)) or ""
    local tick_size = axes_style.theta_tick_fontsize or
      axes_style.tick_fontsize or 11
    local theta_halo = ""
    local theta_halo_color = axes_style.theta_tick_halocolor or
      axes_style.tick_halocolor
    local theta_halo_width = axes_style.theta_tick_halowidth or
      axes_style.tick_halowidth or 2.5
    local theta_halo_alpha = axes_style.theta_tick_haloalpha or
      axes_style.tick_haloalpha or 1
    if theta_halo_color ~= nil and theta_halo_width > 0 then
      local opacity = theta_halo_alpha < 1 and
        string.format(' stroke-opacity="%s"',
          util.fmt(theta_halo_alpha)) or ""
      theta_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        theta_halo_color, util.fmt(theta_halo_width), opacity)
    end
    if axes_style.tick_backgroundcolor ~= nil or
        axes_style.theta_tick_backgroundcolor ~= nil then
      local pad = axes_style.theta_tick_backgroundpad or
        axes_style.tick_backgroundpad or 2
      local label = cfg.theta_labels[index]
      local text_width = #label * tick_size * 0.62
      local box_left = x - pad
      if anchor == "middle" then
        box_left = x - text_width / 2 - pad
      elseif anchor == "end" then
        box_left = x - text_width - pad
      end
      local bg_edge = ""
      local theta_bg_edge_color = axes_style.theta_tick_backgroundedgecolor or
        axes_style.tick_backgroundedgecolor
      if theta_bg_edge_color ~= nil then
        local edge_alpha = axes_style.theta_tick_backgroundedgealpha or
          axes_style.tick_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_style = axes_style.theta_tick_backgroundlinestyle or
          axes_style.tick_backgroundlinestyle
        local bg_dash = ""
        if bg_style == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif bg_style == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local theta_bg_join = axes_style.theta_tick_backgroundlinejoin or
          axes_style.tick_backgroundlinejoin
        local bg_join = theta_bg_join ~= nil and
          theta_bg_join ~= "miter" and
          string.format(' stroke-linejoin="%s"', theta_bg_join) or ""
        local theta_bg_cap = axes_style.theta_tick_backgroundlinecap or
          axes_style.tick_backgroundlinecap
        local bg_cap = theta_bg_cap ~= nil and
          theta_bg_cap ~= "butt" and
          string.format(' stroke-linecap="%s"', theta_bg_cap) or ""
        bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          theta_bg_edge_color,
          util.fmt(axes_style.theta_tick_backgroundedgewidth or
            axes_style.tick_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local theta_bg_fill = axes_style.theta_tick_backgroundcolor or
        axes_style.tick_backgroundcolor
      local theta_hatch = axes_style.theta_tick_backgroundhatch or
        axes_style.tick_backgroundhatch
      if theta_hatch and theta_bg_fill then
        theta_bg_fill = "url(#" ..
          hatch_id(theta_hatch, theta_bg_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '   <rect class="theta-tick-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(box_left), util.fmt(y - tick_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(tick_size + 2 * pad),
        util.fmt(axes_style.theta_tick_backgroundcorner or
          axes_style.tick_backgroundcorner or 2),
        theta_bg_fill,
        util.fmt(axes_style.theta_tick_backgroundalpha or
          axes_style.tick_backgroundalpha or 0.9), bg_edge)
    end
    buf[#buf + 1] = string.format(
      '   <text class="theta-tick" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s>%s</text>',
      util.fmt(x), util.fmt(y), util.fmt(tick_size),
      tick_color, anchor, weight, style_attr, alpha_attr,
      theta_halo, util.escape_xml(cfg.theta_labels[index]))
  end
  buf[#buf + 1] = '  </g>'
end

-- Radial tick labels normally sit on the vertical spoke.  The outermost one
-- would cross the frame, so its baseline is capped a few pixels inside.
local function radius_label_baseline(geom, fraction)
  local y = geom.cy - geom.radius * fraction + 4
  local limit = geom.cy - geom.radius + 13
  if y < limit then return limit, true end
  return y, false
end

local function render_radius_labels(figure, cfg, geom, buf)
  buf[#buf + 1] = '  <g class="r-ticks">'
  for index, value in ipairs(cfg.rticks) do
    local fraction = value / cfg.rmax
    local y, clamped = radius_label_baseline(geom, fraction)
    local axes_style = figure._polar_axes_style or {}
    local tick_weight = axes_style.r_tick_weight or
      axes_style.tick_weight or "normal"
    local weight = tick_weight ~= "normal" and
      string.format(' font-weight="%s"', tick_weight) or ""
    local style_attr = (axes_style.tick_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', axes_style.tick_fontstyle) or ""
    local tick_color = axes_style.r_tick_color or
      axes_style.tick_color or TEXT_COLOR
    local tick_alpha = axes_style.r_tick_alpha or axes_style.tick_alpha or 1
    local alpha_attr = tick_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(tick_alpha)) or ""
    local tick_size = axes_style.r_tick_fontsize or
      axes_style.tick_fontsize or 10
    local r_halo_color = axes_style.r_tick_halocolor or
      axes_style.tick_halocolor
    local r_halo_width = axes_style.r_tick_halowidth or
      axes_style.tick_halowidth or 2.5
    local r_halo = ' paint-order="stroke" stroke="#ffffff" stroke-width="2.5" stroke-linejoin="round"'
    local r_halo_alpha = axes_style.r_tick_haloalpha or
      axes_style.tick_haloalpha or 1
    if (r_halo_color ~= nil or axes_style.r_tick_halowidth ~= nil) and
        r_halo_width > 0 then
      local opacity = r_halo_alpha < 1 and
        string.format(' stroke-opacity="%s"',
          util.fmt(r_halo_alpha)) or ""
      r_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s" stroke-linejoin="round"%s',
        r_halo_color or "#ffffff", util.fmt(r_halo_width), opacity)
    elseif axes_style.r_tick_halowidth ~= nil and r_halo_width <= 0 then
      r_halo = ""
    end
    if axes_style.tick_backgroundcolor ~= nil or
        axes_style.r_tick_backgroundcolor ~= nil then
      local pad = axes_style.r_tick_backgroundpad or
        axes_style.tick_backgroundpad or 2
      local label = cfg.rlabels[index]
      local text_width = #label * tick_size * 0.62
      local bg_edge = ""
      local r_bg_edge_color = axes_style.r_tick_backgroundedgecolor or
        axes_style.tick_backgroundedgecolor
      if r_bg_edge_color ~= nil then
        local edge_alpha = axes_style.r_tick_backgroundedgealpha or
          axes_style.tick_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_style = axes_style.r_tick_backgroundlinestyle or
          axes_style.tick_backgroundlinestyle
        local bg_dash = ""
        if bg_style == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif bg_style == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local r_bg_join = axes_style.r_tick_backgroundlinejoin or
          axes_style.tick_backgroundlinejoin
        local bg_join = r_bg_join ~= nil and
          r_bg_join ~= "miter" and
          string.format(' stroke-linejoin="%s"', r_bg_join) or ""
        local r_bg_cap = axes_style.r_tick_backgroundlinecap or
          axes_style.tick_backgroundlinecap
        local bg_cap = r_bg_cap ~= nil and
          r_bg_cap ~= "butt" and
          string.format(' stroke-linecap="%s"', r_bg_cap) or ""
        bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          r_bg_edge_color,
          util.fmt(axes_style.r_tick_backgroundedgewidth or
            axes_style.tick_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local r_bg_fill = axes_style.r_tick_backgroundcolor or
        axes_style.tick_backgroundcolor
      local r_hatch = axes_style.r_tick_backgroundhatch or
        axes_style.tick_backgroundhatch
      if r_hatch and r_bg_fill then
        r_bg_fill = "url(#" .. hatch_id(r_hatch, r_bg_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '   <rect class="r-tick-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(geom.cx + 6 - pad), util.fmt(y - tick_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(tick_size + 2 * pad),
        util.fmt(axes_style.r_tick_backgroundcorner or
          axes_style.tick_backgroundcorner or 2),
        r_bg_fill,
        util.fmt(axes_style.r_tick_backgroundalpha or
          axes_style.tick_backgroundalpha or 0.9), bg_edge)
    end
    buf[#buf + 1] = string.format(
      '   <text class="r-tick" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="start"%s data-fraction="%s" data-clamped="%s"%s%s%s>%s</text>',
      util.fmt(geom.cx + 6), util.fmt(y), util.fmt(tick_size),
      tick_color, r_halo,
      util.fmt(fraction), clamped and "true" or "false", weight, style_attr,
      alpha_attr, util.escape_xml(cfg.rlabels[index]))
  end
  buf[#buf + 1] = '  </g>'
end

-- Vertical colorbar for the heatmap that requested one.  It is drawn outside
-- the polar clip so the bar and its labels stay crisp at the canvas edge.
local function render_colorbar(figure, geom, buf)
  local heatmap = colorbar_heatmap(figure)
  if heatmap == nil then return end
  local cb = figure._colorbar_style or {}
  local width = cb.width or COLORBAR_WIDTH
  local ticklength = cb.ticklength or 4
  local labelpad = cb.labelpad or 4
  local titlepad = cb.titlepad or 14
  local x, y, width, height = colorbar_geometry(geom, width)
  local vmin, vmax = heatmap.vmin, heatmap.vmax
  local values = colorbar_ticks(heatmap)
  local source = heatmap.colorbar_tick_values ~= nil and "explicit" or
    "uniform"
  local span = vmax - vmin

  buf[#buf + 1] = string.format(
    '  <g class="polar-colorbar" data-orientation="vertical" data-vmin="%s" data-vmax="%s" data-ticks="%d" data-tick-source="%s" data-x="%s" data-y="%s" data-width="%s" data-height="%s">',
    util.fmt(vmin), util.fmt(vmax), #values, source, util.fmt(x), util.fmt(y),
    util.fmt(width), util.fmt(height))

  local steps = 40
  for index = 1, steps do
    local value = vmax - (vmax - vmin) * ((index - 0.5) / steps)
    buf[#buf + 1] = string.format(
      '   <rect class="colorbar-step" x="%s" y="%s" width="%s" height="%s" fill="%s"/>',
      util.fmt(x), util.fmt(y + height * (index - 1) / steps),
      util.fmt(width), util.fmt(height / steps + 0.5),
      colors.heat(value, vmin, vmax))
  end
  local frame_dash = ""
  if cb.framelinestyle == "dashed" then
    frame_dash = ' stroke-dasharray="6 4"'
  elseif cb.framelinestyle == "dotted" then
    frame_dash = ' stroke-dasharray="2 3"'
  end
  local frame_join = cb.framelinejoin ~= nil and
    cb.framelinejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', cb.framelinejoin) or ""
  local frame_cap = cb.framelinecap ~= nil and
    cb.framelinecap ~= "butt" and
    string.format(' stroke-linecap="%s"', cb.framelinecap) or ""
  buf[#buf + 1] = string.format(
    '   <rect class="colorbar-frame" x="%s" y="%s" width="%s" height="%s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
    util.fmt(x - 0.5), util.fmt(y - 0.5), util.fmt(width + 1),
    util.fmt(height + 1), cb.framecolor or AXIS_COLOR,
    util.fmt(cb.framelinewidth or 1),
    (cb.framealpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(cb.framealpha)) or "",
    frame_dash, frame_join, frame_cap)

  local max_label = 0
  for _, spec in ipairs({
    { "tickbackgroundcolors", cb.tickbackgroundcolors },
    { "tickbackgroundalphas", cb.tickbackgroundalphas },
    { "tickbackgroundpads", cb.tickbackgroundpads },
    { "tickbackgroundcorners", cb.tickbackgroundcorners },
    { "tickbackgroundedgecolors", cb.tickbackgroundedgecolors },
    { "tickbackgroundedgewidths", cb.tickbackgroundedgewidths },
    { "tickbackgroundedgealphas", cb.tickbackgroundedgealphas },
    { "tickbackgroundlinestyles", cb.tickbackgroundlinestyles },
    { "tickbackgroundlinejoins", cb.tickbackgroundlinejoins },
    { "tickhalocolors", cb.tickhalocolors },
    { "tickhalowidths", cb.tickhalowidths },
    { "tickhaloalphas", cb.tickhaloalphas },
    { "tickcolors", cb.tickcolors },
    { "tickalphas", cb.tickalphas },
    { "ticklengths", cb.ticklengths },
    { "ticklinewidths", cb.ticklinewidths },
    { "tickcapstyles", cb.tickcapstyles },
    { "ticklinestyles", cb.ticklinestyles },
    { "ticklinealphas", cb.ticklinealphas },
    { "ticklabelalphas", cb.ticklabelalphas },
    { "tickrotations", cb.tickrotations },
    { "labelpads", cb.labelpads },
    { "tickfontstyles", cb.tickfontstyles },
    { "tickweights", cb.tickweights },
    { "ticksizes", cb.ticksizes },
    { "tickformats", cb.tickformats },
  }) do
    if spec[2] ~= nil and #spec[2] ~= #values then
      error("luaplotlib: colorbar " .. spec[1] ..
        " must have one entry per tick", 2)
    end
  end
  for tick_index, value in ipairs(values) do
    local fraction = (value - vmin) / span
    local tick_y = y + height - height * fraction
    local label = colorbar_format(cb, value, tick_index)
    local measured = text.measure(label, cb.ticksizes and
      cb.ticksizes[tick_index] or cb.ticksize or 10)
    if measured > max_label then max_label = measured end
    local tick_color = cb.tickcolors and cb.tickcolors[tick_index] or
      cb.tickcolor
    local tick_length = cb.ticklengths and cb.ticklengths[tick_index] or
      ticklength
    local tick_size = cb.ticksizes and cb.ticksizes[tick_index] or
      cb.ticksize or 10
    local tick_line_width = cb.ticklinewidths and
      cb.ticklinewidths[tick_index] or cb.ticklinewidth or 1
    local tick_cap = cb.tickcapstyles and cb.tickcapstyles[tick_index] or
      cb.tickcapstyle
    local tick_cap_attr = tick_cap ~= nil and
      string.format(' stroke-linecap="%s"', tick_cap) or ""
    local tick_alpha = cb.tickalphas and cb.tickalphas[tick_index] or
      cb.tickalpha or 1
    local tick_line_alpha = cb.ticklinealphas and
      cb.ticklinealphas[tick_index] or cb.ticklinealpha or tick_alpha
    local tick_line_opacity = tick_line_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(tick_line_alpha)) or ""
    local tick_line_style = cb.ticklinestyles and
      cb.ticklinestyles[tick_index] or cb.ticklinestyle or "solid"
    local tick_dash = ""
    if tick_line_style == "dashed" then
      tick_dash = ' stroke-dasharray="6 4"'
    elseif tick_line_style == "dotted" then
      tick_dash = ' stroke-dasharray="2 3"'
    end
    buf[#buf + 1] = string.format(
      '   <line class="colorbar-tick" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" data-value="%s" data-fraction="%s"%s%s%s/>',
      util.fmt(x + width), util.fmt(tick_y),
      util.fmt(x + width + tick_length), util.fmt(tick_y),
      tick_color or AXIS_COLOR, util.fmt(tick_line_width), util.fmt(value),
      util.fmt(fraction), tick_cap_attr, tick_line_opacity, tick_dash)
    local entry_labelpad = cb.labelpads and cb.labelpads[tick_index] or
      labelpad
    local label_x = x + width + tick_length + entry_labelpad
    local label_y = tick_y + 3.5
    local tick_weight = cb.tickweights and cb.tickweights[tick_index] or
      cb.tickweight or "normal"
    local weight_attr = tick_weight ~= "normal" and
      string.format(' font-weight="%s"', tick_weight) or ""
    local tick_fontstyle = cb.tickfontstyles and
      cb.tickfontstyles[tick_index] or cb.tickfontstyle or "normal"
    local style_attr = tick_fontstyle ~= "normal" and
      string.format(' font-style="%s"', tick_fontstyle) or ""
    local tick_label_alpha = cb.ticklabelalphas and
      cb.ticklabelalphas[tick_index] or cb.ticklabelalpha or tick_alpha
    local alpha_attr = tick_label_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(tick_label_alpha)) or ""
    local tick_rotation = cb.tickrotations and
      cb.tickrotations[tick_index] or cb.tickrotation or 0
    local rotation_attr = ""
    if tick_rotation ~= 0 then
      rotation_attr = string.format(' transform="rotate(%s %s %s)"',
        util.fmt(tick_rotation), util.fmt(label_x), util.fmt(label_y))
    end
    local tick_halo_attr = ""
    local halo_color = cb.tickhalocolors and
      cb.tickhalocolors[tick_index] or cb.tickhalocolor
    local halo_width = cb.tickhalowidths and
      cb.tickhalowidths[tick_index] or cb.tickhalowidth or 2.5
    if halo_color ~= nil and halo_width > 0 then
      local halo_alpha = cb.tickhaloalphas and
        cb.tickhaloalphas[tick_index] or cb.tickhaloalpha or
        cb.haloalpha or 1
      local halo_opacity = halo_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
      tick_halo_attr = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        halo_color, util.fmt(halo_width), halo_opacity)
    end
    local bg_color = cb.tickbackgroundcolors and
      cb.tickbackgroundcolors[tick_index] or cb.tickbackgroundcolor
    if bg_color ~= nil then
      local pad = cb.tickbackgroundpads and
        cb.tickbackgroundpads[tick_index] or cb.tickbackgroundpad or 2
      local text_width = #label * tick_size * 0.62
      local bg_edge = ""
      local edge_color = cb.tickbackgroundedgecolors and
        cb.tickbackgroundedgecolors[tick_index] or
        cb.tickbackgroundedgecolor
      if edge_color ~= nil then
        local edge_width = cb.tickbackgroundedgewidths and
          cb.tickbackgroundedgewidths[tick_index] or
          cb.tickbackgroundedgewidth or 1
        local edge_alpha = cb.tickbackgroundedgealphas and
          cb.tickbackgroundedgealphas[tick_index] or
          cb.tickbackgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local tick_style = cb.tickbackgroundlinestyles and
          cb.tickbackgroundlinestyles[tick_index] or
          cb.tickbackgroundlinestyle
        local tick_dash = ""
        if tick_style == "dashed" then
          tick_dash = ' stroke-dasharray="6 4"'
        elseif tick_style == "dotted" then
          tick_dash = ' stroke-dasharray="2 3"'
        end
        local tick_join_style = cb.tickbackgroundlinejoins and
          cb.tickbackgroundlinejoins[tick_index] or
          cb.tickbackgroundlinejoin
        local tick_join = tick_join_style ~= nil and
          tick_join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', tick_join_style) or ""
        local tick_cap = cb.tickbackgroundlinecap ~= nil and
          cb.tickbackgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"', cb.tickbackgroundlinecap) or ""
        bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          edge_color, util.fmt(edge_width), edge_opacity, tick_dash,
          tick_join, tick_cap)
      end
      local bg_alpha = cb.tickbackgroundalphas and
        cb.tickbackgroundalphas[tick_index] or cb.tickbackgroundalpha or 0.9
      local bg_corner = cb.tickbackgroundcorners and
        cb.tickbackgroundcorners[tick_index] or cb.tickbackgroundcorner or 2
      local bg_fill = bg_color
      local tick_hatch = cb.tickbackgroundhatches and
        cb.tickbackgroundhatches[tick_index] or cb.tickbackgroundhatch
      if tick_hatch then
        bg_fill = "url(#" .. hatch_id(tick_hatch, bg_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '   <rect class="colorbar-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
        util.fmt(label_x - pad), util.fmt(label_y - tick_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(tick_size + 2 * pad),
        util.fmt(bg_corner), bg_fill, util.fmt(bg_alpha), bg_edge,
        rotation_attr)
    end
    buf[#buf + 1] = string.format(
      '   <text class="colorbar-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="start" data-value="%s" data-fraction="%s"%s%s%s%s%s>%s</text>',
      util.fmt(label_x), util.fmt(label_y),
      util.fmt(tick_size), tick_color or TEXT_COLOR,
      util.fmt(value), util.fmt(fraction), weight_attr, style_attr,
      alpha_attr, rotation_attr, tick_halo_attr, util.escape_xml(label))
  end
  if heatmap.colorbar_label ~= nil and heatmap.colorbar_label ~= "" then
    local label_x = x + width + ticklength + labelpad + max_label +
      titlepad
    local label_y = y + height / 2
    if cb.titlebackgroundcolor ~= nil then
      local pad = cb.titlebackgroundpad or 2
      local title_size = cb.labelsize or 11
      local text_width = #heatmap.colorbar_label * title_size * 0.62
      local edge = ""
      if cb.titlebackgroundedgecolor ~= nil then
        local edge_alpha = cb.titlebackgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local title_dash = ""
        if cb.titlebackgroundlinestyle == "dashed" then
          title_dash = ' stroke-dasharray="6 4"'
        elseif cb.titlebackgroundlinestyle == "dotted" then
          title_dash = ' stroke-dasharray="2 3"'
        end
        local cb_title_join = cb.titlebackgroundlinejoin ~= nil and
          cb.titlebackgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            cb.titlebackgroundlinejoin) or ""
        local cb_title_cap = cb.titlebackgroundlinecap ~= nil and
          cb.titlebackgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            cb.titlebackgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          cb.titlebackgroundedgecolor,
          util.fmt(cb.titlebackgroundedgewidth or 1), edge_opacity,
          title_dash, cb_title_join, cb_title_cap)
      end
      local title_fill = cb.titlebackgroundcolor
      if cb.titlebackgroundhatch then
        title_fill = "url(#" ..
          hatch_id(cb.titlebackgroundhatch, title_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '   <rect class="colorbar-title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s" transform="rotate(-90 %s %s)"%s/>',
        util.fmt(label_x - text_width / 2 - pad),
        util.fmt(label_y - title_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(title_size + 2 * pad),
        util.fmt(cb.titlebackgroundcorner or 2),
        title_fill,
        util.fmt(cb.titlebackgroundalpha or 0.9),
        util.fmt(label_x), util.fmt(label_y), edge)
    end
    local title_halo_attr = ""
    if cb.titlehalocolor ~= nil and (cb.titlehalowidth or 2.5) > 0 then
      local halo_alpha = cb.titlehaloalpha or cb.haloalpha or 1
      local halo_opacity = halo_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
      title_halo_attr = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        cb.titlehalocolor, util.fmt(cb.titlehalowidth or 2.5), halo_opacity)
    end
    buf[#buf + 1] = string.format(
      '   <text class="colorbar-title" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle" transform="rotate(-90 %s %s)"%s%s%s%s>%s</text>',
      util.fmt(label_x), util.fmt(label_y), util.fmt(cb.labelsize or 11),
      cb.labelcolor or TEXT_COLOR,
      util.fmt(label_x), util.fmt(label_y),
      (cb.titleweight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', cb.titleweight) or "",
      (cb.titlefontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', cb.titlefontstyle) or "",
      (cb.titlealpha or 1) < 1 and
        string.format(' fill-opacity="%s"', util.fmt(cb.titlealpha)) or "",
      title_halo_attr, util.escape_xml(heatmap.colorbar_label))
  end
  buf[#buf + 1] = '  </g>'
end

local ANNOTATION_ANCHORS = {
  left = "start",
  center = "middle",
  right = "end",
}

-- Resolve an annotation's target and text layout once, including the canvas
-- clamp applied to the text box.  The legend planner uses the same boxes so
-- it can avoid covering a shifted label.
local function annotation_layout(figure, cfg, geom, annotation)
  local target_x, target_y = M.point(figure, cfg, geom,
    annotation.theta, annotation.r)
  local text_x, text_y
  if annotation.xytext ~= nil then
    text_x, text_y = M.point(figure, cfg, geom,
      annotation.xytext[1], annotation.xytext[2])
  elseif annotation.arrow ~= nil then
    text_x, text_y = target_x + 12, target_y - 12
  else
    text_x, text_y = target_x, target_y
  end

  local fontsize = annotation.fontsize or 12
  local align = annotation.align or "left"
  local anchor = ANNOTATION_ANCHORS[align] or "start"
  local box = text.bounds(text_x, text_y, annotation.text, fontsize, anchor)
  local padding = 2
  local shift_x, shift_y = 0, 0
  if box.x < padding then
    shift_x = padding - box.x
  elseif box.x + box.width > figure.width - padding then
    shift_x = figure.width - padding - (box.x + box.width)
  end
  if box.y < padding then
    shift_y = padding - box.y
  elseif box.y + box.height > figure.height - padding then
    shift_y = figure.height - padding - (box.y + box.height)
  end
  text_x, text_y = text_x + shift_x, text_y + shift_y
  box = text.bounds(text_x, text_y, annotation.text, fontsize, anchor)
  return {
    target_x = target_x,
    target_y = target_y,
    text_x = text_x,
    text_y = text_y,
    box = box,
    fontsize = fontsize,
    align = align,
    anchor = anchor,
    clamped = shift_x ~= 0 or shift_y ~= 0,
  }
end

local function render_annotations(figure, cfg, geom, buf)
  local annotations = figure._polar.annotations or {}
  if #annotations == 0 then return end

  buf[#buf + 1] = '  <g class="annotation-layer" data-clip="canvas">'
  for index, annotation in ipairs(annotations) do
    local layout = annotation_layout(figure, cfg, geom, annotation)
    local target_x, target_y = layout.target_x, layout.target_y
    local text_x, text_y = layout.text_x, layout.text_y
    local color = annotation.color or TEXT_COLOR
    local fontsize = layout.fontsize
    local align = layout.align
    local anchor = layout.anchor
    local clamped = layout.clamped

    buf[#buf + 1] = string.format(
      '   <g class="annotation" data-index="%d" data-theta="%s" data-r="%s" data-clamped="%s">',
      index, util.fmt(annotation.theta), util.fmt(annotation.r),
      clamped and "true" or "false")

    if annotation.background ~= nil then
      local background = annotation.background
      local pad = background.pad or 3
      local stroke = ""
      local edge_style = background.linestyle or "solid"
      local dash = ""
      if edge_style == "dashed" then
        dash = ' stroke-dasharray="6 4"'
      elseif edge_style == "dotted" then
        dash = ' stroke-dasharray="2 3"'
      end
      if background.edgecolor ~= nil then
        local edge_alpha = background.edgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local join = background.linejoin ~= nil and
          background.linejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"', background.linejoin) or ""
        local cap = background.linecap ~= nil and
          background.linecap ~= "butt" and
          string.format(' stroke-linecap="%s"', background.linecap) or ""
        stroke = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          background.edgecolor, util.fmt(background.linewidth or 1), dash,
          edge_opacity, join, cap)
      end
      local bg_fill = background.color
      if background.hatch then
        bg_fill = "url(#" .. hatch_id(background.hatch, bg_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '    <rect class="annotation-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(layout.box.x - pad), util.fmt(layout.box.y - pad),
        util.fmt(layout.box.width + 2 * pad),
        util.fmt(layout.box.height + 2 * pad),
        util.fmt(background.radius or 2), bg_fill,
        util.fmt(background.alpha), stroke)
    end

    if annotation.arrow ~= nil then
      local dx = target_x - text_x
      local dy = target_y - text_y
      local length = math.sqrt(dx * dx + dy * dy)
      if length > 0.0005 then
        local arrow = annotation.arrow
        local ux, uy = dx / length, dy / length
        local shrink = math.min(arrow.shrink or 0, length - 0.0005)
        local tip_x = target_x - ux * shrink
        local tip_y = target_y - uy * shrink
        local effective_length = length - shrink
        local dash = ""
        if arrow.linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
        elseif arrow.linestyle == "dotted" then dash = ' stroke-dasharray="2 3"' end
        local shaft_alpha = arrow.shaftalpha or arrow.alpha or 1
        local opacity = shaft_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(shaft_alpha)) or ""
        buf[#buf + 1] = string.format(
          '    <line class="annotation-arrow" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="%s"%s%s/>',
          util.fmt(text_x), util.fmt(text_y), util.fmt(tip_x),
          util.fmt(tip_y), arrow.color or color,
          util.fmt(arrow.linewidth or 1.5), arrow.capstyle or "round",
          dash, opacity)
        local head = arrow.head or 8
        if head > effective_length then head = effective_length end
        if head > 0 then
          local base_x, base_y = tip_x - ux * head, tip_y - uy * head
          local half = head * (arrow.headwidth or 0.5)
          local px, py = -uy * half, ux * half
          local head_fill_alpha = arrow.headfillalpha or
            arrow.headalpha or arrow.alpha or 1
          local fill_opacity = head_fill_alpha < 1 and
            string.format(' fill-opacity="%s"',
              util.fmt(head_fill_alpha)) or ""
          local head_fill_color = arrow.headcolor or arrow.color or color
          if arrow.headhatch then
            head_fill_color = "url(#" ..
              hatch_id(arrow.headhatch, head_fill_color) .. ")"
          end
          local head_stroke = ""
          local head_style = arrow.headlinestyle or "solid"
          if arrow.headedgecolor ~= nil and head_style ~= "none" then
            local head_edge_alpha = arrow.headedgealpha or
              arrow.headalpha or arrow.alpha or 1
            local edge_opacity = head_edge_alpha < 1 and
              string.format(' stroke-opacity="%s"',
                util.fmt(head_edge_alpha)) or ""
            local head_join = arrow.headlinejoin ~= nil and
              arrow.headlinejoin ~= "miter" and
              string.format(' stroke-linejoin="%s"', arrow.headlinejoin) or ""
            local head_dash = ""
            if head_style == "dashed" then
              head_dash = ' stroke-dasharray="6 4"'
            elseif head_style == "dotted" then
              head_dash = ' stroke-dasharray="2 3"'
            end
            head_stroke = string.format(
              ' stroke="%s" stroke-width="%s"%s%s%s',
              arrow.headedgecolor, util.fmt(arrow.headedgewidth or 1),
              edge_opacity, head_join, head_dash)
          end
          buf[#buf + 1] = string.format(
            '    <polygon class="annotation-arrow-head" points="%s,%s %s,%s %s,%s" fill="%s"%s%s/>',
            util.fmt(tip_x), util.fmt(tip_y),
            util.fmt(base_x + px), util.fmt(base_y + py),
            util.fmt(base_x - px), util.fmt(base_y - py),
            head_fill_color, fill_opacity, head_stroke)
        end
      end
    end
    local rotation = annotation.rotation or 0
    local rotation_attr = ""
    if rotation ~= 0 then
      rotation_attr = string.format(' transform="rotate(%s %s %s)"',
        util.fmt(rotation), util.fmt(text_x), util.fmt(text_y))
    end
    local weight_attr = ""
    if (annotation.fontweight or "normal") ~= "normal" then
      weight_attr = string.format(' font-weight="%s"', annotation.fontweight)
    end
    local style_attr = (annotation.fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', annotation.fontstyle) or ""
    local opacity_attr = (annotation.textalpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(annotation.textalpha)) or ""
    buf[#buf + 1] = string.format(
      '    <text class="annotation-text" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s" data-align="%s"%s%s%s%s>%s</text>',
      util.fmt(text_x), util.fmt(text_y), util.fmt(fontsize), color, anchor,
      align, rotation_attr, weight_attr, style_attr, opacity_attr,
      util.escape_xml(annotation.text))
    buf[#buf + 1] = '   </g>'
  end
  buf[#buf + 1] = '  </g>'
end

local function title_geometry(figure, geom)
  local loc = figure._title_loc or "center"
  if loc == "left" then return 8, "start" end
  if loc == "right" then return geom.width - 8, "end" end
  return geom.width / 2, "middle"
end

local function render_title(figure, geom, buf)
  if figure._title == nil then return end
  local x, anchor = title_geometry(figure, geom)
  local weight = figure._title_fontweight or "normal"
  local weight_attr = weight ~= "normal" and
    string.format(' font-weight="%s"', weight) or ""
  local style_attr = (figure._title_fontstyle or "normal") ~= "normal" and
    string.format(' font-style="%s"', figure._title_fontstyle) or ""
  local alpha_attr = (figure._title_alpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(figure._title_alpha)) or ""
  local title_halo = ""
  if figure._title_halocolor ~= nil and (figure._title_halowidth or 2.5) > 0 then
    local halo_opacity = (figure._title_haloalpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(figure._title_haloalpha)) or ""
    title_halo = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      figure._title_halocolor, util.fmt(figure._title_halowidth or 2.5),
      halo_opacity)
  end
  if figure._title_backgroundcolor ~= nil then
    local pad = figure._title_backgroundpad or 3
    local title_size = figure._title_fontsize or 18
    local text_width = #figure._title * title_size * 0.62
    local box_left = x - pad
    if anchor == "middle" then
      box_left = x - text_width / 2 - pad
    elseif anchor == "end" then
      box_left = x - text_width - pad
    end
    local edge = ""
    if figure._title_backgroundedgecolor ~= nil then
      local edge_alpha = figure._title_backgroundedgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local bg_dash = ""
      if figure._title_backgroundlinestyle == "dashed" then
        bg_dash = ' stroke-dasharray="6 4"'
      elseif figure._title_backgroundlinestyle == "dotted" then
        bg_dash = ' stroke-dasharray="2 3"'
      end
      local title_join = figure._title_backgroundlinejoin ~= nil and
        figure._title_backgroundlinejoin ~= "miter" and
        string.format(' stroke-linejoin="%s"',
          figure._title_backgroundlinejoin) or ""
      local title_cap = figure._title_backgroundlinecap ~= nil and
        figure._title_backgroundlinecap ~= "butt" and
        string.format(' stroke-linecap="%s"',
          figure._title_backgroundlinecap) or ""
      edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        figure._title_backgroundedgecolor,
        util.fmt(figure._title_backgroundedgewidth or 1), edge_opacity,
        bg_dash, title_join, title_cap)
    end
    local bg_fill = figure._title_backgroundcolor
    if figure._title_backgroundhatch then
      bg_fill = "url(#" .. hatch_id(figure._title_backgroundhatch, bg_fill) .. ")"
    end
    buf[#buf + 1] = string.format(
      '  <rect class="title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
      util.fmt(box_left), util.fmt(30 - title_size + 2 - pad),
      util.fmt(text_width + 2 * pad), util.fmt(title_size + 2 * pad),
      util.fmt(figure._title_backgroundcorner or 3),
      bg_fill,
      util.fmt(figure._title_backgroundalpha or 0.9), edge)
  end
  buf[#buf + 1] = string.format(
    '  <text class="title" x="%s" y="30" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s>%s</text>',
    util.fmt(x), util.fmt(figure._title_fontsize or 18),
    figure._title_color or TEXT_COLOR, anchor, weight_attr, style_attr,
    alpha_attr, title_halo, util.escape_xml(figure._title))
end

local function clamp(value, minimum, maximum)
  if value < minimum then return minimum end
  if value > maximum then return maximum end
  return value
end

-- Text boxes come from the shared approximate metrics module so legend
-- sizing, tick-aware placement, and annotation clamping agree.

local function text_box(x, baseline, value, fontsize, anchor)
  return text.bounds(x, baseline, value, fontsize, anchor)
end

function overlap_area(first, second)
  local left = math.max(first.x, second.x)
  local right = math.min(first.x + first.width, second.x + second.width)
  if right <= left then return 0 end
  local top = math.max(first.y, second.y)
  local bottom = math.min(first.y + first.height, second.y + second.height)
  if bottom <= top then return 0 end
  return (right - left) * (bottom - top)
end

local function point_in_box(x, y, box)
  return x >= box.x and x <= box.x + box.width and
    y >= box.y and y <= box.y + box.height
end

local function corners_inside(box, geom, margin)
  local limit = geom.radius - margin
  local xs = { box.x, box.x + box.width }
  local ys = { box.y, box.y + box.height }
  for _, x in ipairs(xs) do
    for _, y in ipairs(ys) do
      local dx, dy = x - geom.cx, y - geom.cy
      if dx * dx + dy * dy > limit * limit then
        return false
      end
    end
  end
  return true
end

local function legend_entries(figure)
  local entries = {}
  for _, heatmap in ipairs(figure._polar.heatmaps or {}) do
    local label = heatmap.label
    if label ~= nil and label ~= "" then
      entries[#entries + 1] = {
        kind = "heatmap",
        color = colors.heat((heatmap.vmin + heatmap.vmax) / 2,
          heatmap.vmin, heatmap.vmax),
        vmin = heatmap.vmin,
        vmax = heatmap.vmax,
        label = label,
      }
    end
  end
  for _, contour in ipairs(figure._polar.contours or {}) do
    local label = contour.style.label
    if label ~= nil and label ~= "" then
      entries[#entries + 1] = {
        kind = "contour",
        color = contour.style.color,
        label = label,
      }
    end
  end
  for _, series in ipairs(figure._polar.series) do
    local label = series.style.label
    if label ~= nil and label ~= "" then
      entries[#entries + 1] = {
        kind = series.kind,
        color = series.style.color,
        linestyle = series.style.linestyle,
        label = label,
      }
    end
  end
  return entries
end

-- Legend sizing uses measured text widths rather than character counts.
-- The swatch column is 28 user units wide; add left/right padding so every
-- label can be drawn completely inside its column.
local LEGEND_FONT_SIZE = 11
local LEGEND_SWATCH = 28
local LEGEND_PAD = 12

local function legend_dimensions(figure, geom, entries)
  local max_text = 0
  for _, entry in ipairs(entries) do
    local width = text.measure(entry.label, fontsize)
    if width > max_text then max_text = width end
  end

  local opts = figure._legend_opts or {
    loc = "upper right", frame = true, ncol = 1,
  }
  local border = opts.borderpad or 8
  local handle = opts.handlelength or 20
  local labelspacing = opts.labelspacing or 9
  local columnspacing = opts.columnspacing or border
  local handletextpad = opts.handletextpad or 8
  local titlepad = opts.titlepad or 0
  local fontsize = opts.fontsize or LEGEND_FONT_SIZE
  local title_size = opts.title_fontsize or fontsize
  local row_height = fontsize + labelspacing
  local requested_ncol = math.max(1, math.min(opts.ncol or 1, #entries))
  local title_width = 0
  local title_height = 0
  if opts.title ~= nil and opts.title ~= "" then
    title_width = text.measure(opts.title, title_size) + 2 * border
    title_height = math.max(fontsize + labelspacing,
      title_size + 11 + titlepad)
  end

  local max_width = math.max(40, geom.width - 16)
  local ncol = requested_ncol
  local rows, col_width, box_width
  while true do
    rows = math.ceil(#entries / ncol)
    local entry_width = math.max(60,
      handle + handletextpad + max_text + LEGEND_PAD)
    box_width = entry_width * ncol + (ncol - 1) * columnspacing
    if title_width > box_width then box_width = title_width end
    if box_width <= max_width or ncol == 1 then break end
    ncol = ncol - 1
  end
  if box_width > max_width then box_width = max_width end
  col_width = math.max(30,
    math.floor((box_width - (ncol - 1) * columnspacing) / ncol))

  local box_height = 2 * border - 4 + title_height + rows * row_height
  return {
    opts = opts,
    borderpad = border,
    handlelength = handle,
    labelspacing = labelspacing,
    columnspacing = columnspacing,
    handletextpad = handletextpad,
    titlepad = titlepad,
    fontsize = fontsize,
    title_fontsize = title_size,
    row_height = row_height,
    ncol = ncol,
    rows = rows,
    col_width = col_width,
    title_height = title_height,
    width = box_width,
    height = box_height,
    text_width = max_text,
  }
end

local LOC_ANGLES = {
  ["upper right"] = math.pi / 4,
  ["upper left"] = 3 * math.pi / 4,
  ["lower left"] = 5 * math.pi / 4,
  ["lower right"] = 7 * math.pi / 4,
  ["upper center"] = math.pi / 2,
  ["center right"] = 0,
  ["lower center"] = 3 * math.pi / 2,
  ["center left"] = math.pi,
}

-- Estimate the boxes occupied by theta and radius tick labels.  The legend
-- planner keeps its frame out of these boxes, so a polar legend never covers
-- an angular label even when the requested corner points at one.
local function tick_boxes(figure, cfg, geom)
  local state = figure._polar
  local theta_boxes, radius_boxes = {}, {}
  for index, angle in ipairs(cfg.theta_angles) do
    local display = state.theta_zero + state.theta_direction * angle
    local cosine = math.cos(display)
    local x = geom.cx + (geom.radius + 16) * cosine
    local y = geom.cy - (geom.radius + 16) * math.sin(display) + 4
    local anchor = "middle"
    if cosine > 0.25 then
      anchor = "start"
    elseif cosine < -0.25 then
      anchor = "end"
    end
    theta_boxes[index] = text_box(x, y, cfg.theta_labels[index], 11, anchor)
  end
  for index, value in ipairs(cfg.rticks) do
    local y = radius_label_baseline(geom, value / cfg.rmax)
    radius_boxes[index] = text_box(geom.cx + 6, y, cfg.rlabels[index], 10,
      "start")
  end
  return theta_boxes, radius_boxes
end

-- Boxes that contour labels should keep clear of: radial tick labels (drawn
-- above the series) and annotation text.  Angular labels live outside the
-- circle, so contour labels clamped inside the frame cannot reach them.
local function polar_label_obstacles(figure, cfg, geom)
  local _, radius_boxes = tick_boxes(figure, cfg, geom)
  local boxes = {}
  for _, box in ipairs(radius_boxes) do
    boxes[#boxes + 1] = box
  end
  for _, annotation in ipairs(figure._polar.annotations or {}) do
    local layout = annotation_layout(figure, cfg, geom, annotation)
    boxes[#boxes + 1] = layout.box
  end
  return boxes
end

local function legend_plan(figure, cfg, geom, extra_boxes)
  if not figure._legend_requested then return nil end
  local entries = legend_entries(figure)
  if #entries == 0 then return nil end
  local dims = legend_dimensions(figure, geom, entries)
  local width, height = dims.width, dims.height
  local opts = dims.opts
  local theta_boxes, radius_boxes = tick_boxes(figure, cfg, geom)
  local title_box = nil
  if figure._title ~= nil then
    local title_x, title_anchor = title_geometry(figure, geom)
    title_box = text.bounds(title_x, 30, figure._title,
      figure._title_fontsize or 18, title_anchor)
  end

  -- Keep the legend out of the reserved colorbar column as well.
  local colorbar_box = nil
  local bar_heatmap = colorbar_heatmap(figure)
  if bar_heatmap ~= nil then
    local bx, by, bw, bh = colorbar_geometry(geom)
    local max_label = 0
    for _, value in ipairs(colorbar_ticks(bar_heatmap)) do
      local measured = text.measure(colorbar_value(value), 10)
      if measured > max_label then max_label = measured end
    end
    local extra = 0
    if bar_heatmap.colorbar_label ~= nil and
        bar_heatmap.colorbar_label ~= "" then
      extra = 18
    end
    colorbar_box = {
      x = bx, y = by, width = bw + 8 + max_label + extra, height = bh,
    }
  end

  local data_points = {}
  for _, series in ipairs(figure._polar.series) do
    -- Streamplot grids are axes, not point lists; the streamlines themselves
    -- already cover the field area, so they do not add leader targets.
    if series.kind ~= "streamplot" then
      for index = 1, #series.theta do
        local x, y = M.point(figure, cfg, geom, series.theta[index],
          series.r[index])
        data_points[#data_points + 1] = { x, y }
      end
    end
  end

  local annotation_boxes = {}
  for _, annotation in ipairs(figure._polar.annotations or {}) do
    local layout = annotation_layout(figure, cfg, geom, annotation)
    annotation_boxes[#annotation_boxes + 1] = layout.box
    -- A leader arrow target is a data point too; keep the legend off it.
    data_points[#data_points + 1] = { layout.target_x, layout.target_y }
  end

  local candidates = {}
  local function add(x, y)
    if x < 2 or y < 2 or x + width > geom.width - 2 or
        y + height > geom.height - 2 then
      return
    end
    local box = { x = x, y = y, width = width, height = height }
    box.inside = corners_inside(box, geom, 4)
    candidates[#candidates + 1] = box
  end

  -- Prefer a frame that is fully inside the polar circle: angular labels are
  -- drawn outside the circle, so such a frame cannot cover them.  The box is
  -- placed tangent to the circle in each of the eight compass directions and
  -- the scoring step picks the direction closest to the requested location.
  local half_diagonal = math.sqrt(width * width + height * height) / 2
  local tangent_distance = geom.radius - 6 - half_diagonal
  if tangent_distance > 0 then
    local angles = {
      math.pi / 4, 3 * math.pi / 4, 5 * math.pi / 4, 7 * math.pi / 4,
      0, math.pi / 2, math.pi, 3 * math.pi / 2,
    }
    for _, angle in ipairs(angles) do
      add(geom.cx + tangent_distance * math.cos(angle) - width / 2,
        geom.cy - tangent_distance * math.sin(angle) - height / 2)
    end
  end

  -- Canvas corners sit outside the polar circle, where they cover neither the
  -- series nor the angular labels around the frame.  They are often the
  -- cleanest home for a legend on a square-ish canvas.
  local top_y = clamp(geom.cy - geom.radius - 24 - height, 2,
    geom.height - height - 2)
  local bottom_y = clamp(geom.cy + geom.radius + 24, 2,
    geom.height - height - 2)
  add(4, top_y)
  add(geom.width - width - 4, top_y)
  add(4, bottom_y)
  add(geom.width - width - 4, bottom_y)

  -- Fallback positions: the old corner boxes plus the canvas margins.  These
  -- matter when the legend is too large to fit inside the circle.
  local left, top = geom.cx - geom.radius, geom.cy - geom.radius
  local available = geom.radius * 2
  local inset = opts.borderaxespad or 8
  add(left + inset, top + inset)
  add(left + inset, top + available - height - inset)
  add(left + available - width - inset, top + inset)
  add(left + available - width - inset, top + available - height - inset)
  add(geom.cx - width / 2, math.max(4, top - 24 - height))
  add(geom.cx - width / 2, math.min(geom.height - height - 4,
    top + available + 24))
  add(geom.cx + geom.radius + 36, geom.cy - height / 2)
  add(geom.cx - geom.radius - 36 - width, geom.cy - height / 2)
  add(4, 4)
  add(geom.width - width - 4, 4)
  add(4, geom.height - height - 4)
  add(geom.width - width - 4, geom.height - height - 4)

  local target_angle = LOC_ANGLES[opts.loc]
  local target_x, target_y
  if opts.loc == "center" then
    target_x, target_y = geom.cx, geom.cy
  elseif opts.loc == "best" then
    target_x, target_y = geom.cx, geom.cy - geom.radius * 0.45
  else
    target_angle = target_angle or LOC_ANGLES["upper right"]
    target_x = geom.cx + geom.radius * 0.9 * math.cos(target_angle)
    target_y = geom.cy - geom.radius * 0.9 * math.sin(target_angle)
  end

  local function score(box)
    local penalty = 0
    local label_overlap = 0
    for _, tick in ipairs(theta_boxes) do
      label_overlap = label_overlap + overlap_area(box, tick)
    end
    for _, tick in ipairs(radius_boxes) do
      label_overlap = label_overlap + overlap_area(box, tick)
    end
    for _, annotation_box in ipairs(annotation_boxes) do
      label_overlap = label_overlap + overlap_area(box, annotation_box)
    end
    if title_box ~= nil then
      label_overlap = label_overlap + overlap_area(box, title_box)
    end
    if colorbar_box ~= nil then
      label_overlap = label_overlap + overlap_area(box, colorbar_box)
    end
    for _, extra in ipairs(extra_boxes or {}) do
      label_overlap = label_overlap + overlap_area(box, extra)
    end
    penalty = penalty + label_overlap * 10000

    local outside_samples = 0
    for _, fx in ipairs({ 0, 0.5, 1 }) do
      for _, fy in ipairs({ 0, 0.5, 1 }) do
        local dx = box.x + box.width * fx - geom.cx
        local dy = box.y + box.height * fy - geom.cy
        if dx * dx + dy * dy > geom.radius * geom.radius then
          outside_samples = outside_samples + 1
        end
      end
    end
    penalty = penalty + outside_samples * 4

    for _, point in ipairs(data_points) do
      if point_in_box(point[1], point[2], box) then
        penalty = penalty + 25
      end
    end

    local center_x = box.x + box.width / 2
    local center_y = box.y + box.height / 2
    local dx, dy = center_x - target_x, center_y - target_y
    penalty = penalty + math.sqrt(dx * dx + dy * dy)
    return penalty, label_overlap
  end

  local best, best_score, best_overlap = nil, nil, nil
  for _, box in ipairs(candidates) do
    local value, label_overlap = score(box)
    if best_score == nil or value < best_score then
      best, best_score, best_overlap = box, value, label_overlap
    end
  end

  -- Large legends can leave every coarse candidate touching a label.  Fall
  -- back to a bounded grid search for a label-free position in that case.
  if best_overlap ~= nil and best_overlap > 0 then
    for y = 4, math.max(4, geom.height - height - 4), 10 do
      for x = 4, math.max(4, geom.width - width - 4), 10 do
        local box = { x = x, y = y, width = width, height = height }
        local value, label_overlap = score(box)
        if label_overlap == 0 and
            (best_score == nil or value < best_score) then
          box.inside = corners_inside(box, geom, 4)
          best, best_score, best_overlap = box, value, label_overlap
        end
      end
    end
  end

  if best == nil then
    -- The canvas is smaller than the legend; clamp to the top-left.
    best = { x = 4, y = 4, width = width, height = height, inside = false }
  end

  return {
    x = best.x,
    y = best.y,
    width = width,
    height = height,
    entries = entries,
    ncol = dims.ncol,
    rows = dims.rows,
    col_width = dims.col_width,
    title_height = dims.title_height,
    text_width = dims.text_width,
    borderpad = dims.borderpad,
    handlelength = dims.handlelength,
    fontsize = dims.fontsize,
    title_fontsize = dims.title_fontsize,
    row_height = dims.row_height,
    opts = opts,
    loc = opts.loc or "upper right",
    placement = best.inside and "inside" or "outside",
  }
end

local function polar_swatch(entry, x, y, buf, length, opts, entry_index)
  length = length or 20
  opts = opts or {}
  local kind, color = entry.kind, entry.color
  if opts.handlecolors and entry_index then
    color = opts.handlecolors[entry_index] or color
  end
  local height = opts.handleheights and entry_index and
    opts.handleheights[entry_index] or opts.handleheight or 9
  local alpha = opts.handlealphas and entry_index and
    opts.handlealphas[entry_index] or opts.handlealpha or 1
  local fill_opacity = alpha < 1 and
    string.format(' fill-opacity="%s"', util.fmt(alpha)) or ""
  local stroke_opacity = alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(alpha)) or ""
  local edge_alpha = opts.handleedgealphas and entry_index and
    opts.handleedgealphas[entry_index] or opts.handleedgealpha or alpha
  local edge_opacity = edge_alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
  local edge = opts.handleedgecolors and entry_index and
    opts.handleedgecolors[entry_index] or opts.handleedgecolor
  local edge_width = opts.handleedgewidths and entry_index and
    opts.handleedgewidths[entry_index] or opts.handleedgewidth or 1
  local line_cap_style = opts.handlelinecaps and entry_index and
    opts.handlelinecaps[entry_index] or opts.handlelinecap or "round"
  local line_cap = string.format(' stroke-linecap="%s"', line_cap_style)
  local line_join_style = opts.handlelinejoins and entry_index and
    opts.handlelinejoins[entry_index] or opts.handlelinejoin
  local line_join = line_join_style ~= nil and line_join_style ~= "miter" and
    string.format(' stroke-linejoin="%s"', line_join_style) or ""
  local edge_join_style = opts.handleedgejoins and entry_index and
    opts.handleedgejoins[entry_index] or opts.handleedgejoin
  local edge_join = edge_join_style ~= nil and edge_join_style ~= "miter" and
    string.format(' stroke-linejoin="%s"', edge_join_style) or ""
  local line_dash = ""
  local line_style = opts.handlelinestyles and entry_index and
    opts.handlelinestyles[entry_index]
  if line_style == "dashed" then
    line_dash = ' stroke-dasharray="6 4"'
  elseif line_style == "dotted" then
    line_dash = ' stroke-dasharray="2 3"'
  end
  local edge_dash = ""
  local edge_style = opts.handleedgelinestyles and entry_index and
    opts.handleedgelinestyles[entry_index]
  if edge_style == "dashed" then
    edge_dash = ' stroke-dasharray="6 4"'
  elseif edge_style == "dotted" then
    edge_dash = ' stroke-dasharray="2 3"'
  end
  local rect_edge = edge ~= nil and
    string.format(' stroke="%s" stroke-width="%s"%s%s%s', edge,
      util.fmt(edge_width), edge_opacity, edge_dash, edge_join) or ""
  if kind == "scatter" then
    local radius = opts.handlemarkersizes and entry_index and
      opts.handlemarkersizes[entry_index] or opts.handlemarkersize or 4
    local outline = edge ~= nil and
      string.format(' stroke="%s" stroke-width="%s"%s%s%s', edge,
        util.fmt(edge_width), edge_opacity, edge_dash, edge_join) or ""
    local marker_fill_alpha = opts.handlemarkerfillalphas and entry_index and
      opts.handlemarkerfillalphas[entry_index] or alpha
    local marker_fill = marker_fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(marker_fill_alpha)) or ""
    local marker_name = opts.handlemarkers and entry_index and
      opts.handlemarkers[entry_index]
    local marker_angle = opts.handlemarkerangles and entry_index and
      opts.handlemarkerangles[entry_index] or 0
    if marker_name ~= nil or (opts.handlemarkerangles and entry_index) then
      buf[#buf + 1] = '   ' .. markers.svg(marker_name or "circle",
        "legend-swatch-marker", x + length / 2, y, radius, color,
        marker_fill, outline, marker_angle)
    else
      buf[#buf + 1] = string.format(
        '   <circle cx="%s" cy="%s" r="%s" fill="%s"%s%s/>',
        util.fmt(x + length / 2), util.fmt(y), util.fmt(radius), color,
        marker_fill, outline)
    end
  elseif kind == "heatmap" then
    local vmin = entry.vmin or 0
    local vmax = entry.vmax or vmin
    local steps = 5
    local step_height = opts.handleheight or 10
    for step = 1, steps do
      local value = vmin + (vmax - vmin) * (step - 0.5) / steps
      buf[#buf + 1] = string.format(
        '   <rect class="legend-swatch-step" x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>',
        util.fmt(x + (step - 1) * length / steps),
        util.fmt(y - step_height / 2), util.fmt(length / steps + 0.2),
        util.fmt(step_height), colors.heat(value, vmin, vmax),
        fill_opacity)
    end
  elseif kind == "quiver" then
    local width = opts.handlelinewidths and entry_index and
      opts.handlelinewidths[entry_index] or opts.handlelinewidth or 2
    buf[#buf + 1] = string.format(
      '   <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(x + length * 0.7), util.fmt(y),
      color, util.fmt(width), line_cap, stroke_opacity, line_join, line_dash)
    buf[#buf + 1] = string.format(
      '   <polygon points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
      util.fmt(x + length), util.fmt(y), util.fmt(x + length * 0.65),
      util.fmt(y - 3.5), util.fmt(x + length * 0.65), util.fmt(y + 3.5),
      color, fill_opacity)
  elseif kind == "streamplot" then
    local width = opts.handlelinewidth or 2
    local dash = ""
    if entry.linestyle == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif entry.linestyle == "dotted" then
      dash = ' stroke-dasharray="1.5 3"'
    end
    if entry.linestyle ~= "none" then
      buf[#buf + 1] = string.format(
        '   <path class="legend-swatch-streamplot" d="M %s %s Q %s %s %s %s T %s %s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
        util.fmt(x), util.fmt(y), util.fmt(x + length * 0.25),
        util.fmt(y - 5), util.fmt(x + length * 0.5), util.fmt(y),
        util.fmt(x + length * 0.8), util.fmt(y), color, util.fmt(width),
        line_cap, stroke_opacity, line_join, dash)
    end
    buf[#buf + 1] = string.format(
      '   <polygon points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
      util.fmt(x + length), util.fmt(y), util.fmt(x + length * 0.65),
      util.fmt(y - 3.5), util.fmt(x + length * 0.65), util.fmt(y + 3.5),
      color, fill_opacity)
  elseif kind == "bar" then
    buf[#buf + 1] = string.format(
      '   <rect x="%s" y="%s" width="%s" height="%s" rx="1" fill="%s"%s%s/>',
      util.fmt(x), util.fmt(y - height / 2), util.fmt(length),
      util.fmt(height), color, fill_opacity, rect_edge)
  elseif kind == "errorbar" then
    local width = opts.handlelinewidth or 2
    buf[#buf + 1] = string.format(
      '   <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(x + length), util.fmt(y), color,
      util.fmt(width), line_cap, stroke_opacity, line_join, line_dash)
    buf[#buf + 1] = string.format(
      '   <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
      util.fmt(x + length / 2), util.fmt(y - 3),
      util.fmt(x + length / 2), util.fmt(y + 3), color, util.fmt(width),
      stroke_opacity)
  else
    local width = opts.handlelinewidths and entry_index and
      opts.handlelinewidths[entry_index] or opts.handlelinewidth or 2.5
    buf[#buf + 1] = string.format(
      '   <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(x + length), util.fmt(y), color,
      util.fmt(width), line_cap, stroke_opacity, line_join, line_dash)
  end
end

local function render_legend(figure, cfg, geom, buf, extra_boxes)
  local plan = legend_plan(figure, cfg, geom, extra_boxes)
  if plan == nil then return end
  local x, y = plan.x, plan.y
  local opts = plan.opts

  buf[#buf + 1] = string.format(
    '  <g class="polar-legend" data-loc="%s" data-placement="%s" data-x="%s" data-y="%s" data-width="%s" data-height="%s" data-text-width="%s" data-framealpha="%s" data-borderpad="%s" data-handlelength="%s" data-fontsize="%s" data-title-fontsize="%s" data-markerfirst="%s" data-title-align="%s" data-fontweight="%s" data-title-fontweight="%s" data-labelspacing="%s" data-columnspacing="%s" data-handletextpad="%s" data-borderaxespad="%s" data-titlepad="%s">',
    util.escape_xml(plan.loc), plan.placement, util.fmt(x), util.fmt(y),
    util.fmt(plan.width), util.fmt(plan.height),
    util.fmt(plan.text_width or 0), util.fmt(opts.framealpha or 0.92),
    util.fmt(plan.borderpad or 8), util.fmt(plan.handlelength or 20),
    util.fmt(plan.fontsize or 11), util.fmt(plan.title_fontsize or 11),
    opts.markerfirst == false and "false" or "true",
    opts.title_align or "left", opts.fontweight or "normal",
    opts.title_fontweight or "bold",
    util.fmt(opts.labelspacing or 9),
    util.fmt(opts.columnspacing or opts.borderpad or 8),
    util.fmt(opts.handletextpad or 8),
    util.fmt(opts.borderaxespad or opts.borderpad or 8),
    util.fmt(opts.titlepad or 0))
  local framealpha = opts.framealpha or 0.92
  local facecolor = opts.facecolor or "#ffffff"
  local frame_fill = facecolor
  if opts.framehatch then
    frame_fill = "url(#" .. hatch_id(opts.framehatch, frame_fill) .. ")"
  end
  local edgecolor = opts.edgecolor or "#bbbbbb"
  local title_opacity = (opts.titlealpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(opts.titlealpha)) or ""
  local label_opacity = (opts.labelalpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(opts.labelalpha)) or ""
  local function text_halo(color, width, alpha_override)
    if color == nil or (width or 0) <= 0 then return "" end
    local alpha = alpha_override or opts.haloalpha or 1
    local opacity = alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(alpha)) or ""
    return string.format(' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      color, util.fmt(width), opacity)
  end
  if opts.frame ~= false then
    local frame_dash = ""
    if opts.framelinestyle == "dashed" then
      frame_dash = ' stroke-dasharray="6 4"'
    elseif opts.framelinestyle == "dotted" then
      frame_dash = ' stroke-dasharray="2 3"'
    end
    local frame_edge_opacity = (opts.frameedgealpha or 1) < 1 and
      string.format(' stroke-opacity="%s"',
        util.fmt(opts.frameedgealpha)) or ""
    local frame_join = opts.framelinejoin ~= nil and
      opts.framelinejoin ~= "miter" and
      string.format(' stroke-linejoin="%s"', opts.framelinejoin) or ""
    local frame_cap = opts.framelinecap ~= nil and
      opts.framelinecap ~= "butt" and
      string.format(' stroke-linecap="%s"', opts.framelinecap) or ""
    buf[#buf + 1] = string.format(
      '   <rect class="legend-frame" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(plan.width), util.fmt(plan.height),
      util.fmt(opts.framecorner or 3), frame_fill, util.fmt(framealpha),
      edgecolor, util.fmt(opts.framelinewidth or 1), frame_dash,
      frame_edge_opacity, frame_join, frame_cap)
  end
  if opts.title then
    local border = plan.borderpad or 8
    local title_x, title_anchor = x + border, "start"
    local align = opts.title_align or "left"
    if align == "center" then
      title_x = x + plan.width / 2
      title_anchor = "middle"
    elseif align == "right" then
      title_x = x + plan.width - border
      title_anchor = "end"
    end
    if opts.title_backgroundcolor ~= nil then
      local pad = opts.title_backgroundpad or 2
      local text_width = #opts.title * (plan.title_fontsize or 11) * 0.62
      local box_left = title_x - pad
      if title_anchor == "middle" then
        box_left = title_x - text_width / 2 - pad
      elseif title_anchor == "end" then
        box_left = title_x - text_width - pad
      end
      local edge = ""
      if opts.title_backgroundedgecolor ~= nil then
        local edge_alpha = opts.title_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local title_dash = ""
        if opts.title_backgroundlinestyle == "dashed" then
          title_dash = ' stroke-dasharray="6 4"'
        elseif opts.title_backgroundlinestyle == "dotted" then
          title_dash = ' stroke-dasharray="2 3"'
        end
        local title_join = opts.title_backgroundlinejoin ~= nil and
          opts.title_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            opts.title_backgroundlinejoin) or ""
        local title_cap = opts.title_backgroundlinecap ~= nil and
          opts.title_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            opts.title_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          opts.title_backgroundedgecolor,
          util.fmt(opts.title_backgroundedgewidth or 1), edge_opacity,
          title_dash, title_join, title_cap)
      end
      buf[#buf + 1] = string.format(
        '   <rect class="legend-title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(box_left),
        util.fmt(y + border + 3 - pad),
        util.fmt(text_width + 2 * pad),
        util.fmt((plan.title_fontsize or 11) + 2 * pad),
        util.fmt(opts.title_backgroundcorner or 2),
        opts.title_backgroundhatch and
          ("url(#" .. hatch_id(opts.title_backgroundhatch,
            opts.title_backgroundcolor) .. ")") or
          opts.title_backgroundcolor,
        util.fmt(opts.title_backgroundalpha or 0.9), edge)
    end
    local title_style = (opts.title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', opts.title_fontstyle) or ""
    local title_halo = text_halo(opts.titlehalocolor, opts.titlehalowidth,
      opts.titlehaloalpha or opts.haloalpha)
    buf[#buf + 1] = string.format(
      '   <text class="legend-title" x="%s" y="%s" font-size="%s" font-weight="%s" fill="%s"%s%s%s text-anchor="%s">%s</text>',
      util.fmt(title_x),
      util.fmt(y + border + (plan.title_fontsize or 11) + 3),
      util.fmt(plan.title_fontsize or 11),
      opts.title_fontweight or "bold", opts.titlecolor or TEXT_COLOR,
      title_opacity, title_style, title_halo, title_anchor,
      util.escape_xml(opts.title))
  end
  for index, entry in ipairs(plan.entries) do
    local column = math.floor((index - 1) / plan.rows) + 1
    local row = (index - 1) % plan.rows + 1
    local border = plan.borderpad or 8
    local handle = plan.handlelength or 20
    local entry_x = x + border +
      (column - 1) * (plan.col_width + (plan.columnspacing or border))
    local entry_y = y + (2 * border - 4) + plan.title_height +
      (row - 1) * (plan.row_height or 20)
    local function label_background(text, text_x, entry_index)
      local color = opts.labelbackgroundcolors and
        opts.labelbackgroundcolors[entry_index] or opts.labelbackgroundcolor
      if color == nil then return end
      local pad = opts.labelbackgroundpads and
        opts.labelbackgroundpads[entry_index] or opts.labelbackgroundpad or 2
      local font_size = plan.fontsize or 11
      local text_width = #text * font_size * 0.62
      local edge_color = opts.labelbackgroundedgecolors and
        opts.labelbackgroundedgecolors[entry_index] or opts.labelbackgroundedgecolor
      local edge = ""
      if edge_color ~= nil then
        local edge_width = opts.labelbackgroundedgewidths and
          opts.labelbackgroundedgewidths[entry_index] or
          opts.labelbackgroundedgewidth or 1
        local edge_alpha = opts.labelbackgroundedgealphas and
          opts.labelbackgroundedgealphas[entry_index] or
          opts.labelbackgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local label_style = opts.labelbackgroundlinestyles and
          opts.labelbackgroundlinestyles[entry_index] or
          opts.labelbackgroundlinestyle
        local label_dash = ""
        if label_style == "dashed" then
          label_dash = ' stroke-dasharray="6 4"'
        elseif label_style == "dotted" then
          label_dash = ' stroke-dasharray="2 3"'
        end
        local label_join_style = opts.labelbackgroundlinejoins and
          opts.labelbackgroundlinejoins[entry_index] or
          opts.labelbackgroundlinejoin
        local label_join = label_join_style ~= nil and
          label_join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', label_join_style) or ""
        local label_cap_style = opts.labelbackgroundlinecaps and
          opts.labelbackgroundlinecaps[entry_index] or
          opts.labelbackgroundlinecap
        local label_cap = label_cap_style ~= nil and
          label_cap_style ~= "butt" and
          string.format(' stroke-linecap="%s"', label_cap_style) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          edge_color, util.fmt(edge_width), edge_opacity, label_dash,
          label_join, label_cap)
      end
      local alpha = opts.labelbackgroundalphas and
        opts.labelbackgroundalphas[entry_index] or opts.labelbackgroundalpha or 0.9
      local corner = opts.labelbackgroundcorners and
        opts.labelbackgroundcorners[entry_index] or opts.labelbackgroundcorner or 2
      buf[#buf + 1] = string.format(
        '   <rect class="legend-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(text_x - pad),
        util.fmt(entry_y + font_size * 0.36 - font_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(font_size + 2 * pad),
        util.fmt(corner),
        opts.labelbackgroundhatch and
          ("url(#" .. hatch_id(opts.labelbackgroundhatch, color) .. ")") or
          color,
        util.fmt(alpha), edge)
    end
    if opts.markerfirst == false then
      local weight_attr = (opts.fontweight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', opts.fontweight) or ""
      local style_attr = (opts.fontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', opts.fontstyle) or ""
      label_background(entry.label, entry_x, index)
      local label_halo = text_halo(opts.labelhalocolors and opts.labelhalocolors[index] or
        opts.labelhalocolor, opts.labelhalowidths and
        opts.labelhalowidths[index] or opts.labelhalowidth,
        opts.labelhaloalphas and opts.labelhaloalphas[index] or opts.haloalpha)
      local entry_label_color = opts.labelcolors and
        opts.labelcolors[index] or opts.labelcolor or TEXT_COLOR
      local entry_label_alpha = opts.labelalphas and
        opts.labelalphas[index] or opts.labelalpha or 1
      local entry_label_opacity = entry_label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(entry_label_alpha)) or ""
      buf[#buf + 1] = string.format(
        '   <text x="%s" y="%s" font-size="%s" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(entry_x),
        util.fmt(entry_y + (plan.fontsize or 11) * 0.36),
        util.fmt(plan.fontsize or 11), entry_label_color,
        entry_label_opacity, weight_attr, style_attr, label_halo,
        util.escape_xml(entry.label))
      polar_swatch(entry, entry_x + plan.col_width - handle - 4,
        entry_y, buf, handle, opts, index)
    else
      polar_swatch(entry, entry_x, entry_y, buf, handle, opts, index)
      local weight_attr = (opts.fontweight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', opts.fontweight) or ""
      local style_attr = (opts.fontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', opts.fontstyle) or ""
      label_background(entry.label,
        entry_x + handle + (plan.handletextpad or 8), index)
      local label_halo = text_halo(opts.labelhalocolors and opts.labelhalocolors[index] or
        opts.labelhalocolor, opts.labelhalowidths and
        opts.labelhalowidths[index] or opts.labelhalowidth,
        opts.labelhaloalphas and opts.labelhaloalphas[index] or opts.haloalpha)
      local entry_label_color = opts.labelcolors and
        opts.labelcolors[index] or opts.labelcolor or TEXT_COLOR
      local entry_label_alpha = opts.labelalphas and
        opts.labelalphas[index] or opts.labelalpha or 1
      local entry_label_opacity = entry_label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(entry_label_alpha)) or ""
      buf[#buf + 1] = string.format(
        '   <text x="%s" y="%s" font-size="%s" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(entry_x + handle + (plan.handletextpad or 8)),
        util.fmt(entry_y + (plan.fontsize or 11) * 0.36),
        util.fmt(plan.fontsize or 11), entry_label_color,
        entry_label_opacity, weight_attr, style_attr, label_halo,
        util.escape_xml(entry.label))
    end
  end
  buf[#buf + 1] = '  </g>'
end

function M.to_svg(figure)
  if figure._pie ~= nil then
    fail("cannot combine pie and polar plots in one figure")
  end
  if #figure._series > 0 then
    fail("cannot mix cartesian and polar series in one figure")
  end
  if #figure._annotations > 0 then
    fail("cannot mix cartesian annotations and polar series in one figure")
  end

  local cfg = M.resolve(figure)
  local geom = layout(figure)
  local state = figure._polar
  local direction = state.theta_direction < 0 and "clockwise" or
    "counterclockwise"

  local buf = {}
  local function add(line) buf[#buf + 1] = line end

  add('<?xml version="1.0" encoding="UTF-8"?>')
  add(string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" version="1.1" role="img" aria-label="%s" data-dpi="%s" data-polar="true" data-theta-unit="radians" data-theta-zero="%s" data-theta-direction="%s">',
    util.fmt(figure.width), util.fmt(figure.height),
    util.fmt(figure.width), util.fmt(figure.height),
    util.escape_xml(figure._aria_label or figure._title or
      "luaplotlib polar figure"),
    util.fmt(figure.dpi), util.fmt(state.theta_zero), direction))
  add(' <title>' .. util.escape_xml(figure._title or
    "luaplotlib polar figure") .. '</title>')
  add(' <desc>Generated by luaplotlib, a pure-Lua SVG plotting library.</desc>')
  add(string.format(
    ' <rect class="background" x="0" y="0" width="%s" height="%s" fill="%s"/>',
    util.fmt(figure.width), util.fmt(figure.height),
    figure._facecolor or "#ffffff"))

  local clip_id = "luaplotlib-polar-clip-" .. tostring(figure):gsub("%W", "")
  add(' <defs>')
  add(string.format(
    '  <clipPath id="%s"><circle cx="%s" cy="%s" r="%s"/></clipPath>',
    clip_id, util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(geom.radius)))
  local hatch_seen = {}
  local pas = figure._polar_axes_style or {}
  local tick_hatch_items = {
    { pas.tick_backgroundhatch, pas.tick_backgroundcolor },
    { pas.theta_tick_backgroundhatch, pas.theta_tick_backgroundcolor or
      pas.tick_backgroundcolor },
    { pas.r_tick_backgroundhatch, pas.r_tick_backgroundcolor or
      pas.tick_backgroundcolor },
    { pas.tick_backgroundhatch, pas.theta_tick_backgroundcolor or
      pas.tick_backgroundcolor },
    { pas.tick_backgroundhatch, pas.r_tick_backgroundcolor or
      pas.tick_backgroundcolor },
  }
  for _, item in ipairs(tick_hatch_items) do
    local hatch, fill = item[1], item[2]
    if hatch and fill then
      local key = hatch .. fill
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[hatch]
        if spec then
          add(string.format(
            '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(hatch, fill),
            spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
          add('   <rect width="6" height="6" fill="' .. fill ..
            '" fill-opacity="0.15"/>')
          add('   ' .. spec.body)
          add('  </pattern>')
        end
      end
    end
  end
  for _, annotation in ipairs((figure._polar and figure._polar.annotations) or {}) do
    local bg = annotation.background
    if bg and bg.hatch and bg.color then
      local key = bg.hatch .. bg.color
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[bg.hatch]
        if spec then
          add(string.format(
            '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(bg.hatch, bg.color),
            spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
          add('   <rect width="6" height="6" fill="' .. bg.color ..
            '" fill-opacity="0.15"/>')
          add('   ' .. spec.body)
          add('  </pattern>')
        end
      end
    end
  end
  local function add_colorbar_hatches()
    local cbs = figure._colorbar_style
    if not cbs then return end
    local hats = {}
    if cbs.titlebackgroundhatch and cbs.titlebackgroundcolor then
      hats[#hats + 1] = { cbs.titlebackgroundhatch,
        cbs.titlebackgroundcolor }
    end
    if cbs.tickbackgroundhatch or cbs.tickbackgroundhatches then
      if type(cbs.tickbackgroundcolors) == "table" then
        for index, color in ipairs(cbs.tickbackgroundcolors) do
          local hatch = cbs.tickbackgroundhatches and
            cbs.tickbackgroundhatches[index] or cbs.tickbackgroundhatch
          if hatch then hats[#hats + 1] = { hatch, color } end
        end
      elseif cbs.tickbackgroundcolor then
        local hatch = cbs.tickbackgroundhatch or
          (cbs.tickbackgroundhatches and cbs.tickbackgroundhatches[1])
        if hatch then
          hats[#hats + 1] = { hatch, cbs.tickbackgroundcolor }
        end
      end
    end
    for _, item in ipairs(hats) do
      local hatch, fill = item[1], item[2]
      local key = hatch .. fill
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[hatch]
        if spec then
          add(string.format(
            '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(hatch, fill),
            spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
          add('   <rect width="6" height="6" fill="' .. fill ..
            '" fill-opacity="0.15"/>')
          add('   ' .. spec.body)
          add('  </pattern>')
        end
      end
    end
  end
  add_colorbar_hatches()
  for _, annotation in ipairs((figure._polar and figure._polar.annotations) or {}) do
    local arrow = annotation.arrow
    if arrow and arrow.headhatch then
      local fill = arrow.headcolor or arrow.color or
        annotation.color or "#222222"
      local key = arrow.headhatch .. fill
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[arrow.headhatch]
        if spec then
          add(string.format(
            '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(arrow.headhatch, fill),
            spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
          add('   <rect width="6" height="6" fill="' .. fill ..
            '" fill-opacity="0.15"/>')
          add('   ' .. spec.body)
          add('  </pattern>')
        end
      end
    end
  end
  local legend_opts = figure._legend_opts
  if legend_opts then
    local hats = {}
    if legend_opts.framehatch then
      hats[#hats + 1] = { legend_opts.framehatch,
        legend_opts.facecolor or "#ffffff" }
    end
    if legend_opts.title_backgroundhatch and
        legend_opts.title_backgroundcolor then
      hats[#hats + 1] = { legend_opts.title_backgroundhatch,
        legend_opts.title_backgroundcolor }
    end
    if legend_opts.labelbackgroundhatch then
      if type(legend_opts.labelbackgroundcolors) == "table" then
        for _, color in ipairs(legend_opts.labelbackgroundcolors) do
          hats[#hats + 1] = { legend_opts.labelbackgroundhatch, color }
        end
      elseif legend_opts.labelbackgroundcolor then
        hats[#hats + 1] = { legend_opts.labelbackgroundhatch,
          legend_opts.labelbackgroundcolor }
      end
    end
    for _, item in ipairs(hats) do
      local hatch, fill = item[1], item[2]
      local key = hatch .. fill
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[hatch]
        if spec then
          add(string.format(
            '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(hatch, fill),
            spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
          add('   <rect width="6" height="6" fill="' .. fill ..
            '" fill-opacity="0.15"/>')
          add('   ' .. spec.body)
          add('  </pattern>')
        end
      end
    end
  end
  if figure._title_backgroundhatch and figure._title_backgroundcolor then
    local hatch = figure._title_backgroundhatch
    local fill = figure._title_backgroundcolor
    local key = hatch .. fill
    hatch_seen[key] = true
    local spec = HATCH_PATTERNS[hatch]
    if spec then
      add(string.format(
        '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
        hatch_id(hatch, fill),
        spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
      add('   <rect width="6" height="6" fill="' .. fill ..
        '" fill-opacity="0.15"/>')
      add('   ' .. spec.body)
      add('  </pattern>')
    end
  end
  for _, heatmap in ipairs(state.heatmaps or {}) do
    if heatmap.hatch or heatmap.hatches then
      for row = 1, heatmap.rows do
        for col = 1, heatmap.cols do
          local hatch = heatmap.hatches and heatmap.hatches[row][col] or
            heatmap.hatch
          if hatch then
            local fill = colors.heat(heatmap.values[row][col],
              heatmap.vmin, heatmap.vmax)
            local key = hatch .. fill
            if not hatch_seen[key] then
              hatch_seen[key] = true
              local spec = HATCH_PATTERNS[hatch]
              if spec then
                add(string.format(
                  '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                  hatch_id(hatch, fill),
                  spec.transform and
                    (' patternTransform="' .. spec.transform .. '"') or ""))
                add('   <rect width="6" height="6" fill="' .. fill ..
                  '" fill-opacity="0.15"/>')
                add('   ' .. spec.body)
                add('  </pattern>')
              end
            end
          end
        end
      end
    end
  end
  for _, series in ipairs(state.series) do
    if series.kind == "bar" and
        (series.style.hatch or series.style.hatches) then
      for index = 1, #series.theta do
        local hatch = series.style.hatches and
          series.style.hatches[index] or series.style.hatch
        if hatch then
          local fill = series.colors and series.colors[index] or
            series.style.color
          local key = hatch .. fill
          if not hatch_seen[key] then
            hatch_seen[key] = true
            local spec = HATCH_PATTERNS[hatch]
            if spec then
              add(string.format(
                '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                hatch_id(hatch, fill),
                spec.transform and
                  (' patternTransform="' .. spec.transform .. '"') or ""))
              add('   <rect width="6" height="6" fill="' .. fill ..
                '" fill-opacity="0.15"/>')
              add('   ' .. spec.body)
              add('  </pattern>')
            end
          end
        end
      end
    elseif (series.kind == "line" or series.kind == "errorbar") and
        series.style and (series.style.markerhatch or
          series.style.markerhatches) then
      for index = 1, #series.theta do
        local hatch = series.style.markerhatches and
          series.style.markerhatches[index] or series.style.markerhatch
        if hatch then
          local fill = series.style.markerfacecolors and
            series.style.markerfacecolors[index] or
            series.style.markerfacecolor or
            series.style.colors and series.style.colors[index] or
            series.style.color
          local key = hatch .. fill
          if not hatch_seen[key] then
            hatch_seen[key] = true
            local spec = HATCH_PATTERNS[hatch]
            if spec then
              add(string.format(
                '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                hatch_id(hatch, fill),
                spec.transform and
                  (' patternTransform="' .. spec.transform .. '"') or ""))
              add('   <rect width="6" height="6" fill="' .. fill ..
                '" fill-opacity="0.15"/>')
              add('   ' .. spec.body)
              add('  </pattern>')
            end
          end
        end
      end
    elseif series.kind == "scatter" and
        (series.style.hatch or series.style.hatches) then
      for index = 1, #series.theta do
        local hatch = series.style.hatches and series.style.hatches[index] or
          series.style.hatch
        if hatch then
          local fill = series.style.colors and series.style.colors[index] or
            series.style.color
          local key = hatch .. fill
          if not hatch_seen[key] then
            hatch_seen[key] = true
            local spec = HATCH_PATTERNS[hatch]
            if spec then
              add(string.format(
                '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                hatch_id(hatch, fill),
                spec.transform and
                  (' patternTransform="' .. spec.transform .. '"') or ""))
              add('   <rect width="6" height="6" fill="' .. fill ..
                '" fill-opacity="0.15"/>')
              add('   ' .. spec.body)
              add('  </pattern>')
            end
          end
        end
      end
    elseif series.kind == "quiver" and series.style and
        (series.style.headhatch or series.style.headhatches) then
      for index = 1, #series.theta do
        local hatch = series.style.headhatches and
          series.style.headhatches[index] or series.style.headhatch
        if hatch then
          local fill = series.style.headcolors and
            series.style.headcolors[index] or series.style.headcolor or
            series.style.colors and series.style.colors[index] or
            series.style.color
          local key = hatch .. fill
          if not hatch_seen[key] then
            hatch_seen[key] = true
            local spec = HATCH_PATTERNS[hatch]
            if spec then
              add(string.format(
                '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                hatch_id(hatch, fill),
                spec.transform and
                  (' patternTransform="' .. spec.transform .. '"') or ""))
              add('   <rect width="6" height="6" fill="' .. fill ..
                '" fill-opacity="0.15"/>')
              add('   ' .. spec.body)
              add('  </pattern>')
            end
          end
        end
      end
    end
  end
  add(' </defs>')
  add(' <g class="figure" font-family="' .. FONT_FAMILY ..
    '" font-size="12" fill="' .. TEXT_COLOR .. '">')
  render_title(figure, geom, buf)
  add(string.format(
    '  <g class="polar" data-cx="%s" data-cy="%s" data-radius="%s" data-rmax="%s">',
    util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(geom.radius),
    util.fmt(cfg.rmax)))
  render_grid(figure, cfg, geom, buf)
  local polar_axes_style = figure._polar_axes_style or {}
  local frame_dash = ""
  if polar_axes_style.frame_linestyle == "dashed" then
    frame_dash = ' stroke-dasharray="6 4"'
  elseif polar_axes_style.frame_linestyle == "dotted" then
    frame_dash = ' stroke-dasharray="2 3"'
  end
  local frame_opacity = (polar_axes_style.frame_alpha or 1) < 1 and
    string.format(' stroke-opacity="%s"',
      util.fmt(polar_axes_style.frame_alpha)) or ""
  local frame_cap = polar_axes_style.frame_capstyle ~= nil and
    polar_axes_style.frame_capstyle ~= "butt" and
    string.format(' stroke-linecap="%s"',
      polar_axes_style.frame_capstyle) or ""
  add(string.format(
    '  <circle class="polar-frame" cx="%s" cy="%s" r="%s" fill="none" stroke="%s" stroke-width="%s"%s%s%s/>',
    util.fmt(geom.cx), util.fmt(geom.cy), util.fmt(geom.radius),
    polar_axes_style.frame_color or AXIS_COLOR,
    util.fmt(polar_axes_style.frame_width or 1), frame_dash,
    frame_opacity, frame_cap))
  render_theta_labels(figure, cfg, geom, buf)
  add('  <g class="series-layer" clip-path="url(#' .. clip_id .. ')">')
  for _, heatmap in ipairs(state.heatmaps or {}) do
    render_heatmap(heatmap, figure, cfg, geom, buf)
  end
  local label_obstacles = polar_label_obstacles(figure, cfg, geom)
  local contour_label_boxes = {}
  for _, contour in ipairs(state.contours or {}) do
    local plans = render_contour(contour, figure, cfg, geom, buf,
      label_obstacles)
    for _, plan in ipairs(plans) do
      contour_label_boxes[#contour_label_boxes + 1] = plan.box
    end
  end
  for _, series in ipairs(state.series) do
    if series.kind == "line" then
      render_line(series, figure, cfg, geom, buf)
    elseif series.kind == "scatter" then
      render_scatter(series, figure, cfg, geom, buf)
    elseif series.kind == "bar" then
      render_bar(series, figure, cfg, geom, buf)
    elseif series.kind == "errorbar" then
      render_errorbar(series, figure, cfg, geom, buf)
    elseif series.kind == "quiver" then
      render_quiver(series, figure, cfg, geom, buf)
    elseif series.kind == "streamplot" then
      render_streamplot(series, figure, cfg, geom, buf)
    end
  end
  add('  </g>')
  -- Radial labels sit inside the circle.  Draw them after the clipped series
  -- layer so bars and filled heatmap cells cannot hide the numbers.
  render_radius_labels(figure, cfg, geom, buf)
  render_annotations(figure, cfg, geom, buf)
  render_colorbar(figure, geom, buf)
  add('  </g>')
  render_legend(figure, cfg, geom, buf, contour_label_boxes)
  add(' </g>')
  add('</svg>')
  return table.concat(buf, "\n") .. "\n"
end

local function copy_array(source)
  local result = {}
  for index = 1, #source do result[index] = source[index] end
  return result
end

local function copy_matrix(source)
  local result = {}
  for row = 1, #source do result[row] = copy_array(source[row]) end
  return result
end

local function copy_style(style)
  return {
    color = style.color,
    edgecolor = style.edgecolor,
    alpha = style.alpha,
    label = style.label,
    linewidth = style.linewidth,
    linestyle = style.linestyle,
    linestyles = style.linestyles and copy_array(style.linestyles) or nil,
    marker = style.marker,
    markersize = style.markersize,
    markers = style.markers and copy_array(style.markers) or nil,
    colors = style.colors and copy_array(style.colors) or nil,
    alphas = style.alphas and copy_array(style.alphas) or nil,
    edgecolors = style.edgecolors and copy_array(style.edgecolors) or nil,
    linewidths = style.linewidths and copy_array(style.linewidths) or nil,
    linestyles = style.linestyles and copy_array(style.linestyles) or nil,
    linejoin = style.linejoin,
    linecap = style.linecap,
    linejoins = style.linejoins and copy_array(style.linejoins) or nil,
    linecaps = style.linecaps and copy_array(style.linecaps) or nil,
    linealpha = style.linealpha,
    linealphas = style.linealphas and copy_array(style.linealphas) or nil,
    edgealphas = style.edgealphas and copy_array(style.edgealphas) or nil,
    edgealpha = style.edgealpha,
    edgealphas = style.edgealphas and copy_array(style.edgealphas) or nil,
    fillalpha = style.fillalpha,
    fillalphas = style.fillalphas and copy_array(style.fillalphas) or nil,
    edgejoin = style.edgejoin,
    edgejoins = style.edgejoins and copy_array(style.edgejoins) or nil,
    edgecap = style.edgecap,
    edgecaps = style.edgecaps and copy_array(style.edgecaps) or nil,
    edgelinestyle = style.edgelinestyle,
    edgelinestyles = style.edgelinestyles and
      copy_array(style.edgelinestyles) or nil,
    markerangles = style.markerangles and copy_array(style.markerangles) or nil,
    markerhatch = style.markerhatch,
    markerhatches = style.markerhatches and
      copy_array(style.markerhatches) or nil,
    headwidth = style.headwidth,
    headwidths = style.headwidths and copy_array(style.headwidths) or nil,
    heads = style.heads and copy_array(style.heads) or nil,
    shaftcolor = style.shaftcolor,
    headcolor = style.headcolor,
    headedgecolor = style.headedgecolor,
    shaftalpha = style.shaftalpha,
    headalpha = style.headalpha,
    headalphas = style.headalphas and copy_array(style.headalphas) or nil,
    shaftcolors = style.shaftcolors and copy_array(style.shaftcolors) or nil,
    headcolors = style.headcolors and copy_array(style.headcolors) or nil,
    headedgecolors = style.headedgecolors and
      copy_array(style.headedgecolors) or nil,
    headedgewidth = style.headedgewidth,
    headlinejoin = style.headlinejoin,
    headlinejoins = style.headlinejoins and
      copy_array(style.headlinejoins) or nil,
    headlinestyle = style.headlinestyle,
    headlinestyles = style.headlinestyles and
      copy_array(style.headlinestyles) or nil,
    headedgewidths = style.headedgewidths and
      copy_array(style.headedgewidths) or nil,
    headfillalpha = style.headfillalpha,
    headfillalphas = style.headfillalphas and
      copy_array(style.headfillalphas) or nil,
    headedgealpha = style.headedgealpha,
    headedgealphas = style.headedgealphas and
      copy_array(style.headedgealphas) or nil,
    shaftalphas = style.shaftalphas and
      copy_array(style.shaftalphas) or nil,
    capstyle = style.capstyle,
    capstyles = style.capstyles and copy_array(style.capstyles) or nil,
    markersizes = style.markersizes and copy_array(style.markersizes) or nil,
    markerfacecolor = style.markerfacecolor,
    markerfacecolors = style.markerfacecolors and
      copy_array(style.markerfacecolors) or nil,
    markeredgecolors = style.markeredgecolors and
      copy_array(style.markeredgecolors) or nil,
    markeredgewidths = style.markeredgewidths and
      copy_array(style.markeredgewidths) or nil,
    markeredgejoin = style.markeredgejoin,
    markeredgejoins = style.markeredgejoins and
      copy_array(style.markeredgejoins) or nil,
    markeredgecap = style.markeredgecap,
    markeredgecaps = style.markeredgecaps and
      copy_array(style.markeredgecaps) or nil,
    markeredgelinestyle = style.markeredgelinestyle,
    markeredgelinestyles = style.markeredgelinestyles and
      copy_array(style.markeredgelinestyles) or nil,
    markeredgealpha = style.markeredgealpha,
    markeredgealphas = style.markeredgealphas and
      copy_array(style.markeredgealphas) or nil,
    markerfillalpha = style.markerfillalpha,
    markerfillalphas = style.markerfillalphas and
      copy_array(style.markerfillalphas) or nil,
    markerangles = style.markerangles and
      copy_array(style.markerangles) or nil,
    elinestyle = style.elinestyle,
    errorcapstyle = style.errorcapstyle,
    erroralpha = style.erroralpha,
    elinestyles = style.elinestyles and copy_array(style.elinestyles) or nil,
    errorcapstyles = style.errorcapstyles and
      copy_array(style.errorcapstyles) or nil,
    erroralphas = style.erroralphas and copy_array(style.erroralphas) or nil,
    caplinecolor = style.caplinecolor,
    caplinecolors = style.caplinecolors and
      copy_array(style.caplinecolors) or nil,
    caplinewidth = style.caplinewidth,
    caplinewidths = style.caplinewidths and
      copy_array(style.caplinewidths) or nil,
    caplinealpha = style.caplinealpha,
    caplinealphas = style.caplinealphas and
      copy_array(style.caplinealphas) or nil,
    caplinecapstyle = style.caplinecapstyle,
    caplinecapstyles = style.caplinecapstyles and
      copy_array(style.caplinecapstyles) or nil,
    caplinelestyle = style.caplinelestyle,
    caplinelestyles = style.caplinelestyles and
      copy_array(style.caplinelestyles) or nil,
    capsize = style.capsize,
    capsizes = style.capsizes and copy_array(style.capsizes) or nil,
    elinewidths = style.elinewidths and copy_array(style.elinewidths) or nil,
    ecolors = style.ecolors and copy_array(style.ecolors) or nil,
    hatch = style.hatch,
    hatches = style.hatches and copy_array(style.hatches) or nil,
    headhatch = style.headhatch,
    headhatches = style.headhatches and copy_array(style.headhatches) or nil,
    radius = style.radius,
    elinewidth = style.elinewidth,
    ecolor = style.ecolor,
    head = style.head,
    arrowcolor = style.arrowcolor,
    arrowalpha = style.arrowalpha or style.alpha or 1,
    headwidth = style.headwidth or 0.45,
    headedgecolor = style.headedgecolor,
    headedgewidth = style.headedgewidth or 1,
  }
end

local function copy_annotation(annotation)
  local copy = {
    kind = "annotation",
    text = annotation.text,
    theta = annotation.theta,
    r = annotation.r,
    color = annotation.color,
    fontsize = annotation.fontsize,
    fontweight = annotation.fontweight or "normal",
    fontstyle = annotation.fontstyle or "normal",
    textalpha = annotation.textalpha or 1,
    align = annotation.align,
    rotation = annotation.rotation or 0,
    style = {
      color = annotation.color,
      fontsize = annotation.fontsize,
      fontweight = annotation.fontweight or "normal",
      fontstyle = annotation.fontstyle or "normal",
      textalpha = annotation.textalpha or 1,
      align = annotation.align,
      rotation = annotation.rotation or 0,
    },
  }
  if annotation.xytext ~= nil then
    local theta, r = annotation.xytext[1], annotation.xytext[2]
    copy.xytext = { theta, r, theta = theta, r = r }
  end
  if annotation.background ~= nil then
    copy.background = {
      color = annotation.background.color,
      edgecolor = annotation.background.edgecolor,
      alpha = annotation.background.alpha,
      pad = annotation.background.pad,
      radius = annotation.background.radius or 2,
      linestyle = annotation.background.linestyle or "solid",
      linewidth = annotation.background.linewidth or 1,
      linejoin = annotation.background.linejoin or "miter",
      linecap = annotation.background.linecap or "butt",
    }
  end

  if annotation.arrow ~= nil then
    copy.arrow = {
      enabled = true,
      color = annotation.arrow.color,
      linewidth = annotation.arrow.linewidth,
      head = annotation.arrow.head,
      headwidth = annotation.arrow.headwidth or 0.5,
      linestyle = annotation.arrow.linestyle or "solid",
      alpha = annotation.arrow.alpha or 1,
      capstyle = annotation.arrow.capstyle or "round",
      shrink = annotation.arrow.shrink or 0,
      headedgecolor = annotation.arrow.headedgecolor,
      headedgewidth = annotation.arrow.headedgewidth or 1,
      headlinejoin = annotation.arrow.headlinejoin or "miter",
      headlinestyle = annotation.arrow.headlinestyle or "solid",
      headcolor = annotation.arrow.headcolor,
      headalpha = annotation.arrow.headalpha or 1,
      headfillalpha = annotation.arrow.headfillalpha or 1,
      headedgealpha = annotation.arrow.headedgealpha or 1,
      shaftalpha = annotation.arrow.shaftalpha or 1,
    }
  end
  return copy
end

-- Map normalized contour segments back to data-space (theta, r) pairs for
-- non-SVG backends.  `outer` is the resolved effective radial extent.  When
-- labels are enabled each level also exposes its preferred anchor (the
-- farthest segment midpoint) in data coordinates plus the upright screen-space
-- tangent angle; the SVG renderer may skip a label that would collide.
local function contour_scene_levels(contour, outer, figure, cfg)
  local span = contour.theta_max - contour.theta_min
  local radial = outer - contour.rmin
  local levels = {}
  for level_index, level_data in ipairs(contour.levels) do
    local segments = {}
    for segment_index, segment in ipairs(level_data.segments) do
      segments[segment_index] = {
        contour.theta_min + span * segment[1],
        contour.rmin + radial * segment[2],
        contour.theta_min + span * segment[3],
        contour.rmin + radial * segment[4],
      }
    end
    local label = nil
    if contour.labels and #level_data.segments > 0 then
      local best, best_radius = nil, -1
      for _, segment in ipairs(level_data.segments) do
        local mid_u = (segment[1] + segment[3]) / 2
        local mid_v = (segment[2] + segment[4]) / 2
        local radius = math.abs(contour.rmin + radial * mid_v)
        if radius > best_radius then
          best, best_radius = segment, radius
        end
      end
      local u = (best[1] + best[3]) / 2
      local v = (best[2] + best[4]) / 2
      -- Geometry only scales and translates the projection, so a canonical
      -- unit circle yields the same tangent direction as the real canvas.
      local angle = contour_segment_angle(figure, cfg,
        { cx = 0, cy = 0, radius = 1 }, contour, best)
      label = {
        text = util.fmt_tick(level_data.level),
        theta = contour.theta_min + span * u,
        r = contour.rmin + radial * v,
        angle = angle,
        u = u,
        v = v,
      }
    end
    levels[level_index] = {
      level = level_data.level,
      segments = segments,
      label = label,
      linewidth = level_data.linewidth,
      linestyle = level_data.linestyle,
      color = level_data.color,
      alpha = level_data.alpha,
    }
  end
  return levels
end

-- Renderer-agnostic polar scene.  Grid values are included so a non-SVG
-- backend can draw the same axes without reimplementing the "nice" tick rules.
function M.to_scene(figure)
  if figure._pie ~= nil then
    fail("cannot combine pie and polar plots in one figure")
  end
  if #figure._series > 0 then
    fail("cannot mix cartesian and polar series in one figure")
  end
  if #figure._annotations > 0 then
    fail("cannot mix cartesian annotations and polar series in one figure")
  end

  local cfg = M.resolve(figure)
  local state = figure._polar
  local scene = {
    version = 1,
    type = "luaplotlib",
    polar_axes_style = {
      frame_color = (figure._polar_axes_style or {}).frame_color or "#333333",
      frame_width = (figure._polar_axes_style or {}).frame_width or 1,
      frame_linestyle = (figure._polar_axes_style or {}).frame_linestyle or
        "solid",
      frame_alpha = (figure._polar_axes_style or {}).frame_alpha or 1,
      frame_capstyle = (figure._polar_axes_style or {}).frame_capstyle or "butt",
      grid_color = (figure._polar_axes_style or {}).grid_color or "#d9d9d9",
      grid_width = (figure._polar_axes_style or {}).grid_width or 1,
      grid_linestyle = (figure._polar_axes_style or {}).grid_linestyle or
        "solid",
      grid_alpha = (figure._polar_axes_style or {}).grid_alpha or 1,
      theta_grid_color = (figure._polar_axes_style or {}).theta_grid_color,
      r_grid_color = (figure._polar_axes_style or {}).r_grid_color,
      theta_grid_alpha = (figure._polar_axes_style or {}).theta_grid_alpha,
      r_grid_alpha = (figure._polar_axes_style or {}).r_grid_alpha,
      grid_capstyle = (figure._polar_axes_style or {}).grid_capstyle,
      theta_grid_capstyle =
        (figure._polar_axes_style or {}).theta_grid_capstyle,
      r_grid_capstyle = (figure._polar_axes_style or {}).r_grid_capstyle,
      theta_grid_width = (figure._polar_axes_style or {}).theta_grid_width,
      r_grid_width = (figure._polar_axes_style or {}).r_grid_width,
      theta_grid_linestyle =
        (figure._polar_axes_style or {}).theta_grid_linestyle,
      r_grid_linestyle = (figure._polar_axes_style or {}).r_grid_linestyle,
      tick_color = (figure._polar_axes_style or {}).tick_color or "#222222",
      tick_fontsize = (figure._polar_axes_style or {}).tick_fontsize,
      theta_tick_fontsize = (figure._polar_axes_style or {}).theta_tick_fontsize,
      r_tick_fontsize = (figure._polar_axes_style or {}).r_tick_fontsize,
      theta_tick_weight = (figure._polar_axes_style or {}).theta_tick_weight,
      r_tick_weight = (figure._polar_axes_style or {}).r_tick_weight,
      tick_fontstyle = (figure._polar_axes_style or {}).tick_fontstyle or "normal",
      theta_tick_color = (figure._polar_axes_style or {}).theta_tick_color,
      r_tick_color = (figure._polar_axes_style or {}).r_tick_color,
      tick_alpha = (figure._polar_axes_style or {}).tick_alpha or 1,
      theta_tick_alpha = (figure._polar_axes_style or {}).theta_tick_alpha,
      r_tick_alpha = (figure._polar_axes_style or {}).r_tick_alpha,
      tick_backgroundcolor = (figure._polar_axes_style or {}).tick_backgroundcolor,
      tick_backgroundhatch = (figure._polar_axes_style or {}).tick_backgroundhatch,
      theta_tick_backgroundhatch = (figure._polar_axes_style or {}).theta_tick_backgroundhatch,
      r_tick_backgroundhatch = (figure._polar_axes_style or {}).r_tick_backgroundhatch,
      tick_backgroundalpha = (figure._polar_axes_style or {}).tick_backgroundalpha or 0.9,
      tick_backgroundpad = (figure._polar_axes_style or {}).tick_backgroundpad or 2,
      tick_backgroundcorner = (figure._polar_axes_style or {}).tick_backgroundcorner or 2,
      tick_backgroundedgecolor = (figure._polar_axes_style or {}).tick_backgroundedgecolor,
      tick_backgroundedgewidth = (figure._polar_axes_style or {}).tick_backgroundedgewidth or 1,
      tick_backgroundedgealpha = (figure._polar_axes_style or {}).tick_backgroundedgealpha or 1,
      tick_backgroundlinestyle =
        (figure._polar_axes_style or {}).tick_backgroundlinestyle or "solid",
      tick_backgroundlinejoin =
        (figure._polar_axes_style or {}).tick_backgroundlinejoin or "miter",
      tick_backgroundlinecap =
        (figure._polar_axes_style or {}).tick_backgroundlinecap or "butt",
      theta_tick_backgroundedgealpha =
        (figure._polar_axes_style or {}).theta_tick_backgroundedgealpha,
      r_tick_backgroundedgealpha =
        (figure._polar_axes_style or {}).r_tick_backgroundedgealpha,
      theta_tick_backgroundcolor =
        (figure._polar_axes_style or {}).theta_tick_backgroundcolor,
      r_tick_backgroundcolor =
        (figure._polar_axes_style or {}).r_tick_backgroundcolor,
      theta_tick_backgroundalpha =
        (figure._polar_axes_style or {}).theta_tick_backgroundalpha,
      r_tick_backgroundalpha =
        (figure._polar_axes_style or {}).r_tick_backgroundalpha,
      theta_tick_backgroundlinestyle =
        (figure._polar_axes_style or {}).theta_tick_backgroundlinestyle,
      r_tick_backgroundlinestyle =
        (figure._polar_axes_style or {}).r_tick_backgroundlinestyle,
      theta_tick_backgroundlinejoin =
        (figure._polar_axes_style or {}).theta_tick_backgroundlinejoin,
      theta_tick_backgroundlinecap =
        (figure._polar_axes_style or {}).theta_tick_backgroundlinecap,
      r_tick_backgroundlinejoin =
        (figure._polar_axes_style or {}).r_tick_backgroundlinejoin,
      r_tick_backgroundlinecap =
        (figure._polar_axes_style or {}).r_tick_backgroundlinecap,
      theta_tick_backgroundpad =
        (figure._polar_axes_style or {}).theta_tick_backgroundpad,
      r_tick_backgroundpad =
        (figure._polar_axes_style or {}).r_tick_backgroundpad,
      theta_tick_backgroundcorner =
        (figure._polar_axes_style or {}).theta_tick_backgroundcorner,
      r_tick_backgroundcorner =
        (figure._polar_axes_style or {}).r_tick_backgroundcorner,
      theta_tick_backgroundedgewidth =
        (figure._polar_axes_style or {}).theta_tick_backgroundedgewidth,
      r_tick_backgroundedgewidth =
        (figure._polar_axes_style or {}).r_tick_backgroundedgewidth,
      theta_tick_backgroundedgecolor =
        (figure._polar_axes_style or {}).theta_tick_backgroundedgecolor,
      r_tick_backgroundedgecolor =
        (figure._polar_axes_style or {}).r_tick_backgroundedgecolor,
      tick_halocolor = (figure._polar_axes_style or {}).tick_halocolor,
      tick_halowidth = (figure._polar_axes_style or {}).tick_halowidth or 2.5,
      tick_haloalpha = (figure._polar_axes_style or {}).tick_haloalpha or 1,
      theta_tick_halocolor = (figure._polar_axes_style or {}).theta_tick_halocolor,
      r_tick_halocolor = (figure._polar_axes_style or {}).r_tick_halocolor,
      theta_tick_halowidth = (figure._polar_axes_style or {}).theta_tick_halowidth,
      r_tick_halowidth = (figure._polar_axes_style or {}).r_tick_halowidth,
      theta_tick_haloalpha =
        (figure._polar_axes_style or {}).theta_tick_haloalpha,
      r_tick_haloalpha = (figure._polar_axes_style or {}).r_tick_haloalpha,
      tick_weight = (figure._polar_axes_style or {}).tick_weight or "normal",
    },
    colorbar_style = {
      width = (figure._colorbar_style or {}).width or 16,
      ticksize = (figure._colorbar_style or {}).ticksize or 10,
      tickcolor = (figure._colorbar_style or {}).tickcolor or "#222222",
      labelsize = (figure._colorbar_style or {}).labelsize or 11,
      labelcolor = (figure._colorbar_style or {}).labelcolor or "#222222",
      framecolor = (figure._colorbar_style or {}).framecolor or "#333333",
      framelinewidth = (figure._colorbar_style or {}).framelinewidth or 1,
      framelinestyle = (figure._colorbar_style or {}).framelinestyle or "solid",
      framelinejoin = (figure._colorbar_style or {}).framelinejoin or "miter",
      framelinecap = (figure._colorbar_style or {}).framelinecap or "butt",
      tickfontstyle = (figure._colorbar_style or {}).tickfontstyle or "normal",
      tickalpha = (figure._colorbar_style or {}).tickalpha or 1,
      titlefontstyle = (figure._colorbar_style or {}).titlefontstyle or "normal",
      titlealpha = (figure._colorbar_style or {}).titlealpha or 1,
      titlebackgroundcolor = (figure._colorbar_style or {}).titlebackgroundcolor,
      titlebackgroundalpha = (figure._colorbar_style or {}).titlebackgroundalpha or 0.9,
      titlebackgroundpad = (figure._colorbar_style or {}).titlebackgroundpad or 2,
      titlebackgroundcorner = (figure._colorbar_style or {}).titlebackgroundcorner or 2,
      titlebackgroundedgecolor = (figure._colorbar_style or {}).titlebackgroundedgecolor,
      titlebackgroundedgewidth = (figure._colorbar_style or {}).titlebackgroundedgewidth or 1,
      titlebackgroundedgealpha = (figure._colorbar_style or {}).titlebackgroundedgealpha or 1,
      titlebackgroundlinestyle =
        (figure._colorbar_style or {}).titlebackgroundlinestyle or "solid",
      titlebackgroundlinejoin =
        (figure._colorbar_style or {}).titlebackgroundlinejoin or "miter",
      titlebackgroundlinecap =
        (figure._colorbar_style or {}).titlebackgroundlinecap or "butt",
      tickbackgroundcolor = (figure._colorbar_style or {}).tickbackgroundcolor,
      tickbackgroundalpha = (figure._colorbar_style or {}).tickbackgroundalpha or 0.9,
      tickbackgroundpad = (figure._colorbar_style or {}).tickbackgroundpad or 2,
      tickbackgroundcorner = (figure._colorbar_style or {}).tickbackgroundcorner or 2,
      tickbackgroundedgecolor = (figure._colorbar_style or {}).tickbackgroundedgecolor,
      tickbackgroundedgewidth = (figure._colorbar_style or {}).tickbackgroundedgewidth or 1,
      tickbackgroundcolors = (figure._colorbar_style or {}).tickbackgroundcolors and
        copy_array((figure._colorbar_style or {}).tickbackgroundcolors) or nil,
      tickbackgroundalphas = (figure._colorbar_style or {}).tickbackgroundalphas and
        copy_array((figure._colorbar_style or {}).tickbackgroundalphas) or nil,
      tickbackgroundpads = (figure._colorbar_style or {}).tickbackgroundpads and
        copy_array((figure._colorbar_style or {}).tickbackgroundpads) or nil,
      tickbackgroundcorners = (figure._colorbar_style or {}).tickbackgroundcorners and
        copy_array((figure._colorbar_style or {}).tickbackgroundcorners) or nil,
      tickbackgroundedgecolors = (figure._colorbar_style or {}).tickbackgroundedgecolors and
        copy_array((figure._colorbar_style or {}).tickbackgroundedgecolors) or nil,
      tickbackgroundedgewidths = (figure._colorbar_style or {}).tickbackgroundedgewidths and
        copy_array((figure._colorbar_style or {}).tickbackgroundedgewidths) or nil,
      tickbackgroundedgealphas = (figure._colorbar_style or {}).tickbackgroundedgealphas and
        copy_array((figure._colorbar_style or {}).tickbackgroundedgealphas) or nil,
      tickbackgroundlinestyle =
        (figure._colorbar_style or {}).tickbackgroundlinestyle or "solid",
      tickbackgroundlinestyles =
        (figure._colorbar_style or {}).tickbackgroundlinestyles and
        copy_array((figure._colorbar_style or {}).tickbackgroundlinestyles) or nil,
      tickbackgroundlinejoin =
        (figure._colorbar_style or {}).tickbackgroundlinejoin or "miter",
      tickbackgroundlinecap =
        (figure._colorbar_style or {}).tickbackgroundlinecap or "butt",
      tickbackgroundlinejoins =
        (figure._colorbar_style or {}).tickbackgroundlinejoins and
        copy_array((figure._colorbar_style or {}).tickbackgroundlinejoins) or nil,
      tickbackgroundedgealpha = (figure._colorbar_style or {}).tickbackgroundedgealpha or 1,
      tickhalocolors = (figure._colorbar_style or {}).tickhalocolors and
        copy_array((figure._colorbar_style or {}).tickhalocolors) or nil,
      tickhalowidths = (figure._colorbar_style or {}).tickhalowidths and
        copy_array((figure._colorbar_style or {}).tickhalowidths) or nil,
      tickhaloalphas = (figure._colorbar_style or {}).tickhaloalphas and
        copy_array((figure._colorbar_style or {}).tickhaloalphas) or nil,
      tickcolors = (figure._colorbar_style or {}).tickcolors and
        copy_array((figure._colorbar_style or {}).tickcolors) or nil,
      tickalphas = (figure._colorbar_style or {}).tickalphas and
        copy_array((figure._colorbar_style or {}).tickalphas) or nil,
      ticklengths = (figure._colorbar_style or {}).ticklengths and
        copy_array((figure._colorbar_style or {}).ticklengths) or nil,
      ticklinewidth = (figure._colorbar_style or {}).ticklinewidth or 1,
      ticklinewidths = (figure._colorbar_style or {}).ticklinewidths and
        copy_array((figure._colorbar_style or {}).ticklinewidths) or nil,
      tickcapstyle = (figure._colorbar_style or {}).tickcapstyle,
      tickcapstyles = (figure._colorbar_style or {}).tickcapstyles and
        copy_array((figure._colorbar_style or {}).tickcapstyles) or nil,
      ticklinestyle = (figure._colorbar_style or {}).ticklinestyle or "solid",
      ticklinestyles = (figure._colorbar_style or {}).ticklinestyles and
        copy_array((figure._colorbar_style or {}).ticklinestyles) or nil,
      ticklinealpha = (figure._colorbar_style or {}).ticklinealpha,
      ticklinealphas = (figure._colorbar_style or {}).ticklinealphas and
        copy_array((figure._colorbar_style or {}).ticklinealphas) or nil,
      ticklabelalpha = (figure._colorbar_style or {}).ticklabelalpha,
      ticklabelalphas = (figure._colorbar_style or {}).ticklabelalphas and
        copy_array((figure._colorbar_style or {}).ticklabelalphas) or nil,
      tickrotations = (figure._colorbar_style or {}).tickrotations and
        copy_array((figure._colorbar_style or {}).tickrotations) or nil,
      labelpads = (figure._colorbar_style or {}).labelpads and
        copy_array((figure._colorbar_style or {}).labelpads) or nil,
      tickfontstyles = (figure._colorbar_style or {}).tickfontstyles and
        copy_array((figure._colorbar_style or {}).tickfontstyles) or nil,
      tickweights = (figure._colorbar_style or {}).tickweights and
        copy_array((figure._colorbar_style or {}).tickweights) or nil,
      ticksizes = (figure._colorbar_style or {}).ticksizes and
        copy_array((figure._colorbar_style or {}).ticksizes) or nil,
      tickformats = (figure._colorbar_style or {}).tickformats and
        copy_array((figure._colorbar_style or {}).tickformats) or nil,
      titlehalocolor = (figure._colorbar_style or {}).titlehalocolor,
      titlehalowidth = (figure._colorbar_style or {}).titlehalowidth or 2.5,
      titlehaloalpha = (figure._colorbar_style or {}).titlehaloalpha or 1,
      tickhalocolor = (figure._colorbar_style or {}).tickhalocolor,
      tickhalowidth = (figure._colorbar_style or {}).tickhalowidth or 2.5,
      tickhaloalpha = (figure._colorbar_style or {}).tickhaloalpha or 1,
      haloalpha = (figure._colorbar_style or {}).haloalpha or 1,
      framealpha = (figure._colorbar_style or {}).framealpha or 1,
      ticklength = (figure._colorbar_style or {}).ticklength or 4,
      labelpad = (figure._colorbar_style or {}).labelpad or 4,
      titlepad = (figure._colorbar_style or {}).titlepad or 14,
      tickformat = (figure._colorbar_style or {}).tickformat,
      tickweight = (figure._colorbar_style or {}).tickweight or "normal",
      titleweight = (figure._colorbar_style or {}).titleweight or "normal",
      tickrotation = (figure._colorbar_style or {}).tickrotation or 0,
    },
    orientation = "polar",
    width = figure.width,
    height = figure.height,
    dpi = figure.dpi,
    title = figure._title,
    title_align = figure._title_loc or "center",
    title_fontsize = figure._title_fontsize or 18,
    title_color = figure._title_color or "#222222",
    title_fontweight = figure._title_fontweight or "normal",
    title_fontstyle = figure._title_fontstyle or "normal",
    title_alpha = figure._title_alpha or 1,
    title_backgroundcolor = figure._title_backgroundcolor,
    title_backgroundalpha = figure._title_backgroundalpha or 0.9,
    title_backgroundpad = figure._title_backgroundpad or 3,
    title_backgroundcorner = figure._title_backgroundcorner or 3,
    title_backgroundedgecolor = figure._title_backgroundedgecolor,
    title_backgroundedgewidth = figure._title_backgroundedgewidth or 1,
    title_backgroundedgealpha = figure._title_backgroundedgealpha or 1,
    title_backgroundlinestyle = figure._title_backgroundlinestyle or "solid",
    title_backgroundlinejoin = figure._title_backgroundlinejoin or "miter",
    title_backgroundlinecap = figure._title_backgroundlinecap or "butt",
    title_halocolor = figure._title_halocolor,
    title_halowidth = figure._title_halowidth or 2.5,
    title_haloalpha = figure._title_haloalpha or 1,
    grid = true,
    legend = figure._legend_requested and true or false,
    series = {},
    annotations = {},
    polar = {
      theta_unit = "radians",
      theta_zero = state.theta_zero,
      theta_direction = state.theta_direction < 0 and "clockwise" or
        "counterclockwise",
      rmin = 0,
      rmax = cfg.rmax,
      theta_ticks = {},
      r_ticks = {},
      heatmaps = {},
      series = {},
    },
  }

  for index, angle in ipairs(cfg.theta_angles) do
    scene.polar.theta_ticks[index] = {
      value = angle,
      degrees = angle * 180 / math.pi,
      label = cfg.theta_labels[index],
    }
  end
  for index, value in ipairs(cfg.rticks) do
    scene.polar.r_ticks[index] = {
      value = value,
      fraction = value / cfg.rmax,
      label = cfg.rlabels[index],
    }
  end

  local entries = legend_entries(figure)
  if figure._legend_requested and #entries > 0 then
    local opts = figure._legend_opts or {
      loc = "upper right", frame = true, ncol = 1,
    }
    local exported = {
      loc = opts.loc or "upper right",
      frame = opts.frame ~= false,
      framealpha = opts.framealpha or 0.92,
      frameedgealpha = opts.frameedgealpha or 1,
      facecolor = opts.facecolor or "#ffffff",
      edgecolor = opts.edgecolor or "#bbbbbb",
      borderpad = opts.borderpad or 8,
      handlelength = opts.handlelength or 20,
      handleheight = opts.handleheight or 9,
      handlelinewidth = opts.handlelinewidth,
      handlemarkersize = opts.handlemarkersize or 4,
      handlealpha = opts.handlealpha or 1,
      handleedgecolor = opts.handleedgecolor,
      labelspacing = opts.labelspacing or 9,
      columnspacing = opts.columnspacing or opts.borderpad or 8,
      handletextpad = opts.handletextpad or 8,
      borderaxespad = opts.borderaxespad or opts.borderpad or 8,
      titlepad = opts.titlepad or 0,
      fontsize = opts.fontsize or 11,
      title_fontsize = opts.title_fontsize or opts.fontsize or 11,
      fontweight = opts.fontweight or "normal",
      fontstyle = opts.fontstyle or "normal",
      handleedgealpha = opts.handleedgealpha or opts.handlealpha or 1,
      handleedgewidth = opts.handleedgewidth or 1,
      framelinestyle = opts.framelinestyle or "solid",
      framelinejoin = opts.framelinejoin or "miter",
      framelinecap = opts.framelinecap or "butt",
      framecorner = opts.framecorner or 3,
      title_fontstyle = opts.title_fontstyle or "normal",
      title_backgroundcolor = opts.title_backgroundcolor,
      title_backgroundalpha = opts.title_backgroundalpha or 0.9,
      title_backgroundpad = opts.title_backgroundpad or 2,
      title_backgroundcorner = opts.title_backgroundcorner or 2,
      title_backgroundedgecolor = opts.title_backgroundedgecolor,
      title_backgroundedgewidth = opts.title_backgroundedgewidth or 1,
      title_backgroundedgealpha = opts.title_backgroundedgealpha or 1,
      title_backgroundlinestyle =
        opts.title_backgroundlinestyle or "solid",
      title_backgroundlinejoin =
        opts.title_backgroundlinejoin or "miter",
      title_backgroundlinecap =
        opts.title_backgroundlinecap or "butt",
      labelcolor = opts.labelcolor or "#222222",
      labelcolors = opts.labelcolors and copy_array(opts.labelcolors) or nil,
      labelalpha = opts.labelalpha or 1,
      labelalphas = opts.labelalphas and copy_array(opts.labelalphas) or nil,
      handlealphas = opts.handlealphas and
        copy_array(opts.handlealphas) or nil,
      handlecolors = opts.handlecolors and
        copy_array(opts.handlecolors) or nil,
      handleedgecolors = opts.handleedgecolors and
        copy_array(opts.handleedgecolors) or nil,
      handlemarkersizes = opts.handlemarkersizes and
        copy_array(opts.handlemarkersizes) or nil,
      handlelinewidths = opts.handlelinewidths and
        copy_array(opts.handlelinewidths) or nil,
      handleheights = opts.handleheights and
        copy_array(opts.handleheights) or nil,
      handlemarkers = opts.handlemarkers and
        copy_array(opts.handlemarkers) or nil,
      handlemarkerangles = opts.handlemarkerangles and
        copy_array(opts.handlemarkerangles) or nil,
      handlelinestyles = opts.handlelinestyles and
        copy_array(opts.handlelinestyles) or nil,
      handlelinecap = opts.handlelinecap or "round",
      handlelinecaps = opts.handlelinecaps and
        copy_array(opts.handlelinecaps) or nil,
      handlelinejoin = opts.handlelinejoin or "miter",
      handlelinejoins = opts.handlelinejoins and
        copy_array(opts.handlelinejoins) or nil,
      handleedgejoin = opts.handleedgejoin or "miter",
      handleedgejoins = opts.handleedgejoins and
        copy_array(opts.handleedgejoins) or nil,
      handlemarkerfillalphas = opts.handlemarkerfillalphas and
        copy_array(opts.handlemarkerfillalphas) or nil,
      handleedgelinestyles = opts.handleedgelinestyles and
        copy_array(opts.handleedgelinestyles) or nil,
      handleedgealphas = opts.handleedgealphas and
        copy_array(opts.handleedgealphas) or nil,
      handleedgewidths = opts.handleedgewidths and
        copy_array(opts.handleedgewidths) or nil,
      labelbackgroundcolor = opts.labelbackgroundcolor,
      labelbackgroundalpha = opts.labelbackgroundalpha or 0.9,
      labelbackgroundpad = opts.labelbackgroundpad or 2,
      labelbackgroundcorner = opts.labelbackgroundcorner or 2,
      labelbackgroundedgecolor = opts.labelbackgroundedgecolor,
      labelbackgroundedgewidth = opts.labelbackgroundedgewidth or 1,
      labelbackgroundcolors = opts.labelbackgroundcolors and
        copy_array(opts.labelbackgroundcolors) or nil,
      labelbackgroundalphas = opts.labelbackgroundalphas and
        copy_array(opts.labelbackgroundalphas) or nil,
      labelbackgroundpads = opts.labelbackgroundpads and
        copy_array(opts.labelbackgroundpads) or nil,
      labelbackgroundcorners = opts.labelbackgroundcorners and
        copy_array(opts.labelbackgroundcorners) or nil,
      labelbackgroundedgecolors = opts.labelbackgroundedgecolors and
        copy_array(opts.labelbackgroundedgecolors) or nil,
      labelbackgroundedgewidths = opts.labelbackgroundedgewidths and
        copy_array(opts.labelbackgroundedgewidths) or nil,
      labelbackgroundedgealpha = opts.labelbackgroundedgealpha or 1,
      labelbackgroundedgealphas = opts.labelbackgroundedgealphas and
        copy_array(opts.labelbackgroundedgealphas) or nil,
      labelbackgroundlinestyle = opts.labelbackgroundlinestyle or "solid",
      labelbackgroundlinestyles = opts.labelbackgroundlinestyles and
        copy_array(opts.labelbackgroundlinestyles) or nil,
      labelbackgroundlinejoin = opts.labelbackgroundlinejoin or "miter",
      labelbackgroundlinejoins = opts.labelbackgroundlinejoins and
        copy_array(opts.labelbackgroundlinejoins) or nil,
      labelbackgroundlinecap = opts.labelbackgroundlinecap or "butt",
      labelbackgroundlinecaps = opts.labelbackgroundlinecaps and
        copy_array(opts.labelbackgroundlinecaps) or nil,
      labelhalocolor = opts.labelhalocolor,
      labelhalowidth = opts.labelhalowidth or 2.5,
      labelhalocolors = opts.labelhalocolors and
        copy_array(opts.labelhalocolors) or nil,
      labelhalowidths = opts.labelhalowidths and
        copy_array(opts.labelhalowidths) or nil,
      labelhaloalphas = opts.labelhaloalphas and
        copy_array(opts.labelhaloalphas) or nil,
      titlehalocolor = opts.titlehalocolor,
      titlehalowidth = opts.titlehalowidth or 2.5,
      titlehaloalpha = opts.titlehaloalpha or opts.haloalpha or 1,
      haloalpha = opts.haloalpha or 1,
      framelinewidth = opts.framelinewidth or 1,
      titlecolor = opts.titlecolor or "#222222",
      titlealpha = opts.titlealpha or 1,
      titlebackgroundcolor = opts.titlebackgroundcolor,
      titlebackgroundalpha = opts.titlebackgroundalpha or 0.9,
      titlebackgroundpad = opts.titlebackgroundpad or 2,
      titlebackgroundcorner = opts.titlebackgroundcorner or 2,
      titlebackgroundedgecolor = opts.titlebackgroundedgecolor,
      titlebackgroundedgewidth = opts.titlebackgroundedgewidth or 1,
      tickbackgroundcolor = opts.tickbackgroundcolor,
      tickbackgroundalpha = opts.tickbackgroundalpha or 0.9,
      tickbackgroundpad = opts.tickbackgroundpad or 2,
      tickbackgroundcorner = opts.tickbackgroundcorner or 2,
      tickbackgroundedgecolor = opts.tickbackgroundedgecolor,
      tickbackgroundedgewidth = opts.tickbackgroundedgewidth or 1,
      titlehalocolor = opts.titlehalocolor,
      titlehalowidth = opts.titlehalowidth or 2.5,
      tickhalocolor = opts.tickhalocolor,
      tickhalowidth = opts.tickhalowidth or 2.5,
      haloalpha = opts.haloalpha or 1,
      title_fontweight = opts.title_fontweight or "bold",
      title_align = opts.title_align or "left",
      markerfirst = opts.markerfirst ~= false,
      title = opts.title,
      ncol = opts.ncol or 1,
      entries = {},
    }
    for index, entry in ipairs(entries) do
      local exported_entry = {
        kind = entry.kind,
        label = entry.label,
        color = entry.color,
      }
      if entry.linestyle ~= nil then
        exported_entry.linestyle = entry.linestyle
      end
      if entry.kind == "heatmap" then
        exported_entry.vmin = entry.vmin
        exported_entry.vmax = entry.vmax
      end
      exported.entries[index] = exported_entry
    end
    scene.polar.legend = exported
  end

  for heatmap_index, heatmap in ipairs(state.heatmaps or {}) do
    scene.polar.heatmaps[#scene.polar.heatmaps + 1] = {
      kind = "heatmap",
      rows = heatmap.rows,
      cols = heatmap.cols,
      values = copy_matrix(heatmap.values),
      vmin = heatmap.vmin,
      vmax = heatmap.vmax,
      rmin = heatmap.rmin,
      rmax = heatmap_rmax(state, heatmap),
      theta_min = heatmap.theta_min,
      theta_max = heatmap.theta_max,
      alpha = heatmap.alpha,
      alphas = heatmap.alphas and copy_matrix(heatmap.alphas) or nil,
      linewidths = heatmap.linewidths and copy_matrix(heatmap.linewidths) or nil,
      edgecolors = heatmap.edgecolors and
        copy_matrix(heatmap.edgecolors) or nil,
      edgealphas = heatmap.edgealphas and
        copy_matrix(heatmap.edgealphas) or nil,
      linestyles = heatmap.linestyles and
        copy_matrix(heatmap.linestyles) or nil,
      hatch = heatmap.hatch,
      hatches = heatmap.hatches and copy_matrix(heatmap.hatches) or nil,
      edgecolor = heatmap.edgecolor,
      linewidth = heatmap.linewidth or 0.35,
      edgealpha = heatmap.edgealpha or heatmap.alpha,
      linestyle = heatmap.linestyle or "solid",
      linejoin = heatmap.linejoin or "miter",
      label = heatmap.label,
      colorbar = heatmap.colorbar and true or false,
      colorbar_ticks = heatmap.colorbar_ticks,
      colorbar_tick_values = heatmap.colorbar_tick_values and
        copy_array(heatmap.colorbar_tick_values) or nil,
    }
  end

  local bar_heatmap = colorbar_heatmap(figure)
  if bar_heatmap ~= nil then
    local values = colorbar_ticks(bar_heatmap)
    local labels, fractions = {}, {}
    local span = bar_heatmap.vmax - bar_heatmap.vmin
    for index, value in ipairs(values) do
      labels[index] = colorbar_value(value)
      fractions[index] = (value - bar_heatmap.vmin) / span
    end
    scene.polar.colorbar = {
      orientation = "vertical",
      vmin = bar_heatmap.vmin,
      vmax = bar_heatmap.vmax,
      ticks = values,
      tick_labels = labels,
      tick_fractions = fractions,
      tick_source = bar_heatmap.colorbar_tick_values ~= nil and "explicit" or
        "uniform",
      label = bar_heatmap.colorbar_label,
    }
  end

  if #(state.contours or {}) > 0 then
    scene.polar.contours = {}
    for _, contour in ipairs(state.contours) do
      local outer = contour_rmax(state, contour)
      scene.polar.contours[#scene.polar.contours + 1] = {
        kind = "contour",
        rows = contour.rows,
        cols = contour.cols,
        vmin = contour.vmin,
        vmax = contour.vmax,
        rmin = contour.rmin,
        rmax = outer,
        theta_min = contour.theta_min,
        theta_max = contour.theta_max,
        labels = contour.labels,
        label_fontsize = contour.label_fontsize or 10,
        label_color = contour.label_color,
        label_format = contour.label_format,
        label_weight = contour.label_weight or "normal",
        label_fontstyle = contour.label_fontstyle or "normal",
        label_halo_color = contour.label_halo_color or "#ffffff",
        labelalpha = contour.labelalpha or 1,
        label_halo_width = contour.label_halo_width or 2.5,
        label_halo_alpha = contour.label_halo_alpha or 1,
        label_backgroundcolor = contour.label_backgroundcolor,
        label_backgroundalpha = contour.label_backgroundalpha or 1,
        label_backgroundpad = contour.label_backgroundpad or 2,
        label_backgroundedgecolor = contour.label_backgroundedgecolor,
        label_backgroundedgewidth = contour.label_backgroundedgewidth or 0,
        label_backgroundcolors = contour.label_backgroundcolors and
          copy_array(contour.label_backgroundcolors) or nil,
        label_backgroundalphas = contour.label_backgroundalphas and
          copy_array(contour.label_backgroundalphas) or nil,
        label_backgroundpads = contour.label_backgroundpads and
          copy_array(contour.label_backgroundpads) or nil,
        label_backgroundcorner = contour.label_backgroundcorner or 2,
        label_backgroundcorners = contour.label_backgroundcorners and
          copy_array(contour.label_backgroundcorners) or nil,
        label_backgroundedgecolors = contour.label_backgroundedgecolors and
          copy_array(contour.label_backgroundedgecolors) or nil,
        label_backgroundedgewidths = contour.label_backgroundedgewidths and
          copy_array(contour.label_backgroundedgewidths) or nil,
        label_backgroundedgealpha = contour.label_backgroundedgealpha or 1,
        label_backgroundlinestyle =
          contour.label_backgroundlinestyle or "solid",
        label_backgroundlinejoin =
          contour.label_backgroundlinejoin or "miter",
        label_backgroundlinecap =
          contour.label_backgroundlinecap or "butt",
        label_backgroundlinecaps = contour.label_backgroundlinecaps and
          copy_array(contour.label_backgroundlinecaps) or nil,
        label_backgroundedgealphas = contour.label_backgroundedgealphas and
          copy_array(contour.label_backgroundedgealphas) or nil,
        label_backgroundlinestyles = contour.label_backgroundlinestyles and
          copy_array(contour.label_backgroundlinestyles) or nil,
        label_backgroundlinejoins = contour.label_backgroundlinejoins and
          copy_array(contour.label_backgroundlinejoins) or nil,
        label_colors = contour.label_colors and
          copy_array(contour.label_colors) or nil,
        labelalphas = contour.labelalphas and
          copy_array(contour.labelalphas) or nil,
        label_halo_colors = contour.label_halo_colors and
          copy_array(contour.label_halo_colors) or nil,
        label_halo_widths = contour.label_halo_widths and
          copy_array(contour.label_halo_widths) or nil,
        label_halo_alphas = contour.label_halo_alphas and
          copy_array(contour.label_halo_alphas) or nil,
        style = copy_style(contour.style),
        levels = contour_scene_levels(contour, outer, figure, cfg),
      }
    end
  end

  for _, series in ipairs(state.series) do
    local copy = {
      kind = series.kind,
      theta = copy_array(series.theta),
      r = copy_array(series.r),
      style = copy_style(series.style),
    }
    if series.kind == "scatter" then
      if series.style.radii then
        copy.radii = copy_array(series.style.radii)
      end
      if series.style.colors then
        copy.colors = copy_array(series.style.colors)
      end
    elseif series.kind == "bar" then
      copy.widths = copy_array(series.widths)
      if series.colors then copy.colors = copy_array(series.colors) end
      copy.show_values = series.show_values and true or false
      copy.valuecolor = series.valuecolor or "#222222"
      copy.valuesize = series.valuesize or 10
      copy.valueweight = series.valueweight or "normal"
      copy.valuesizes = series.valuesizes and
        copy_array(series.valuesizes) or nil
      copy.valueweights = series.valueweights and
        copy_array(series.valueweights) or nil
      copy.valueformat = series.valueformat
      copy.valuecolors = series.valuecolors and
        copy_array(series.valuecolors) or nil
      copy.valuealpha = series.valuealpha or 1
      copy.valuealphas = series.valuealphas and
        copy_array(series.valuealphas) or nil
      copy.valuealpha = series.valuealpha or 1
      copy.valueoffset = series.valueoffset or 0
      copy.valueoffsets = series.valueoffsets and
        copy_array(series.valueoffsets) or nil
      copy.valuerotation = series.valuerotation or 0
      copy.valuebackgroundcolor = series.valuebackgroundcolor
      copy.valuebackgroundalpha = series.valuebackgroundalpha or 0.85
      copy.valuebackgroundpad = series.valuebackgroundpad or 3
      copy.valuebackgroundcorner = series.valuebackgroundcorner or 3
      copy.valuerotations = series.valuerotations and
        copy_array(series.valuerotations) or nil
      copy.valuebackgroundcolors = series.valuebackgroundcolors and
        copy_array(series.valuebackgroundcolors) or nil
      copy.valuebackgroundalphas = series.valuebackgroundalphas and
        copy_array(series.valuebackgroundalphas) or nil
      copy.valuebackgroundpads = series.valuebackgroundpads and
        copy_array(series.valuebackgroundpads) or nil
      copy.valuebackgroundcorners = series.valuebackgroundcorners and
        copy_array(series.valuebackgroundcorners) or nil
      copy.valuebackgroundedgecolor = series.valuebackgroundedgecolor
      copy.valuebackgroundedgewidth = series.valuebackgroundedgewidth or 1
      copy.valuebackgroundedgealpha = series.valuebackgroundedgealpha or 1
      copy.valuebackgroundedgecolors = series.valuebackgroundedgecolors and
        copy_array(series.valuebackgroundedgecolors) or nil
      copy.valuebackgroundedgewidths = series.valuebackgroundedgewidths and
        copy_array(series.valuebackgroundedgewidths) or nil
      copy.valuebackgroundedgealphas = series.valuebackgroundedgealphas and
        copy_array(series.valuebackgroundedgealphas) or nil
      copy.valuebackgroundlinestyle = series.valuebackgroundlinestyle
      copy.valuebackgroundlinestyles = series.valuebackgroundlinestyles and
        copy_array(series.valuebackgroundlinestyles) or nil
      copy.valuebackgroundlinejoin = series.valuebackgroundlinejoin
      copy.valuebackgroundlinejoins = series.valuebackgroundlinejoins and
        copy_array(series.valuebackgroundlinejoins) or nil
      copy.valuebackgroundlinecap = series.valuebackgroundlinecap or "butt"
      copy.valuebackgroundlinecaps = series.valuebackgroundlinecaps and
        copy_array(series.valuebackgroundlinecaps) or nil
      copy.valuehalocolor = series.valuehalocolor
      copy.valuehalowidth = series.valuehalowidth or 2.5
      copy.valuehaloalpha = series.valuehaloalpha or 1
      copy.valuehalocolors = series.valuehalocolors and
        copy_array(series.valuehalocolors) or nil
      copy.valuehalowidths = series.valuehalowidths and
        copy_array(series.valuehalowidths) or nil
      copy.valuehaloalphas = series.valuehaloalphas and
        copy_array(series.valuehaloalphas) or nil
    elseif series.kind == "errorbar" then
      copy.rerr = copy_array(series.rerr)
      if series.thetaerr ~= nil then
        copy.thetaerr = copy_array(series.thetaerr)
      end
    elseif series.kind == "quiver" then
      local resolved, automatic = quiver_scale(series)
      local indices, stride = quiver_indices(series)
      copy.u = copy_array(series.u)
      copy.v = copy_array(series.v)
      copy.components = "tangential_radial"
      copy.scale = series.scale
      copy.auto_scale = automatic
      copy.resolved_scale = resolved
      copy.scale_unit = "svg_user_units_per_magnitude"
      copy.pivot = series.pivot
      copy.pivots = series.pivots and copy_array(series.pivots) or nil
      copy.scales = series.scales and copy_array(series.scales) or nil
      copy.max_arrows = series.max_arrows
      copy.normalize = series.normalize
      copy.stride = stride
      copy.drawn = quiver_drawn(series, indices)
    elseif series.kind == "streamplot" then
      local built = build_streamplot(series, figure, cfg)
      local stream_geom
      local stream_geom_ready = false
      copy.cols = #series.theta
      copy.rows = #series.r
      copy.u = copy_matrix(series.u)
      copy.v = copy_matrix(series.v)
      copy.components = "tangential_radial"
      copy.periodic = built.periodic
      copy.density = series.density
      copy.step = series.step
      copy.step_mode = built.automatic and "auto" or "explicit"
      copy.resolved_step = built.step
      copy.step_unit = "data_radius_units"
      copy.max_steps = series.max_steps
      copy.max_lines = series.max_lines
      copy.max_points = series.max_points
      copy.arrows = series.arrows
      copy.arrow_fraction = series.arrow_fraction
      copy.head = series.style.head
      copy.closed_line_count = built.closed_count
      copy.arc_length_unit = "data_radius_units"
      copy.clip = "polar_circle"
      copy.truncated = built.truncated
      copy.line_count = #built.lines
      copy.point_count = built.points
      copy.arrow_count = 0
      copy.clipped_arrow_count = 0
      copy.lines = {}
      for line_index, points in ipairs(built.lines) do
        local exported = {
          theta = {},
          r = {},
          points = #points,
          closed = points.closed and true or false,
          seed_theta = points.seed_theta,
          seed_r = points.seed_r,
          arc_length = points.arc_length,
          arrow_count = 0,
          clipped_arrows = 0,
          arrows = {},
        }
        for point_index, point in ipairs(points) do
          exported.theta[point_index] = point.theta
          exported.r[point_index] = point.r
        end
        for arrow_index, arrow in ipairs(points.arrows or {}) do
          local clipped = false
          if series.arrows and series.style.head > 0 then
            if not stream_geom_ready then
              stream_geom_ready = true
              local ok
              ok, stream_geom = pcall(layout, figure)
              if not ok then stream_geom = nil end
            end
            if stream_geom ~= nil then
              local _, _, _, _, _, _, is_clipped = stream_arrow_geometry(
                figure, cfg, stream_geom, arrow, series.style.head)
              clipped = is_clipped
            end
          end
          exported.arrows[arrow_index] = {
            index = arrow.index,
            fraction = arrow.fraction,
            theta = arrow.theta,
            r = arrow.r,
            angle = arrow.angle,
            clipped = clipped,
          }
          exported.arrow_count = exported.arrow_count + 1
          if clipped then
            exported.clipped_arrows = exported.clipped_arrows + 1
            copy.clipped_arrow_count = copy.clipped_arrow_count + 1
          end
        end
        copy.arrow_count = copy.arrow_count + exported.arrow_count
        copy.lines[line_index] = exported
      end
    end
    scene.polar.series[#scene.polar.series + 1] = copy
  end

  for _, annotation in ipairs(state.annotations or {}) do
    scene.annotations[#scene.annotations + 1] = copy_annotation(annotation)
  end

  return scene
end

return M
