-- Pure-Lua SVG renderer for luaplotlib figures.

local area = require("luaplotlib.area")
local grid = require("luaplotlib.grid")
local markers = require("luaplotlib.markers")
local text = require("luaplotlib.text")
local ticks = require("luaplotlib.ticks")
local util = require("luaplotlib.util")

local M = {}

local FONT_FAMILY = "Helvetica, Arial, sans-serif"
local TEXT_COLOR = "#222222"
local AXIS_COLOR = "#333333"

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
  return util.fmt_tick(value)
end
local hatch_id

local function clamp(value, minimum, maximum)
  if value < minimum then return minimum end
  if value > maximum then return maximum end
  return value
end

local function layout(fig)
  local width = fig.width
  local height = fig.height
  local tick_extra = math.max(0, (fig._ticklabelsize or 11) - 11)
  local label_extra = math.max(0, math.max(
    (fig._xlabel_fontsize or 13), (fig._ylabel_fontsize or 13)) - 13)
  local left = math.min(72, math.max(36, width * 0.14)) +
    (fig._ylabel_pad or 0) + tick_extra + label_extra
  local right = width - math.min(28, math.max(12, width * 0.04))
  if fig._colorbar then
    local cb = fig._colorbar_style or { width = 16 }
    right = right - (cb.width + 46)
  end
  if fig._twin then right = right - 58 end
  local top = math.min(48, math.max(24, height * 0.10))
  if fig._twiny then top = top + 52 end
  local bottom = height - math.min(66, math.max(36, height * 0.16)) -
    (fig._xlabel_pad or 0) - tick_extra - label_extra

  if right - left < 20 or bottom - top < 20 then
    util.fail("figure is too small to render a plot area", 3)
  end

  return {
    width = width,
    height = height,
    left = left,
    right = right,
    top = top,
    bottom = bottom,
    plot_width = right - left,
    plot_height = bottom - top,
  }
end

-- Shrink and center the plot box so the requested data-unit aspect ratio is
-- honored.  The label margins around the returned box stay untouched.
local function apply_aspect(geom, aspect, xspan, yspan)
  if aspect == nil or xspan <= 0 or yspan <= 0 then return end
  local desired_height = aspect * (yspan / xspan) * geom.plot_width
  if desired_height <= geom.plot_height then
    if desired_height < 20 then
      util.fail("aspect ratio leaves no drawable plot height", 3)
    end
    local offset = (geom.plot_height - desired_height) / 2
    geom.top = geom.top + offset
    geom.bottom = geom.top + desired_height
    geom.plot_height = desired_height
  else
    local desired_width = geom.plot_height * xspan / (aspect * yspan)
    if desired_width < 20 then
      util.fail("aspect ratio leaves no drawable plot width", 3)
    end
    local offset = (geom.plot_width - desired_width) / 2
    geom.left = geom.left + offset
    geom.right = geom.left + desired_width
    geom.plot_width = desired_width
  end
end

-- Collect data extents in axis coordinates. Linear axes use the raw values;
-- log axes use log10(value) and reject non-positive values with a clear error.
local function data_extents(fig, xscale, yscale)
  local min_x, max_x, min_y, max_y
  local baseline_x = false
  local baseline_y = false
  local any = false
  local has_x, has_y = false, false
  local x_log = xscale == "log"
  local y_log = yscale == "log"

  local function check_positive(value, axis, series_index, point_index, role)
    if value <= 0 then
      util.fail(string.format(
        "%s axis uses a log scale but %s %d has non-positive value %s at point %d; " ..
        "log scales require strictly positive values",
        axis, role, series_index, util.fmt_tick(value), point_index), 3)
    end
  end

  local function include_x(value, series_index, point_index, role)
    if x_log then
      check_positive(value, "x", series_index, point_index, role)
      value = util.log10(value)
    end
    any = true
    has_x = true
    if min_x == nil or value < min_x then min_x = value end
    if max_x == nil or value > max_x then max_x = value end
  end

  local function include_y(value, series_index, point_index, role)
    if y_log then
      check_positive(value, "y", series_index, point_index, role)
      value = util.log10(value)
    end
    any = true
    has_y = true
    if min_y == nil or value < min_y then min_y = value end
    if max_y == nil or value > max_y then max_y = value end
  end

  for series_index, series in ipairs(fig._series) do
    if series.kind == "image" then
      if series.extent ~= nil then
        include_x(series.extent[1], series_index, 1, "image")
        include_x(series.extent[2], series_index, 1, "image")
        include_y(series.extent[3], series_index, 1, "image")
        include_y(series.extent[4], series_index, 1, "image")
      else
        include_x(0, series_index, 1, "image")
        include_x(series.cols, series_index, 1, "image")
        include_y(0, series_index, 1, "image")
        include_y(series.rows, series_index, 1, "image")
      end
    elseif series.kind == "axhspan" then
      include_y(series.y1, series_index, 1, "axhspan")
      include_y(series.y2, series_index, 1, "axhspan")
    elseif series.kind == "axvspan" then
      include_x(series.x1, series_index, 1, "axvspan")
      include_x(series.x2, series_index, 1, "axvspan")
    elseif series.kind == "axhline" then
      include_y(series.y, series_index, 1, "axhline")
    elseif series.kind == "axvline" then
      include_x(series.x, series_index, 1, "axvline")
    elseif series.kind == "axline" then
      include_x(series.x1, series_index, 1, "axline")
      include_x(series.x2, series_index, 2, "axline")
      include_y(series.y1, series_index, 1, "axline")
      include_y(series.y2, series_index, 2, "axline")
    elseif series.kind == "line" or series.kind == "scatter" or
        series.kind == "quiver" then
      for i = 1, #series.x do
        include_x(series.x[i], series_index, i, "series")
        include_y(series.y[i], series_index, i, "series")
      end
    elseif series.kind == "hist2d" then
      include_x(series.edges_x[1], series_index, 1, "hist2d x")
      include_x(series.edges_x[#series.edges_x], series_index,
        #series.edges_x, "hist2d x")
      include_y(series.edges_y[1], series_index, 1, "hist2d y")
      include_y(series.edges_y[#series.edges_y], series_index,
        #series.edges_y, "hist2d y")
    elseif series.kind == "hexbin" then
      for _, cell in ipairs(series.cells) do
        include_x(cell.x - series.width / 2, series_index, 1, "hexbin")
        include_x(cell.x + series.width / 2, series_index, 1, "hexbin")
        include_y(cell.y - series.radius, series_index, 1, "hexbin")
        include_y(cell.y + series.radius, series_index, 1, "hexbin")
      end
      if #series.cells == 0 then
        for i = 1, #series.x do
          include_x(series.x[i], series_index, i, "hexbin point")
          include_y(series.y[i], series_index, i, "hexbin point")
        end
      end
    elseif series.kind == "hist" then
      local horizontal = series.orientation == "horizontal"
      if horizontal then
        if x_log then
          -- Zero-count bins are not drawn, so they do not define a log range.
          for i = 1, #series.counts do
            local count = series.counts[i]
            if count > 0 then
              include_x(count, series_index, i, "histogram count")
            elseif count < 0 then
              check_positive(count, "x", series_index, i, "histogram count")
            end
          end
        else
          baseline_x = true
          include_x(0, series_index, 1, "histogram baseline")
          for i = 1, #series.counts do
            include_x(series.counts[i], series_index, i, "histogram count")
          end
        end
        include_y(series.edges[1], series_index, 1, "histogram edge")
        include_y(series.edges[#series.edges], series_index, #series.edges,
          "histogram edge")
      else
        include_x(series.edges[1], series_index, 1, "histogram edge")
        include_x(series.edges[#series.edges], series_index, #series.edges,
          "histogram edge")
        if y_log then
          -- Zero-count bins are not drawn, so they do not define a log range.
          for i = 1, #series.counts do
            local count = series.counts[i]
            if count > 0 then
              include_y(count, series_index, i, "histogram count")
            elseif count < 0 then
              check_positive(count, "y", series_index, i, "histogram count")
            end
          end
        else
          baseline_y = true
          include_y(0, series_index, 1, "histogram baseline")
          for i = 1, #series.counts do
            include_y(series.counts[i], series_index, i, "histogram count")
          end
        end
      end
    elseif series.kind == "errorbar" then
      local every = series.errorevery or 1
      for i = 1, #series.x do
        local x, y = series.x[i], series.y[i]
        if (i - 1) % every == 0 then
          local xerr_lower = (series.xerr_lower or series.xerr) and
            (series.xerr_lower or series.xerr)[i] or 0
          local xerr_upper = (series.xerr_upper or series.xerr) and
            (series.xerr_upper or series.xerr)[i] or 0
          local yerr_lower = (series.yerr_lower or series.yerr)[i]
          local yerr_upper = (series.yerr_upper or series.yerr)[i]
          include_x(x - xerr_lower, series_index, i, "errorbar x")
          include_x(x + xerr_upper, series_index, i, "errorbar x")
          include_y(y - yerr_lower, series_index, i, "errorbar y")
          include_y(y + yerr_upper, series_index, i, "errorbar y")
        else
          include_x(x, series_index, i, "errorbar x")
          include_y(y, series_index, i, "errorbar y")
        end
      end
    elseif series.kind == "fill" or series.kind == "fillx" then
      local fillx = series.kind == "fillx"
      for _, run in ipairs(area.segments(series)) do
        for i = 1, #run[fillx and "y" or "x"] do
          if fillx then
            include_y(run.y[i], series_index, i, "fillx y")
            include_x(run.x1[i], series_index, i, "fillx left")
            include_x(run.x2[i], series_index, i, "fillx right")
          else
            include_x(run.x[i], series_index, i, "fill x")
            include_y(run.y1[i], series_index, i, "fill lower")
            include_y(run.y2[i], series_index, i, "fill upper")
          end
        end
      end
    elseif series.kind == "eventplot" then
      local horizontal = series.orientation == "horizontal"
      for row = 1, #series.rows do
        local offset = series.lineoffsets[row]
        local half = series.linelengths[row] / 2
        for i = 1, #series.rows[row] do
          local value = series.rows[row][i]
          if horizontal then
            include_y(value, series_index, i, "eventplot value")
          else
            include_x(value, series_index, i, "eventplot value")
          end
        end
        if horizontal then
          include_x(offset - half, series_index, 1, "eventplot extent")
          include_x(offset + half, series_index, 1, "eventplot extent")
        else
          include_y(offset - half, series_index, 1, "eventplot extent")
          include_y(offset + half, series_index, 1, "eventplot extent")
        end
      end
    elseif series.kind == "step" then
      for i = 1, #series.x do
        include_x(series.x[i], series_index, i, "step x")
        include_y(series.y[i], series_index, i, "step y")
      end
    elseif series.kind == "stem" then
      if series.orientation == "horizontal" then
        include_x(series.base or 0, series_index, 1, "stem baseline")
        for i = 1, #series.x do
          include_x(series.y[i], series_index, i, "stem value")
          include_y(series.x[i], series_index, i, "stem position")
        end
      else
        include_y(series.base or 0, series_index, 1, "stem baseline")
        for i = 1, #series.x do
          include_x(series.x[i], series_index, i, "stem x")
          include_y(series.y[i], series_index, i, "stem y")
        end
      end
    elseif series.kind == "contour" then
      if series.x_coords ~= nil then
        for _, value in ipairs(series.x_coords) do
          include_x(value, series_index, 1, "contour x")
        end
      else
        include_x(0, series_index, 1, "contour")
        include_x(series.cols or 1, series_index, 1, "contour")
      end
      if series.y_coords ~= nil then
        for _, value in ipairs(series.y_coords) do
          include_y(value, series_index, 1, "contour y")
        end
      else
        include_y(0, series_index, 1, "contour")
        include_y(series.rows or 1, series_index, 1, "contour")
      end
    elseif series.kind == "barh" then
      if series.lefts == nil then
        include_x(0, series_index, 1, "barh baseline")
      end
      for i = 1, #series.x do
        local left = series.lefts and series.lefts[i] or 0
        include_x(left, series_index, i, "barh left")
        local endpoint = left + series.x[i]
        include_x(endpoint, series_index, i, "barh value")
        if series.xerr_lower ~= nil and
            (i - 1) % (series.errorevery or 1) == 0 then
          include_x(endpoint - series.xerr_lower[i], series_index, i,
            "barh xerr")
          include_x(endpoint + series.xerr_upper[i], series_index, i,
            "barh xerr")
        end
        local bar_height = series.heights and series.heights[i] or
          series.height
        local y0, y1
        if series.align == "edge" then
          y0, y1 = series.y[i] - bar_height, series.y[i]
        else
          y0 = series.y[i] - bar_height / 2
          y1 = series.y[i] + bar_height / 2
        end
        include_y(y0, series_index, i, "barh")
        include_y(y1, series_index, i, "barh")
      end
    elseif series.kind == "broken_barh" then
      for index = 1, #series.ranges do
        local range = series.ranges[index]
        include_x(range[1], series_index, index, "broken_barh start")
        include_x(range[1] + range[2], series_index, index,
          "broken_barh end")
      end
      include_y(series.y, series_index, 1, "broken_barh y")
      include_y(series.y + series.height, series_index, 1,
        "broken_barh height")
    elseif series.kind == "violin" then
      if series.orientation == "horizontal" then
        include_y(series.position - series.width / 2, series_index, 1,
          "violin")
        include_y(series.position + series.width / 2, series_index, 1,
          "violin")
        include_x(series.minimum, series_index, 1, "violin minimum")
        include_x(series.maximum, series_index, 1, "violin maximum")
      else
        include_x(series.position - series.width / 2, series_index, 1, "violin")
        include_x(series.position + series.width / 2, series_index, 1, "violin")
        include_y(series.minimum, series_index, 1, "violin minimum")
        include_y(series.maximum, series_index, 1, "violin maximum")
      end
    elseif series.kind == "box" then
      local horizontal = series.orientation == "horizontal"
      local low_edge = series.position - series.width / 2
      local high_edge = series.position + series.width / 2
      if horizontal then
        include_y(low_edge, series_index, 1, "box")
        include_y(high_edge, series_index, 1, "box")
        include_x(series.low, series_index, 1, "box whisker")
        include_x(series.high, series_index, 1, "box whisker")
        if series.showfliers ~= false then
          for _, value in ipairs(series.outliers) do
            include_x(value, series_index, 1, "box outlier")
          end
        end
      else
        include_x(low_edge, series_index, 1, "box")
        include_x(high_edge, series_index, 1, "box")
        include_y(series.low, series_index, 1, "box whisker")
        include_y(series.high, series_index, 1, "box whisker")
        if series.showfliers ~= false then
          for _, value in ipairs(series.outliers) do
            include_y(value, series_index, 1, "box outlier")
          end
        end
      end
    elseif series.kind == "bar" then
      local offset = series.offset or 0
      for i = 1, #series.x do
        local center = series.x[i] + offset
        local width = series.widths and series.widths[i] or series.width
        local left, right
        if series.align == "edge" then
          left = center
          right = center + width
        else
          left = center - width / 2
          right = center + width / 2
        end
        if x_log then
          -- The bar position is data and must be positive. Its left edge is
          -- derived geometry, so it may be clipped to the axis instead of
          -- rejecting an otherwise valid positive position.
          include_x(center, series_index, i, "bar x")
          if left > 0 then
            include_x(left, series_index, i, "bar edge")
          end
          include_x(right, series_index, i, "bar edge")
        else
          include_x(left, series_index, i, "bar edge")
          include_x(right, series_index, i, "bar edge")
        end
        if series.bottom ~= nil then
          -- Stacked bars occupy the interval [bottom, bottom + value]. Positive
          -- and negative stacks are accumulated separately by the figure.
          local bottom = series.bottom[i]
          local top = bottom + series.y[i]
          if not y_log and series.mode == "stacked" then
            include_y(0, series_index, i, "bar baseline")
          end
          if not y_log then
            include_y(bottom, series_index, i, "bar stack")
            include_y(top, series_index, i, "bar stack top")
          else
            if bottom > 0 then
              include_y(bottom, series_index, i, "bar stack")
            end
            include_y(top, series_index, i, "bar stack top")
          end
        else
          if not y_log then
            include_y(0, series_index, i, "bar baseline")
          end
          include_y(series.y[i], series_index, i, "bar value")
        end
        if series.yerr_lower ~= nil then
          local reference = series.y[i]
          if series.bottom ~= nil then
            reference = series.bottom[i] + series.y[i]
          end
          include_y(reference - series.yerr_lower[i], series_index, i,
            "bar lower error")
          include_y(reference + series.yerr_upper[i], series_index, i,
            "bar upper error")
        end
      end
    end
  end

  if not any then
    return nil
  end
  return {
    min_x = min_x,
    max_x = max_x,
    min_y = min_y,
    max_y = max_y,
    baseline_x = baseline_x,
    baseline_y = baseline_y,
    has_x = has_x,
    has_y = has_y,
  }
end

local function auto_range(lo, hi, zero_baseline)
  local raw_lo, raw_hi = lo, hi
  if raw_hi < raw_lo then
    raw_lo, raw_hi = raw_hi, raw_lo
  end

  if raw_lo == raw_hi then
    if zero_baseline and raw_lo == 0 then
      return 0, 1
    end
    local pad = math.abs(raw_lo) * 0.1
    if pad == 0 then pad = 1 end
    lo, hi = raw_lo - pad, raw_hi + pad
  else
    local pad = (raw_hi - raw_lo) * 0.05
    lo, hi = raw_lo - pad, raw_hi + pad
    if zero_baseline then
      if raw_lo == 0 and lo < 0 then lo = 0 end
      if raw_hi == 0 and hi > 0 then hi = 0 end
    end
  end

  if not (hi > lo) then
    lo, hi = raw_lo - 1, raw_hi + 1
  end
  return lo, hi
end

local function auto_limits(lo, hi, target, zero_baseline)
  lo, hi = auto_range(lo, hi, zero_baseline)
  return lo, hi, ticks.generate(lo, hi, target)
end

-- Build the view for one axis. Extents are already in axis (transformed)
-- coordinates; explicit limits are in data coordinates.
local function make_axis(axis_name, scale, explicit, extents_min, extents_max, target,
    zero_baseline, default_lo, default_hi)
  local is_log = scale == "log"
  local to_axis
  local from_axis
  if is_log then
    to_axis = function(value) return util.log10(value) end
    from_axis = function(value) return 10 ^ value end
  else
    to_axis = function(value) return value end
    from_axis = function(value) return value end
  end

  local minimum, maximum, tick_values
  if explicit ~= nil then
    local lo, hi = explicit[1], explicit[2]
    if is_log then
      if lo <= 0 then
        util.fail(axis_name .. " minimum must be positive for a log axis, got " ..
          util.fmt_tick(lo), 3)
      end
      if hi <= 0 then
        util.fail(axis_name .. " maximum must be positive for a log axis, got " ..
          util.fmt_tick(hi), 3)
      end
    end
    minimum, maximum = to_axis(lo), to_axis(hi)
    if is_log then
      tick_values = ticks.generate_log(lo, hi, target)
    else
      tick_values = ticks.generate(lo, hi, target)
    end
  elseif extents_min ~= nil then
    if is_log then
      minimum, maximum = auto_range(extents_min, extents_max, false)
      tick_values = ticks.generate_log(from_axis(minimum), from_axis(maximum), target)
    else
      minimum, maximum, tick_values =
        auto_limits(extents_min, extents_max, target, zero_baseline)
    end
  else
    if is_log then
      minimum, maximum = 0, 1
      tick_values = ticks.generate_log(1, 10, target)
    else
      minimum, maximum = default_lo, default_hi
      tick_values = ticks.generate(minimum, maximum, target)
    end
  end

  return {
    scale = scale,
    minimum = minimum,
    maximum = maximum,
    to_axis = to_axis,
    from_axis = from_axis,
    ticks = tick_values,
    data_minimum = from_axis(minimum),
    data_maximum = from_axis(maximum),
  }
end

local function tick_count(plot_width, plot_height)
  local x_target = clamp(math.floor(plot_width / 85), 3, 8)
  local y_target = clamp(math.floor(plot_height / 60), 3, 8)
  return x_target, y_target
end

local function find_category_ticks(fig, minimum, maximum, axis)
  if not fig._category_ticks then
    return nil
  end
  if (fig._category_axis or "x") ~= axis then
    return nil
  end
  local result = {}
  local tolerance = (maximum - minimum) * 1e-9
  for _, category in ipairs(fig._category_ticks) do
    if category.position >= minimum - tolerance and
        category.position <= maximum + tolerance then
      result[#result + 1] = category
    end
  end
  return result
end

local function swatch(buf, kind, color, x, y, length, opts, entry_index)
  length = length or 20
  opts = opts or {}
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
  local edge_cap_style = opts.handleedgecaps and entry_index and
    opts.handleedgecaps[entry_index] or opts.handleedgecap
  local edge_cap = edge_cap_style ~= nil and edge_cap_style ~= "butt" and
    string.format(' stroke-linecap="%s"', edge_cap_style) or ""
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
    string.format(' stroke="%s" stroke-width="%s"%s%s%s%s', edge,
      util.fmt(edge_width), edge_opacity, edge_dash, edge_join, edge_cap) or ""
  if kind == "scatter" then
    local radius = opts.handlemarkersizes and entry_index and
      opts.handlemarkersizes[entry_index] or opts.handlemarkersize or 4
    local outline = edge ~= nil and
      string.format(' stroke="%s" stroke-width="%s"%s%s%s%s', edge,
        util.fmt(edge_width), edge_opacity, edge_dash, edge_join, edge_cap) or ""
    local marker_fill_alpha = opts.handlemarkerfillalphas and entry_index and
      opts.handlemarkerfillalphas[entry_index] or alpha
    local marker_fill = marker_fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(marker_fill_alpha)) or ""
    local marker_name = opts.handlemarkers and entry_index and
      opts.handlemarkers[entry_index]
    local marker_angle = opts.handlemarkerangles and entry_index and
      opts.handlemarkerangles[entry_index] or 0
    if marker_name ~= nil or (opts.handlemarkerangles and entry_index) then
      buf[#buf + 1] = '  ' .. markers.svg(marker_name or "circle",
        "legend-swatch-marker", x + length / 2, y, radius, color,
        marker_fill, outline, marker_angle)
    else
      buf[#buf + 1] = string.format(
        '  <circle cx="%s" cy="%s" r="%s" fill="%s"%s%s/>',
        util.fmt(x + length / 2), util.fmt(y), util.fmt(radius), color,
        marker_fill, outline)
    end
  elseif kind == "fill" or kind == "hist" or kind == "bar" or
      kind == "hexbin" or kind == "hist2d" or kind == "violin" or
      kind == "broken_barh" then
    buf[#buf + 1] = string.format(
      '  <rect x="%s" y="%s" width="%s" height="%s" rx="1" fill="%s"%s%s/>',
      util.fmt(x), util.fmt(y - height / 2), util.fmt(length),
      util.fmt(height), color, fill_opacity, rect_edge)
  elseif kind == "quiver" then
    local width = opts.handlelinewidths and entry_index and
      opts.handlelinewidths[entry_index] or opts.handlelinewidth or 2
    buf[#buf + 1] = string.format(
      '  <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(x + length * 0.7), util.fmt(y),
      color, util.fmt(width), line_cap, stroke_opacity, line_join, line_dash)
    buf[#buf + 1] = string.format(
      '  <polygon points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
      util.fmt(x + length), util.fmt(y), util.fmt(x + length * 0.65),
      util.fmt(y - 3.5), util.fmt(x + length * 0.65), util.fmt(y + 3.5),
      color, fill_opacity)
  else
    local width = opts.handlelinewidths and entry_index and
      opts.handlelinewidths[entry_index] or opts.handlelinewidth or 2.5
    buf[#buf + 1] = string.format(
      '  <line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(x + length), util.fmt(y), color,
      util.fmt(width), line_cap, stroke_opacity, line_join, line_dash)
  end
end

local function render_legend(fig, geom, buf)
  if not fig._legend_requested then
    return
  end

  local entries = {}
  for _, series in ipairs(fig._series) do
    local label = series.style.label
    if label ~= nil and label ~= "" then
      entries[#entries + 1] = {
        kind = series.kind,
        color = series.style.color,
        label = label,
      }
    end
  end
  if #entries == 0 then
    return
  end

  local max_chars = 0
  for _, entry in ipairs(entries) do
    if #entry.label > max_chars then
      max_chars = #entry.label
    end
  end

  local opts = fig._legend_opts or { loc = "upper right", frame = true, ncol = 1 }
  local border = opts.borderpad or 8
  local handle = opts.handlelength or 20
  local labelspacing = opts.labelspacing or 9
  local columnspacing = opts.columnspacing or border
  local handletextpad = opts.handletextpad or 8
  local borderaxespad = opts.borderaxespad or border
  local titlepad = opts.titlepad or 0
  local fontsize = opts.fontsize or 11
  local title_size = opts.title_fontsize or fontsize
  local row_height = fontsize + labelspacing
  local char_width = fontsize * 6.5 / 11
  local ncol = math.max(1, math.min(opts.ncol or 1, #entries))
  local rows = math.ceil(#entries / ncol)
  local col_width = math.min(geom.plot_width - border,
    math.max(88, border + handle + handletextpad + 16 +
      max_chars * char_width))
  local box_width = math.min(geom.plot_width - border,
    col_width * ncol + (ncol - 1) * columnspacing)
  local title_height = opts.title and
    math.max(row_height, title_size + 9 + titlepad) or 0
  local box_height = 2 * border - 4 + title_height + rows * row_height
  local loc = opts.loc or "upper right"
  local center_x = geom.left + (geom.plot_width - box_width) / 2
  local center_y = geom.top + (geom.plot_height - box_height) / 2
  local x, y
  if loc == "upper left" then
    x, y = geom.left + borderaxespad, geom.top + borderaxespad
  elseif loc == "upper center" then
    x, y = center_x, geom.top + borderaxespad
  elseif loc == "lower left" then
    x, y = geom.left + borderaxespad, geom.bottom - box_height - borderaxespad
  elseif loc == "lower center" then
    x, y = center_x, geom.bottom - box_height - borderaxespad
  elseif loc == "lower right" then
    x, y = geom.right - box_width - borderaxespad,
      geom.bottom - box_height - borderaxespad
  elseif loc == "center left" then
    x, y = geom.left + borderaxespad, center_y
  elseif loc == "center right" then
    x, y = geom.right - box_width - borderaxespad, center_y
  elseif loc == "center" then
    x, y = center_x, center_y
  else
    x, y = geom.right - box_width - borderaxespad, geom.top + borderaxespad
  end
  x = clamp(x, geom.left + 4, math.max(geom.left + 4, geom.right - box_width - 4))
  y = clamp(y, geom.top + 4, math.max(geom.top + 4, geom.bottom - box_height - 4))

  local framealpha = opts.framealpha or 0.92
  local facecolor = opts.facecolor or "#ffffff"
  local frame_fill = facecolor
  if opts.framehatch then
    frame_fill = "url(#" .. hatch_id(opts.framehatch, frame_fill) .. ")"
  end
  local edgecolor = opts.edgecolor or "#bbbbbb"
  local title_opacity = (opts.titlealpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(opts.titlealpha)) or ""
  local function text_halo(color, width, alpha_override)
    if color == nil or (width or 0) <= 0 then return "" end
    local alpha = alpha_override or opts.haloalpha or 1
    local opacity = alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(alpha)) or ""
    return string.format(' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      color, util.fmt(width), opacity)
  end
  local label_opacity = (opts.labelalpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(opts.labelalpha)) or ""
  buf[#buf + 1] = ' <g class="legend">'
  buf[#buf + 1] = string.format(
    '  <g class="legend-meta" data-loc="%s" data-framealpha="%s" data-borderpad="%s" data-handlelength="%s" data-fontsize="%s" data-title-fontsize="%s" data-markerfirst="%s" data-title-align="%s" data-fontweight="%s" data-title-fontweight="%s" data-labelspacing="%s" data-columnspacing="%s" data-handletextpad="%s" data-borderaxespad="%s" data-titlepad="%s"/>',
    util.escape_xml(loc), util.fmt(framealpha), util.fmt(border),
    util.fmt(handle), util.fmt(fontsize), util.fmt(title_size),
    opts.markerfirst == false and "false" or "true",
    opts.title_align or "left", opts.fontweight or "normal",
    opts.title_fontweight or "bold", util.fmt(labelspacing),
    util.fmt(columnspacing), util.fmt(handletextpad),
    util.fmt(borderaxespad), util.fmt(titlepad))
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
      '  <rect class="legend-frame" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y), util.fmt(box_width), util.fmt(box_height),
      util.fmt(opts.framecorner or 3), frame_fill, util.fmt(framealpha),
      edgecolor, util.fmt(opts.framelinewidth or 1), frame_dash,
      frame_edge_opacity, frame_join, frame_cap)
  end
  if opts.title then
    local title_x, title_anchor = x + border, "start"
    local align = opts.title_align or "left"
    if align == "center" then
      title_x = x + box_width / 2
      title_anchor = "middle"
    elseif align == "right" then
      title_x = x + box_width - border
      title_anchor = "end"
    end
    if opts.title_backgroundcolor ~= nil then
      local pad = opts.title_backgroundpad or 2
      local text_width = #opts.title * title_size * 0.62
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
      local title_fill = opts.title_backgroundcolor
      if opts.title_backgroundhatch then
        title_fill = "url(#" ..
          hatch_id(opts.title_backgroundhatch, title_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '  <rect class="legend-title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(box_left),
        util.fmt(y + border + 3 - pad),
        util.fmt(text_width + 2 * pad),
        util.fmt(title_size + 2 * pad),
        util.fmt(opts.title_backgroundcorner or 2),
        title_fill,
        util.fmt(opts.title_backgroundalpha or 0.9), edge)
    end
    local title_style = (opts.title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', opts.title_fontstyle) or ""
    local title_halo = text_halo(opts.titlehalocolor, opts.titlehalowidth,
      opts.titlehaloalpha or opts.haloalpha)
    buf[#buf + 1] = string.format(
      '  <text class="legend-title" x="%s" y="%s" font-size="%s" font-weight="%s" fill="%s"%s%s%s text-anchor="%s">%s</text>',
      util.fmt(title_x), util.fmt(y + border + title_size + 3),
      util.fmt(title_size), opts.title_fontweight or "bold",
      opts.titlecolor or TEXT_COLOR, title_opacity, title_style, title_halo,
      title_anchor, util.escape_xml(opts.title))
  end
  for i, entry in ipairs(entries) do
    local column = math.floor((i - 1) / rows) + 1
    local row = (i - 1) % rows + 1
    local entry_x = x + border + (column - 1) * (col_width + columnspacing)
    local entry_y = y + (2 * border - 4) + title_height +
      (row - 1) * row_height
    local function label_background(text, text_x, entry_index)
      local color = opts.labelbackgroundcolors and
        opts.labelbackgroundcolors[entry_index] or opts.labelbackgroundcolor
      if color == nil then return end
      local pad = opts.labelbackgroundpads and
        opts.labelbackgroundpads[entry_index] or opts.labelbackgroundpad or 2
      local text_width = #text * fontsize * 0.62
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
      local label_fill = color
      if opts.labelbackgroundhatch then
        label_fill = "url(#" ..
          hatch_id(opts.labelbackgroundhatch, label_fill) .. ")"
      end
      buf[#buf + 1] = string.format(
        '  <rect class="legend-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(text_x - pad),
        util.fmt(entry_y + fontsize * 0.36 - fontsize + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(fontsize + 2 * pad),
        util.fmt(corner), label_fill, util.fmt(alpha), edge)
    end
    if opts.markerfirst == false then
      local weight_attr = (opts.fontweight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', opts.fontweight) or ""
      local style_attr = (opts.fontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', opts.fontstyle) or ""
      label_background(entry.label, entry_x, i)
      local label_halo = text_halo(opts.labelhalocolors and opts.labelhalocolors[i] or
        opts.labelhalocolor, opts.labelhalowidths and
        opts.labelhalowidths[i] or opts.labelhalowidth,
        opts.labelhaloalphas and opts.labelhaloalphas[i] or opts.haloalpha)
      local entry_label_color = opts.labelcolors and opts.labelcolors[i] or
        opts.labelcolor or TEXT_COLOR
      local entry_label_alpha = opts.labelalphas and opts.labelalphas[i] or
        opts.labelalpha or 1
      local entry_label_opacity = entry_label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(entry_label_alpha)) or ""
      buf[#buf + 1] = string.format(
        '  <text x="%s" y="%s" font-size="%s" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(entry_x), util.fmt(entry_y + fontsize * 0.36),
        util.fmt(fontsize), entry_label_color,
        entry_label_opacity, weight_attr, style_attr, label_halo,
        util.escape_xml(entry.label))
      swatch(buf, entry.kind, entry.color,
        entry_x + col_width - handle - 4, entry_y, handle, opts, i)
    else
      swatch(buf, entry.kind, entry.color, entry_x, entry_y, handle, opts, i)
      local weight_attr = (opts.fontweight or "normal") ~= "normal" and
        string.format(' font-weight="%s"', opts.fontweight) or ""
      local style_attr = (opts.fontstyle or "normal") ~= "normal" and
        string.format(' font-style="%s"', opts.fontstyle) or ""
      label_background(entry.label, entry_x + handle + handletextpad, i)
      local label_halo = text_halo(opts.labelhalocolors and opts.labelhalocolors[i] or
        opts.labelhalocolor, opts.labelhalowidths and
        opts.labelhalowidths[i] or opts.labelhalowidth,
        opts.labelhaloalphas and opts.labelhaloalphas[i] or opts.haloalpha)
      local entry_label_color = opts.labelcolors and opts.labelcolors[i] or
        opts.labelcolor or TEXT_COLOR
      local entry_label_alpha = opts.labelalphas and opts.labelalphas[i] or
        opts.labelalpha or 1
      local entry_label_opacity = entry_label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(entry_label_alpha)) or ""
      buf[#buf + 1] = string.format(
        '  <text x="%s" y="%s" font-size="%s" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(entry_x + handle + handletextpad),
        util.fmt(entry_y + fontsize * 0.36),
        util.fmt(fontsize), entry_label_color,
        entry_label_opacity, weight_attr, style_attr, label_halo,
        util.escape_xml(entry.label))
    end
  end
  buf[#buf + 1] = ' </g>'
end

local function attribute(value)
  return util.escape_xml(value)
end

local function render_image(series, map_x, map_y, buf)
  local colors = require("luaplotlib.colors")
  local extent = series.extent
  local lower = series.origin == "lower"
  local metadata = ""
  if extent ~= nil or lower then
    local ext = extent or { 0, series.cols, 0, series.rows }
    metadata = string.format(
      ' data-origin="%s" data-extent="%s,%s,%s,%s"',
      series.origin or "upper", util.fmt(ext[1]), util.fmt(ext[2]),
      util.fmt(ext[3]), util.fmt(ext[4]))
  end
  local style = series.style
  local alpha = style.alpha or 1
  local opacity = ""
  if alpha < 1 then
    metadata = metadata .. string.format(' data-alpha="%s"', util.fmt(alpha))
    opacity = string.format(' fill-opacity="%s"', util.fmt(alpha))
  end
  local cell_dash, cell_join = "", ""
  if style.linestyle == "dashed" then
    cell_dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    cell_dash = ' stroke-dasharray="2 3"'
  end
  cell_join = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  if extent == nil and lower then
    extent = { 0, series.cols, 0, series.rows }
  end
  buf[#buf + 1] = string.format('  <g class="heatmap"%s>', metadata)
  for row = 1, series.rows do
    for col = 1, series.cols do
      local data_x0, data_x1, data_y0, data_y1
      if extent ~= nil then
        local step_x = (extent[2] - extent[1]) / series.cols
        local step_y = (extent[4] - extent[3]) / series.rows
        data_x0 = extent[1] + (col - 1) * step_x
        data_x1 = extent[1] + col * step_x
        if lower then
          data_y0 = extent[3] + (row - 1) * step_y
          data_y1 = extent[3] + row * step_y
        else
          data_y0 = extent[4] - row * step_y
          data_y1 = extent[4] - (row - 1) * step_y
        end
      else
        data_x0, data_x1 = col - 1, col
        data_y0, data_y1 = series.rows - row, series.rows - row + 1
      end
      local x0 = map_x(data_x0)
      local x1 = map_x(data_x1)
      local y0 = map_y(data_y0)
      local y1 = map_y(data_y1)
      local left = math.min(x0, x1)
      local top = math.min(y0, y1)
      local color = colors.heat(series.values[row][col], series.vmin,
        series.vmax)
      local cell_fill = color
      local cell_hatch = series.hatches and series.hatches[row][col] or
        series.hatch
      if cell_hatch then
        cell_fill = "url(#" .. hatch_id(cell_hatch, color) .. ")"
      end
      local cell_metadata = ""
      if metadata ~= "" then
        cell_metadata = string.format(' data-row="%d" data-col="%d"', row, col)
      end
      local edge_color = series.edgecolors and
        series.edgecolors[row][col] or style.edgecolor
      local cell_dash_attr = cell_dash
      if series.linestyles ~= nil then
        local cell_style = series.linestyles[row][col]
        if cell_style == "dashed" then
          cell_dash_attr = ' stroke-dasharray="6 4"'
        elseif cell_style == "dotted" then
          cell_dash_attr = ' stroke-dasharray="2 3"'
        else
          cell_dash_attr = ""
        end
      end
      local cell_edge_attr = ""
      if edge_color ~= nil then
        local cell_edge_alpha = series.edgealphas and
          series.edgealphas[row][col] or style.edgealpha or 1
        local edge_opacity = cell_edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(cell_edge_alpha)) or ""
        local cell_edge_width = series.linewidths and
          series.linewidths[row][col] or style.linewidth or 1
        cell_edge_attr = string.format(
          ' stroke="%s" stroke-width="%s"%s%s%s', edge_color,
          util.fmt(cell_edge_width), edge_opacity, cell_dash_attr, cell_join)
      end
      local cell_corner = series.corners and
        series.corners[row][col] or series.corner or 0
      local radius_attr = cell_corner > 0 and
        string.format(' rx="%s"', util.fmt(cell_corner)) or ""
      local cell_opacity = opacity
      if series.alphas ~= nil then
        local cell_alpha = series.alphas[row][col]
        cell_opacity = cell_alpha < 1 and
          string.format(' fill-opacity="%s"', util.fmt(cell_alpha)) or ""
      end
      buf[#buf + 1] = string.format(
        '   <rect class="heatmap-cell" x="%s" y="%s" width="%s" height="%s" fill="%s"%s%s%s%s/>',
        util.fmt(left), util.fmt(top), util.fmt(math.abs(x1 - x0)),
        util.fmt(math.abs(y1 - y0)), cell_fill, cell_metadata, cell_opacity,
        cell_edge_attr, radius_attr)
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_colorbar(series, geom, buf, cb)
  local colors = require("luaplotlib.colors")
  cb = cb or { width = 16, ticksize = 10, tickcolor = "#222222" }
  local width = cb.width or 16
  local x = geom.right + 14
  local y = geom.top
  local height = geom.plot_height
  local steps = 40
  buf[#buf + 1] = '  <g class="colorbar">'
  for index = 1, steps do
    local value = series.vmin + (series.vmax - series.vmin) *
      ((index - 0.5) / steps)
    buf[#buf + 1] = string.format(
      '   <rect x="%s" y="%s" width="%s" height="%s" fill="%s"/>',
      util.fmt(x), util.fmt(y + height * (index - 1) / steps),
      util.fmt(width),
      util.fmt(height / steps + 0.5), colors.heat(value, series.vmin,
        series.vmax))
  end
  local simple_weight = (cb.tickweight or "normal") ~= "normal" and
    string.format(' font-weight="%s"', cb.tickweight) or ""
  local simple_rotation = (cb.tickrotation or 0) ~= 0 and
    string.format(' transform="rotate(%s %s %s)"', util.fmt(cb.tickrotation),
      util.fmt(x + width + 6), util.fmt(y + 10)) or ""
  buf[#buf + 1] = string.format(
    '   <text x="%s" y="%s" font-size="%s" fill="%s" text-anchor="start"%s%s>%s</text>',
    util.fmt(x + width + 6), util.fmt(y + 10), util.fmt(cb.ticksize or 10),
    cb.tickcolor or "#222222", simple_weight, simple_rotation,
    util.escape_xml(colorbar_format(cb, series.vmax)))
  local simple_rotation_low = (cb.tickrotation or 0) ~= 0 and
    string.format(' transform="rotate(%s %s %s)"', util.fmt(cb.tickrotation),
      util.fmt(x + width + 6), util.fmt(y + height)) or ""
  buf[#buf + 1] = string.format(
    '   <text x="%s" y="%s" font-size="%s" fill="%s" text-anchor="start"%s%s>%s</text>',
    util.fmt(x + width + 6), util.fmt(y + height),
    util.fmt(cb.ticksize or 10), cb.tickcolor or "#222222",
    simple_weight, simple_rotation_low,
    util.escape_xml(colorbar_format(cb, series.vmin)))
  buf[#buf + 1] = '  </g>'
end

local function render_span(series, map_x, map_y, geom, buf)
  local style = series.style
  local x1, x2, y1, y2
  if series.kind == "axhspan" then
    x1, x2 = geom.left, geom.right
    y1, y2 = map_y(series.y1), map_y(series.y2)
  else
    x1, x2 = map_x(series.x1), map_x(series.x2)
    y1, y2 = geom.top, geom.bottom
  end
  local left, right = math.min(x1, x2), math.max(x1, x2)
  local top, bottom = math.min(y1, y2), math.max(y1, y2)
  local fill = style.color
  if style.hatch then fill = "url(#" .. hatch_id(style.hatch, fill) .. ")" end
  local edge = ""
  if style.edgecolor ~= nil then
    local dash = ""
    if style.linestyle == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif style.linestyle == "dotted" then
      dash = ' stroke-dasharray="2 3"'
    end
    local stroke_alpha = style.linealpha ~= nil and style.linealpha or
      (style.edgealpha or 1)
    local edge_opacity = stroke_alpha < 1 and
      string.format(' stroke-opacity="%s"',
        util.fmt(stroke_alpha)) or ""
    local join = style.linejoin ~= nil and style.linejoin ~= "miter" and
      string.format(' stroke-linejoin="%s"', style.linejoin) or ""
    local cap_style = style.linecaps and style.linecaps[index] or
      style.linecap
    local cap = cap_style ~= nil and cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', cap_style) or ""
    edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
      style.edgecolor, util.fmt(style.edgewidth or 1), edge_opacity,
      join, dash, cap)
  end
  local corner = style.corner or 0
  local radius_attr = corner > 0 and
    string.format(' rx="%s"', util.fmt(corner)) or ""
  buf[#buf + 1] = string.format(
    '  <rect class="span %s" x="%s" y="%s" width="%s" height="%s"%s fill="%s" fill-opacity="%s"%s/>',
    series.kind, util.fmt(left), util.fmt(top), util.fmt(right - left),
    util.fmt(bottom - top), radius_attr, fill, util.fmt(style.alpha), edge)
end

local function render_reference(series, map_x, map_y, geom, buf)
  local style = series.style
  local dash = ""
  if style.linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then dash = ' stroke-dasharray="1.5 3"' end
  local opacity = style.alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(style.alpha)) or ""
  local cap = style.capstyle ~= nil and
    string.format(' stroke-linecap="%s"', style.capstyle) or ""
  local join = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local label = style.label and
    string.format(' data-label="%s"', attribute(style.label)) or ""
  if series.kind == "axhline" then
    local xmin = series.xmin or 0
    local xmax = series.xmax or 1
    local y = map_y(series.y)
    local x1 = geom.left + xmin * geom.plot_width
    local x2 = geom.left + xmax * geom.plot_width
    buf[#buf + 1] = string.format(
      '  <g class="series series-%s" data-xmin="%s" data-xmax="%s"%s>',
      series.kind, util.fmt(xmin), util.fmt(xmax), label)
    buf[#buf + 1] = string.format(
      '   <line class="reference" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x1), util.fmt(y), util.fmt(x2), util.fmt(y),
      style.color, util.fmt(style.linewidth), dash, opacity, cap, join)
  else
    local ymin = series.ymin or 0
    local ymax = series.ymax or 1
    local x = map_x(series.x)
    local y1 = geom.bottom - ymin * geom.plot_height
    local y2 = geom.bottom - ymax * geom.plot_height
    buf[#buf + 1] = string.format(
      '  <g class="series series-%s" data-ymin="%s" data-ymax="%s"%s>',
      series.kind, util.fmt(ymin), util.fmt(ymax), label)
    buf[#buf + 1] = string.format(
      '   <line class="reference" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x), util.fmt(y1), util.fmt(x), util.fmt(y2),
      style.color, util.fmt(style.linewidth), dash, opacity, cap, join)
  end
  buf[#buf + 1] = '  </g>'
end

-- Liang-Barsky clipping for the infinite axline. Coordinates are already in
-- screen space, so the line is clipped to the plot rectangle after projection.
local function clip_segment(x0, y0, x1, y1, left, top, right, bottom)
  local dx, dy = x1 - x0, y1 - y0
  local t0, t1 = 0, 1

  local function edge(p, q)
    if math.abs(p) < 1e-12 then
      return q >= 0
    end
    local r = q / p
    if p < 0 then
      if r > t1 then return false end
      if r > t0 then t0 = r end
    else
      if r < t0 then return false end
      if r < t1 then t1 = r end
    end
    return true
  end

  if not edge(-dx, x0 - left) then return nil end
  if not edge(dx, right - x0) then return nil end
  if not edge(-dy, y0 - top) then return nil end
  if not edge(dy, bottom - y0) then return nil end

  return x0 + t0 * dx, y0 + t0 * dy, x0 + t1 * dx, y0 + t1 * dy
end

local function render_axline(series, map_x, map_y, geom, buf)
  local style = series.style
  local dash = ""
  if style.linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then dash = ' stroke-dasharray="1.5 3"' end
  local opacity = style.alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(style.alpha)) or ""
  local label = style.label and
    string.format(' data-label="%s"', attribute(style.label)) or ""

  local ax, ay = map_x(series.x1), map_y(series.y1)
  local bx, by = map_x(series.x2), map_y(series.y2)
  local dx, dy = bx - ax, by - ay
  local length = math.sqrt(dx * dx + dy * dy)
  if length < 1e-9 then return end
  -- axline is infinite: extend the defining segment well past the plot
  -- rectangle before clipping, then keep only the visible intersection.
  local extension = (geom.plot_width + geom.plot_height) / length
  local sx, sy = ax - dx * extension, ay - dy * extension
  local ex, ey = bx + dx * extension, by + dy * extension
  local x0, y0, x1, y1 = clip_segment(sx, sy, ex, ey, geom.left, geom.top,
    geom.right, geom.bottom)
  if x0 == nil then return end

  local clipped = math.abs(x0 - ax) > 1e-6 or math.abs(y0 - ay) > 1e-6 or
    math.abs(x1 - bx) > 1e-6 or math.abs(y1 - by) > 1e-6
  buf[#buf + 1] = string.format(
    '  <g class="series series-axline" data-x1="%s" data-y1="%s" data-x2="%s" data-y2="%s" data-clipped="%s"%s>',
    util.fmt(series.x1), util.fmt(series.y1), util.fmt(series.x2),
    util.fmt(series.y2), clipped and "true" or "false", label)
  if style.linestyle ~= "none" then
    local cap = style.capstyle ~= nil and
      string.format(' stroke-linecap="%s"', style.capstyle) or ""
    local join = style.linejoin ~= nil and style.linejoin ~= "miter" and
      string.format(' stroke-linejoin="%s"', style.linejoin) or ""
    buf[#buf + 1] = string.format(
      '   <line class="reference axline" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(x0), util.fmt(y0), util.fmt(x1), util.fmt(y1), style.color,
      util.fmt(style.linewidth), dash, opacity, cap, join)
  end
  buf[#buf + 1] = '  </g>'
end

local function render_line(series, map_x, map_y, buf)
  local style = series.style
  local color = style.color
  local line_alpha = style.linealpha or style.alpha
  local opacity = ""
  if line_alpha < 1 then
    opacity = string.format(' stroke-opacity="%s"', util.fmt(line_alpha))
  end

  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end

  local draw_line = style.linestyle ~= "none"
  local draw_marker = style.marker ~= nil or (#series.x == 1 and draw_line)
  local marker_indices = {}
  if draw_marker then
    if style.markevery then
      for _, index in ipairs(style.markevery) do
        marker_indices[#marker_indices + 1] = index
      end
    else
      for index = 1, #series.x do marker_indices[#marker_indices + 1] = index end
    end
  end
  local metadata = label
  if draw_marker then
    metadata = metadata .. string.format(' data-marker-count="%d"',
      #marker_indices)
    if style.markevery then metadata = metadata .. ' data-markevery="true"' end
  end
  buf[#buf + 1] = string.format('  <g class="series series-line"%s>', metadata)

  if draw_line then
    local points = {}
    for i = 1, #series.x do
      points[i] = util.fmt(map_x(series.x[i])) .. "," .. util.fmt(map_y(series.y[i]))
    end
    local dash = ""
    if style.linestyle == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif style.linestyle == "dotted" then
      dash = ' stroke-dasharray="1.5 3"'
    end
    local linecap = style.linecap or "round"
    local linejoin = style.linejoin or "round"
    buf[#buf + 1] = string.format(
      '   <polyline class="line" points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linecap="%s" stroke-linejoin="%s"%s%s/>',
      table.concat(points, " "), color, util.fmt(style.linewidth), linecap,
      linejoin, dash, opacity)
  end

  if draw_marker then
    for _, i in ipairs(marker_indices) do
      local fill_alpha = style.markerfillalphas and
        style.markerfillalphas[i] or style.markerfillalpha or style.alpha
      local edge_alpha = style.markeredgealphas and
        style.markeredgealphas[i] or style.markeredgealpha or style.alpha
      local marker_opacity = fill_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
      local marker_stroke_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local marker_size = style.markersizes and style.markersizes[i] or
        style.markersize
      local marker_fill = style.markerfacecolors and
        style.markerfacecolors[i] or style.markerfacecolor or color
      local marker_hatch = style.markerhatches and
        style.markerhatches[i] or style.markerhatch
      if marker_hatch then
        marker_fill = "url(#" .. hatch_id(marker_hatch, marker_fill) .. ")"
      end
      local marker_edge = style.markeredgecolors and
        style.markeredgecolors[i] or style.markeredgecolor
      local marker_outline = ""
      local edge_style = style.markeredgelinestyles and
        style.markeredgelinestyles[i] or style.markeredgelinestyle or "solid"
      if marker_edge ~= nil and edge_style ~= "none" then
        local edge_width = style.markeredgewidths and
          style.markeredgewidths[i] or style.markeredgewidth or 1
        local join_style = style.markeredgejoins and
          style.markeredgejoins[i] or style.markeredgejoin
        local join = join_style ~= nil and join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', join_style) or ""
        local cap_style = style.markeredgecaps and
          style.markeredgecaps[i] or style.markeredgecap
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
      local marker_name = style.markers and style.markers[i] or
        style.marker or "circle"
      local marker_angle = style.markerangles and style.markerangles[i] or
        style.markerangle or 0
      buf[#buf + 1] = markers.svg(marker_name, "marker",
        map_x(series.x[i]), map_y(series.y[i]), marker_size,
        marker_fill, marker_opacity, marker_outline, marker_angle)
    end
  end

  buf[#buf + 1] = '  </g>'
end

local function render_scatter(series, map_x, map_y, buf)
  local style = series.style
  local outline = ""
  if style.edgecolor ~= nil then
    outline = string.format(' stroke="%s" stroke-width="%s"',
      style.edgecolor, util.fmt(style.linewidth))
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  if series.color_values ~= nil then
    label = label .. string.format(
      ' data-color-values="true" data-vmin="%s" data-vmax="%s"',
      util.fmt(series.vmin), util.fmt(series.vmax))
  end

  buf[#buf + 1] = string.format('  <g class="series series-scatter"%s>', label)
  for i = 1, #series.x do
    local radius = style.radii and style.radii[i] or style.radius
    local color = style.colors and style.colors[i] or style.color
    local fill = color
    local hatch = style.hatches and style.hatches[i] or style.hatch
    if hatch then fill = "url(#" .. hatch_id(hatch, color) .. ")" end
    local marker = style.markers and style.markers[i] or style.marker
    local alpha = style.alphas and style.alphas[i] or style.alpha
    local edge = style.edgecolors and style.edgecolors[i] or style.edgecolor
    local width = style.linewidths and style.linewidths[i] or style.linewidth
    local point_outline = ""
    local edge_style = style.edgelinestyles and style.edgelinestyles[i] or
      style.edgelinestyle or "solid"
    if edge ~= nil and edge_style ~= "none" then
      local join_style = style.edgejoins and style.edgejoins[i] or
        style.edgejoin
      local join = join_style ~= nil and join_style ~= "miter" and
        string.format(' stroke-linejoin="%s"', join_style) or ""
      local cap_style = style.edgecaps and style.edgecaps[i] or style.edgecap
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
    local fill_alpha = style.fillalphas and style.fillalphas[i] or
      style.fillalpha or alpha
    local edge_alpha = style.edgealphas and style.edgealphas[i] or
      style.edgealpha or alpha
    local fade = fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
    if point_outline ~= "" and edge_alpha < 1 then
      point_outline = point_outline ..
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha))
    end
    local angle = style.markerangles and style.markerangles[i] or 0
    buf[#buf + 1] = markers.svg(marker, "point",
      map_x(series.x[i]), map_y(series.y[i]), radius, fill, fade,
      point_outline, angle)
  end
  buf[#buf + 1] = '  </g>'
end

local CARTESIAN_QUIVER_AUTO_LENGTH = 18
local QUIVER_PIVOT_FRACTIONS = { tail = 0, middle = 0.5, tip = 1 }

local function render_quiver(series, map_x, map_y, buf)
  local style = series.style
  local count = #series.x
  local stride = math.max(1, math.ceil(count / series.max_arrows))
  local entries = {}
  local maximum = 0
  for index = 1, count, stride do
    local u, v = series.u[index], series.v[index]
    local magnitude = math.sqrt(u * u + v * v)
    if magnitude > 1e-12 then
      local x, y = series.x[index], series.y[index]
      local dx, dy
      if series.angles == "uv" then
        dx, dy = u, -v
      else
        dx = map_x(x + u) - map_x(x)
        dy = map_y(y + v) - map_y(y)
      end
      local length = math.sqrt(dx * dx + dy * dy)
      if length > 1e-12 then
        if series.normalize then
          dx, dy = dx / length, dy / length
          length = 1
        end
        entries[#entries + 1] = {
          index = index, x = x, y = y, magnitude = magnitude,
          dx = dx, dy = dy, length = length,
        }
        if length > maximum then maximum = length end
      end
    end
  end
  local automatic = series.scale == nil
  local scale = series.scale
  if scale == nil then
    scale = maximum > 0 and CARTESIAN_QUIVER_AUTO_LENGTH / maximum or 1
  end
  local pivot = QUIVER_PIVOT_FRACTIONS[series.pivot] or 0
  local stroke_opacity, fill_opacity = "", ""
  if style.alpha < 1 then
    local alpha = util.fmt(style.alpha)
    stroke_opacity = string.format(' stroke-opacity="%s"', alpha)
    fill_opacity = string.format(' fill-opacity="%s"', alpha)
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end

  buf[#buf + 1] = string.format(
    '  <g class="series series-quiver" data-count="%d" data-drawn="%d" data-stride="%d" data-max-arrows="%d" data-headwidth="%s" data-scale="%s" data-scale-mode="%s" data-pivot="%s" data-normalize="%s" data-angles="%s"%s>',
    count, #entries, stride, series.max_arrows,
    util.fmt(style.headwidth or 0.9), util.fmt(scale),
    automatic and "auto" or "explicit", series.pivot,
    series.normalize and "true" or "false", series.angles or "xy", label)

  for _, entry in ipairs(entries) do
    local color = style.colors and style.colors[entry.index] or style.color
    local shaft_color = style.shaftcolors and
      style.shaftcolors[entry.index] or style.shaftcolor or color
    local head_color = style.headcolors and
      style.headcolors[entry.index] or style.headcolor or color
    local entry_linewidth = style.linewidths and
      style.linewidths[entry.index] or style.linewidth
    local entry_alpha = style.alphas and style.alphas[entry.index] or
      style.alpha
    local entry_stroke, entry_fill = "", ""
    if entry_alpha < 1 then
      local alpha = util.fmt(entry_alpha)
      entry_stroke = string.format(' stroke-opacity="%s"', alpha)
      entry_fill = string.format(' fill-opacity="%s"', alpha)
    end
    local shaft_alpha = style.shaftalphas and
      style.shaftalphas[entry.index] or style.shaftalpha or entry_alpha
    local shaft_stroke = shaft_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(shaft_alpha)) or ""
    local head_alpha = style.headalphas and
      style.headalphas[entry.index] or style.headalpha
    local head_fill_alpha = style.headfillalphas and
      style.headfillalphas[entry.index] or style.headfillalpha or
      head_alpha or entry_alpha
    local head_edge_alpha = style.headedgealphas and
      style.headedgealphas[entry.index] or style.headedgealpha or
      head_alpha or entry_alpha
    local head_fill = head_fill_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(head_fill_alpha)) or ""
    local head_edge_opacity = head_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(head_edge_alpha)) or ""
    local head_paint = head_color
    local entry_head_hatch = style.headhatches and
      style.headhatches[entry.index] or style.headhatch
    if entry_head_hatch then
      head_paint = "url(#" .. hatch_id(entry_head_hatch, head_color) .. ")"
    end
    local entry_scale = series.scales and series.scales[entry.index] or 1
    local length = entry.length * scale * entry_scale
    local base_length = entry.length
    local ux, uy = entry.dx / base_length, entry.dy / base_length
    local entry_pivot = QUIVER_PIVOT_FRACTIONS[
      series.pivots and series.pivots[entry.index] or series.pivot] or 0
    local anchor_x, anchor_y = map_x(entry.x), map_y(entry.y)
    local tail_x = anchor_x - ux * length * entry_pivot
    local tail_y = anchor_y - uy * length * entry_pivot
    local tip_x = tail_x + ux * length
    local tip_y = tail_y + uy * length
    local entry_head = style.heads and style.heads[entry.index] or style.head
    local head = math.min(entry_head or 0, length)
    local neck_x = tip_x - ux * head
    local neck_y = tip_y - uy * head
    local angle = math.deg(math.atan2(entry.dy, entry.dx))
    local entry_style = style.linestyles and style.linestyles[entry.index] or
      style.linestyle or "solid"
    local shaft_dash = ""
    if entry_style == "dashed" then
      shaft_dash = ' stroke-dasharray="6 4"'
    elseif entry_style == "dotted" then
      shaft_dash = ' stroke-dasharray="2 3"'
    end
    buf[#buf + 1] = string.format(
      '   <g class="quiver-arrow" data-index="%d" data-magnitude="%s" data-x="%s" data-y="%s" data-angle="%s">',
      entry.index, util.fmt(entry.magnitude), util.fmt(entry.x),
      util.fmt(entry.y), util.fmt(angle))
    if entry_linewidth > 0 and length - head > 1e-9 and
        entry_style ~= "none" then
      buf[#buf + 1] = string.format(
        '    <line class="quiver-shaft" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="%s"%s%s/>',
        util.fmt(tail_x), util.fmt(tail_y), util.fmt(neck_x),
        util.fmt(neck_y), shaft_color, util.fmt(entry_linewidth),
        style.capstyles and style.capstyles[entry.index] or
          style.capstyle or "round", shaft_stroke, shaft_dash)
    end
    if head > 1e-9 then
      local entry_headwidth = style.headwidths and
        style.headwidths[entry.index] or style.headwidth
      local half = head * (entry_headwidth or 0.9) / 2
      local px, py = -uy * half, ux * half
      local head_edge = style.headedgecolors and
        style.headedgecolors[entry.index] or style.headedgecolor
      local head_outline = ""
      local head_style = style.headlinestyles and
        style.headlinestyles[entry.index] or style.headlinestyle or "solid"
      if head_edge ~= nil and head_style ~= "none" then
        local head_width = style.headedgewidths and
          style.headedgewidths[entry.index] or style.headedgewidth or 1
        local head_join_style = style.headlinejoins and
          style.headlinejoins[entry.index] or style.headlinejoin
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
        '    <polygon class="quiver-head" points="%s,%s %s,%s %s,%s" fill="%s"%s%s/>',
        util.fmt(tip_x), util.fmt(tip_y),
        util.fmt(neck_x + px), util.fmt(neck_y + py),
        util.fmt(neck_x - px), util.fmt(neck_y - py),
        head_paint, head_fill, head_outline)
    end
    buf[#buf + 1] = '   </g>'
  end
  buf[#buf + 1] = '  </g>'
end

local function render_hexbin(series, map_x, map_y, buf)
  local colors = require("luaplotlib.colors")
  local style = series.style
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  local opacity = ""
  if style.alpha < 1 then
    opacity = string.format(' fill-opacity="%s"', util.fmt(style.alpha))
  end
  local stroke_alpha = style.linealpha ~= nil and style.linealpha or
    style.edgealpha
  local edge_opacity = stroke_alpha ~= nil and stroke_alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(stroke_alpha)) or ""
  local cell_join = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local cell_cap = style.linecap ~= nil and style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.linecap) or ""
  local cell_dash = ""
  if style.linestyle == "dashed" then
    cell_dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    cell_dash = ' stroke-dasharray="2 3"'
  end
  buf[#buf + 1] = string.format(
    '  <g class="series series-hexbin" data-bins="%d" data-points="%d" data-gridsize="%d" data-mincnt="%d" data-norm="%s" data-vmin="%s" data-vmax="%s"%s>',
    #series.cells, series.point_count, series.gridsize, series.mincnt,
    series.norm or "linear", util.fmt(series.vmin), util.fmt(series.vmax),
    label)
  local half_width = series.width / 2
  local half_height = series.radius / 2
  for _, cell in ipairs(series.cells) do
    local left = map_x(cell.x - half_width)
    local right = map_x(cell.x + half_width)
    local center_x = map_x(cell.x)
    local top = map_y(cell.y + series.radius)
    local bottom = map_y(cell.y - series.radius)
    local upper = map_y(cell.y + half_height)
    local lower = map_y(cell.y - half_height)
    local points = string.format(
      "%s,%s %s,%s %s,%s %s,%s %s,%s %s,%s",
      util.fmt(center_x), util.fmt(top), util.fmt(right), util.fmt(upper),
      util.fmt(right), util.fmt(lower), util.fmt(center_x), util.fmt(bottom),
      util.fmt(left), util.fmt(lower), util.fmt(left), util.fmt(upper))
    local cell_fill = colors.heat(cell.color_value or cell.count,
      series.color_vmin or series.vmin, series.color_vmax or series.vmax)
    if series.hatch then
      cell_fill = "url(#" .. hatch_id(series.hatch, cell_fill) .. ")"
    end
    buf[#buf + 1] = string.format(
      '   <polygon class="hexbin-cell" data-row="%d" data-col="%d" data-count="%d" data-x="%s" data-y="%s" points="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s/>',
      cell.row, cell.column, cell.count, util.fmt(cell.x), util.fmt(cell.y),
      points, cell_fill,
      series.edgecolor, util.fmt(series.linewidth), opacity, edge_opacity,
      cell_join, cell_cap, cell_dash)
  end
  buf[#buf + 1] = '  </g>'
end

local function colorbar_values(series)
  if series.colorbar_tick_values ~= nil then
    return series.colorbar_tick_values, "explicit"
  end
  local count = series.colorbar_ticks or 3
  local values = {}
  for index = 1, count do
    local fraction = (index - 1) / (count - 1)
    if (series.color_norm or series.norm) == "log" then
      values[index] = math.exp(math.log(1 + series.vmin) +
        (math.log(1 + series.vmax) - math.log(1 + series.vmin)) * fraction) - 1
    else
      values[index] = series.vmin +
        (series.vmax - series.vmin) * fraction
    end
  end
  return values, "uniform"
end

-- Shared vertical heat colorbar used by image, hexbin, hist2d, and numeric
-- scatter series.  `class_name` preserves the existing feature-specific
-- classes and `extra_attributes` carries additive norm metadata.
local function render_value_colorbar(series, geom, buf, class_name,
    extra_attributes, cb)
  local colors = require("luaplotlib.colors")
  cb = cb or {}
  local values, source = colorbar_values(series)
  local x = geom.right + 14
  local y = geom.top
  local width = cb.width or 16
  local ticklength = cb.ticklength or 4
  local labelpad = cb.labelpad or 4
  local titlepad = cb.titlepad or 14
  local height = geom.plot_height
  local color_vmin = series.color_vmin or series.vmin
  local color_vmax = series.color_vmax or series.vmax
  local span = color_vmax - color_vmin
  local function transform(value)
    if (series.color_norm or series.norm) == "log" then
      return math.log(1 + value)
    end
    return value
  end
  buf[#buf + 1] = string.format(
    '  <g class="%s" data-orientation="vertical" data-vmin="%s" data-vmax="%s" data-ticks="%d" data-tick-source="%s" data-x="%s" data-y="%s" data-width="%s" data-height="%s"%s>',
    class_name, util.fmt(series.vmin), util.fmt(series.vmax), #values, source,
    util.fmt(x), util.fmt(y), util.fmt(width), util.fmt(height),
    extra_attributes or "")
  local steps = 40
  for index = 1, steps do
    local value = color_vmax - span * ((index - 0.5) / steps)
    buf[#buf + 1] = string.format(
      '   <rect class="colorbar-step" x="%s" y="%s" width="%s" height="%s" fill="%s"/>',
      util.fmt(x), util.fmt(y + height * (index - 1) / steps),
      util.fmt(width), util.fmt(height / steps + 0.5),
      colors.heat(value, color_vmin, color_vmax))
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
  local frame_corner = (cb.framecorner or 0) > 0 and
    string.format(' rx="%s"', util.fmt(cb.framecorner)) or ""
  buf[#buf + 1] = string.format(
    '   <rect class="colorbar-frame" x="%s" y="%s" width="%s" height="%s"%s fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
    util.fmt(x - 0.5), util.fmt(y - 0.5), util.fmt(width + 1),
    util.fmt(height + 1), frame_corner, cb.framecolor or AXIS_COLOR,
    util.fmt(cb.framelinewidth or 1),
    (cb.framealpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(cb.framealpha)) or "",
    frame_dash, frame_join, frame_cap)
  local maximum_label = 0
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
    local fraction = span == 0 and 0 or (transform(value) - color_vmin) / span
    local tick_y = y + height - height * fraction
    local label = colorbar_format(cb, value, tick_index)
    local measured = #label * (cb.ticksizes and
      cb.ticksizes[tick_index] or cb.ticksize or 10) * 0.6
    if measured > maximum_label then maximum_label = measured end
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
  if series.colorbar_label ~= nil and series.colorbar_label ~= "" then
    local label_x = x + width + ticklength + labelpad + maximum_label +
      titlepad
    local label_y = y + height / 2
    if cb.titlebackgroundcolor ~= nil then
      local pad = cb.titlebackgroundpad or 2
      local title_size = cb.labelsize or 11
      local text_width = #series.colorbar_label * title_size * 0.62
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
      title_halo_attr, util.escape_xml(series.colorbar_label))
  end
  buf[#buf + 1] = '  </g>'
end

local function render_hexbin_colorbar(series, geom, buf, cb)
  render_value_colorbar(series, geom, buf, "colorbar hexbin-colorbar", nil, cb)
end

local function render_hist2d(series, map_x, map_y, buf)
  local colors = require("luaplotlib.colors")
  local style = series.style
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  local opacity = ""
  if style.alpha < 1 then
    opacity = string.format(' fill-opacity="%s"', util.fmt(style.alpha))
  end
  local stroke_alpha = style.linealpha ~= nil and style.linealpha or
    style.edgealpha
  local edge_opacity = stroke_alpha ~= nil and stroke_alpha < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(stroke_alpha)) or ""
  local cell_join = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local cell_cap = style.linecap ~= nil and style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.linecap) or ""
  local cell_dash = ""
  if style.linestyle == "dashed" then
    cell_dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    cell_dash = ' stroke-dasharray="2 3"'
  end
  local norm = series.density and "density" or "count"
  buf[#buf + 1] = string.format(
    '  <g class="series series-hist2d" data-points="%d" data-inside="%d" data-bins-x="%d" data-bins-y="%d" data-norm="%s" data-color-norm="%s" data-show-empty="%s" data-vmin="%s" data-vmax="%s" data-explicit-bins="%s"%s>',
    series.point_count, series.inside_count, series.bins_x, series.bins_y, norm,
    series.color_norm or "linear", series.show_empty and "true" or "false",
    util.fmt(series.vmin), util.fmt(series.vmax),
    series.explicit_edges and "true" or "false", label)
  for _, cell in ipairs(series.cells) do
    local x0 = map_x(cell.x0)
    local x1 = map_x(cell.x1)
    local y0 = map_y(cell.y0)
    local y1 = map_y(cell.y1)
    local left = math.min(x0, x1)
    local top = math.min(y0, y1)
    local cell_fill = colors.heat(cell.color_value or cell.value,
      series.color_vmin or series.vmin, series.color_vmax or series.vmax)
    local cell_hatch = series.hatches and
      series.hatches[cell.row][cell.column] or series.hatch
    if cell_hatch then
      cell_fill = "url(#" .. hatch_id(cell_hatch, cell_fill) .. ")"
    end
    local edge_color = series.edgecolors and
      series.edgecolors[cell.row][cell.column] or series.edgecolor
    local cell_edge_alpha = series.edgealphas and
      series.edgealphas[cell.row][cell.column] or
      style.linealpha or style.edgealpha
    local cell_edge_opacity = cell_edge_alpha ~= nil and
      cell_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(cell_edge_alpha)) or ""
    local cell_edge_width = series.linewidths and
      series.linewidths[cell.row][cell.column] or series.linewidth
    local cell_dash_attr = cell_dash
    if series.linestyles ~= nil then
      local cell_style = series.linestyles[cell.row][cell.column]
      if cell_style == "dashed" then
        cell_dash_attr = ' stroke-dasharray="6 4"'
      elseif cell_style == "dotted" then
        cell_dash_attr = ' stroke-dasharray="2 3"'
      else
        cell_dash_attr = ""
      end
    end
    local cell_corner = series.corners and
      series.corners[cell.row][cell.column] or series.corner or 0
    local radius_attr = cell_corner > 0 and
      string.format(' rx="%s"', util.fmt(cell_corner)) or ""
    local cell_opacity = opacity
    if series.alphas ~= nil then
      local cell_alpha = series.alphas[cell.row][cell.column]
      cell_opacity = cell_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(cell_alpha)) or ""
    end
    buf[#buf + 1] = string.format(
      '   <rect class="hist2d-cell" data-row="%d" data-col="%d" data-count="%d" data-value="%s" data-x0="%s" data-x1="%s" data-y0="%s" data-y1="%s" x="%s" y="%s" width="%s" height="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s%s/>',
      cell.row, cell.column, cell.count, util.fmt(cell.value),
      util.fmt(cell.x0), util.fmt(cell.x1), util.fmt(cell.y0),
      util.fmt(cell.y1), util.fmt(left), util.fmt(top),
      util.fmt(math.abs(x1 - x0)), util.fmt(math.abs(y1 - y0)),
      cell_fill,
      edge_color, util.fmt(cell_edge_width),
      cell_opacity, cell_edge_opacity, cell_join, cell_cap, cell_dash_attr,
      radius_attr)
  end
  buf[#buf + 1] = '  </g>'
end

local function render_errorbar(series, map_x, map_y, buf)
  local style = series.style
  local base_cap = style.capsize or 4
  local base_width = style.elinewidth or 1
  local base_color = style.ecolor or style.color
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
  local main_attrs = error_opacity .. error_dash .. error_cap
  local cap_attrs = error_opacity .. error_cap
  local fill_opacity = ""
  if (style.erroralpha or 1) < 1 then
    fill_opacity = string.format(' fill-opacity="%s"',
      util.fmt(style.erroralpha))
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  local every = series.errorevery or 1
  local drawn = math.floor((#series.x - 1) / every) + 1
  local any_lolims, any_uplims = false, false
  local any_xlolims, any_xuplims = false, false
  for index = 1, #series.x do
    if series.lolims and series.lolims[index] then any_lolims = true end
    if series.uplims and series.uplims[index] then any_uplims = true end
    if series.xlolims and series.xlolims[index] then any_xlolims = true end
    if series.xuplims and series.xuplims[index] then any_xuplims = true end
  end
  local metadata = string.format(
    ' data-errorevery="%d" data-error-points="%d" data-lolims="%s" data-uplims="%s" data-xlolims="%s" data-xuplims="%s"',
    every, drawn, any_lolims and "true" or "false",
    any_uplims and "true" or "false", any_xlolims and "true" or "false",
    any_xuplims and "true" or "false")
  if series.yerr_asymmetric then metadata = metadata .. ' data-yerr-mode="asymmetric"' end
  if series.xerr_asymmetric then metadata = metadata .. ' data-xerr-mode="asymmetric"' end
  buf[#buf + 1] = string.format('  <g class="series series-errorbar"%s%s>',
    label, metadata)
  for i = 1, #series.x do
    if (i - 1) % every == 0 then
      local color = style.ecolors and style.ecolors[i] or base_color
      local width = style.elinewidths and style.elinewidths[i] or base_width
      local cap = style.capsizes and style.capsizes[i] or base_cap
      local err_alpha = style.erroralphas and style.erroralphas[i] or
        style.erroralpha or 1
      local err_style = style.elinestyles and style.elinestyles[i] or
        style.elinestyle
      local err_capstyle = style.errorcapstyles and style.errorcapstyles[i] or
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
        string.format(' stroke-linecap="%s"', err_capstyle)
      local cap_alpha = style.caplinealphas and style.caplinealphas[i] or
        style.caplinealpha or err_alpha
      local cap_opacity = cap_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(cap_alpha)) or ""
      local cap_capstyle = style.caplinecapstyles and
        style.caplinecapstyles[i] or style.caplinecapstyle or err_capstyle
      local cap_linestyle = style.caplinelestyles and
        style.caplinelestyles[i] or style.caplinelestyle or "solid"
      local cap_dash = ""
      if cap_linestyle == "dashed" then
        cap_dash = ' stroke-dasharray="6 4"'
      elseif cap_linestyle == "dotted" then
        cap_dash = ' stroke-dasharray="2 3"'
      end
      local cap_attrs = cap_opacity ..
        string.format(' stroke-linecap="%s"', cap_capstyle) .. cap_dash
      local fill_opacity = err_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(err_alpha)) or ""
      local cap_color = style.caplinecolors and style.caplinecolors[i] or
        style.caplinecolor or color
      local cap_width = style.caplinewidths and style.caplinewidths[i] or
        style.caplinewidth or width
      local x = map_x(series.x[i])
      local y = series.y[i]
      local yerr_lower = (series.yerr_lower or series.yerr)[i]
      local yerr_upper = (series.yerr_upper or series.yerr)[i]
      local xerr_lower = (series.xerr_lower or series.xerr) and
        (series.xerr_lower or series.xerr)[i] or 0
      local xerr_upper = (series.xerr_upper or series.xerr) and
        (series.xerr_upper or series.xerr)[i] or 0
      local top = map_y(y + yerr_upper)
      local bottom = map_y(y - yerr_lower)
      buf[#buf + 1] = string.format(
        '   <line class="errorbar" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(x), util.fmt(top), util.fmt(x), util.fmt(bottom), color,
        util.fmt(width), main_attrs)
      if series.uplims and series.uplims[i] then
        buf[#buf + 1] = string.format(
          '   <polygon class="errorbar-limit-upper" points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
          util.fmt(x), util.fmt(top), util.fmt(x - cap * 0.5),
          util.fmt(top + cap), util.fmt(x + cap * 0.5),
          util.fmt(top + cap), cap_color, fill_opacity)
      else
        buf[#buf + 1] = string.format(
          '   <line class="errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
          util.fmt(x - cap), util.fmt(top), util.fmt(x + cap), util.fmt(top),
          cap_color, util.fmt(cap_width), cap_attrs)
      end
      if series.lolims and series.lolims[i] then
        buf[#buf + 1] = string.format(
          '   <polygon class="errorbar-limit-lower" points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
          util.fmt(x), util.fmt(bottom), util.fmt(x - cap * 0.5),
          util.fmt(bottom - cap), util.fmt(x + cap * 0.5),
          util.fmt(bottom - cap), cap_color, fill_opacity)
      else
        buf[#buf + 1] = string.format(
          '   <line class="errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
          util.fmt(x - cap), util.fmt(bottom), util.fmt(x + cap),
          util.fmt(bottom), color, util.fmt(width), cap_attrs)
      end
      if series.xerr then
        local left = map_x(series.x[i] - xerr_lower)
        local right = map_x(series.x[i] + xerr_upper)
        local center = map_y(y)
        buf[#buf + 1] = string.format(
          '   <line class="errorbar" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
          util.fmt(left), util.fmt(center), util.fmt(right), util.fmt(center),
          color, util.fmt(width), main_attrs)
        if series.xlolims and series.xlolims[i] then
          buf[#buf + 1] = string.format(
            '   <polygon class="errorbar-limit-left" points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
            util.fmt(left), util.fmt(center), util.fmt(left + cap),
            util.fmt(center - cap * 0.5), util.fmt(left + cap),
            util.fmt(center + cap * 0.5), cap_color, fill_opacity)
        else
          buf[#buf + 1] = string.format(
            '   <line class="errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
            util.fmt(left), util.fmt(center - cap), util.fmt(left),
            util.fmt(center + cap), color, util.fmt(width), cap_attrs)
        end
        if series.xuplims and series.xuplims[i] then
          buf[#buf + 1] = string.format(
            '   <polygon class="errorbar-limit-right" points="%s,%s %s,%s %s,%s" fill="%s"%s/>',
            util.fmt(right), util.fmt(center), util.fmt(right - cap),
            util.fmt(center - cap * 0.5), util.fmt(right - cap),
            util.fmt(center + cap * 0.5), cap_color, fill_opacity)
        else
          buf[#buf + 1] = string.format(
            '   <line class="errorbar-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
            util.fmt(right), util.fmt(center - cap), util.fmt(right),
            util.fmt(center + cap), color, util.fmt(width), cap_attrs)
        end
      end
    end
  end
  buf[#buf + 1] = '  </g>'
  render_line(series, map_x, map_y, buf)
end

local function hist_step_points(series, map_x, map_y, baseline, horizontal)
  local points = {}
  local function add(x, y)
    points[#points + 1] = util.fmt(x) .. "," .. util.fmt(y)
  end
  if horizontal then
    add(baseline, map_y(series.edges[1]))
    for index = 1, #series.counts do
      local x = map_x(series.counts[index])
      add(x, map_y(series.edges[index]))
      add(x, map_y(series.edges[index + 1]))
    end
    add(baseline, map_y(series.edges[#series.edges]))
  else
    add(map_x(series.edges[1]), baseline)
    for index = 1, #series.counts do
      local y = map_y(series.counts[index])
      add(map_x(series.edges[index]), y)
      add(map_x(series.edges[index + 1]), y)
    end
    add(map_x(series.edges[#series.edges]), baseline)
  end
  return table.concat(points, " ")
end

local function hist_value_text(series, value)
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

local function hist_value_label(series, buf, text, x, y, anchor, fontsize,
    bin_index)
  if series.valuesizes and series.valuesizes[bin_index] then
    fontsize = series.valuesizes[bin_index]
  end
  local rotation = series.valuerotations and
    series.valuerotations[bin_index] or series.valuerotation or 0
  local transform = rotation ~= 0 and
    string.format(' transform="rotate(%s %s %s)"', util.fmt(rotation),
      util.fmt(x), util.fmt(y)) or ""
  local background_color = series.valuebackgroundcolors and
    series.valuebackgroundcolors[bin_index] or series.valuebackgroundcolor
  if background_color ~= nil then
    local pad = series.valuebackgroundpads and
      series.valuebackgroundpads[bin_index] or series.valuebackgroundpad or 3
    local width = #text * fontsize * 0.62
    local left = anchor == "middle" and x - width / 2 - pad or x - pad
    local edge_color = series.valuebackgroundedgecolors and
      series.valuebackgroundedgecolors[bin_index] or
      series.valuebackgroundedgecolor
    local bg_edge = ""
    if edge_color ~= nil then
      local edge_width = series.valuebackgroundedgewidths and
        series.valuebackgroundedgewidths[bin_index] or
        series.valuebackgroundedgewidth or 1
      local edge_alpha = series.valuebackgroundedgealphas and
        series.valuebackgroundedgealphas[bin_index] or
        series.valuebackgroundedgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local edge_style = series.valuebackgroundlinestyles and
        series.valuebackgroundlinestyles[bin_index] or
        series.valuebackgroundlinestyle
      local edge_dash = ""
      if edge_style == "dashed" then
        edge_dash = ' stroke-dasharray="6 4"'
      elseif edge_style == "dotted" then
        edge_dash = ' stroke-dasharray="2 3"'
      end
      local edge_join_style = series.valuebackgroundlinejoins and
        series.valuebackgroundlinejoins[bin_index] or
        series.valuebackgroundlinejoin
      local edge_join = edge_join_style ~= nil and
        edge_join_style ~= "miter" and
        string.format(' stroke-linejoin="%s"', edge_join_style) or ""
      local edge_cap_style = series.valuebackgroundlinecaps and
        series.valuebackgroundlinecaps[bin_index] or
        series.valuebackgroundlinecap
      local edge_cap = edge_cap_style ~= nil and edge_cap_style ~= "butt" and
        string.format(' stroke-linecap="%s"', edge_cap_style) or ""
      bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        edge_color, util.fmt(edge_width), edge_opacity, edge_dash, edge_join,
        edge_cap)
    end
    buf[#buf + 1] = string.format(
      '   <rect class="hist-value-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
      util.fmt(left), util.fmt(y - fontsize + 2 - pad),
      util.fmt(width + 2 * pad), util.fmt(fontsize + 2 * pad),
      util.fmt(series.valuebackgroundcorners and
        series.valuebackgroundcorners[bin_index] or
        series.valuebackgroundcorner or 3),
      background_color,
      util.fmt(series.valuebackgroundalphas and
        series.valuebackgroundalphas[bin_index] or
        series.valuebackgroundalpha or 0.85), bg_edge, transform)
  end
  local label_weight = series.valueweights and
    series.valueweights[bin_index] or series.valueweight or "normal"
  local value_alpha = series.valuealphas and
    series.valuealphas[bin_index] or series.valuealpha or 1
  local value_opacity = value_alpha < 1 and
    string.format(' fill-opacity="%s"', util.fmt(value_alpha)) or ""
  local weight = label_weight ~= "normal" and
    string.format(' font-weight="%s"', label_weight) or ""
  local halo_color = series.valuehalocolors and
    series.valuehalocolors[bin_index] or series.valuehalocolor
  local halo_width = series.valuehalowidths and
    series.valuehalowidths[bin_index] or series.valuehalowidth or 2.5
  local halo_attr = ""
  if halo_color ~= nil and halo_width > 0 then
    local halo_alpha = series.valuehaloalphas and
      series.valuehaloalphas[bin_index] or series.valuehaloalpha or 1
    local halo_opacity = halo_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
    halo_attr = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      halo_color, util.fmt(halo_width), halo_opacity)
  end
  buf[#buf + 1] = string.format(
    '   <text class="hist-value" x="%s" y="%s" font-size="%s" text-anchor="%s" fill="%s"%s%s%s%s>%s</text>',
    util.fmt(x), util.fmt(y), util.fmt(fontsize), anchor,
    series.valuecolors and series.valuecolors[bin_index] or
      series.valuecolor or TEXT_COLOR, value_opacity, weight, transform,
    halo_attr, util.escape_xml(text))
end

local function render_hist(series, map_x, map_y, y_baseline, x_baseline, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    local a = util.fmt(style.alpha)
    opacity = string.format(' fill-opacity="%s" stroke-opacity="%s"', a, a)
  end
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  local horizontal = series.orientation == "horizontal"
  local orientation = horizontal and "horizontal" or "vertical"
  local histtype = series.histtype or "bar"
  local edge = style.edgecolor or "#ffffff"
  local style_dash = ""
  if style.linestyle == "dashed" then
    style_dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    style_dash = ' stroke-dasharray="2 3"'
  end
  local join_attr = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local cap_attr = style.linecap ~= nil and style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.linecap) or ""

  buf[#buf + 1] = string.format(
    '  <g class="series series-hist"%s data-orientation="%s" data-histtype="%s">',
    label, orientation, histtype)
  if histtype == "step" or histtype == "stepfilled" then
    local points = hist_step_points(series, map_x, map_y,
      horizontal and x_baseline or y_baseline, horizontal)
    if histtype == "step" then
      local stroke_opacity = ""
      if style.alpha < 1 then
        stroke_opacity = string.format(' stroke-opacity="%s"',
          util.fmt(style.alpha))
      end
      buf[#buf + 1] = string.format(
        '   <polyline class="hist-step" points="%s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
        points, style.color, util.fmt(style.linewidth or 1), stroke_opacity,
        style_dash, cap_attr, join_attr)
    else
      local fill = style.color
      if style.hatch then
        fill = "url(#" .. hatch_id(style.hatch, fill) .. ")"
      end
      local stroke = style.edgecolor or style.color
      buf[#buf + 1] = string.format(
        '   <polygon class="hist-step-filled" points="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
        points, fill, stroke, util.fmt(style.linewidth or 1), opacity,
        join_attr, cap_attr)
    end
  else
    for i = 1, #series.counts do
      local count = series.counts[i]
      if count > 0 then
        if horizontal then
          local y1 = map_y(series.edges[i])
          local y2 = map_y(series.edges[i + 1])
          local value_x = map_x(count)
          local left = math.min(x_baseline, value_x)
          local rwidth = series.rwidths and series.rwidths[i] or
            series.rwidth or 1
          local y_center = (y1 + y2) / 2
          local bar_height = math.abs(y2 - y1) * rwidth
          local top = y_center - bar_height / 2
          local fill = style.colors and style.colors[i] or style.color
          local hatch = style.hatch
          if style.hatches ~= nil then hatch = style.hatches[i] end
          if hatch then
            fill = "url(#" .. hatch_id(hatch, fill) .. ")"
          end
          local point_edge = style.edgecolors and style.edgecolors[i] or edge
          local point_width = style.linewidths and style.linewidths[i] or
            style.linewidth or 1
          local point_alpha = style.alphas and style.alphas[i] or style.alpha
          local point_fill_opacity = point_alpha < 1 and
            string.format(' fill-opacity="%s"', util.fmt(point_alpha)) or ""
          local line_alpha = style.linealphas and style.linealphas[i] or
            style.linealpha
          local point_edge_alpha = line_alpha ~= nil and line_alpha or
            (style.edgealphas and style.edgealphas[i] or style.edgealpha or
              point_alpha)
          local point_stroke_opacity = point_edge_alpha < 1 and
            string.format(' stroke-opacity="%s"',
              util.fmt(point_edge_alpha)) or ""
          local point_style = style.linestyles and style.linestyles[i] or
            style.linestyle
          local point_dash = ""
          if point_style == "dashed" then
            point_dash = ' stroke-dasharray="6 4"'
          elseif point_style == "dotted" then
            point_dash = ' stroke-dasharray="2 3"'
          end
          local point_join_style = style.linejoins and style.linejoins[i] or
            style.linejoin
          local point_join = point_join_style ~= nil and
            point_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', point_join_style) or ""
          local point_cap_style = style.linecaps and style.linecaps[i] or
            style.linecap
          local point_cap = point_cap_style ~= nil and
            point_cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', point_cap_style) or ""
          local corner = style.corners and style.corners[i] or
            style.corner or 0
          local radius_attr = corner > 0 and
            string.format(' rx="%s"', util.fmt(corner)) or ""
          buf[#buf + 1] = string.format(
            '   <rect class="hist-bin" x="%s" y="%s" width="%s" height="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s%s/>',
            util.fmt(left), util.fmt(top),
            util.fmt(math.abs(value_x - x_baseline)),
            util.fmt(bar_height), fill, point_edge,
            util.fmt(point_width), point_fill_opacity, point_stroke_opacity,
            point_dash, point_join, point_cap, radius_attr)
          if series.show_values then
            local label_offset = series.valueoffsets and
              series.valueoffsets[i] or series.valueoffset or 4
            hist_value_label(series, buf, hist_value_text(series, count),
              value_x + label_offset, top + bar_height / 2 + 3, "start",
              series.valuesize or 10, i)
          end
        else
          local x1 = map_x(series.edges[i])
          local x2 = map_x(series.edges[i + 1])
          local rwidth = series.rwidths and series.rwidths[i] or
            series.rwidth or 1
          local x_center = (x1 + x2) / 2
          local bar_width = math.abs(x2 - x1) * rwidth
          x1 = x_center - bar_width / 2
          x2 = x_center + bar_width / 2
          local top = map_y(count)
          local fill = style.colors and style.colors[i] or style.color
          local hatch = style.hatch
          if style.hatches ~= nil then hatch = style.hatches[i] end
          if hatch then
            fill = "url(#" .. hatch_id(hatch, fill) .. ")"
          end
          local point_edge = style.edgecolors and style.edgecolors[i] or edge
          local point_width = style.linewidths and style.linewidths[i] or
            style.linewidth or 1
          local point_alpha = style.alphas and style.alphas[i] or style.alpha
          local point_fill_opacity = point_alpha < 1 and
            string.format(' fill-opacity="%s"', util.fmt(point_alpha)) or ""
          local line_alpha = style.linealphas and style.linealphas[i] or
            style.linealpha
          local point_edge_alpha = line_alpha ~= nil and line_alpha or
            (style.edgealphas and style.edgealphas[i] or style.edgealpha or
              point_alpha)
          local point_stroke_opacity = point_edge_alpha < 1 and
            string.format(' stroke-opacity="%s"',
              util.fmt(point_edge_alpha)) or ""
          local point_style = style.linestyles and style.linestyles[i] or
            style.linestyle
          local point_dash = ""
          if point_style == "dashed" then
            point_dash = ' stroke-dasharray="6 4"'
          elseif point_style == "dotted" then
            point_dash = ' stroke-dasharray="2 3"'
          end
          local point_join_style = style.linejoins and style.linejoins[i] or
            style.linejoin
          local point_join = point_join_style ~= nil and
            point_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', point_join_style) or ""
          local point_cap_style = style.linecaps and style.linecaps[i] or
            style.linecap
          local point_cap = point_cap_style ~= nil and
            point_cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', point_cap_style) or ""
          local corner = style.corners and style.corners[i] or
            style.corner or 0
          local radius_attr = corner > 0 and
            string.format(' rx="%s"', util.fmt(corner)) or ""
          buf[#buf + 1] = string.format(
            '   <rect class="hist-bin" x="%s" y="%s" width="%s" height="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s%s/>',
            util.fmt(x1), util.fmt(top), util.fmt(x2 - x1),
            util.fmt(y_baseline - top), fill, point_edge,
            util.fmt(point_width), point_fill_opacity, point_stroke_opacity,
            point_dash, point_join, point_cap, radius_attr)
          if series.show_values then
            local label_offset = series.valueoffsets and
              series.valueoffsets[i] or series.valueoffset or 4
            hist_value_label(series, buf, hist_value_text(series, count),
              (x1 + x2) / 2, top - label_offset, "middle",
              series.valuesize or 10, i)
          end
        end
      end
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function bar_value_text(series, value)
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

local function bar_value_attrs(series, entry_index)
  local label_weight = series.valueweights and
    series.valueweights[entry_index] or series.valueweight or "normal"
  local weight = label_weight ~= "normal" and
    string.format(' font-weight="%s"', label_weight) or ""
  local offset = series.valueoffsets and series.valueoffsets[entry_index] or
    series.valueoffset or 4
  local size = series.valuesizes and series.valuesizes[entry_index] or
    series.valuesize or 10
  local alpha = series.valuealphas and series.valuealphas[entry_index] or
    series.valuealpha or 1
  return series.valuecolor or TEXT_COLOR, size, offset, weight, alpha
end

local function bar_value_transform(series, x, y)
  if (series.valuerotation or 0) == 0 then return "" end
  return string.format(' transform="rotate(%s %s %s)"',
    util.fmt(series.valuerotation), util.fmt(x), util.fmt(y))
end

local function bar_value_background(series, label, x, y, fontsize, anchor,
    class_name, buf, entry_index)
  local color = series.style.valuebackgroundcolors and
    series.style.valuebackgroundcolors[entry_index] or
    series.valuebackgroundcolor
  if color == nil then return end
  local pad = series.style.valuebackgroundpads and
    series.style.valuebackgroundpads[entry_index] or
    series.valuebackgroundpad or 3
  local width = #label * fontsize * 0.62
  local height = fontsize + 2 * pad
  local left
  if anchor == "start" then
    left = x - pad
  elseif anchor == "end" then
    left = x - width - pad
  else
    left = x - width / 2 - pad
  end
  local top = y - fontsize + 2 - pad
  local transform = bar_value_transform(series, x, y)
  local edge_color = series.style.valuebackgroundedgecolors and
    series.style.valuebackgroundedgecolors[entry_index] or
    series.style.valuebackgroundedgecolor
  local bg_edge = ""
  if edge_color ~= nil then
    local edge_width = series.style.valuebackgroundedgewidths and
      series.style.valuebackgroundedgewidths[entry_index] or
      series.style.valuebackgroundedgewidth or 1
    local edge_alpha = series.style.valuebackgroundedgealphas and
      series.style.valuebackgroundedgealphas[entry_index] or
      series.style.valuebackgroundedgealpha or 1
    local edge_opacity = edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
    local edge_style = series.style.valuebackgroundlinestyles and
      series.style.valuebackgroundlinestyles[entry_index] or
      series.style.valuebackgroundlinestyle
    local edge_dash = ""
    if edge_style == "dashed" then
      edge_dash = ' stroke-dasharray="6 4"'
    elseif edge_style == "dotted" then
      edge_dash = ' stroke-dasharray="2 3"'
    end
    local edge_join_style = series.style.valuebackgroundlinejoins and
      series.style.valuebackgroundlinejoins[entry_index] or
      series.style.valuebackgroundlinejoin
    local edge_join = edge_join_style ~= nil and
      edge_join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', edge_join_style) or ""
    local edge_cap_style = series.style.valuebackgroundlinecaps and
      series.style.valuebackgroundlinecaps[entry_index] or
      series.style.valuebackgroundlinecap
    local edge_cap = edge_cap_style ~= nil and edge_cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', edge_cap_style) or ""
    bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
      edge_color, util.fmt(edge_width), edge_opacity, edge_dash, edge_join,
      edge_cap)
  end
  buf[#buf + 1] = string.format(
    '   <rect class="%s-value-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
    class_name, util.fmt(left), util.fmt(top), util.fmt(width + 2 * pad),
    util.fmt(height),
    util.fmt(series.style.valuebackgroundcorners and
      series.style.valuebackgroundcorners[entry_index] or
      series.valuebackgroundcorner or 3), color,
    util.fmt(series.style.valuebackgroundalphas and
      series.style.valuebackgroundalphas[entry_index] or
      series.valuebackgroundalpha or 0.85), bg_edge, transform)
end

local function render_barh(series, map_x, map_y, baseline, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    local a = util.fmt(style.alpha)
    opacity = string.format(' fill-opacity="%s" stroke-opacity="%s"', a, a)
  end
  local edge = style.edgecolor or "#ffffff"
  local barh_meta = ""
  if series.align == "edge" then barh_meta = barh_meta .. ' data-align="edge"' end
  if series.lefts ~= nil then barh_meta = barh_meta .. ' data-left="true"' end
  if series.xerr_lower ~= nil then barh_meta = barh_meta .. ' data-xerr="true"' end
  buf[#buf + 1] = '  <g class="series series-barh"' .. barh_meta .. '>'
  for i = 1, #series.x do
    local value = series.x[i]
    local start = series.lefts and series.lefts[i] or 0
    local center = map_y(series.y[i])
    local bar_height = series.heights and series.heights[i] or series.height
    local height = math.abs(map_y(series.y[i] + bar_height / 2) -
      map_y(series.y[i] - bar_height / 2))
    local top
    if series.align == "edge" then
      top = center - height
    else
      top = center - height / 2
    end
    local value_x = map_x(start + value)
    local origin_x = map_x(start)
    local left = math.min(origin_x, value_x)
    local width = math.abs(value_x - origin_x)
    local fill = series.bar_colors and series.bar_colors[i] or style.color
    local hatch = style.hatch
    if style.hatches ~= nil then hatch = style.hatches[i] end
    if hatch then fill = "url(#" .. hatch_id(hatch, fill) .. ")" end
    local point_edge = style.edgecolors and style.edgecolors[i] or edge
    local point_width = style.linewidths and style.linewidths[i] or
      style.linewidth or 1
    local point_alpha = style.alphas and style.alphas[i] or style.alpha
    local point_fill_opacity = point_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(point_alpha)) or ""
    local line_alpha = style.linealphas and style.linealphas[i] or
      style.linealpha
    local point_edge_alpha = line_alpha ~= nil and line_alpha or
      (style.edgealphas and style.edgealphas[i] or style.edgealpha or
        point_alpha)
    local point_stroke_opacity = point_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(point_edge_alpha)) or ""
    local point_style = style.linestyles and style.linestyles[i] or
      style.linestyle
    local point_dash = ""
    if point_style == "dashed" then
      point_dash = ' stroke-dasharray="6 4"'
    elseif point_style == "dotted" then
      point_dash = ' stroke-dasharray="2 3"'
    end
    local join_style = style.linejoins and style.linejoins[i] or
      style.linejoin
    local join = join_style ~= nil and join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', join_style) or ""
    local cap_style = style.linecaps and style.linecaps[i] or style.linecap
    local cap = cap_style ~= nil and cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', cap_style) or ""
    local corner = style.corners and style.corners[i] or style.corner or 0
    local radius_attr = corner > 0 and
      string.format(' rx="%s"', util.fmt(corner)) or ""
    buf[#buf + 1] = string.format(
      '   <rect class="barh" x="%s" y="%s" width="%s" height="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s%s/>',
      util.fmt(left), util.fmt(top), util.fmt(width), util.fmt(height), fill,
      point_edge, util.fmt(point_width), point_fill_opacity,
      point_stroke_opacity, point_dash, join, cap, radius_attr)
    if series.xerr_lower ~= nil and
        (i - 1) % (series.errorevery or 1) == 0 then
      local endpoint = start + value
      local lower = map_x(endpoint - series.xerr_lower[i])
      local upper = map_x(endpoint + series.xerr_upper[i])
      local error_left, error_right = math.min(lower, upper), math.max(lower, upper)
      local error_color = series.ecolors and series.ecolors[i] or
        series.ecolor or style.color
      local error_width = series.elinewidths and series.elinewidths[i] or
        series.elinewidth or 1
      local cap = series.capsizes and series.capsizes[i] or
        series.capsize or 4
      local error_alpha = series.erroralphas and series.erroralphas[i] or
        series.erroralpha or 1
      local error_opacity = ""
      if error_alpha < 1 then
        error_opacity = string.format(' stroke-opacity="%s"',
          util.fmt(error_alpha))
      end
      local error_style = series.elinestyles and series.elinestyles[i] or
        series.elinestyle
      local error_dash = ""
      if error_style == "dashed" then
        error_dash = ' stroke-dasharray="6 4"'
      elseif error_style == "dotted" then
        error_dash = ' stroke-dasharray="2 3"'
      end
      local error_capstyle = series.errorcapstyles and
        series.errorcapstyles[i] or series.errorcapstyle or "round"
      local error_cap = string.format(' stroke-linecap="%s"', error_capstyle)
      buf[#buf + 1] = string.format(
        '   <line class="barh-error" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
        util.fmt(error_left), util.fmt(center), util.fmt(error_right),
        util.fmt(center), error_color, util.fmt(error_width),
        error_opacity, error_dash, error_cap)
      if cap > 0 then
        for _, x in ipairs({ error_left, error_right }) do
          buf[#buf + 1] = string.format(
            '   <line class="barh-error-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
            util.fmt(x), util.fmt(center - cap), util.fmt(x),
            util.fmt(center + cap), error_color, util.fmt(error_width),
            error_opacity, error_cap)
        end
      end
    end
    if series.show_values then
      local endpoint = start + value
      local value_color, value_size, value_offset, value_weight,
        value_alpha = bar_value_attrs(series, i)
      if series.style.valuecolors ~= nil then
        value_color = series.style.valuecolors[i]
      end
      local value_opacity = value_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(value_alpha)) or ""
      local text_x = endpoint >= 0 and (value_x + value_offset) or
        (value_x - value_offset)
      local anchor = endpoint >= 0 and "start" or "end"
      local label = bar_value_text(series, value)
      bar_value_background(series, label, text_x, center + 3, value_size,
        anchor, "barh", buf, i)
      local transform = bar_value_transform(series, text_x, center + 3)
      local halo_color = series.style.valuehalocolors and
        series.style.valuehalocolors[i] or series.style.valuehalocolor
      local halo_width = series.style.valuehalowidths and
        series.style.valuehalowidths[i] or series.style.valuehalowidth or 2.5
      local halo_attr = ""
      if halo_color ~= nil and halo_width > 0 then
        local halo_alpha = series.style.valuehaloalphas and
          series.style.valuehaloalphas[i] or series.style.valuehaloalpha or 1
        local halo_opacity = halo_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
        halo_attr = string.format(
          ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
          halo_color, util.fmt(halo_width), halo_opacity)
      end
      buf[#buf + 1] = string.format(
        '   <text class="barh-value" x="%s" y="%s" font-size="%s" text-anchor="%s" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(text_x), util.fmt(center + 3), util.fmt(value_size),
        anchor, value_color, value_opacity, value_weight, transform, halo_attr,
        util.escape_xml(label))
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_broken_barh(series, map_x, map_y, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    local a = util.fmt(style.alpha)
    opacity = string.format(' fill-opacity="%s" stroke-opacity="%s"', a, a)
  end
  local edge = style.edgecolor or "#ffffff"
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  buf[#buf + 1] = string.format(
    '  <g class="series series-broken-barh" data-y="%s" data-height="%s"%s>',
    util.fmt(series.y), util.fmt(series.height), label)
  for index, range in ipairs(series.ranges) do
    local x1 = map_x(range[1])
    local x2 = map_x(range[1] + range[2])
    local y1 = map_y(series.y)
    local y2 = map_y(series.y + series.height)
    local left, right = math.min(x1, x2), math.max(x1, x2)
    local top, bottom = math.min(y1, y2), math.max(y1, y2)
    local fill = style.colors and style.colors[index] or style.color
    local hatch = style.hatch
    if style.hatches ~= nil then hatch = style.hatches[index] end
    if hatch then fill = "url(#" .. hatch_id(hatch, fill) .. ")" end
    local range_alpha = style.alphas and style.alphas[index] or style.alpha
    local fill_opacity = range_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(range_alpha)) or ""
    local edge = style.edgecolors and style.edgecolors[index] or
      style.edgecolor or "#ffffff"
    local edge_alpha = style.edgealphas and style.edgealphas[index] or
      style.edgealpha or range_alpha
    local line_alpha = style.linealphas and style.linealphas[index] or
      style.linealpha
    local stroke_alpha = line_alpha ~= nil and line_alpha or edge_alpha
    local stroke_opacity = stroke_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(stroke_alpha)) or ""
    local range_style = style.linestyles and style.linestyles[index] or
      style.linestyle
    local dash = ""
    if range_style == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif range_style == "dotted" then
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
    local corner = style.corners and style.corners[index] or style.corner
    local radius_attr = (corner or 0) > 0 and
      string.format(' rx="%s"', util.fmt(corner)) or ""
    buf[#buf + 1] = string.format(
      '   <rect class="broken-barh" data-index="%d" data-start="%s" data-width="%s" x="%s" y="%s" width="%s" height="%s"%s fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s/>',
      index, util.fmt(range[1]), util.fmt(range[2]), util.fmt(left),
      util.fmt(top), util.fmt(right - left), util.fmt(bottom - top),
      radius_attr, fill, edge,
      util.fmt(style.linewidths and style.linewidths[index] or
        style.linewidth or 1), fill_opacity,
      stroke_opacity, join, dash, cap)
  end
  buf[#buf + 1] = '  </g>'
end

local function fill_polygon_points(run, map_x, map_y)
  local points = {}
  if run.kind == "fillx" then
    for index = 1, #run.y do
      points[#points + 1] = string.format("%s,%s", util.fmt(map_x(run.x1[index])),
        util.fmt(map_y(run.y[index])))
    end
    for index = #run.y, 1, -1 do
      points[#points + 1] = string.format("%s,%s", util.fmt(map_x(run.x2[index])),
        util.fmt(map_y(run.y[index])))
    end
  else
    for index = 1, #run.x do
      points[#points + 1] = string.format("%s,%s", util.fmt(map_x(run.x[index])),
        util.fmt(map_y(run.y1[index])))
    end
    for index = #run.x, 1, -1 do
      points[#points + 1] = string.format("%s,%s", util.fmt(map_x(run.x[index])),
        util.fmt(map_y(run.y2[index])))
    end
  end
  return table.concat(points, " ")
end

local function render_fill(series, map_x, map_y, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    opacity = string.format(' fill-opacity="%s"', util.fmt(style.alpha))
  end
  local edge_alpha = style.edgealpha or style.alpha
  local stroke_opacity = ""
  if edge_alpha < 1 then
    stroke_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(edge_alpha))
  end
  local showline = series.showline ~= false
  local width = showline and (style.linewidth or 1) or 0
  local linecolor = series.linecolor or style.edgecolor or style.color
  local line_style = series.linestyle or style.linestyle
  local dash = ""
  if line_style == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif line_style == "dotted" then
    dash = ' stroke-dasharray="2 3"'
  end
  local line_opacity = ""
  if (series.linealpha or 1) < 1 then
    line_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(series.linealpha))
  end
  local edge_opacity = line_opacity ~= "" and line_opacity or stroke_opacity
  local join_attr = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local cap_attr = style.linecap ~= nil and style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.linecap) or ""
  if series.where == nil and not series.interpolate then
    local points = fill_polygon_points({
      kind = "fill", x = series.x, y1 = series.y1, y2 = series.y2,
    }, map_x, map_y)
    local stack = ""
    if series.stack_baseline ~= nil then
      stack = string.format(' data-stack="true" data-baseline="%s" data-index="%d"',
        series.stack_baseline, series.stack_index or 1)
    end
    local fill = style.color
    if style.hatch then fill = "url(#" .. hatch_id(style.hatch, fill) .. ")" end
    buf[#buf + 1] = string.format(
      '  <polygon class="fill-between"%s points="%s" fill="%s"%s stroke="%s" stroke-width="%s"%s%s%s%s/>',
      stack, points, fill, opacity, linecolor,
      util.fmt(width), dash, edge_opacity, join_attr, cap_attr)
    return
  end

  local segments = area.segments(series)
  buf[#buf + 1] = string.format(
    '  <g class="series series-fill" data-where="masked" data-interpolate="%s" data-segments="%d">',
    series.interpolate and "true" or "false", #segments)
  for index, run in ipairs(segments) do
    local fill = style.color
    if style.hatch then fill = "url(#" .. hatch_id(style.hatch, fill) .. ")" end
    buf[#buf + 1] = string.format(
      '   <polygon class="fill-between" data-index="%d" points="%s" fill="%s"%s stroke="%s" stroke-width="%s"%s%s%s%s/>',
      index, fill_polygon_points(run, map_x, map_y), fill, opacity,
      linecolor, util.fmt(width), dash, edge_opacity, join_attr, cap_attr)
  end
  buf[#buf + 1] = '  </g>'
end

local function render_fillx(series, map_x, map_y, buf)
  local style = series.style
  local showline = series.showline ~= false
  local width = showline and (style.linewidth or 1) or 0
  local linecolor = series.linecolor or style.edgecolor or style.color
  local line_style = series.linestyle or style.linestyle
  local dash = ""
  if line_style == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif line_style == "dotted" then
    dash = ' stroke-dasharray="2 3"'
  end
  local line_opacity = ""
  if (series.linealpha or 1) < 1 then
    line_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(series.linealpha))
  end
  local edge_alpha = style.edgealpha or style.alpha
  local edge_opacity = line_opacity ~= "" and line_opacity or
    (edge_alpha < 1 and string.format(' stroke-opacity="%s"',
      util.fmt(edge_alpha)) or "")
  local join_attr = style.linejoin ~= nil and style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', style.linejoin) or ""
  local cap_attr = style.linecap ~= nil and style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.linecap) or ""
  if series.where == nil and not series.interpolate then
    local points = fill_polygon_points({
      kind = "fillx", y = series.y, x1 = series.x1, x2 = series.x2,
    }, map_x, map_y)
    local fill = style.color
    if style.hatch then fill = "url(#" .. hatch_id(style.hatch, fill) .. ")" end
    buf[#buf + 1] = string.format(
      '  <polygon class="fill-betweenx" points="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      points, fill, util.fmt(style.alpha), linecolor, util.fmt(width),
      dash, edge_opacity, join_attr, cap_attr)
    return
  end

  local segments = area.segments(series)
  local opacity = ""
  if style.alpha < 1 then opacity = string.format(' fill-opacity="%s"',
    util.fmt(style.alpha)) end
  buf[#buf + 1] = string.format(
    '  <g class="series series-fillx" data-where="masked" data-interpolate="%s" data-segments="%d">',
    series.interpolate and "true" or "false", #segments)
  for index, run in ipairs(segments) do
    local fill = style.color
    if style.hatch then fill = "url(#" .. hatch_id(style.hatch, fill) .. ")" end
    buf[#buf + 1] = string.format(
      '   <polygon class="fill-betweenx" data-index="%d" points="%s" fill="%s"%s stroke="%s" stroke-width="%s"%s%s%s%s/>',
      index, fill_polygon_points(run, map_x, map_y), fill, opacity,
      linecolor, util.fmt(width), dash, edge_opacity, join_attr, cap_attr)
  end
  buf[#buf + 1] = '  </g>'
end

local function render_step(series, map_x, map_y, buf)
  local xs, ys = {}, {}
  for i = 1, #series.x do
    if i > 1 then
      if series.where == "pre" then
        xs[#xs + 1] = series.x[i]
        ys[#ys + 1] = series.y[i - 1]
      elseif series.where == "post" then
        xs[#xs + 1] = series.x[i - 1]
        ys[#ys + 1] = series.y[i]
      else
        local mid = (series.x[i - 1] + series.x[i]) / 2
        xs[#xs + 1] = mid
        ys[#ys + 1] = series.y[i - 1]
        xs[#xs + 1] = mid
        ys[#ys + 1] = series.y[i]
      end
    end
    xs[#xs + 1] = series.x[i]
    ys[#ys + 1] = series.y[i]
  end
  local metadata = ""
  if series.ecdf then
    metadata = ' data-ecdf="true"'
    if series.complementary then
      metadata = metadata .. ' data-complementary="true"'
    end
  end
  if series.fill then metadata = metadata .. ' data-fill="true"' end
  buf[#buf + 1] = string.format('  <g class="series series-step"%s>',
    metadata)
  if series.fill then
    local baseline = map_y(0)
    local polygon = {}
    for index = 1, #xs do
      polygon[#polygon + 1] = util.fmt(map_x(xs[index])) .. "," ..
        util.fmt(ys[index])
    end
    for index = #xs, 1, -1 do
      polygon[#polygon + 1] = util.fmt(map_x(xs[index])) .. "," ..
        util.fmt(baseline)
    end
    local fill_color = series.fillcolor or series.style.color
    if series.fillhatch then
      fill_color = "url(#" .. hatch_id(series.fillhatch, fill_color) .. ")"
    end
    local stroke = ' stroke="none"'
    if (series.filledgewidth or 0) > 0 and series.filledgecolor ~= nil then
      local dash = ""
      if series.filllinestyle == "dashed" then
        dash = ' stroke-dasharray="6 4"'
      elseif series.filllinestyle == "dotted" then
        dash = ' stroke-dasharray="2 3"'
      end
      local edge_alpha = series.filledgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local fill_join = series.filllinejoin ~= nil and
        series.filllinejoin ~= "miter" and
        string.format(' stroke-linejoin="%s"', series.filllinejoin) or ""
      local fill_cap = series.filllinecap ~= nil and
        series.filllinecap ~= "butt" and
        string.format(' stroke-linecap="%s"', series.filllinecap) or ""
      stroke = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        series.filledgecolor, util.fmt(series.filledgewidth), dash,
        edge_opacity, fill_join, fill_cap)
    end
    buf[#buf + 1] = string.format(
      '   <polygon class="step-fill" points="%s" fill="%s" fill-opacity="%s"%s/>',
      table.concat(polygon, " "), fill_color,
      util.fmt(series.fillalpha or 0.2), stroke)
  end
  render_line({ x = xs, y = ys, style = series.style, kind = "line" },
    map_x, map_y, buf)
  buf[#buf + 1] = '  </g>'
end

local function render_stem(series, map_x, map_y, geom, buf)
  local style = series.style
  local horizontal = series.orientation == "horizontal"
  local baseline = horizontal and map_x(series.base or 0) or
    map_y(series.base or 0)
  local dash = ""
  if style.linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then dash = ' stroke-dasharray="1.5 3"' end
  local line_alpha = style.linealpha or style.alpha
  local line_opacity = ""
  if line_alpha < 1 then
    line_opacity = string.format(' stroke-opacity="%s"',
      util.fmt(line_alpha))
  end
  local marker_opacity = ""
  local marker_outline = ""
  if style.alpha < 1 then
    local alpha = util.fmt(style.alpha)
    marker_opacity = string.format(' fill-opacity="%s"', alpha)
    if style.markeredgecolor ~= nil then
      marker_outline = string.format(' stroke-opacity="%s"', alpha)
    end
  end
  local marker_fill = style.markerfacecolor or style.color
  buf[#buf + 1] = string.format(
    '  <g class="series series-stem" data-base="%s" data-marker="%s" data-linestyle="%s" data-orientation="%s">',
    util.fmt(series.base or 0),
    (style.markers and style.markers[1]) or style.marker or "none",
    (style.linestyles and style.linestyles[1]) or style.linestyle or "solid",
    horizontal and "horizontal" or "vertical")
  if series.showbaseline then
    local dash = ""
    if series.baselinelinestyle == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif series.baselinelinestyle == "dotted" then
      dash = ' stroke-dasharray="1.5 3"'
    end
    local opacity = (series.baselinealpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(series.baselinealpha)) or ""
    local x1, y1, x2, y2
    if horizontal then
      x1, y1 = baseline, geom.top
      x2, y2 = baseline, geom.bottom
    else
      x1, y1 = geom.left, baseline
      x2, y2 = geom.right, baseline
    end
    buf[#buf + 1] = string.format(
      '   <line class="stem-baseline" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
      util.fmt(x1), util.fmt(y1), util.fmt(x2), util.fmt(y2),
      series.baselinecolor or "#555555",
      util.fmt(series.baselinelinewidth or 1), dash, opacity)
  end
  for i = 1, #series.x do
    local color = style.colors and style.colors[i] or style.color
    local linestyle = style.linestyles and style.linestyles[i] or
      style.linestyle or "solid"
    local alpha = style.alphas and style.alphas[i] or style.alpha or 1
    local point_dash = ""
    if linestyle == "dashed" then point_dash = ' stroke-dasharray="6 4"'
    elseif linestyle == "dotted" then point_dash = ' stroke-dasharray="1.5 3"' end
    local point_line_alpha = style.linealpha or alpha
    local line_opacity = point_line_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(point_line_alpha)) or ""
    local value = horizontal and map_x(series.y[i]) or map_y(series.y[i])
    local position = horizontal and map_y(series.x[i]) or map_x(series.x[i])
    if linestyle ~= "none" then
      local x1, y1, x2, y2
      if horizontal then
        x1, y1, x2, y2 = baseline, position, value, position
      else
        x1, y1, x2, y2 = position, baseline, position, value
      end
      local stem_cap = style.capstyles and style.capstyles[i] or
        style.capstyle
      local line_cap = stem_cap ~= nil and
        string.format(' stroke-linecap="%s"', stem_cap) or ""
      buf[#buf + 1] = string.format(
        '   <line class="stem-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
        util.fmt(x1), util.fmt(y1), util.fmt(x2), util.fmt(y2), color,
        util.fmt(style.linewidths and style.linewidths[i] or
          style.linewidth or 1.5), point_dash, line_opacity, line_cap)
    end
    local marker = style.markers and style.markers[i] or style.marker
    if marker ~= nil and marker ~= false then
      local marker_size = style.markersizes and style.markersizes[i] or
        style.markersize or 4
      local point_fill = style.markerfacecolors and
        style.markerfacecolors[i] or style.markerfacecolor or color
      local marker_hatch = style.markerhatches and
        style.markerhatches[i] or style.markerhatch
      if marker_hatch then
        point_fill = "url(#" .. hatch_id(marker_hatch, point_fill) .. ")"
      end
      local fill_alpha = style.markerfillalphas and
        style.markerfillalphas[i] or style.markerfillalpha or alpha
      local edge_alpha = style.markeredgealphas and
        style.markeredgealphas[i] or style.markeredgealpha or alpha
      local marker_opacity = fill_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
      local marker_stroke_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local marker_angle = style.markerangles and style.markerangles[i] or
        style.markerangle or 0
      local edge = style.markeredgecolors and style.markeredgecolors[i] or
        style.markeredgecolor
      local point_outline = ""
      local edge_style = style.markeredgelinestyles and
        style.markeredgelinestyles[i] or style.markeredgelinestyle or "solid"
      if edge ~= nil and edge_style ~= "none" then
        local edge_width = style.markeredgewidths and
          style.markeredgewidths[i] or style.markeredgewidth or 1
        local join_style = style.markeredgejoins and
          style.markeredgejoins[i] or style.markeredgejoin
        local join = join_style ~= nil and join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', join_style) or ""
        local cap_style = style.markeredgecaps and
          style.markeredgecaps[i] or style.markeredgecap
        local cap = cap_style ~= nil and cap_style ~= "butt" and
          string.format(' stroke-linecap="%s"', cap_style) or ""
        local dash = ""
        if edge_style == "dashed" then
          dash = ' stroke-dasharray="6 4"'
        elseif edge_style == "dotted" then
          dash = ' stroke-dasharray="2 3"'
        end
        point_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          edge, util.fmt(edge_width), marker_stroke_opacity, join, cap, dash)
      end
      buf[#buf + 1] = markers.svg(marker, "stem-marker", value,
        position, marker_size, point_fill, marker_opacity, point_outline,
        marker_angle)
    end
  end
  buf[#buf + 1] = '  </g>'
end

local function render_contour(series, map_x, map_y, buf)
  local dash = ""
  if series.style.linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
  elseif series.style.linestyle == "dotted" then dash = ' stroke-dasharray="2 3"' end
  local opacity = (series.style.alpha or 1) < 1 and
    string.format(' stroke-opacity="%s"', util.fmt(series.style.alpha)) or ""
  local cap = series.style.linecap ~= nil and
    series.style.linecap ~= "butt" and
    string.format(' stroke-linecap="%s"', series.style.linecap) or ""
  local join = series.style.linejoin ~= nil and
    series.style.linejoin ~= "miter" and
    string.format(' stroke-linejoin="%s"', series.style.linejoin) or ""
  buf[#buf + 1] = '  <g class="contour">'
  for _, segment in ipairs(series.segments) do
    buf[#buf + 1] = string.format(
      '   <line class="contour-segment" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(map_x(segment[1])), util.fmt(map_y(segment[2])),
      util.fmt(map_x(segment[3])), util.fmt(map_y(segment[4])),
      series.style.color, util.fmt(series.style.linewidth), dash, opacity,
      cap, join)
  end
  if series.level_label and series.segments[1] then
    local segment = series.segments[1]
    local x = (map_x(segment[1]) + map_x(segment[3])) / 2
    local y = (map_y(segment[2]) + map_y(segment[4])) / 2
    local label_text
    if series.label_format ~= nil then
      local ok, formatted = pcall(string.format, series.label_format,
        series.level_label)
      label_text = ok and formatted or util.fmt(series.level_label)
    else
      label_text = util.fmt(series.level_label)
    end
    local fontsize = series.label_fontsize or 10
    local rotation = series.label_rotation or 0
    local transform = rotation ~= 0 and
      string.format(' transform="rotate(%s %s %s)"', util.fmt(rotation),
        util.fmt(x), util.fmt(y)) or ""
    if series.label_backgroundcolor ~= nil then
      local pad = series.label_backgroundpad or 2
      local width = #label_text * fontsize * 0.62
      local height = fontsize
      local border = ""
      if (series.label_backgroundedgewidth or 0) > 0 and
          series.label_backgroundedgecolor ~= nil then
        local edge_alpha = series.label_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_style = series.label_backgroundlinestyle or "solid"
        local bg_dash = ""
        if bg_style == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif bg_style == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join_style = series.label_backgroundlinejoin
        local bg_join = bg_join_style ~= nil and
          bg_join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', bg_join_style) or ""
        local bg_cap_style = series.label_backgroundlinecap
        local bg_cap = bg_cap_style ~= nil and bg_cap_style ~= "butt" and
          string.format(' stroke-linecap="%s"', bg_cap_style) or ""
        border = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          series.label_backgroundedgecolor,
          util.fmt(series.label_backgroundedgewidth), edge_opacity, bg_dash,
          bg_join, bg_cap)
      end
      buf[#buf + 1] = string.format(
        '   <rect class="contour-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
        util.fmt(x - width / 2 - pad), util.fmt(y - height + 2 - pad),
        util.fmt(width + 2 * pad), util.fmt(height + 2 * pad),
        util.fmt(series.label_backgroundcorner or 2),
        series.label_backgroundcolor,
        util.fmt(series.label_backgroundalpha or 1), border, transform)
    end
    local weight = (series.label_weight or "normal") ~= "normal" and
      string.format(' font-weight="%s"', series.label_weight) or ""
    local fontstyle = (series.label_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', series.label_fontstyle) or ""
    local alpha_attr = (series.labelalpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(series.labelalpha)) or ""
    local halo_attr = ""
    if (series.label_halo_width or 0) > 0 then
      local halo_opacity = (series.label_halo_alpha or 1) < 1 and
        string.format(' stroke-opacity="%s"',
          util.fmt(series.label_halo_alpha)) or ""
      halo_attr = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s" stroke-linejoin="round"%s',
        series.label_halo_color or "#ffffff",
        util.fmt(series.label_halo_width), halo_opacity)
    end
    buf[#buf + 1] = string.format(
      '   <text class="contour-label" x="%s" y="%s" font-size="%s" fill="%s"%s%s%s%s%s>%s</text>',
      util.fmt(x), util.fmt(y), util.fmt(fontsize),
      series.label_color or series.style.color, weight, fontstyle,
      alpha_attr, halo_attr, transform, util.escape_xml(label_text))
  end
  buf[#buf + 1] = '  </g>'
end

local function render_violin(series, map_x, map_y, buf)
  local style = series.style
  local horizontal = series.orientation == "horizontal"
  local value_map = horizontal and map_x or map_y
  local position_map = horizontal and map_y or map_x
  local points = {}
  for index = 1, #series.body_x do
    points[index] = util.fmt(map_x(series.body_x[index])) .. "," ..
      util.fmt(map_y(series.body_y[index]))
  end
  local dash = ""
  if style.linestyle == "dashed" then
    dash = ' stroke-dasharray="6 4"'
  elseif style.linestyle == "dotted" then
    dash = ' stroke-dasharray="2 3"'
  end
  local function component_dash(value, default)
    if value == "solid" then return "" end
    if value == "dotted" then return ' stroke-dasharray="2 3"' end
    if value == "dashed" then
      return string.format(' stroke-dasharray="%s"', default)
    end
    return string.format(' stroke-dasharray="%s"', default)
  end
  local median_dash = style.medianlinestyle and
    component_dash(style.medianlinestyle, "6 4") or ""
  local quartile_dash = component_dash(style.quartilelinestyle, "3 2")
  local center_dash = style.centerlinestyle and
    component_dash(style.centerlinestyle, "6 4") or ""
  local mean_dash = component_dash(style.meanlinestyle, "4 2")
  local body_join_style = style.bodylinejoin
  local body_join = body_join_style ~= nil and body_join_style ~= "miter" and
    string.format(' stroke-linejoin="%s"', body_join_style) or ""
  local median_cap = style.medianlinecap ~= nil and
    style.medianlinecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.medianlinecap) or ""
  local quartile_cap = style.quartilelinecap ~= nil and
    style.quartilelinecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.quartilelinecap) or ""
  local center_cap = style.centerlinecap ~= nil and
    style.centerlinecap ~= "butt" and
    string.format(' stroke-linecap="%s"', style.centerlinecap) or ""
  local body_opacity = style.bodyalpha or style.alpha
  local body_fill = style.color
  if style.hatch then
    body_fill = "url(#" .. hatch_id(style.hatch, body_fill) .. ")"
  end
  local median_color = style.mediancolor or style.edgecolor or style.color
  local mean_color = style.meanlinecolor or style.edgecolor or style.color
  local quartile_color = style.quartilecolor or style.edgecolor or style.color
  local center_color = style.centercolor or style.edgecolor or style.color
  local center_width = style.centerwidth or 1
  local extrema_color = style.extremacolor or style.edgecolor or style.color
  local extrema_size = style.extremasize or 2.5
  local mean_marker_color = style.meancolor or style.edgecolor or style.color
  local mean_marker_alpha = style.meanmarkeralpha or 1
  local mean_marker_fill_opacity = mean_marker_alpha < 1 and
    string.format(' fill-opacity="%s"', util.fmt(mean_marker_alpha)) or ""
  local mean_marker_edge_alpha = style.meanmarkeredgealpha or
    mean_marker_alpha
  local mean_marker_edge_opacity = mean_marker_edge_alpha < 1 and
    string.format(' stroke-opacity="%s"',
      util.fmt(mean_marker_edge_alpha)) or ""
  local mean_marker_stroke_opacity = mean_marker_edge_opacity
  local median_width = style.medianwidth or 2
  local quartile_width = style.quartilewidth or 1
  local meanmarker = style.meanmarker or "circle"
  local meansize = style.meansize or 3
  local extrema_marker = style.extremamarker or "circle"
  local extrema_alpha = style.extremaalpha or 1
  local extrema_fill_opacity = extrema_alpha < 1 and
    string.format(' fill-opacity="%s"', util.fmt(extrema_alpha)) or ""
  local extrema_outline = ""
  local extrema_style = style.extremaedgelinestyle or "solid"
  if style.extremaedgewidth ~= nil and extrema_style ~= "none" then
    local extrema_edge = style.extremaedgecolor or extrema_color
    local extrema_edge_alpha = style.extremaedgealpha or extrema_alpha
    local extrema_stroke_opacity = extrema_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(extrema_edge_alpha)) or ""
    local extrema_join_style = style.extremaedgejoin
    local extrema_join = extrema_join_style ~= nil and
      extrema_join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', extrema_join_style) or ""
    local extrema_cap_style = style.extremaedgecap
    local extrema_cap = extrema_cap_style ~= nil and
      extrema_cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', extrema_cap_style) or ""
    local extrema_dash = ""
    if extrema_style == "dashed" then
      extrema_dash = ' stroke-dasharray="6 4"'
    elseif extrema_style == "dotted" then
      extrema_dash = ' stroke-dasharray="2 3"'
    end
    extrema_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
      extrema_edge, util.fmt(style.extremaedgewidth),
      extrema_stroke_opacity, extrema_join, extrema_cap, extrema_dash)
  end
  local mean_edge = style.meanmarkeredgecolor
  local mean_marker_outline = ""
  if mean_edge ~= nil then
    local mean_join_style = style.meanmarkeredgejoin
    local mean_join = mean_join_style ~= nil and mean_join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', mean_join_style) or ""
    local mean_cap_style = style.meanmarkeredgecap
    local mean_cap = mean_cap_style ~= nil and mean_cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', mean_cap_style) or ""
    mean_marker_outline = string.format(
      ' stroke="%s" stroke-width="%s"%s%s%s',
      mean_edge, util.fmt(style.meanmarkeredgewidth or 1), mean_join,
      mean_cap, mean_marker_edge_opacity)
  end
  local mean_marker_angle = style.meanmarkerangle or 0
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end
  buf[#buf + 1] = string.format(
    '  <g class="series series-violin" data-position="%s" data-width="%s" data-points="%d" data-bandwidth="%s" data-min="%s" data-max="%s" data-mean="%s" data-q1="%s" data-median="%s" data-q3="%s" data-showmeans="%s" data-meanline="%s" data-orientation="%s"%s>',
    util.fmt(series.position), util.fmt(series.width), series.points,
    util.fmt(series.bandwidth),
    util.fmt(series.minimum), util.fmt(series.maximum), util.fmt(series.mean),
    util.fmt(series.q1), util.fmt(series.median), util.fmt(series.q3),
    series.showmeans and "true" or "false",
    series.meanline and "true" or "false",
    horizontal and "horizontal" or "vertical", label)
  buf[#buf + 1] = string.format(
    '   <polygon class="violin-body" points="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s/>',
    table.concat(points, " "), body_fill, util.fmt(body_opacity),
    style.edgecolor or style.color, util.fmt(style.linewidth or 1), dash,
    body_join)
  local center = position_map(series.position)
  if horizontal then
    buf[#buf + 1] = string.format(
      '   <line class="violin-center" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
      util.fmt(value_map(series.minimum)), util.fmt(center),
      util.fmt(value_map(series.maximum)), util.fmt(center),
      center_color, util.fmt(center_width), center_dash, center_cap)
  else
    buf[#buf + 1] = string.format(
      '   <line class="violin-center" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
      util.fmt(center), util.fmt(value_map(series.minimum)),
      util.fmt(center), util.fmt(value_map(series.maximum)),
      center_color, util.fmt(center_width), center_dash, center_cap)
  end
  if series.showquartiles then
    for _, value in ipairs({ series.q1, series.q3 }) do
      if horizontal then
        local low = position_map(series.position - series.width * 0.25)
        local high = position_map(series.position + series.width * 0.25)
        buf[#buf + 1] = string.format(
          '   <line class="violin-quartile" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
          util.fmt(value_map(value)), util.fmt(low),
          util.fmt(value_map(value)), util.fmt(high),
          quartile_color, util.fmt(quartile_width), quartile_dash,
          quartile_cap)
      else
        local half = (map_x(series.position + series.width * 0.25) -
          map_x(series.position - series.width * 0.25)) / 2
        local y = map_y(value)
        buf[#buf + 1] = string.format(
          '   <line class="violin-quartile" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
          util.fmt(center - half), util.fmt(y), util.fmt(center + half),
          util.fmt(y), quartile_color, util.fmt(quartile_width),
          quartile_dash, quartile_cap)
      end
    end
  end
  if series.showmedians then
    if horizontal then
      local low = position_map(series.position - series.width * 0.5)
      local high = position_map(series.position + series.width * 0.5)
      buf[#buf + 1] = string.format(
        '   <line class="violin-median" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(value_map(series.median)), util.fmt(low),
        util.fmt(value_map(series.median)), util.fmt(high),
        median_color, util.fmt(median_width), median_dash, median_cap)
    else
      local half = (map_x(series.position + series.width * 0.5) -
        map_x(series.position - series.width * 0.5)) / 2
      local y = map_y(series.median)
      buf[#buf + 1] = string.format(
        '   <line class="violin-median" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(center - half), util.fmt(y), util.fmt(center + half),
        util.fmt(y), median_color, util.fmt(median_width), median_dash,
        median_cap)
    end
  end
  if series.showextrema then
    for _, value in ipairs({ series.minimum, series.maximum }) do
      local marker_x, marker_y
      if horizontal then
        marker_x, marker_y = value_map(value), center
      else
        marker_x, marker_y = center, value_map(value)
      end
      buf[#buf + 1] = markers.svg(extrema_marker, "violin-extrema",
        marker_x, marker_y, extrema_size, extrema_color,
        extrema_fill_opacity, extrema_outline)
    end
  end
  if series.showmeans then
    local mean_line_width = style.meanlinewidth or 1.5
    local mean_line_alpha = style.meanlinealpha or 1
    local mean_line_opacity = mean_line_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(mean_line_alpha)) or ""
    local mean_line_cap = style.meanlinecap ~= nil and
      style.meanlinecap ~= "butt" and
      string.format(' stroke-linecap="%s"', style.meanlinecap) or ""
    if horizontal then
      if series.meanline then
        local low = position_map(series.position - series.width * 0.5)
        local high = position_map(series.position + series.width * 0.5)
        buf[#buf + 1] = string.format(
          '   <line class="violin-mean-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
          util.fmt(value_map(series.mean)), util.fmt(low),
          util.fmt(value_map(series.mean)), util.fmt(high),
          mean_color, util.fmt(mean_line_width), mean_dash,
          mean_line_opacity, mean_line_cap)
      else
        buf[#buf + 1] = markers.svg(meanmarker, "violin-mean-marker",
          value_map(series.mean), center, meansize, mean_marker_color,
          mean_marker_fill_opacity, mean_marker_outline, mean_marker_angle)
      end
    elseif series.meanline then
      local half = (map_x(series.position + series.width * 0.5) -
        map_x(series.position - series.width * 0.5)) / 2
      buf[#buf + 1] = string.format(
        '   <line class="violin-mean-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
        util.fmt(center - half), util.fmt(map_y(series.mean)),
        util.fmt(center + half), util.fmt(map_y(series.mean)),
        mean_color, util.fmt(mean_line_width), mean_dash,
        mean_line_opacity, mean_line_cap)
    else
      buf[#buf + 1] = markers.svg(meanmarker, "violin-mean-marker",
        center, map_y(series.mean), meansize, mean_marker_color,
        mean_marker_fill_opacity, mean_marker_outline, mean_marker_angle)
    end
  end
  buf[#buf + 1] = '  </g>'
end
local function render_box(series, map_x, map_y, buf)
  local color = series.style.color
  local edge = series.style.edgecolor or color
  local alpha = series.style.alpha or 1
  local body_opacity = series.style.boxalpha or 0.25 * alpha
  local box_fill = color
  if series.style.hatch then
    box_fill = "url(#" .. hatch_id(series.style.hatch, box_fill) .. ")"
  end
  local linewidth = series.style.linewidth
  local box_width = linewidth or 1.5
  local function line_dash(style_name)
    local value = series.style[style_name] or series.style.linestyle
    if value == "dashed" then return ' stroke-dasharray="6 4"' end
    if value == "dotted" then return ' stroke-dasharray="2 3"' end
    return ""
  end
  local dash = line_dash("boxlinestyle")
  local median_dash = line_dash("medianlinestyle")
  local whisker_dash = line_dash("whiskerlinestyle")
  local cap_dash = line_dash("caplinestyle")
  local median_cap_style = series.style.medianlinecap
  local median_cap = median_cap_style ~= nil and
    median_cap_style ~= "butt" and
    string.format(' stroke-linecap="%s"', median_cap_style) or ""
  local box_join_style = series.style.boxlinejoin
  local box_join = box_join_style ~= nil and box_join_style ~= "miter" and
    string.format(' stroke-linejoin="%s"', box_join_style) or ""
  local whisker_cap_style = series.style.whiskerlinecap
  local whisker_cap = whisker_cap_style ~= nil and
    whisker_cap_style ~= "butt" and
    string.format(' stroke-linecap="%s"', whisker_cap_style) or ""
  local cap_attr = series.style.capstyle ~= nil and
    string.format(' stroke-linecap="%s"', series.style.capstyle) or ""
  local median_color = series.style.mediancolor or edge
  local mean_color = series.style.meanlinecolor or edge
  local median_width = series.style.medianwidth or 2
  local whisker_width = series.style.whiskerwidth or linewidth or 1.5
  local cap_width = series.style.capwidth or linewidth or 2
  local meanmarker = series.style.meanmarker or "circle"
  local meansize = series.style.meansize or 3
  local mean_marker_color = series.style.meancolor or edge
  local mean_alpha = series.style.meanmarkeralpha or 1
  local mean_fill_opacity = mean_alpha < 1 and
    string.format(' fill-opacity="%s"', util.fmt(mean_alpha)) or ""
  local mean_edge = series.style.meanmarkeredgecolor
  local mean_outline = ""
  if mean_edge ~= nil then
    local edge_alpha = series.style.meanmarkeredgealpha or mean_alpha
    local edge_opacity = edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
    local mean_join_style = series.style.meanmarkeredgejoin
    local mean_join = mean_join_style ~= nil and mean_join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', mean_join_style) or ""
    local mean_cap_style = series.style.meanmarkeredgecap
    local mean_cap = mean_cap_style ~= nil and mean_cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', mean_cap_style) or ""
    mean_outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s',
      mean_edge, util.fmt(series.style.meanmarkeredgewidth or 1),
      edge_opacity, mean_join, mean_cap)
  end
  local mean_angle = series.style.meanmarkerangle or 0
  local horizontal = series.orientation == "horizontal"
  local half = series.width / 2
  local low_position = series.position - half
  local high_position = series.position + half
  local position_a = horizontal and map_y(low_position) or map_x(low_position)
  local position_b = horizontal and map_y(high_position) or map_x(high_position)
  local q1_screen = horizontal and map_x(series.q1) or map_y(series.q1)
  local q3_screen = horizontal and map_x(series.q3) or map_y(series.q3)
  local center = horizontal and map_y(series.position) or map_x(series.position)
  local low_screen = horizontal and map_x(series.low) or map_y(series.low)
  local high_screen = horizontal and map_x(series.high) or map_y(series.high)
  local median_screen = horizontal and map_x(series.median) or
    map_y(series.median)
  local mean_screen = horizontal and map_x(series.mean) or
    map_y(series.mean)
  local cap_a = horizontal and map_y(series.position - half + 0.1) or
    map_x(series.position - half + 0.1)
  local cap_b = horizontal and map_y(series.position + half - 0.1) or
    map_x(series.position + half - 0.1)

  local rect_left = math.min(horizontal and q1_screen or position_a,
    horizontal and q3_screen or position_b)
  local rect_top = math.min(horizontal and position_a or q1_screen,
    horizontal and position_b or q3_screen)
  local rect_width = math.abs(horizontal and (q3_screen - q1_screen) or
    (position_b - position_a))
  local rect_height = math.abs(horizontal and (position_b - position_a) or
    (q3_screen - q1_screen))

  buf[#buf + 1] = string.format(
    '  <g class="series series-box" data-position="%s" data-orientation="%s" data-width="%s" data-mean="%s" data-showmeans="%s" data-meanline="%s" data-showmedians="%s" data-notch="%s" data-whis="%s" data-showfliers="%s" data-showbox="%s" data-showwhiskers="%s" data-showcaps="%s">',
    util.fmt(series.position), horizontal and "horizontal" or "vertical",
    util.fmt(series.width), util.fmt(series.mean),
    series.showmeans and "true" or "false",
    series.meanline and "true" or "false",
    series.showmedians == false and "false" or "true",
    series.notch and "true" or "false", util.fmt(series.whis or 1.5),
    series.showfliers == false and "false" or "true",
    series.showbox == false and "false" or "true",
    series.showwhiskers == false and "false" or "true",
    series.showcaps == false and "false" or "true")

  if series.showbox ~= false then
    if series.notch then
      local function point(position, value)
        if horizontal then
          return util.fmt(map_x(value)) .. "," .. util.fmt(map_y(position))
        end
        return util.fmt(map_x(position)) .. "," .. util.fmt(map_y(value))
      end
      local notch_points = {
        point(low_position, series.q3),
        point(high_position, series.q3),
        point(high_position, series.notch_high),
        point(series.position, series.median),
        point(high_position, series.notch_low),
        point(high_position, series.q1),
        point(low_position, series.q1),
        point(low_position, series.notch_low),
        point(series.position, series.median),
        point(low_position, series.notch_high),
      }
      buf[#buf + 1] = string.format(
        '   <polygon class="box box-notch" points="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s/>',
        table.concat(notch_points, " "), box_fill, util.fmt(body_opacity), edge,
        util.fmt(box_width), dash, box_join)
    else
      buf[#buf + 1] = string.format(
        '   <rect class="box" x="%s" y="%s" width="%s" height="%s" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(rect_left), util.fmt(rect_top), util.fmt(rect_width),
        util.fmt(rect_height), box_fill, util.fmt(body_opacity), edge,
        util.fmt(box_width), dash, box_join)
    end
  end

  if horizontal then
    if series.showmedians ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-median" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(median_screen), util.fmt(math.min(position_a, position_b)),
        util.fmt(median_screen), util.fmt(math.max(position_a, position_b)),
        median_color, util.fmt(median_width), median_dash, median_cap)
    end
    if series.showwhiskers ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-whisker" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(q3_screen), util.fmt(center), util.fmt(high_screen),
        util.fmt(center), edge, util.fmt(whisker_width), whisker_dash,
        whisker_cap)
      buf[#buf + 1] = string.format(
        '   <line class="box-whisker" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(low_screen), util.fmt(center), util.fmt(q1_screen),
        util.fmt(center), edge, util.fmt(whisker_width), whisker_dash,
        whisker_cap)
    end
    if series.showcaps ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(high_screen), util.fmt(cap_a), util.fmt(high_screen),
        util.fmt(cap_b), edge, util.fmt(cap_width), cap_dash .. cap_attr)
      buf[#buf + 1] = string.format(
        '   <line class="box-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(low_screen), util.fmt(cap_a), util.fmt(low_screen),
        util.fmt(cap_b), edge, util.fmt(cap_width), cap_dash .. cap_attr)
    end
  else
    if series.showmedians ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-median" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(math.min(position_a, position_b)), util.fmt(median_screen),
        util.fmt(math.max(position_a, position_b)), util.fmt(median_screen),
        median_color, util.fmt(median_width), median_dash, median_cap)
    end
    if series.showwhiskers ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-whisker" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(center), util.fmt(q3_screen), util.fmt(center),
        util.fmt(high_screen), edge, util.fmt(whisker_width), whisker_dash,
        whisker_cap)
      buf[#buf + 1] = string.format(
        '   <line class="box-whisker" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(center), util.fmt(low_screen), util.fmt(center),
        util.fmt(q1_screen), edge, util.fmt(whisker_width), whisker_dash,
        whisker_cap)
    end
    if series.showcaps ~= false then
      buf[#buf + 1] = string.format(
        '   <line class="box-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(cap_a), util.fmt(high_screen), util.fmt(cap_b),
        util.fmt(high_screen), edge, util.fmt(cap_width), cap_dash .. cap_attr)
      buf[#buf + 1] = string.format(
        '   <line class="box-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>',
        util.fmt(cap_a), util.fmt(low_screen), util.fmt(cap_b),
        util.fmt(low_screen), edge, util.fmt(cap_width), cap_dash .. cap_attr)
    end
  end

  if series.showmeans then
    if series.meanline then
      local mean_line_style = series.style.meanlinestyle or "dashed"
      local mean_line_dash = ""
      if mean_line_style == "dashed" then
        mean_line_dash = ' stroke-dasharray="4 2"'
      elseif mean_line_style == "dotted" then
        mean_line_dash = ' stroke-dasharray="2 3"'
      end
      local mean_line_width = series.style.meanlinewidth or 1.5
      local mean_line_alpha = series.style.meanlinealpha or 1
      local mean_line_opacity = mean_line_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(mean_line_alpha)) or ""
      local mean_line_cap = series.style.meanlinecap ~= nil and
        series.style.meanlinecap ~= "butt" and
        string.format(' stroke-linecap="%s"', series.style.meanlinecap) or ""
      if horizontal then
        buf[#buf + 1] = string.format(
          '   <line class="box-mean-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
          util.fmt(mean_screen), util.fmt(math.min(position_a, position_b)),
          util.fmt(mean_screen), util.fmt(math.max(position_a, position_b)),
          mean_color, util.fmt(mean_line_width), mean_line_dash,
          mean_line_opacity, mean_line_cap)
      else
        buf[#buf + 1] = string.format(
          '   <line class="box-mean-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
          util.fmt(math.min(position_a, position_b)), util.fmt(mean_screen),
          util.fmt(math.max(position_a, position_b)), util.fmt(mean_screen),
          mean_color, util.fmt(mean_line_width), mean_line_dash,
          mean_line_opacity, mean_line_cap)
      end
    elseif horizontal then
      buf[#buf + 1] = markers.svg(meanmarker, "box-mean-marker",
        mean_screen, center, meansize, mean_marker_color, mean_fill_opacity,
        mean_outline, mean_angle)
    else
      buf[#buf + 1] = markers.svg(meanmarker, "box-mean-marker",
        center, mean_screen, meansize, mean_marker_color, mean_fill_opacity,
        mean_outline, mean_angle)
    end
  end

  if series.showfliers ~= false then
    local flier_marker = series.flier_marker or "circle"
    local flier_size = series.flier_size or 3
    local flier_color = series.flier_color or "#ffffff"
    local flier_edge = series.flier_edgecolor or edge
    local flier_width = series.flier_edgewidth or 1.5
    local flier_alpha = series.flier_alpha or 1
    local flier_angle = series.flier_markerangle or 0
    local flier_opacity = flier_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(flier_alpha)) or ""
    local outline_opacity = flier_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(flier_alpha)) or ""
    local flier_join_style = series.flier_edgejoin
    local flier_join = flier_join_style ~= nil and
      flier_join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', flier_join_style) or ""
    local flier_cap_style = series.flier_edgecap
    local flier_cap = flier_cap_style ~= nil and flier_cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', flier_cap_style) or ""
    local flier_line_style = series.flier_edgelinestyle or "solid"
    local flier_dash = ""
    if flier_line_style == "dashed" then
      flier_dash = ' stroke-dasharray="6 4"'
    elseif flier_line_style == "dotted" then
      flier_dash = ' stroke-dasharray="2 3"'
    elseif flier_line_style == "none" then
      flier_join = ""
    end
    local outline = flier_line_style ~= "none" and
      string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        flier_edge, util.fmt(flier_width), outline_opacity, flier_join,
        flier_cap, flier_dash) or ""
    for _, value in ipairs(series.outliers) do
      local x = horizontal and map_x(value) or center
      local y = horizontal and center or map_y(value)
      buf[#buf + 1] = markers.svg(flier_marker, "box-outlier",
        x, y, flier_size, flier_color, flier_opacity, outline, flier_angle)
    end
  end
  buf[#buf + 1] = '  </g>'
end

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

hatch_id = function(hatch, color)
  local token = hatch:gsub(".", function(character)
    return string.format("%02x", string.byte(character))
  end)
  return "hatch-" .. token .. "-" .. color:gsub("[^%w]", "")
end

local function hatch_defs(fig)
  local out, seen = {}, {}
  local function add(hatch, color)
    if not hatch or seen[hatch .. color] then return end
    seen[hatch .. color] = true
    local spec = HATCH_PATTERNS[hatch]
    if not spec then return end
    out[#out + 1] = string.format(
      '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
      hatch_id(hatch, color), spec.transform and (' patternTransform="' .. spec.transform .. '"') or "")
    out[#out + 1] = '   <rect width="6" height="6" fill="' .. color .. '" fill-opacity="0.15"/>'
    out[#out + 1] = '   ' .. spec.body
    out[#out + 1] = '  </pattern>'
  end
  for _, annotation in ipairs(fig._annotations or {}) do
    local bg = annotation.background
    if bg and bg.hatch and bg.color then add(bg.hatch, bg.color) end
    local arrow = annotation.arrow
    if arrow and arrow.headhatch then
      add(arrow.headhatch, arrow.headcolor or arrow.color or
        annotation.color or "#222222")
    end
  end
  local cbs = fig._colorbar_style
  if cbs then
    if cbs.titlebackgroundhatch and cbs.titlebackgroundcolor then
      add(cbs.titlebackgroundhatch, cbs.titlebackgroundcolor)
    end
    if cbs.tickbackgroundhatch or cbs.tickbackgroundhatches then
      if type(cbs.tickbackgroundcolors) == "table" then
        for index, color in ipairs(cbs.tickbackgroundcolors) do
          local hatch = cbs.tickbackgroundhatches and
            cbs.tickbackgroundhatches[index] or cbs.tickbackgroundhatch
          if hatch then add(hatch, color) end
        end
      elseif cbs.tickbackgroundcolor then
        local hatch = cbs.tickbackgroundhatch or
          (cbs.tickbackgroundhatches and cbs.tickbackgroundhatches[1])
        if hatch then add(hatch, cbs.tickbackgroundcolor) end
      end
    end
  end
  local legend_opts = fig._legend_opts
  if legend_opts then
    if legend_opts.framehatch then
      add(legend_opts.framehatch, legend_opts.facecolor or "#ffffff")
    end
    if legend_opts.title_backgroundhatch and
        legend_opts.title_backgroundcolor then
      add(legend_opts.title_backgroundhatch,
        legend_opts.title_backgroundcolor)
    end
    if legend_opts.labelbackgroundhatch then
      if type(legend_opts.labelbackgroundcolors) == "table" then
        for _, color in ipairs(legend_opts.labelbackgroundcolors) do
          add(legend_opts.labelbackgroundhatch, color)
        end
      elseif legend_opts.labelbackgroundcolor then
        add(legend_opts.labelbackgroundhatch,
          legend_opts.labelbackgroundcolor)
      end
    end
  end
  if fig._title_backgroundhatch and fig._title_backgroundcolor then
    add(fig._title_backgroundhatch, fig._title_backgroundcolor)
  end
  if fig._xlabel_backgroundhatch and fig._xlabel_backgroundcolor then
    add(fig._xlabel_backgroundhatch, fig._xlabel_backgroundcolor)
  end
  if fig._ylabel_backgroundhatch and fig._ylabel_backgroundcolor then
    add(fig._ylabel_backgroundhatch, fig._ylabel_backgroundcolor)
  end
  for _, series in ipairs(fig._series) do
    local style = series.style
    if series.hatch or series.hatches then
      local colors = require("luaplotlib.colors")
      if series.kind == "image" then
        for row = 1, series.rows do
          for col = 1, series.cols do
            local hatch = series.hatches and series.hatches[row][col] or
              series.hatch
            if hatch then
              add(hatch, colors.heat(series.values[row][col], series.vmin,
                series.vmax))
            end
          end
        end
      elseif series.kind == "hist2d" then
        for _, cell in ipairs(series.cells) do
          local hatch = series.hatches and
            series.hatches[cell.row][cell.column] or series.hatch
          if hatch then
            add(hatch, colors.heat(cell.color_value or cell.value,
              series.color_vmin or series.vmin,
              series.color_vmax or series.vmax))
          end
        end
      end
    end
    if style and (style.markerhatch or style.markerhatches) and
        (series.kind == "line" or series.kind == "errorbar" or
          series.kind == "stem" or series.kind == "step") then
      for index = 1, #series.x do
        local hatch = style.markerhatches and style.markerhatches[index] or
          style.markerhatch
        if hatch then
          local color = style.markerfacecolors and
            style.markerfacecolors[index] or style.markerfacecolor or
            style.colors and style.colors[index] or style.color
          add(hatch, color)
        end
      end
    end
    if series.kind == "quiver" and style and
        (style.headhatch or style.headhatches) then
      for index = 1, #series.x do
        local hatch = style.headhatches and style.headhatches[index] or
          style.headhatch
        if hatch then
          local color = style.headcolors and style.headcolors[index] or
            style.headcolor or style.colors and style.colors[index] or
            style.color
          add(hatch, color)
        end
      end
    end
    if series.hatch and series.kind == "hexbin" then
      local colors = require("luaplotlib.colors")
      for _, cell in ipairs(series.cells) do
        add(series.hatch, colors.heat(cell.color_value or cell.count,
          series.color_vmin or series.vmin,
          series.color_vmax or series.vmax))
      end
    end
    if style and style.hatch then
      add(style.hatch, style.color)
      if series.bar_colors then
        for _, color in ipairs(series.bar_colors) do add(style.hatch, color) end
      end
      if style.colors then
        for _, color in ipairs(style.colors) do add(style.hatch, color) end
      end
    end
    if style and style.hatches then
      for index, hatch in ipairs(style.hatches) do
        if hatch then
          local color = series.bar_colors and series.bar_colors[index] or
            (style.colors and style.colors[index]) or style.color
          add(hatch, color)
        end
      end
    end
    if series.fillhatch then
      add(series.fillhatch, series.fillcolor or (style and style.color))
    end
  end
  return table.concat(out, "\n")
end

local function render_bar(series, map_x, map_y, baseline, yscale, buf)
  local style = series.style
  local opacity = ""
  if style.alpha < 1 then
    local a = util.fmt(style.alpha)
    opacity = string.format(' fill-opacity="%s" stroke-opacity="%s"', a, a)
  end
  local edge = style.edgecolor or "#ffffff"
  local label = ""
  if style.label ~= nil then
    label = string.format(' data-label="%s"', attribute(style.label))
  end

  local offset = series.offset or 0
  local yerr_meta = ""
  if series.yerr_lower ~= nil then
    yerr_meta = ' data-yerr="true"'
    if (series.errorevery or 1) > 1 then
      yerr_meta = yerr_meta .. string.format(' data-errorevery="%d"',
        series.errorevery)
    end
    if series.yerr_asymmetric then
      yerr_meta = yerr_meta .. ' data-yerr-mode="asymmetric"'
    end
  end
  local color_meta = series.bar_colors ~= nil and
    ' data-per-bar-colors="true"' or ""
  if series.align == "edge" then
    color_meta = color_meta .. ' data-align="edge"'
  end
  buf[#buf + 1] = string.format('  <g class="series series-bar"%s%s%s>',
    label, yerr_meta, color_meta)
  for i = 1, #series.x do
    local value = series.y[i]
    local width = series.widths and series.widths[i] or series.width
    local left_data, right_data
    if series.align == "edge" then
      left_data = series.x[i] + offset
      right_data = left_data + width
    else
      left_data = series.x[i] + offset - width / 2
      right_data = series.x[i] + offset + width / 2
    end
    local x1 = map_x(left_data)
    local x2 = map_x(right_data)
    local base_y
    local value_y
    if series.bottom ~= nil then
      local bottom = series.bottom[i]
      if yscale == "log" and bottom <= 0 then
        base_y = baseline
      else
        base_y = map_y(bottom)
      end
      value_y = map_y(bottom + value)
    else
      base_y = baseline
      value_y = map_y(value)
    end
    local top = math.min(base_y, value_y)
    local height = math.abs(base_y - value_y)
    local fill = series.bar_colors and series.bar_colors[i] or style.color
    local hatch = style.hatch
    if style.hatches ~= nil then hatch = style.hatches[i] end
    if hatch then fill = "url(#" .. hatch_id(hatch, fill) .. ")" end
    local point_edge = style.edgecolors and style.edgecolors[i] or edge
    local point_width = style.linewidths and style.linewidths[i] or
      style.linewidth or 1
    local point_alpha = style.alphas and style.alphas[i] or style.alpha
    local point_fill_opacity = point_alpha < 1 and
      string.format(' fill-opacity="%s"', util.fmt(point_alpha)) or ""
    local line_alpha = style.linealphas and style.linealphas[i] or
      style.linealpha
    local point_edge_alpha = line_alpha ~= nil and line_alpha or
      (style.edgealphas and style.edgealphas[i] or style.edgealpha or
        point_alpha)
    local point_stroke_opacity = point_edge_alpha < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(point_edge_alpha)) or ""
    local point_style = style.linestyles and style.linestyles[i] or
      style.linestyle
    local point_dash = ""
    if point_style == "dashed" then
      point_dash = ' stroke-dasharray="6 4"'
    elseif point_style == "dotted" then
      point_dash = ' stroke-dasharray="2 3"'
    end
    local join_style = style.linejoins and style.linejoins[i] or
      style.linejoin
    local join = join_style ~= nil and join_style ~= "miter" and
      string.format(' stroke-linejoin="%s"', join_style) or ""
    local cap_style = style.linecaps and style.linecaps[i] or style.linecap
    local cap = cap_style ~= nil and cap_style ~= "butt" and
      string.format(' stroke-linecap="%s"', cap_style) or ""
    local corner = style.corners and style.corners[i] or style.corner or 0
    local radius_attr = corner > 0 and
      string.format(' rx="%s"', util.fmt(corner)) or ""
    buf[#buf + 1] = string.format(
      '   <rect class="bar" x="%s" y="%s" width="%s" height="%s" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s%s/>',
      util.fmt(x1), util.fmt(top), util.fmt(x2 - x1), util.fmt(height),
      fill, point_edge, util.fmt(point_width), point_fill_opacity,
      point_stroke_opacity, point_dash, join, cap, radius_attr)
    if series.yerr_lower ~= nil and
        (i - 1) % (series.errorevery or 1) == 0 then
      local reference = value
      if series.bottom ~= nil then reference = series.bottom[i] + value end
      local upper_y = map_y(reference + series.yerr_upper[i])
      local lower_y = map_y(reference - series.yerr_lower[i])
      local center_x = (x1 + x2) / 2
      local error_color = series.ecolors and series.ecolors[i] or
        series.ecolor or style.color
      local error_width = series.elinewidths and series.elinewidths[i] or
        series.elinewidth or 1
      local cap = series.capsizes and series.capsizes[i] or
        series.capsize or 4
      local error_alpha = series.erroralphas and series.erroralphas[i] or
        series.erroralpha or 1
      local error_opacity = ""
      if error_alpha < 1 then
        error_opacity = string.format(' stroke-opacity="%s"',
          util.fmt(error_alpha))
      end
      local error_style = series.elinestyles and series.elinestyles[i] or
        series.elinestyle
      local error_dash = ""
      if error_style == "dashed" then
        error_dash = ' stroke-dasharray="6 4"'
      elseif error_style == "dotted" then
        error_dash = ' stroke-dasharray="2 3"'
      end
      local error_capstyle = series.errorcapstyles and
        series.errorcapstyles[i] or series.errorcapstyle or "round"
      local error_cap = string.format(' stroke-linecap="%s"', error_capstyle)
      buf[#buf + 1] = string.format(
        '   <line class="bar-error" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
        util.fmt(center_x), util.fmt(upper_y), util.fmt(center_x),
        util.fmt(lower_y), error_color, util.fmt(error_width),
        error_opacity, error_dash, error_cap)
      buf[#buf + 1] = string.format(
        '   <line class="bar-error-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(center_x - cap), util.fmt(upper_y),
        util.fmt(center_x + cap), util.fmt(upper_y), error_color,
        util.fmt(error_width), error_opacity, error_cap)
      buf[#buf + 1] = string.format(
        '   <line class="bar-error-cap" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(center_x - cap), util.fmt(lower_y),
        util.fmt(center_x + cap), util.fmt(lower_y), error_color,
        util.fmt(error_width), error_opacity, error_cap)
    end
    if series.show_values then
      local center_x = (x1 + x2) / 2
      local value_y = value_y or top
      local value_color, value_size, value_offset, value_weight,
        value_alpha = bar_value_attrs(series, i)
      if series.style.valuecolors ~= nil then
        value_color = series.style.valuecolors[i]
      end
      local value_opacity = value_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(value_alpha)) or ""
      local text_y = top - value_offset
      if top > base_y then text_y = top + value_offset + value_size end
      local label = bar_value_text(series, value)
      bar_value_background(series, label, center_x, text_y, value_size,
        "middle", "bar", buf, i)
      local transform = bar_value_transform(series, center_x, text_y)
      local halo_color = series.style.valuehalocolors and
        series.style.valuehalocolors[i] or series.style.valuehalocolor
      local halo_width = series.style.valuehalowidths and
        series.style.valuehalowidths[i] or series.style.valuehalowidth or 2.5
      local halo_attr = ""
      if halo_color ~= nil and halo_width > 0 then
        local halo_alpha = series.style.valuehaloalphas and
          series.style.valuehaloalphas[i] or series.style.valuehaloalpha or 1
        local halo_opacity = halo_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(halo_alpha)) or ""
        halo_attr = string.format(
          ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
          halo_color, util.fmt(halo_width), halo_opacity)
      end
      buf[#buf + 1] = string.format(
        '   <text class="bar-value" x="%s" y="%s" font-size="%s" text-anchor="middle" fill="%s"%s%s%s%s>%s</text>',
        util.fmt(center_x), util.fmt(text_y), util.fmt(value_size),
        value_color, value_opacity, value_weight, transform, halo_attr,
        util.escape_xml(label))
    end
  end
  buf[#buf + 1] = '  </g>'
end

local ANNOTATION_ANCHORS = {
  left = "start",
  center = "middle",
  right = "end",
}

local function check_annotation_positive(value, axis, annotation)
  if value <= 0 then
    util.fail(string.format(
      "%s axis uses a log scale but annotation %q has non-positive %s value %s; " ..
      "log scales require strictly positive values",
      axis, annotation.text or "", axis, util.fmt_tick(value)), 3)
  end
end

local function render_annotation(annotation, index, map_x, map_y, xscale, yscale, buf)
  local xscale_is_log = xscale == "log"
  local yscale_is_log = yscale == "log"
  if xscale_is_log then
    check_annotation_positive(annotation.x, "x", annotation)
    if annotation.xytext ~= nil then
      check_annotation_positive(annotation.xytext[1], "x", annotation)
    end
  end
  if yscale_is_log then
    check_annotation_positive(annotation.y, "y", annotation)
    if annotation.xytext ~= nil then
      check_annotation_positive(annotation.xytext[2], "y", annotation)
    end
  end

  local target_x = map_x(annotation.x)
  local target_y = map_y(annotation.y)
  local text_x, text_y
  if annotation.xytext ~= nil then
    text_x = map_x(annotation.xytext[1])
    text_y = map_y(annotation.xytext[2])
  elseif annotation.arrow ~= nil then
    -- With no explicit text position, offset the label so the leader line is
    -- visible instead of collapsing to a zero-length segment.
    text_x, text_y = target_x + 12, target_y - 12
  else
    text_x, text_y = target_x, target_y
  end

  local color = annotation.color or TEXT_COLOR
  local fontsize = annotation.fontsize or 12
  local align = annotation.align or "left"
  local anchor = ANNOTATION_ANCHORS[align] or "start"

  buf[#buf + 1] = string.format('   <g class="annotation" data-index="%d">', index)
  if annotation.background ~= nil then
    local background = annotation.background
    local box = text.bounds(text_x, text_y, annotation.text, fontsize, anchor)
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
      util.fmt(box.x - pad), util.fmt(box.y - pad),
      util.fmt(box.width + 2 * pad), util.fmt(box.height + 2 * pad),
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
        util.fmt(text_x), util.fmt(text_y), util.fmt(tip_x), util.fmt(tip_y),
        arrow.color or color, util.fmt(arrow.linewidth or 1.5),
        arrow.capstyle or "round", dash, opacity)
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
  local halo_attr = ""
  if annotation.halocolor ~= nil and (annotation.halowidth or 2.5) > 0 then
    local halo_opacity = (annotation.haloalpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(annotation.haloalpha)) or ""
    halo_attr = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      annotation.halocolor, util.fmt(annotation.halowidth or 2.5), halo_opacity)
  end
  buf[#buf + 1] = string.format(
    '    <text class="annotation-text" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s" data-align="%s"%s%s%s%s%s>%s</text>',
    util.fmt(text_x), util.fmt(text_y), util.fmt(fontsize), color, anchor, align,
    rotation_attr, weight_attr, style_attr, opacity_attr, halo_attr,
    util.escape_xml(annotation.text))
  buf[#buf + 1] = '   </g>'
end

local function pie_point(cx, cy, radius, degrees)
  local radians = math.rad(degrees)
  return cx + radius * math.cos(radians), cy - radius * math.sin(radians)
end

function M.to_pie_svg(fig)
  local pie = fig._pie
  local width, height = fig.width, fig.height
  local cx, cy = width * 0.42, height / 2 + 8
  local radius = math.min(width, height) * pie.radius * 1.55
  local inner = radius * pie.inner_radius
  local buf = {}
  local function add(line) buf[#buf + 1] = line end
  add('<?xml version="1.0" encoding="UTF-8"?>')
  add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" version="1.1" data-dpi="%s" data-pie="true" data-labeldistance="%s" data-pctdistance="%s" data-labelsize="%s" data-labelcolor="%s" data-pctsize="%s" data-pctcolor="%s" data-labelweight="%s" data-pctweight="%s" data-rotatelabels="%s" data-counterclock="%s" data-alpha="%s">',
    util.fmt(width), util.fmt(height), util.fmt(width), util.fmt(height),
    util.fmt(fig.dpi), util.fmt(pie.labeldistance or 1.08),
    util.fmt(pie.pctdistance or 0.64), util.fmt(pie.labelsize or 12),
    pie.labelcolor or "#222222", util.fmt(pie.pctsize or 12),
    pie.pctcolor or "#ffffff", pie.labelweight or "normal",
    pie.pctweight or "normal",
    pie.rotatelabels and "true" or "false",
    pie.counterclock and "true" or "false",
    pie.alphas and "true" or "false"))
  add(' <desc>Generated by luaplotlib, a pure-Lua SVG plotting library.</desc>')
  add(' <rect class="background" width="' .. util.fmt(width) .. '" height="' ..
    util.fmt(height) .. '" fill="#ffffff"/>')
  if pie.hatches ~= nil or pie.shadow_hatch or pie.shadow_hatches or
      pie.labelbackgroundhatch or pie.labelbackgroundhatches or
      pie.pctbackgroundhatch or pie.pctbackgroundhatches then
    local seen = {}
    local defs_added = false
    local function add_defs_header()
      if not defs_added then
        add(' <defs>')
        defs_added = true
      end
    end
    local function add_pattern(hatch, color)
      local key = hatch .. color
      if seen[key] then return end
      seen[key] = true
      local spec = HATCH_PATTERNS[hatch]
      if not spec then return end
      add_defs_header()
      add(string.format(
        '  <pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
        hatch_id(hatch, color),
        spec.transform and (' patternTransform="' .. spec.transform .. '"') or ""))
      add('   <rect width="6" height="6" fill="' .. color ..
        '" fill-opacity="0.15"/>')
      add('   ' .. spec.body)
      add('  </pattern>')
    end
    if pie.hatches ~= nil then
      for index, hatch in ipairs(pie.hatches) do
        add_pattern(hatch, pie.slices[index].color)
      end
    end
    if pie.shadow_hatch or pie.shadow_hatches then
      for index = 1, #pie.slices do
        local hatch = pie.shadow_hatches and pie.shadow_hatches[index] or
          pie.shadow_hatch
        if hatch then
          local color = pie.shadow_colors and pie.shadow_colors[index] or
            pie.shadow_color or "#000000"
          add_pattern(hatch, color)
        end
      end
    end
    if pie.labelbackgroundhatch or pie.labelbackgroundhatches then
      for index = 1, #pie.slices do
        local hatch = pie.labelbackgroundhatches and
          pie.labelbackgroundhatches[index] or pie.labelbackgroundhatch
        local color = pie.labelbackgroundcolors and
          pie.labelbackgroundcolors[index] or pie.labelbackgroundcolor
        if hatch and color then add_pattern(hatch, color) end
      end
    end
    if pie.pctbackgroundhatch or pie.pctbackgroundhatches then
      for index = 1, #pie.slices do
        local hatch = pie.pctbackgroundhatches and
          pie.pctbackgroundhatches[index] or pie.pctbackgroundhatch
        local color = pie.pctbackgroundcolors and
          pie.pctbackgroundcolors[index] or pie.pctbackgroundcolor
        if hatch and color then add_pattern(hatch, color) end
      end
    end
    if defs_added then add(' </defs>') end
  end
  if fig._title ~= nil then
    local title_x, title_anchor = cx, "middle"
    if fig._title_loc == "left" then
      title_x, title_anchor = width * 0.05, "start"
    elseif fig._title_loc == "right" then
      title_x, title_anchor = width * 0.95, "end"
    end
    local weight = fig._title_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (fig._title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', fig._title_fontstyle) or ""
    local alpha_attr = (fig._title_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fig._title_alpha)) or ""
    local title_halo = ""
    if fig._title_halocolor ~= nil and (fig._title_halowidth or 2.5) > 0 then
      local halo_opacity = (fig._title_haloalpha or 1) < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(fig._title_haloalpha)) or ""
      title_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        fig._title_halocolor, util.fmt(fig._title_halowidth or 2.5),
        halo_opacity)
    end
    if fig._title_backgroundcolor ~= nil then
      local pad = fig._title_backgroundpad or 3
      local title_size = fig._title_fontsize or 18
      local text_width = #fig._title * title_size * 0.62
      local box_left = title_x - pad
      if title_anchor == "middle" then
        box_left = title_x - text_width / 2 - pad
      elseif title_anchor == "end" then
        box_left = title_x - text_width - pad
      end
      local edge = ""
      if fig._title_backgroundedgecolor ~= nil then
        local edge_alpha = fig._title_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_dash = ""
        if fig._title_backgroundlinestyle == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._title_backgroundlinestyle == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join = fig._title_backgroundlinejoin ~= nil and
          fig._title_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._title_backgroundlinejoin) or ""
        local bg_cap = fig._title_backgroundlinecap ~= nil and
          fig._title_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._title_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._title_backgroundedgecolor,
          util.fmt(fig._title_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local bg_fill = fig._title_backgroundcolor
      if fig._title_backgroundhatch then
        bg_fill = "url(#" .. hatch_id(fig._title_backgroundhatch, bg_fill) .. ")"
      end
      add(string.format(' <rect class="title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(box_left), util.fmt(28 - title_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(title_size + 2 * pad),
        util.fmt(fig._title_backgroundcorner or 3),
        bg_fill,
        util.fmt(fig._title_backgroundalpha or 0.9), edge))
    end
    add(string.format(' <text class="title" x="%s" y="28" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s>%s</text>',
      util.fmt(title_x), util.fmt(fig._title_fontsize or 18),
      fig._title_color or "#222222", title_anchor, weight_attr, style_attr,
      alpha_attr, title_halo, util.escape_xml(fig._title)))
  end
  add(' <g class="pie" font-family="Helvetica, Arial, sans-serif">')
  for index, slice in ipairs(pie.slices) do
    local sweep = math.abs(slice.end_angle - slice.start_angle)
    if sweep > 0 then
      local middle = (slice.start_angle + slice.end_angle) / 2
      local arc_sweep = slice.end_angle < slice.start_angle and 1 or 0
      local offset = radius * (slice.explode or 0)
      local slice_cx, slice_cy = pie_point(cx, cy, offset, middle)
      local x1, y1 = pie_point(slice_cx, slice_cy, radius, slice.start_angle)
      local x2, y2 = pie_point(slice_cx, slice_cy, radius, slice.end_angle)
      local large = sweep > 180 and 1 or 0
      local slice_alpha = pie.alphas and pie.alphas[index] or 1
      local opacity = ""
      if slice_alpha < 1 then
        opacity = string.format(' fill-opacity="%s"',
          util.fmt(slice_alpha))
      end
      local slice_edge = pie.edgecolors and pie.edgecolors[index] or
        pie.edgecolor or "#ffffff"
      local slice_width = pie.linewidths and pie.linewidths[index] or
        pie.linewidth or 1.5
      local slice_fill = slice.color
      if pie.hatches ~= nil then
        slice_fill = "url(#" .. hatch_id(pie.hatches[index], slice.color) .. ")"
      end
      local shadow_on = pie.shadow
      if pie.shadows ~= nil then shadow_on = pie.shadows[index] end
      if shadow_on then
        local dx, dy = pie.shadow_dx or 4, pie.shadow_dy or 4
        if pie.shadow_offsets and pie.shadow_offsets[index] then
          dx = pie.shadow_offsets[index][1]
          dy = pie.shadow_offsets[index][2]
        end
        local shadow_fill = pie.shadow_colors and pie.shadow_colors[index] or
          pie.shadow_color or "#000000"
        local shadow_hatch = pie.shadow_hatches and
          pie.shadow_hatches[index] or pie.shadow_hatch
        if shadow_hatch then
          shadow_fill = "url(#" .. hatch_id(shadow_hatch, shadow_fill) .. ")"
        end
        local shadow_opacity = pie.shadow_alphas and pie.shadow_alphas[index] or
          pie.shadow_alpha or 0.18
        local shadow_stroke = ""
        local shadow_edge = pie.shadow_edgecolors and
          pie.shadow_edgecolors[index] or pie.shadow_edgecolor
        local shadow_width = pie.shadow_edgewidths and
          pie.shadow_edgewidths[index] or pie.shadow_edgewidth or 0
        if shadow_edge ~= nil and shadow_width > 0 then
          local shadow_edge_alpha = pie.shadow_edgealphas and
            pie.shadow_edgealphas[index] or pie.shadow_edgealpha or 1
          local shadow_edge_opacity = shadow_edge_alpha < 1 and
            string.format(' stroke-opacity="%s"',
              util.fmt(shadow_edge_alpha)) or ""
          local shadow_join_style = pie.shadow_linejoins and
            pie.shadow_linejoins[index] or pie.shadow_linejoin
          local shadow_join = shadow_join_style ~= nil and
            shadow_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', shadow_join_style) or ""
          local shadow_style = pie.shadow_linestyles and
            pie.shadow_linestyles[index] or pie.shadow_linestyle or "solid"
          local shadow_dash = ""
          if shadow_style == "dashed" then
            shadow_dash = ' stroke-dasharray="6 4"'
          elseif shadow_style == "dotted" then
            shadow_dash = ' stroke-dasharray="2 3"'
          end
          local shadow_cap_style = pie.shadow_linecaps and
            pie.shadow_linecaps[index] or pie.shadow_linecap
          local shadow_cap = shadow_cap_style ~= nil and
            shadow_cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', shadow_cap_style) or ""
          shadow_stroke = string.format(
            ' stroke="%s" stroke-width="%s"%s%s%s%s', shadow_edge,
            util.fmt(shadow_width), shadow_edge_opacity, shadow_join,
            shadow_dash, shadow_cap)
        end
        add(string.format('  <path class="pie-shadow" d="M %s %s L %s %s A %s %s 0 %d %d %s %s Z" fill="%s" fill-opacity="%s"%s/>',
          util.fmt(slice_cx + dx), util.fmt(slice_cy + dy),
          util.fmt(x1 + dx), util.fmt(y1 + dy), util.fmt(radius),
          util.fmt(radius), large, arc_sweep, util.fmt(x2 + dx),
          util.fmt(y2 + dy), shadow_fill, util.fmt(shadow_opacity),
          shadow_stroke))
      end
      local edge_alpha = pie.edgealphas and pie.edgealphas[index] or
        pie.edgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local slice_join_style = pie.linejoins and pie.linejoins[index] or
        pie.linejoin
      local slice_join = slice_join_style ~= nil and
        slice_join_style ~= "miter" and
        string.format(' stroke-linejoin="%s"', slice_join_style) or ""
      local slice_style = pie.linestyles and pie.linestyles[index] or
        pie.linestyle or "solid"
      local slice_dash = ""
      if slice_style == "dashed" then
        slice_dash = ' stroke-dasharray="6 4"'
      elseif slice_style == "dotted" then
        slice_dash = ' stroke-dasharray="2 3"'
      end
      local slice_cap_style = pie.linecaps and pie.linecaps[index] or
        pie.linecap
      local slice_cap = slice_cap_style ~= nil and
        slice_cap_style ~= "butt" and
        string.format(' stroke-linecap="%s"', slice_cap_style) or ""
      add(string.format('  <path class="pie-slice" data-explode="%s" d="M %s %s L %s %s A %s %s 0 %d %d %s %s Z" fill="%s" stroke="%s" stroke-width="%s"%s%s%s%s%s/>',
        util.fmt(slice.explode or 0), util.fmt(slice_cx), util.fmt(slice_cy),
        util.fmt(x1), util.fmt(y1), util.fmt(radius), util.fmt(radius),
        large, arc_sweep, util.fmt(x2), util.fmt(y2), slice_fill,
        slice_edge, util.fmt(slice_width), opacity, edge_opacity, slice_join,
        slice_dash, slice_cap))
      if pie.autopct then
        local pct_distance = pie.pctdistances and pie.pctdistances[index] or
          pie.pctdistance or 0.64
        local tx, ty = pie_point(slice_cx, slice_cy, radius * pct_distance, middle)
        local format_string = pie.autopct == true and "%.1f%%" or pie.autopct
        local ok, text = pcall(string.format, format_string, slice.percent)
        if not ok then text = string.format("%.1f%%", slice.percent) end
        local pct_weight = pie.pctweight or "normal"
        local pct_weight_attr = pct_weight ~= "normal" and
          string.format(' font-weight="%s"', pct_weight) or ""
        local pct_style = pie.pctfontstyles and pie.pctfontstyles[index] or
          pie.pctfontstyle or "normal"
        local pct_style_attr = pct_style ~= "normal" and
          string.format(' font-style="%s"', pct_style) or ""
        local pct_alpha = pie.pctalphas and pie.pctalphas[index] or
          pie.pctalpha or 1
        local pct_alpha_attr = pct_alpha < 1 and
          string.format(' fill-opacity="%s"', util.fmt(pct_alpha)) or ""
        local pct_halo_color = pie.pcthalocolors and
          pie.pcthalocolors[index] or pie.pcthalocolor
        local pct_halo_width = pie.pcthalowidths and
          pie.pcthalowidths[index] or pie.pcthalowidth or 2.5
        local pct_halo_alpha = pie.pcthaloalphas and
          pie.pcthaloalphas[index] or pie.haloalphas and
          pie.haloalphas[index] or pie.haloalpha or 1
        local pct_halo_attr = ""
        if pct_halo_color ~= nil and pct_halo_width > 0 then
          local halo_opacity = pct_halo_alpha < 1 and
            string.format(' stroke-opacity="%s"', util.fmt(pct_halo_alpha)) or ""
          pct_halo_attr = string.format(
            ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
            pct_halo_color, util.fmt(pct_halo_width), halo_opacity)
        end
        local pct_bg_color = pie.pctbackgroundcolors and
          pie.pctbackgroundcolors[index] or pie.pctbackgroundcolor
        if pct_bg_color ~= nil then
          local bgpad = pie.pctbackgroundpads and
            pie.pctbackgroundpads[index] or pie.pctbackgroundpad or 2
          local pct_size = pie.pctsizes and pie.pctsizes[index] or
            pie.pctsize or 12
          local text_width = #text * pct_size * 0.62
          local bg_edge_color = pie.pctbackgroundedgecolors and
            pie.pctbackgroundedgecolors[index] or pie.pctbackgroundedgecolor
          local bg_edge = ""
          if bg_edge_color ~= nil then
            local edge_width = pie.pctbackgroundedgewidths and
              pie.pctbackgroundedgewidths[index] or
              pie.pctbackgroundedgewidth or 1
            local edge_alpha = pie.pctbackgroundedgealphas and
              pie.pctbackgroundedgealphas[index] or
              pie.pctbackgroundedgealpha or 1
            local edge_opacity = edge_alpha < 1 and
              string.format(' stroke-opacity="%s"',
                util.fmt(edge_alpha)) or ""
            local pct_bg_style = pie.pctbackgroundlinestyles and
              pie.pctbackgroundlinestyles[index] or
              pie.pctbackgroundlinestyle
            local pct_bg_dash = ""
            if pct_bg_style == "dashed" then
              pct_bg_dash = ' stroke-dasharray="6 4"'
            elseif pct_bg_style == "dotted" then
              pct_bg_dash = ' stroke-dasharray="2 3"'
            end
            local pct_bg_join_style = pie.pctbackgroundlinejoins and
              pie.pctbackgroundlinejoins[index] or
              pie.pctbackgroundlinejoin
            local pct_bg_join = pct_bg_join_style ~= nil and
              pct_bg_join_style ~= "miter" and
              string.format(' stroke-linejoin="%s"', pct_bg_join_style) or ""
            local pct_bg_cap_style = pie.pctbackgroundlinecaps and
              pie.pctbackgroundlinecaps[index] or
              pie.pctbackgroundlinecap
            local pct_bg_cap = pct_bg_cap_style ~= nil and
              pct_bg_cap_style ~= "butt" and
              string.format(' stroke-linecap="%s"', pct_bg_cap_style) or ""
            bg_edge = string.format(
              ' stroke="%s" stroke-width="%s"%s%s%s%s',
              bg_edge_color, util.fmt(edge_width), edge_opacity,
              pct_bg_dash, pct_bg_join, pct_bg_cap)
          end
          local bg_alpha = pie.pctbackgroundalphas and
            pie.pctbackgroundalphas[index] or pie.pctbackgroundalpha or 0.9
          local bg_corner = pie.pctbackgroundcorners and
            pie.pctbackgroundcorners[index] or pie.pctbackgroundcorner or 2
          local pct_hatch = pie.pctbackgroundhatches and
            pie.pctbackgroundhatches[index] or pie.pctbackgroundhatch
          if pct_hatch then
            pct_hatch = hatch_id(pct_hatch, pct_bg_color)
            pct_bg_color = "url(#" .. pct_hatch .. ")"
          end
          add(string.format('  <rect class="pie-percent-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
            util.fmt(tx - text_width / 2 - bgpad),
            util.fmt(ty + 4 - pct_size + 2 - bgpad),
            util.fmt(text_width + 2 * bgpad), util.fmt(pct_size + 2 * bgpad),
            util.fmt(bg_corner), pct_bg_color, util.fmt(bg_alpha), bg_edge))
        end
        add(string.format('  <text class="pie-percent" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s%s%s%s>%s</text>',
          util.fmt(tx), util.fmt(ty + 4), util.fmt(pie.pctsizes and
            pie.pctsizes[index] or pie.pctsize or 12),
          pie.pctcolors and pie.pctcolors[index] or pie.pctcolor or "#ffffff",
          pct_weight_attr, pct_style_attr, pct_alpha_attr, pct_halo_attr,
          util.escape_xml(text)))
      end
      local label_distance = pie.labeldistances and pie.labeldistances[index] or
        pie.labeldistance or 1.08
      local lx, ly = pie_point(slice_cx, slice_cy, radius * label_distance, middle)
      local edge_x, edge_y = pie_point(slice_cx, slice_cy, radius, middle)
      local leader_visible = pie.leader_visible
      if pie.leader_visibles ~= nil then
        leader_visible = pie.leader_visibles[index]
      end
      if leader_visible ~= false then
        local leader_color = pie.leader_colors and
          pie.leader_colors[index] or pie.leader_color or "#777777"
        local leader_width = pie.leader_widths and
          pie.leader_widths[index] or pie.leader_width or 1
        local leader_style = pie.leader_styles and
          pie.leader_styles[index] or pie.leader_linestyle or "solid"
        local leader_dash = ""
        if leader_style == "dashed" then
          leader_dash = ' stroke-dasharray="6 4"'
        elseif leader_style == "dotted" then
          leader_dash = ' stroke-dasharray="2 3"'
        end
        local leader_alpha = pie.leader_alphas and
          pie.leader_alphas[index] or pie.leader_alpha or 1
        local leader_opacity = leader_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(leader_alpha)) or ""
        local leader_capstyle = pie.leader_capstyles and
          pie.leader_capstyles[index] or pie.leader_capstyle
        local leader_cap = leader_capstyle ~= nil and
          string.format(' stroke-linecap="%s"', leader_capstyle) or ""
        local leader_join_style = pie.leader_linejoins and
          pie.leader_linejoins[index] or pie.leader_linejoin
        local leader_join = leader_join_style ~= nil and
          leader_join_style ~= "miter" and
          string.format(' stroke-linejoin="%s"', leader_join_style) or ""
        add(string.format('  <line class="pie-label-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',
          util.fmt(edge_x), util.fmt(edge_y), util.fmt(lx), util.fmt(ly),
          leader_color, util.fmt(leader_width), leader_dash, leader_opacity,
          leader_cap, leader_join))
      end
      local anchor = math.cos(math.rad(middle)) >= 0 and "start" or "end"
      local rotation = 0
      if pie.rotatelabels then
        local normalized = middle % 360
        if normalized < 0 then normalized = normalized + 360 end
        rotation = -normalized
        if normalized > 90 and normalized < 270 then
          rotation = rotation + 180
        end
      end
      local transform = ""
      if rotation ~= 0 then
        transform = string.format(' transform="rotate(%s %s %s)"',
          util.fmt(rotation), util.fmt(lx), util.fmt(ly + 4))
      end
      local label_weight = pie.labelweights and pie.labelweights[index] or
        pie.labelweight or "normal"
      local label_weight_attr = label_weight ~= "normal" and
        string.format(' font-weight="%s"', label_weight) or ""
      local label_style = pie.labelfontstyles and
        pie.labelfontstyles[index] or pie.labelfontstyle or "normal"
      local label_style_attr = label_style ~= "normal" and
        string.format(' font-style="%s"', label_style) or ""
      local label_alpha = pie.labelalphas and pie.labelalphas[index] or
        pie.labelalpha or 1
      local label_alpha_attr = label_alpha < 1 and
        string.format(' fill-opacity="%s"', util.fmt(label_alpha)) or ""
      local label_halo_color = pie.labelhalocolors and
        pie.labelhalocolors[index] or pie.labelhalocolor
      local label_halo_width = pie.labelhalowidths and
        pie.labelhalowidths[index] or pie.labelhalowidth or 2.5
      local label_halo_alpha = pie.labelhaloalphas and
        pie.labelhaloalphas[index] or pie.haloalphas and
        pie.haloalphas[index] or pie.haloalpha or 1
      local label_halo_attr = ""
      if label_halo_color ~= nil and label_halo_width > 0 then
        local halo_opacity = label_halo_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(label_halo_alpha)) or ""
        label_halo_attr = string.format(
          ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
          label_halo_color, util.fmt(label_halo_width), halo_opacity)
      end
      local label_bg_color = pie.labelbackgroundcolors and
        pie.labelbackgroundcolors[index] or pie.labelbackgroundcolor
      if label_bg_color ~= nil then
        local bgpad = pie.labelbackgroundpads and
          pie.labelbackgroundpads[index] or pie.labelbackgroundpad or 2
        local label_size = pie.labelsizes and pie.labelsizes[index] or
          pie.labelsize or 12
        local text_width = #slice.label * label_size * 0.62
        local box_left = lx - bgpad
        if anchor == "end" then box_left = lx - text_width - bgpad end
        local bg_edge_color = pie.labelbackgroundedgecolors and
          pie.labelbackgroundedgecolors[index] or pie.labelbackgroundedgecolor
        local bg_edge = ""
        if bg_edge_color ~= nil then
          local edge_width = pie.labelbackgroundedgewidths and
            pie.labelbackgroundedgewidths[index] or
            pie.labelbackgroundedgewidth or 1
          local edge_alpha = pie.labelbackgroundedgealphas and
            pie.labelbackgroundedgealphas[index] or
            pie.labelbackgroundedgealpha or 1
          local edge_opacity = edge_alpha < 1 and
            string.format(' stroke-opacity="%s"',
              util.fmt(edge_alpha)) or ""
          local label_bg_style = pie.labelbackgroundlinestyles and
            pie.labelbackgroundlinestyles[index] or
            pie.labelbackgroundlinestyle
          local label_bg_dash = ""
          if label_bg_style == "dashed" then
            label_bg_dash = ' stroke-dasharray="6 4"'
          elseif label_bg_style == "dotted" then
            label_bg_dash = ' stroke-dasharray="2 3"'
          end
          local label_bg_join_style = pie.labelbackgroundlinejoins and
            pie.labelbackgroundlinejoins[index] or
            pie.labelbackgroundlinejoin
          local label_bg_join = label_bg_join_style ~= nil and
            label_bg_join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', label_bg_join_style) or ""
          local label_bg_cap_style = pie.labelbackgroundlinecaps and
            pie.labelbackgroundlinecaps[index] or
            pie.labelbackgroundlinecap
          local label_bg_cap = label_bg_cap_style ~= nil and
            label_bg_cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', label_bg_cap_style) or ""
          bg_edge = string.format(
            ' stroke="%s" stroke-width="%s"%s%s%s%s',
            bg_edge_color, util.fmt(edge_width), edge_opacity,
            label_bg_dash, label_bg_join, label_bg_cap)
        end
        local bg_alpha = pie.labelbackgroundalphas and
          pie.labelbackgroundalphas[index] or pie.labelbackgroundalpha or 0.9
        local bg_corner = pie.labelbackgroundcorners and
          pie.labelbackgroundcorners[index] or pie.labelbackgroundcorner or 2
        local label_hatch = pie.labelbackgroundhatches and
          pie.labelbackgroundhatches[index] or pie.labelbackgroundhatch
        if label_hatch then
          label_bg_color = "url(#" ..
            hatch_id(label_hatch, label_bg_color) .. ")"
        end
        add(string.format('  <rect class="pie-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
          util.fmt(box_left), util.fmt(ly + 4 - label_size + 2 - bgpad),
          util.fmt(text_width + 2 * bgpad), util.fmt(label_size + 2 * bgpad),
          util.fmt(bg_corner), label_bg_color, util.fmt(bg_alpha), bg_edge,
          transform))
      end
      add(string.format('  <text class="pie-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s%s>%s</text>',
        util.fmt(lx), util.fmt(ly + 4), util.fmt(pie.labelsizes and
          pie.labelsizes[index] or pie.labelsize or 12),
        pie.labelcolors and pie.labelcolors[index] or
          pie.labelcolor or "#222222",
        anchor, label_weight_attr, label_style_attr, label_alpha_attr,
        transform, label_halo_attr, util.escape_xml(slice.label)))
    end
  end
  if inner > 0 then
    add(string.format('  <circle class="pie-inner" cx="%s" cy="%s" r="%s" fill="#ffffff"/>',
      util.fmt(cx), util.fmt(cy), util.fmt(inner)))
  end
  add(' </g>')
  if pie.legend then
    local x = width - 180
    local y = 58
    add(' <g class="legend">')
    for index, slice in ipairs(pie.slices) do
      local entry_y = y + (index - 1) * 20
      add(string.format('  <rect x="%s" y="%s" width="12" height="12" fill="%s"/>',
        util.fmt(x), util.fmt(entry_y - 10), slice.color))
      add(string.format('  <text x="%s" y="%s" font-size="12" fill="#222222">%s (%.1f%%)</text>',
        util.fmt(x + 18), util.fmt(entry_y), util.escape_xml(slice.label),
        slice.percent))
    end
    add(' </g>')
  end
  add('</svg>')
  return table.concat(buf, "\n") .. "\n"
end

function M.data_extents(fig, xscale, yscale)
  return data_extents(fig, xscale or "linear", yscale or "linear")
end

function M.to_svg(fig)
  if fig._pie ~= nil then return M.to_pie_svg(fig) end
  local geom = layout(fig)
  local xscale = fig._xscale or "linear"
  local yscale = fig._yscale or "linear"
  local extents = data_extents(fig, xscale, yscale)
  local twin = fig._twin
  local twiny = fig._twiny
  local twiny_extents = twiny and data_extents(twiny,
    twiny._xscale or "linear", yscale) or nil
  if twiny_extents ~= nil then
    if extents == nil then extents = twiny_extents
    else
      if twiny_extents.has_y then
        extents.has_y = true
        if extents.min_y == nil or twiny_extents.min_y < extents.min_y then
          extents.min_y = twiny_extents.min_y
        end
        if extents.max_y == nil or twiny_extents.max_y > extents.max_y then
          extents.max_y = twiny_extents.max_y
        end
      end
    end
  end
  local twin_extents = twin and data_extents(twin, xscale,
    twin._yscale or "linear") or nil
  if twin_extents ~= nil then
    if extents == nil then
      extents = twin_extents
    else
      if twin_extents.has_x then
        extents.has_x = true
        if extents.min_x == nil or twin_extents.min_x < extents.min_x then
          extents.min_x = twin_extents.min_x
        end
        if extents.max_x == nil or twin_extents.max_x > extents.max_x then
          extents.max_x = twin_extents.max_x
        end
      end
    end
  end
  local x_target, y_target = tick_count(geom.plot_width, geom.plot_height)

  local xaxis = make_axis("xlim", xscale, fig._xlim,
    extents and extents.has_x and extents.min_x or nil,
    extents and extents.has_x and extents.max_x or nil,
    x_target, extents and extents.baseline_x or false, 0, 1)
  local yaxis = make_axis("ylim", yscale, fig._ylim,
    extents and extents.has_y and extents.min_y or nil,
    extents and extents.has_y and extents.max_y or nil,
    y_target, extents and extents.baseline_y or false, 0, 1)

  if fig._aspect ~= nil then
    apply_aspect(geom, fig._aspect, xaxis.maximum - xaxis.minimum,
      yaxis.maximum - yaxis.minimum)
    x_target, y_target = tick_count(geom.plot_width, geom.plot_height)
    xaxis = make_axis("xlim", xscale, fig._xlim,
      extents and extents.has_x and extents.min_x or nil,
      extents and extents.has_x and extents.max_x or nil,
      x_target, extents and extents.baseline_x or false, 0, 1)
    yaxis = make_axis("ylim", yscale, fig._ylim,
      extents and extents.has_y and extents.min_y or nil,
      extents and extents.has_y and extents.max_y or nil,
      y_target, extents and extents.baseline_y or false, 0, 1)
  end

  local twiny_xaxis
  if twiny ~= nil then
    twiny_xaxis = make_axis("twin xlim", twiny._xscale or "linear",
      twiny._xlim,
      twiny_extents and twiny_extents.has_x and twiny_extents.min_x or nil,
      twiny_extents and twiny_extents.has_x and twiny_extents.max_x or nil,
      x_target, false, 0, 1)
  end

  local twin_yaxis
  if twin ~= nil then
    twin_yaxis = make_axis("twin ylim", twin._yscale or "linear", twin._ylim,
      twin_extents and twin_extents.has_y and twin_extents.min_y or nil,
      twin_extents and twin_extents.has_y and twin_extents.max_y or nil,
      y_target, twin_extents and twin_extents.baseline_y or false, 0, 1)
  end

  local xmin, xmax = xaxis.data_minimum, xaxis.data_maximum
  local xticks = xaxis.ticks
  local yticks = yaxis.ticks

  local categories = find_category_ticks(fig, xmin, xmax, "x")
  local function format_value(fig_value, formatter)
    if formatter ~= nil then
      local ok, text = pcall(formatter, fig_value)
      if not ok then util.fail("tick formatter failed: " .. tostring(text), 3) end
      return tostring(text)
    end
    return util.fmt_tick(fig_value)
  end
  local function format_x(fig_value)
    if fig._xdate_format ~= nil then
      local ok, text = pcall(os.date, fig._xdate_format, math.floor(fig_value))
      if not ok then util.fail("xdate formatting failed: " .. tostring(text), 3) end
      return text
    end
    return format_value(fig_value, fig._xtick_format)
  end
  local x_display = {}
  if categories then
    for _, category in ipairs(categories) do
      x_display[#x_display + 1] = {
        value = category.position,
        label = category.label,
      }
    end
  elseif fig._xticks ~= nil then
    for index, value in ipairs(fig._xticks.values) do
      x_display[#x_display + 1] = {
        value = value,
        label = fig._xticks.labels and fig._xticks.labels[index] or
          format_x(value),
      }
    end
  else
    for _, value in ipairs(xticks) do
      x_display[#x_display + 1] = {
        value = value, label = format_x(value),
      }
    end
  end
  local y_categories = find_category_ticks(fig, yaxis.data_minimum,
    yaxis.data_maximum, "y")
  local y_display = {}
  if y_categories then
    for _, category in ipairs(y_categories) do
      y_display[#y_display + 1] = {
        value = category.position,
        label = category.label,
      }
    end
  elseif fig._yticks ~= nil then
    for index, value in ipairs(fig._yticks.values) do
      y_display[#y_display + 1] = {
        value = value,
        label = fig._yticks.labels and fig._yticks.labels[index] or
          format_value(value, fig._ytick_format),
      }
    end
  else
    for _, value in ipairs(yticks) do
      y_display[#y_display + 1] = {
        value = value, label = format_value(value, fig._ytick_format),
      }
    end
  end

  local minorticks = fig._minorticks or
    { enabled = false, axis = "both", subdivisions = 5 }
  local minor_axis = minorticks.axis or "both"
  local minor_subdivisions = minorticks.subdivisions or 5
  local grid_minor = fig._grid and fig._grid_opts and
    fig._grid_opts.minor == true
  local x_minor, y_minor = {}, {}
  if minorticks.enabled or grid_minor then
    if not categories then
      local major_x = {}
      for _, tick in ipairs(x_display) do
        major_x[#major_x + 1] = tick.value
      end
      x_minor = ticks.generate_minor(xmin, xmax, major_x, xscale,
        minor_subdivisions)
    end
    if not y_categories then
      local major_y = {}
      for _, tick in ipairs(y_display) do
        major_y[#major_y + 1] = tick.value
      end
      y_minor = ticks.generate_minor(yaxis.data_minimum, yaxis.data_maximum,
        major_y, yscale, minor_subdivisions)
    end
  end

  local twin_y_display = {}
  if twin_yaxis ~= nil then
    for _, value in ipairs(twin_yaxis.ticks) do
      twin_y_display[#twin_y_display + 1] = {
        value = value, label = format_value(value, twin._ytick_format),
      }
    end
  end

  local function map_x(value)
    -- Bar edges derived from a positive position can cross zero. Clamp that
    -- geometry to the left edge of a log plot instead of taking log10(<= 0).
    if xscale == "log" and value <= 0 then
      return geom.left
    end
    local transformed = xaxis.to_axis(value)
    return geom.left +
      (transformed - xaxis.minimum) / (xaxis.maximum - xaxis.minimum) * geom.plot_width
  end

  local function map_x2(value)
    if (twiny._xscale or "linear") == "log" and value <= 0 then
      return geom.left
    end
    local transformed = twiny_xaxis.to_axis(value)
    return geom.left + (transformed - twiny_xaxis.minimum) /
      (twiny_xaxis.maximum - twiny_xaxis.minimum) * geom.plot_width
  end

  local function map_y(value)
    local transformed = yaxis.to_axis(value)
    return geom.bottom -
      (transformed - yaxis.minimum) / (yaxis.maximum - yaxis.minimum) * geom.plot_height
  end

  local function map_y2(value)
    local transformed = twin_yaxis.to_axis(value)
    return geom.bottom -
      (transformed - twin_yaxis.minimum) /
      (twin_yaxis.maximum - twin_yaxis.minimum) * geom.plot_height
  end

  -- A log y axis has no zero baseline; bars and histogram bins grow from the
  -- bottom of the visible plot area instead.
  local y_baseline = geom.bottom
  if yscale ~= "log" then
    y_baseline = map_y(0)
  end
  local x_baseline = geom.left
  if xscale ~= "log" then
    x_baseline = map_x(0)
  end

  local buf = {}
  local function add(line)
    buf[#buf + 1] = line
  end
  local function printf(format, ...)
    buf[#buf + 1] = string.format(format, ...)
  end

  local clip_id = "luaplotlib-plot-clip-" .. tostring(fig):gsub("%W", "")
  local aspect_metadata = ""
  if fig._aspect ~= nil then
    aspect_metadata = string.format(
      ' data-aspect="%s" data-plot-width="%s" data-plot-height="%s"',
      fig._aspect == 1 and "equal" or util.fmt(fig._aspect),
      util.fmt(geom.plot_width), util.fmt(geom.plot_height))
  end
  local labelpad_metadata = ""
  if (fig._xlabel_pad or 0) > 0 or (fig._ylabel_pad or 0) > 0 then
    labelpad_metadata = string.format(
      ' data-xlabel-pad="%s" data-ylabel-pad="%s"',
      util.fmt(fig._xlabel_pad or 0), util.fmt(fig._ylabel_pad or 0))
  end
  local tickstyle_metadata = ""
  if (fig._ticklabelsize or 11) ~= 11 or
      (fig._ticklabelcolor or "#222222") ~= "#222222" or
      (fig._ticklabelweight or "normal") ~= "normal" then
    tickstyle_metadata = string.format(
      ' data-ticklabelsize="%s" data-ticklabelcolor="%s" data-ticklabelweight="%s"',
      util.fmt(fig._ticklabelsize or 11),
      util.escape_xml(fig._ticklabelcolor or "#222222"),
      fig._ticklabelweight or "normal")
  end

  add('<?xml version="1.0" encoding="UTF-8"?>')
  printf('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" version="1.1" role="img" aria-label="%s" data-dpi="%s" data-xscale="%s" data-yscale="%s" data-minorticks="%s" data-minor-subdivisions="%d" data-minor-grid="%s"%s>',
    util.fmt(fig.width), util.fmt(fig.height),
    util.fmt(fig.width), util.fmt(fig.height),
    util.escape_xml(fig._aria_label or fig._title or "luaplotlib figure"),
    util.fmt(fig.dpi), util.escape_xml(xscale), util.escape_xml(yscale),
    minorticks.enabled and minor_axis or "none", minor_subdivisions,
    grid_minor and "true" or "false",
    aspect_metadata .. labelpad_metadata .. tickstyle_metadata ..
    ((fig._grid and fig._grid_opts and fig._grid_opts.zorder == "front") and
      ' data-grid-zorder="front"' or ""))
  add(' <title>' .. util.escape_xml(fig._title or "luaplotlib figure") .. '</title>')
  add(' <desc>Generated by luaplotlib, a pure-Lua SVG plotting library.</desc>')
  printf(' <rect class="background" x="0" y="0" width="%s" height="%s" fill="%s"/>',
    util.fmt(fig.width), util.fmt(fig.height), fig._facecolor or "#ffffff")
  add(' <defs>')
  printf('  <clipPath id="%s"><rect x="%s" y="%s" width="%s" height="%s"/></clipPath>',
    clip_id, util.fmt(geom.left), util.fmt(geom.top),
    util.fmt(geom.plot_width), util.fmt(geom.plot_height))
  local hatch_markup = hatch_defs(fig)
  if hatch_markup ~= "" then add(hatch_markup) end
  add(' </defs>')
  add(' <g class="figure" font-family="' .. FONT_FAMILY .. '" font-size="12" fill="' .. TEXT_COLOR .. '">')

  local function draw_grid()
    if not fig._grid then return end
    local grid_opts = fig._grid_opts or {}
    local major, minor = grid.styles(grid_opts)
    local function dash_for(style)
      if style.linestyle == "dashed" then return ' stroke-dasharray="6 4"' end
      if style.linestyle == "dotted" then return ' stroke-dasharray="2 3"' end
      return ""
    end
    local function opacity_for(style)
      if style.alpha < 1 then
        return ' stroke-opacity="' .. util.fmt(style.alpha) .. '"'
      end
      return ""
    end
    local function axis_attrs(axis)
      local attrs = ""
      if grid_opts[axis .. "color"] ~= nil then
        attrs = attrs .. ' stroke="' .. grid_opts[axis .. "color"] .. '"'
      end
      if grid_opts[axis .. "alpha"] ~= nil then
        attrs = attrs .. ' stroke-opacity="' ..
          util.fmt(grid_opts[axis .. "alpha"]) .. '"'
      end
      return attrs
    end
    local function minor_axis_attrs(axis)
      local attrs = ""
      local color = grid_opts["minor_" .. axis .. "color"] or
        grid_opts[axis .. "color"]
      if color ~= nil then
        attrs = attrs .. ' stroke="' .. color .. '"'
      end
      local alpha = grid_opts["minor_" .. axis .. "alpha"] or
        grid_opts[axis .. "alpha"]
      if alpha ~= nil then
        attrs = attrs .. ' stroke-opacity="' .. util.fmt(alpha) .. '"'
      end
      return attrs
    end
    local cap_attr = grid_opts.capstyle ~= nil and
      (' stroke-linecap="' .. grid_opts.capstyle .. '"') or ""
    local minor_cap_value = grid_opts.minor_capstyle or grid_opts.capstyle
    local minor_cap_attr = minor_cap_value ~= nil and
      (' stroke-linecap="' .. minor_cap_value .. '"') or ""
    add('  <g class="grid" stroke="' .. major.color ..
      '" stroke-width="' .. util.fmt(major.linewidth) .. '"' ..
      dash_for(major) .. opacity_for(major) .. cap_attr .. '>')
    local grid_axis = major.axis
    local x_attrs, y_attrs = axis_attrs("x"), axis_attrs("y")
    local minor_x_attrs = minor_axis_attrs("x")
    local minor_y_attrs = minor_axis_attrs("y")
    if grid_axis ~= "y" then
      for _, tick in ipairs(x_display) do
        local x = map_x(tick.value)
        printf('   <line x1="%s" y1="%s" x2="%s" y2="%s"%s/>',
          util.fmt(x), util.fmt(geom.top), util.fmt(x), util.fmt(geom.bottom),
          x_attrs)
      end
    end
    if grid_axis ~= "x" then
      for _, tick in ipairs(y_display) do
        local y = map_y(tick.value)
        printf('   <line x1="%s" y1="%s" x2="%s" y2="%s"%s/>',
          util.fmt(geom.left), util.fmt(y), util.fmt(geom.right), util.fmt(y),
          y_attrs)
      end
    end
    add('  </g>')
    if grid_opts.minor then
      add('  <g class="grid-minor" stroke="' .. minor.color ..
        '" stroke-width="' .. util.fmt(minor.linewidth) .. '"' ..
        dash_for(minor) .. opacity_for(minor) .. minor_cap_attr .. '>')
      if grid_axis ~= "y" then
        for _, value in ipairs(x_minor) do
          local x = map_x(value)
          printf('   <line class="minor-grid-line" x1="%s" y1="%s" x2="%s" y2="%s"%s/>',
            util.fmt(x), util.fmt(geom.top), util.fmt(x),
            util.fmt(geom.bottom), minor_x_attrs)
        end
      end
      if grid_axis ~= "x" then
        for _, value in ipairs(y_minor) do
          local y = map_y(value)
          printf('   <line class="minor-grid-line" x1="%s" y1="%s" x2="%s" y2="%s"%s/>',
            util.fmt(geom.left), util.fmt(y), util.fmt(geom.right),
            util.fmt(y), minor_y_attrs)
        end
      end
      add('  </g>')
    end
  end
  local grid_zorder = fig._grid and fig._grid_opts and
    (fig._grid_opts.zorder or "back") or "back"
  if grid_zorder ~= "front" then draw_grid() end
  add('  <g class="series-layer" clip-path="url(#' .. clip_id .. ')">')
  for _, series in ipairs(fig._series) do
    if series.kind == "image" then
      render_image(series, map_x, map_y, buf)
    elseif series.kind == "axhspan" or series.kind == "axvspan" then
      render_span(series, map_x, map_y, geom, buf)
    elseif series.kind == "axline" then
      render_axline(series, map_x, map_y, geom, buf)
    elseif series.kind == "axhline" or series.kind == "axvline" then
      render_reference(series, map_x, map_y, geom, buf)
    elseif series.kind == "line" then
      render_line(series, map_x, map_y, buf)
    elseif series.kind == "scatter" then
      render_scatter(series, map_x, map_y, buf)
    elseif series.kind == "quiver" then
      render_quiver(series, map_x, map_y, buf)
    elseif series.kind == "hist2d" then
      render_hist2d(series, map_x, map_y, buf)
    elseif series.kind == "hexbin" then
      render_hexbin(series, map_x, map_y, buf)
    elseif series.kind == "hist" then
      render_hist(series, map_x, map_y, y_baseline, x_baseline, buf)
    elseif series.kind == "bar" then
      render_bar(series, map_x, map_y, y_baseline, yscale, buf)
    elseif series.kind == "fill" then
      render_fill(series, map_x, map_y, buf)
    elseif series.kind == "fillx" then
      render_fillx(series, map_x, map_y, buf)
    elseif series.kind == "eventplot" then
      local style = series.style
      local horizontal = series.orientation == "horizontal"
      local label = ""
      if style.label ~= nil then
        label = string.format(' data-label="%s"', attribute(style.label))
      end
      local row_colors = series.colors
      buf[#buf + 1] = string.format(
        '  <g class="series series-eventplot" data-orientation="%s" data-rows="%d" data-colors="%s" data-eventcolors="%s" data-labels="%s" data-linestyle="%s" data-linestyles="%s"%s>',
        horizontal and "horizontal" or "vertical", #series.rows,
        row_colors ~= nil and "true" or "false",
        series.eventcolors ~= nil and "true" or "false",
        series.labels ~= nil and "true" or "false",
        style.linestyle or "solid",
        style.linestyles ~= nil and "true" or "false", label)
      local event_index = 0
      for row, events in ipairs(series.rows) do
        local row_offset = series.lineoffsets[row]
        local row_length = series.linelengths[row]
        local row_color = row_colors and row_colors[row] or style.color
        local row_width = style.linewidths and style.linewidths[row] or
          style.linewidth
        local row_alpha = style.alphas and style.alphas[row] or style.alpha
        local row_linestyle = style.linestyles and style.linestyles[row] or
          style.linestyle
        for _, value in ipairs(events) do
          event_index = event_index + 1
          local event_color = series.eventcolors and
            series.eventcolors[event_index] or row_color
          local offset = series.eventoffsets and
            series.eventoffsets[event_index] or row_offset
          local length = series.eventlengths and
            series.eventlengths[event_index] or row_length
          local half = length / 2
          local width = series.eventlinewidths and
            series.eventlinewidths[event_index] or row_width
          local alpha = series.eventalphas and
            series.eventalphas[event_index] or row_alpha
          local linestyle = series.eventlinestyles and
            series.eventlinestyles[event_index] or row_linestyle
          local opacity = alpha < 1 and
            string.format(' stroke-opacity="%s"', util.fmt(alpha)) or ""
          local dash = ""
          if linestyle == "dashed" then
            dash = ' stroke-dasharray="6 4"'
          elseif linestyle == "dotted" then
            dash = ' stroke-dasharray="1.5 3"'
          end
          local event_capstyle = series.eventcapstyles and
            series.eventcapstyles[event_index] or
            (style.capstyles and style.capstyles[row]) or style.capstyle
          local row_cap = event_capstyle ~= nil and event_capstyle ~= "butt" and
            string.format(' stroke-linecap="%s"', event_capstyle) or ""
          local line
          if horizontal then
            local y = map_y(value)
            local x1, x2 = map_x(offset - half), map_x(offset + half)
            line = string.format(
              '   <line class="event" data-row="%d" data-offset="%s" data-length="%s" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
              row, util.fmt(offset), util.fmt(length),
              util.fmt(x1), util.fmt(y), util.fmt(x2), util.fmt(y),
              event_color, util.fmt(width), dash, opacity, row_cap)
          else
            local x = map_x(value)
            local y1, y2 = map_y(offset - half), map_y(offset + half)
            line = string.format(
              '   <line class="event" data-row="%d" data-offset="%s" data-length="%s" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s/>',
              row, util.fmt(offset), util.fmt(length),
              util.fmt(x), util.fmt(y1), util.fmt(x), util.fmt(y2),
              event_color, util.fmt(width), dash, opacity, row_cap)
          end
          if linestyle ~= "none" then buf[#buf + 1] = line end
        end
      end
      buf[#buf + 1] = '  </g>'
    elseif series.kind == "step" then
      render_step(series, map_x, map_y, buf)
    elseif series.kind == "stem" then
      render_stem(series, map_x, map_y, geom, buf)
    elseif series.kind == "barh" then
      render_barh(series, map_x, map_y, map_x(0), buf)
    elseif series.kind == "broken_barh" then
      render_broken_barh(series, map_x, map_y, buf)
    elseif series.kind == "contour" then
      render_contour(series, map_x, map_y, buf)
    elseif series.kind == "violin" then
      render_violin(series, map_x, map_y, buf)
    elseif series.kind == "box" then
      render_box(series, map_x, map_y, buf)
    elseif series.kind == "errorbar" then
      render_errorbar(series, map_x, map_y, buf)
    end
  end
  add('  </g>')

  if twin ~= nil then
    add('  <g class="series-layer twin-series" clip-path="url(#' .. clip_id .. ')">')
    for _, series in ipairs(twin._series) do
      if series.kind == "line" then
        render_line(series, map_x, map_y2, buf)
      elseif series.kind == "scatter" then
        render_scatter(series, map_x, map_y2, buf)
      elseif series.kind == "errorbar" then
        render_errorbar(series, map_x, map_y2, buf)
      elseif series.kind == "bar" then
        local baseline = geom.bottom
        if (twin._yscale or "linear") ~= "log" then baseline = map_y2(0) end
        render_bar(series, map_x, map_y2, baseline, twin._yscale, buf)
      end
    end
    add('  </g>')
  end

  if twiny ~= nil then
    add('  <g class="series-layer twiny-series" clip-path="url(#' .. clip_id .. ')">')
    for _, series in ipairs(twiny._series) do
      if series.kind == "line" then
        render_line(series, map_x2, map_y, buf)
      elseif series.kind == "scatter" then
        render_scatter(series, map_x2, map_y, buf)
      elseif series.kind == "errorbar" then
        render_errorbar(series, map_x2, map_y, buf)
      end
    end
    add('  </g>')
  end

  if grid_zorder == "front" then draw_grid() end

  if #(fig._annotations or {}) > 0 then
    add('  <g class="annotation-layer" clip-path="url(#' .. clip_id .. ')">')
    for index, annotation in ipairs(fig._annotations) do
      render_annotation(annotation, index, map_x, map_y, xscale, yscale, buf)
    end
    add('  </g>')
  end

  local axes_style = fig._axes_style or {}
  local spine_color = axes_style.spinecolor or AXIS_COLOR
  local spine_width = util.fmt(axes_style.spinelinewidth or 1)
  local tick_color = axes_style.tickcolor or AXIS_COLOR
  local tick_width = util.fmt(axes_style.tickwidth or 1)
  local tick_length = axes_style.ticklength or 5
  local spine_dash = ""
  if axes_style.spinelinstyles == "dashed" then
    spine_dash = ' stroke-dasharray="6 4"'
  elseif axes_style.spinelinstyles == "dotted" then
    spine_dash = ' stroke-dasharray="2 3"'
  end
  local minor_color = axes_style.minortickcolor or tick_color
  local minor_width = util.fmt(axes_style.minortickwidth or
    axes_style.tickwidth or 1)
  local minor_length = axes_style.minorticklength or tick_length * 0.6
  local label_pad = axes_style.ticklabelpad or 0
  local spine_opacity = (axes_style.spinealpha or 1) < 1 and
    string.format(' stroke-opacity="%s"',
      util.fmt(axes_style.spinealpha)) or ""
  local spine_cap = axes_style.spinecapstyle ~= nil and
    string.format(' stroke-linecap="%s"', axes_style.spinecapstyle) or ""
  local spine_join = axes_style.spinejoinstyle ~= nil and
    string.format(' stroke-linejoin="%s"', axes_style.spinejoinstyle) or ""
  local tick_opacity = (axes_style.tickalpha or 1) < 1 and
    string.format(' stroke-opacity="%s"',
      util.fmt(axes_style.tickalpha)) or ""
  local tick_cap = axes_style.tickcapstyle ~= nil and
    string.format(' stroke-linecap="%s"', axes_style.tickcapstyle) or ""
  local minor_tick_opacity = (axes_style.minortickalpha or 1) < 1 and
    string.format(' stroke-opacity="%s"',
      util.fmt(axes_style.minortickalpha)) or ""
  local minor_tick_cap = axes_style.minortickcapstyle ~= nil and
    string.format(' stroke-linecap="%s"',
      axes_style.minortickcapstyle) or ""
  local tick_style_attr = (fig._ticklabel_fontstyle or "normal") ~= "normal" and
    string.format(' font-style="%s"', fig._ticklabel_fontstyle) or ""
  local tick_alpha_attr = (fig._ticklabel_alpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(fig._ticklabel_alpha)) or ""

  if twin ~= nil then
    add('  <g class="twin-axis">')
    printf('   <path class="spine" d="M %s %s L %s %s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(geom.right), util.fmt(geom.top), util.fmt(geom.right),
      util.fmt(geom.bottom), spine_color, spine_width, spine_dash,
      spine_opacity, spine_cap, spine_join)
    for _, tick in ipairs(twin_y_display) do
      local y = map_y2(tick.value)
      printf('   <line class="tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(geom.right), util.fmt(y),
        util.fmt(geom.right + tick_length), util.fmt(y), tick_color,
        tick_width, tick_cap, tick_opacity)
      local rotation = fig._ytick_rotation or 0
      local transform = ""
      if rotation ~= 0 then
        transform = string.format(' transform="rotate(%d %s %s)"', rotation,
          util.fmt(geom.right + tick_length + 4 + label_pad), util.fmt(y + 4))
      end
      printf('   <text class="tick-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="start"%s%s%s%s>%s</text>',
        util.fmt(geom.right + tick_length + 4 + label_pad), util.fmt(y + 4),
        util.fmt(fig._ticklabelsize or 11), fig._ticklabelcolor or TEXT_COLOR,
        transform, tick_weight_attr, tick_style_attr, tick_alpha_attr,
        util.escape_xml(tick.label))
    end
    if twin._ylabel ~= nil then
      local center_y = geom.top + geom.plot_height / 2
      local x = geom.width - 14
      printf('   <text class="ylabel" x="%s" y="%s" font-size="13" fill="%s" text-anchor="middle" transform="rotate(90 %s %s)">%s</text>',
        util.fmt(x), util.fmt(center_y), TEXT_COLOR, util.fmt(x),
        util.fmt(center_y), util.escape_xml(twin._ylabel))
    end
    add('  </g>')
  end

  local tick_weight_attr = ""
  if (fig._ticklabelweight or "normal") ~= "normal" then
    tick_weight_attr = string.format(' font-weight="%s"',
      fig._ticklabelweight)
  end

  if twiny ~= nil then
    add('  <g class="twiny-axis">')
    printf('   <path class="spine" d="M %s %s L %s %s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
      util.fmt(geom.left), util.fmt(geom.top), util.fmt(geom.right),
      util.fmt(geom.top), spine_color, spine_width, spine_dash,
      spine_opacity, spine_cap, spine_join)
    for _, value in ipairs(twiny_xaxis.ticks) do
      local x = map_x2(value)
      printf('   <line class="tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(x), util.fmt(geom.top), util.fmt(x),
        util.fmt(geom.top - tick_length), tick_color, tick_width,
        tick_cap, tick_opacity)
      local label = format_value(value, twiny._xtick_format)
      printf('   <text class="tick-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s%s%s>%s</text>',
        util.fmt(x), util.fmt(geom.top - tick_length - 4 - label_pad),
        util.fmt(fig._ticklabelsize or 11), fig._ticklabelcolor or TEXT_COLOR,
        tick_weight_attr, tick_style_attr, tick_alpha_attr,
        util.escape_xml(label))
    end
    if twiny._xlabel ~= nil then
      printf('   <text class="xlabel" x="%s" y="%s" font-size="13" fill="%s" text-anchor="middle">%s</text>',
        util.fmt(geom.left + geom.plot_width / 2), util.fmt(14),
        TEXT_COLOR, util.escape_xml(twiny._xlabel))
    end
    add('  </g>')
  end

  add('  <g class="axes">')
  printf('   <path class="spine" d="M %s %s L %s %s L %s %s" fill="none" stroke="%s" stroke-width="%s"%s%s%s%s/>',
    util.fmt(geom.left), util.fmt(geom.top), util.fmt(geom.left),
    util.fmt(geom.bottom), util.fmt(geom.right), util.fmt(geom.bottom),
    spine_color, spine_width, spine_dash, spine_opacity, spine_cap,
    spine_join)

  add('   <g class="ticks x-ticks">')
  local tick_halo_attr = ""
  if fig._ticklabel_halocolor ~= nil and
      (fig._ticklabel_halowidth or 2.5) > 0 then
    local opacity = (fig._ticklabel_haloalpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(fig._ticklabel_haloalpha)) or ""
    tick_halo_attr = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      fig._ticklabel_halocolor, util.fmt(fig._ticklabel_halowidth or 2.5),
      opacity)
  end
  for _, tick in ipairs(x_display) do
    local x = map_x(tick.value)
    printf('    <line class="tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
      util.fmt(x), util.fmt(geom.bottom), util.fmt(x),
      util.fmt(geom.bottom + tick_length), tick_color, tick_width,
      tick_cap, tick_opacity)
    local rotation = fig._xtick_rotation or 0
    local transform = ""
    local anchor = "middle"
    if rotation ~= 0 then
      transform = string.format(' transform="rotate(%d %s %s)"', rotation,
        util.fmt(x), util.fmt(geom.bottom + tick_length + 14 + label_pad))
      anchor = rotation > 0 and "end" or "start"
    end
    if fig._ticklabel_backgroundcolor ~= nil then
      local bgpad = fig._ticklabel_backgroundpad or 2
      local tick_size = fig._ticklabelsize or 11
      local text_width = #tick.label * tick_size * 0.62
      local box_left = x - bgpad
      if anchor == "middle" then
        box_left = x - text_width / 2 - bgpad
      elseif anchor == "end" then
        box_left = x - text_width - bgpad
      end
      local bg_edge = ""
      if fig._ticklabel_backgroundedgecolor ~= nil then
        local edge_alpha = fig._ticklabel_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local tick_bg_dash = ""
        if fig._ticklabel_backgroundlinestyle == "dashed" then
          tick_bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._ticklabel_backgroundlinestyle == "dotted" then
          tick_bg_dash = ' stroke-dasharray="2 3"'
        end
        local tick_bg_join = fig._ticklabel_backgroundlinejoin ~= nil and
          fig._ticklabel_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._ticklabel_backgroundlinejoin) or ""
        local tick_bg_cap = fig._ticklabel_backgroundlinecap ~= nil and
          fig._ticklabel_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._ticklabel_backgroundlinecap) or ""
        bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._ticklabel_backgroundedgecolor,
          util.fmt(fig._ticklabel_backgroundedgewidth or 1), edge_opacity,
          tick_bg_dash, tick_bg_join, tick_bg_cap)
      end
      printf('    <rect class="tick-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
        util.fmt(box_left),
        util.fmt(geom.bottom + tick_length + 14 + label_pad - tick_size + 2 - bgpad),
        util.fmt(text_width + 2 * bgpad), util.fmt(tick_size + 2 * bgpad),
        util.fmt(fig._ticklabel_backgroundcorner or 2),
        fig._ticklabel_backgroundcolor,
        util.fmt(fig._ticklabel_backgroundalpha or 0.9), bg_edge, transform)
    end
    printf('    <text class="tick-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s%s>%s</text>',
      util.fmt(x), util.fmt(geom.bottom + tick_length + 14 + label_pad),
      util.fmt(fig._ticklabelsize or 11), fig._ticklabelcolor or TEXT_COLOR,
      anchor, transform, tick_weight_attr, tick_style_attr, tick_alpha_attr,
      tick_halo_attr, util.escape_xml(tick.label))
  end
  if minorticks.enabled and minor_axis ~= "y" then
    for _, value in ipairs(x_minor) do
      local x = map_x(value)
      printf('    <line class="minor-tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(x), util.fmt(geom.bottom), util.fmt(x),
        util.fmt(geom.bottom + minor_length), minor_color, minor_width,
        minor_tick_cap, minor_tick_opacity)
    end
  end
  add('   </g>')

  add('   <g class="ticks y-ticks">')
  for _, tick in ipairs(y_display) do
    local y = map_y(tick.value)
    printf('    <line class="tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
      util.fmt(geom.left - tick_length), util.fmt(y), util.fmt(geom.left),
      util.fmt(y), tick_color, tick_width, tick_cap, tick_opacity)
    local rotation = fig._ytick_rotation or 0
    local transform = ""
    if rotation ~= 0 then
      transform = string.format(' transform="rotate(%d %s %s)"', rotation,
        util.fmt(geom.left - tick_length - 4 - label_pad), util.fmt(y + 4))
    end
    if fig._ticklabel_backgroundcolor ~= nil then
      local bgpad = fig._ticklabel_backgroundpad or 2
      local tick_size = fig._ticklabelsize or 11
      local text_width = #tick.label * tick_size * 0.62
      local bg_edge = ""
      if fig._ticklabel_backgroundedgecolor ~= nil then
        local edge_alpha = fig._ticklabel_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local tick_bg_dash = ""
        if fig._ticklabel_backgroundlinestyle == "dashed" then
          tick_bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._ticklabel_backgroundlinestyle == "dotted" then
          tick_bg_dash = ' stroke-dasharray="2 3"'
        end
        local tick_bg_join = fig._ticklabel_backgroundlinejoin ~= nil and
          fig._ticklabel_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._ticklabel_backgroundlinejoin) or ""
        local tick_bg_cap = fig._ticklabel_backgroundlinecap ~= nil and
          fig._ticklabel_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._ticklabel_backgroundlinecap) or ""
        bg_edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._ticklabel_backgroundedgecolor,
          util.fmt(fig._ticklabel_backgroundedgewidth or 1), edge_opacity,
          tick_bg_dash, tick_bg_join, tick_bg_cap)
      end
      printf('    <rect class="tick-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s%s/>',
        util.fmt(geom.left - tick_length - 4 - label_pad - text_width - bgpad),
        util.fmt(y + 4 - tick_size + 2 - bgpad),
        util.fmt(text_width + 2 * bgpad), util.fmt(tick_size + 2 * bgpad),
        util.fmt(fig._ticklabel_backgroundcorner or 2),
        fig._ticklabel_backgroundcolor,
        util.fmt(fig._ticklabel_backgroundalpha or 0.9), bg_edge, transform)
    end
    printf('    <text class="tick-label" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="end"%s%s%s%s%s>%s</text>',
      util.fmt(geom.left - tick_length - 4 - label_pad), util.fmt(y + 4),
      util.fmt(fig._ticklabelsize or 11), fig._ticklabelcolor or TEXT_COLOR,
      transform, tick_weight_attr, tick_style_attr, tick_alpha_attr,
      tick_halo_attr, util.escape_xml(tick.label))
  end
  if minorticks.enabled and minor_axis ~= "x" then
    for _, value in ipairs(y_minor) do
      local y = map_y(value)
      printf('    <line class="minor-tick-mark" x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s/>',
        util.fmt(geom.left - minor_length), util.fmt(y),
        util.fmt(geom.left), util.fmt(y), minor_color, minor_width,
        minor_tick_cap, minor_tick_opacity)
    end
  end
  add('   </g>')

  if fig._xlabel ~= nil then
    local weight = fig._xlabel_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (fig._xlabel_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', fig._xlabel_fontstyle) or ""
    local alpha_attr = (fig._xlabel_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fig._xlabel_alpha)) or ""
    local label_halo = ""
    if fig._xlabel_halocolor ~= nil and (fig._xlabel_halowidth or 2.5) > 0 then
      local halo_opacity = (fig._xlabel_haloalpha or 1) < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(fig._xlabel_haloalpha)) or ""
      label_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        fig._xlabel_halocolor, util.fmt(fig._xlabel_halowidth or 2.5),
        halo_opacity)
    end
    if fig._xlabel_backgroundcolor ~= nil then
      local pad = fig._xlabel_backgroundpad or 2
      local label_size = fig._xlabel_fontsize or 13
      local text_width = #fig._xlabel * label_size * 0.62
      local edge = ""
      if fig._xlabel_backgroundedgecolor ~= nil then
        local edge_alpha = fig._xlabel_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_dash = ""
        if fig._xlabel_backgroundlinestyle == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._xlabel_backgroundlinestyle == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join = fig._xlabel_backgroundlinejoin ~= nil and
          fig._xlabel_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._xlabel_backgroundlinejoin) or ""
        local bg_cap = fig._xlabel_backgroundlinecap ~= nil and
          fig._xlabel_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._xlabel_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._xlabel_backgroundedgecolor,
          util.fmt(fig._xlabel_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local bg_fill = fig._xlabel_backgroundcolor
      if fig._xlabel_backgroundhatch then
        bg_fill = "url(#" .. hatch_id(fig._xlabel_backgroundhatch, bg_fill) .. ")"
      end
      printf('   <rect class="xlabel-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(geom.left + geom.plot_width / 2 - text_width / 2 - pad),
        util.fmt(geom.height - 14 - label_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(label_size + 2 * pad),
        util.fmt(fig._xlabel_backgroundcorner or 2),
        bg_fill,
        util.fmt(fig._xlabel_backgroundalpha or 0.9), edge)
    end
    printf('   <text class="xlabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s%s%s%s>%s</text>',
      util.fmt(geom.left + geom.plot_width / 2), util.fmt(geom.height - 14),
      util.fmt(fig._xlabel_fontsize or 13),
      fig._xlabel_color or TEXT_COLOR, weight_attr, style_attr, alpha_attr,
      label_halo, util.escape_xml(fig._xlabel))
  end

  if fig._ylabel ~= nil then
    local center_y = geom.top + geom.plot_height / 2
    local x = 18
    local weight = fig._ylabel_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (fig._ylabel_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', fig._ylabel_fontstyle) or ""
    local alpha_attr = (fig._ylabel_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fig._ylabel_alpha)) or ""
    local label_halo = ""
    if fig._ylabel_halocolor ~= nil and (fig._ylabel_halowidth or 2.5) > 0 then
      local halo_opacity = (fig._ylabel_haloalpha or 1) < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(fig._ylabel_haloalpha)) or ""
      label_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        fig._ylabel_halocolor, util.fmt(fig._ylabel_halowidth or 2.5),
        halo_opacity)
    end
    if fig._ylabel_backgroundcolor ~= nil then
      local pad = fig._ylabel_backgroundpad or 2
      local label_size = fig._ylabel_fontsize or 13
      local text_width = #fig._ylabel * label_size * 0.62
      local edge = ""
      if fig._ylabel_backgroundedgecolor ~= nil then
        local edge_alpha = fig._ylabel_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_dash = ""
        if fig._ylabel_backgroundlinestyle == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._ylabel_backgroundlinestyle == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join = fig._ylabel_backgroundlinejoin ~= nil and
          fig._ylabel_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._ylabel_backgroundlinejoin) or ""
        local bg_cap = fig._ylabel_backgroundlinecap ~= nil and
          fig._ylabel_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._ylabel_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._ylabel_backgroundedgecolor,
          util.fmt(fig._ylabel_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local bg_fill = fig._ylabel_backgroundcolor
      if fig._ylabel_backgroundhatch then
        bg_fill = "url(#" .. hatch_id(fig._ylabel_backgroundhatch, bg_fill) .. ")"
      end
      printf('   <rect class="ylabel-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s" transform="rotate(-90 %s %s)"%s/>',
        util.fmt(x - text_width / 2 - pad),
        util.fmt(center_y - label_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(label_size + 2 * pad),
        util.fmt(fig._ylabel_backgroundcorner or 2),
        bg_fill,
        util.fmt(fig._ylabel_backgroundalpha or 0.9),
        util.fmt(x), util.fmt(center_y), edge)
    end
    printf('   <text class="ylabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle" transform="rotate(-90 %s %s)"%s%s%s%s>%s</text>',
      util.fmt(x), util.fmt(center_y),
      util.fmt(fig._ylabel_fontsize or 13), fig._ylabel_color or TEXT_COLOR,
      util.fmt(x), util.fmt(center_y), weight_attr, style_attr, alpha_attr,
      label_halo, util.escape_xml(fig._ylabel))
  end

  if fig._title ~= nil then
    local title_x, title_anchor = geom.left + geom.plot_width / 2, "middle"
    if fig._title_loc == "left" then
      title_x, title_anchor = geom.left, "start"
    elseif fig._title_loc == "right" then
      title_x, title_anchor = geom.right, "end"
    end
    local weight = fig._title_fontweight or "normal"
    local weight_attr = weight ~= "normal" and
      string.format(' font-weight="%s"', weight) or ""
    local style_attr = (fig._title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', fig._title_fontstyle) or ""
    local alpha_attr = (fig._title_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(fig._title_alpha)) or ""
    local title_halo = ""
    if fig._title_halocolor ~= nil and (fig._title_halowidth or 2.5) > 0 then
      local halo_opacity = (fig._title_haloalpha or 1) < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(fig._title_haloalpha)) or ""
      title_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        fig._title_halocolor, util.fmt(fig._title_halowidth or 2.5),
        halo_opacity)
    end
    local title_baseline = math.max(16, geom.top - 22)
    if fig._title_backgroundcolor ~= nil then
      local pad = fig._title_backgroundpad or 3
      local title_size = fig._title_fontsize or 18
      local text_width = #fig._title * title_size * 0.62
      local box_left = title_x - pad
      if title_anchor == "middle" then
        box_left = title_x - text_width / 2 - pad
      elseif title_anchor == "end" then
        box_left = title_x - text_width - pad
      end
      local edge = ""
      if fig._title_backgroundedgecolor ~= nil then
        local edge_alpha = fig._title_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_dash = ""
        if fig._title_backgroundlinestyle == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif fig._title_backgroundlinestyle == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join = fig._title_backgroundlinejoin ~= nil and
          fig._title_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            fig._title_backgroundlinejoin) or ""
        local bg_cap = fig._title_backgroundlinecap ~= nil and
          fig._title_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            fig._title_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          fig._title_backgroundedgecolor,
          util.fmt(fig._title_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local bg_fill = fig._title_backgroundcolor
      if fig._title_backgroundhatch then
        bg_fill = "url(#" .. hatch_id(fig._title_backgroundhatch, bg_fill) .. ")"
      end
      printf('   <rect class="title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(box_left), util.fmt(title_baseline - title_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(title_size + 2 * pad),
        util.fmt(fig._title_backgroundcorner or 3),
        bg_fill,
        util.fmt(fig._title_backgroundalpha or 0.9), edge)
    end
    printf('   <text class="title" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="%s"%s%s%s%s>%s</text>',
      util.fmt(title_x), util.fmt(title_baseline),
      util.fmt(fig._title_fontsize or 18),
      fig._title_color or TEXT_COLOR, title_anchor, weight_attr, style_attr,
      alpha_attr, title_halo, util.escape_xml(fig._title))
  end
  add('  </g>')

  for _, series in ipairs(fig._series) do
    if series.kind == "image" and fig._colorbar then
      if series.colorbar_ticks ~= nil or
          series.colorbar_tick_values ~= nil or
          (series.colorbar_label ~= nil and series.colorbar_label ~= "") then
        render_value_colorbar(series, geom, buf, "colorbar imshow-colorbar",
          nil, fig._colorbar_style)
      else
        render_colorbar(series, geom, buf, fig._colorbar_style)
      end
    elseif series.kind == "hexbin" and series.colorbar then
      render_hexbin_colorbar(series, geom, buf, fig._colorbar_style)
    elseif series.kind == "hist2d" and series.colorbar then
      local norm = series.density and "density" or "count"
      render_value_colorbar(series, geom, buf, "colorbar hist2d-colorbar",
        ' data-norm="' .. norm .. '"', fig._colorbar_style)
    elseif series.kind == "scatter" and series.colorbar then
      render_value_colorbar(series, geom, buf, "colorbar scatter-colorbar",
        ' data-norm="linear"', fig._colorbar_style)
    end
  end
  render_legend(fig, geom, buf)

  add(' </g>')
  add('</svg>')
  return table.concat(buf, "\n") .. "\n"
end

return M
