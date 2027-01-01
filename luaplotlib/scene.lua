--
-- Renderer-agnostic scene export for luaplotlib figures.
--
-- SVG remains the default backend.  This module converts a Figure into a
-- plain Lua table that another backend (LÖVR, a rasterizer, an interactive
-- canvas, ...) can render without depending on luaplotlib internals.
--
local area = require("luaplotlib.area")
local grid = require("luaplotlib.grid")
local util = require("luaplotlib.util")

local M = {}

local function copy_array(source)
  local result = {}
  for index = 1, #source do
    result[index] = source[index]
  end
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
    mediancolor = style.mediancolor,
    meanlinecolor = style.meanlinecolor,
    meanlinestyle = style.meanlinestyle,
    meanlinewidth = style.meanlinewidth,
    meanlinealpha = style.meanlinealpha,
    meanlinecap = style.meanlinecap,
    boxlinejoin = style.boxlinejoin,
    whiskerlinecap = style.whiskerlinecap,
    meanlinewidth = style.meanlinewidth,
    meanlinealpha = style.meanlinealpha,
    medianwidth = style.medianwidth,
    whiskerwidth = style.whiskerwidth,
    capwidth = style.capwidth,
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
    medianlinestyle = style.medianlinestyle,
    quartilelinestyle = style.quartilelinestyle,
    centerlinestyle = style.centerlinestyle,
    meanlinestyle = style.meanlinestyle,
    bodyalpha = style.bodyalpha,
    bodylinejoin = style.bodylinejoin,
    medianlinecap = style.medianlinecap,
    quartilelinecap = style.quartilelinecap,
    centerlinecap = style.centerlinecap,
    boxlinestyle = style.boxlinestyle,
    whiskerlinestyle = style.whiskerlinestyle,
    caplinestyle = style.caplinestyle,
    medianlinestyle = style.medianlinestyle,
    boxalpha = style.boxalpha,
    meanmarker = style.meanmarker,
    meansize = style.meansize,
    extremamarker = style.extremamarker,
    extremaedgecolor = style.extremaedgecolor,
    extremaalpha = style.extremaalpha or 1,
    meanmarkeredgecolor = style.meanmarkeredgecolor,
    meanmarkeredgewidth = style.meanmarkeredgewidth or 1,
    meanmarkeredgejoin = style.meanmarkeredgejoin,
    meanmarkeredgecap = style.meanmarkeredgecap,
    meanmarkeralpha = style.meanmarkeralpha,
    meanmarkeredgealpha = style.meanmarkeredgealpha,
    meanmarkeralpha = style.meanmarkeralpha or 1,
    meanmarkerangle = style.meanmarkerangle or 0,
    quartilecolor = style.quartilecolor,
    centercolor = style.centercolor,
    centerwidth = style.centerwidth,
    extremacolor = style.extremacolor,
    extremasize = style.extremasize,
    extremaedgewidth = style.extremaedgewidth,
    extremaedgejoin = style.extremaedgejoin,
    extremaedgecap = style.extremaedgecap,
    extremaedgealpha = style.extremaedgealpha,
    extremaedgelinestyle = style.extremaedgelinestyle,
    meancolor = style.meancolor,
    medianwidth = style.medianwidth,
    quartilewidth = style.quartilewidth,
    meanmarker = style.meanmarker,
    meansize = style.meansize,
    capstyle = style.capstyle,
    capstyles = style.capstyles and copy_array(style.capstyles) or nil,
    marker = style.marker,
    markersize = style.markersize,
    markers = style.markers and copy_array(style.markers) or nil,
    colors = style.colors and copy_array(style.colors) or nil,
    alphas = style.alphas and copy_array(style.alphas) or nil,
    edgecolors = style.edgecolors and copy_array(style.edgecolors) or nil,
    hatches = style.hatches and copy_array(style.hatches) or nil,
    edgealphas = style.edgealphas and copy_array(style.edgealphas) or nil,
    valuecolors = style.valuecolors and copy_array(style.valuecolors) or nil,
    valuehalocolor = style.valuehalocolor,
    valuehalowidth = style.valuehalowidth or 2.5,
    valuehaloalpha = style.valuehaloalpha or 1,
    valuehalocolors = style.valuehalocolors and
      copy_array(style.valuehalocolors) or nil,
    valuehalowidths = style.valuehalowidths and
      copy_array(style.valuehalowidths) or nil,
    valuehaloalphas = style.valuehaloalphas and
      copy_array(style.valuehaloalphas) or nil,
    valuebackgroundedgecolor = style.valuebackgroundedgecolor,
    valuebackgroundedgewidth = style.valuebackgroundedgewidth or 1,
    valuebackgroundedgealpha = style.valuebackgroundedgealpha or 1,
    valuebackgroundedgecolors = style.valuebackgroundedgecolors and
      copy_array(style.valuebackgroundedgecolors) or nil,
    valuebackgroundedgewidths = style.valuebackgroundedgewidths and
      copy_array(style.valuebackgroundedgewidths) or nil,
    valuebackgroundcolors = style.valuebackgroundcolors and
      copy_array(style.valuebackgroundcolors) or nil,
    valuebackgroundalphas = style.valuebackgroundalphas and
      copy_array(style.valuebackgroundalphas) or nil,
    valuebackgroundpads = style.valuebackgroundpads and
      copy_array(style.valuebackgroundpads) or nil,
    valuebackgroundcorners = style.valuebackgroundcorners and
      copy_array(style.valuebackgroundcorners) or nil,
    valuebackgroundedgealphas = style.valuebackgroundedgealphas and
      copy_array(style.valuebackgroundedgealphas) or nil,
    valuebackgroundlinestyle = style.valuebackgroundlinestyle,
    valuebackgroundlinestyles = style.valuebackgroundlinestyles and
      copy_array(style.valuebackgroundlinestyles) or nil,
    valuebackgroundlinejoin = style.valuebackgroundlinejoin,
    valuebackgroundlinejoins = style.valuebackgroundlinejoins and
      copy_array(style.valuebackgroundlinejoins) or nil,
    valuebackgroundlinecap = style.valuebackgroundlinecap,
    valuebackgroundlinecaps = style.valuebackgroundlinecaps and
      copy_array(style.valuebackgroundlinecaps) or nil,
    linewidths = style.linewidths and copy_array(style.linewidths) or nil,
    linestyles = style.linestyles and copy_array(style.linestyles) or nil,
    markerangle = style.markerangle or 0,
    markerangles = style.markerangles and copy_array(style.markerangles) or nil,
    markerhatch = style.markerhatch,
    markerhatches = style.markerhatches and
      copy_array(style.markerhatches) or nil,
    markeredgealpha = style.markeredgealpha,
    markeredgealphas = style.markeredgealphas and
      copy_array(style.markeredgealphas) or nil,
    markerfillalpha = style.markerfillalpha,
    markerfillalphas = style.markerfillalphas and
      copy_array(style.markerfillalphas) or nil,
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
    markersizes = style.markersizes and copy_array(style.markersizes) or nil,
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
    elinestyle = style.elinestyle,
    errorcapstyle = style.errorcapstyle,
    erroralpha = style.erroralpha,
    elinewidths = style.elinewidths and copy_array(style.elinewidths) or nil,
    ecolors = style.ecolors and copy_array(style.ecolors) or nil,
    hatch = style.hatch,
    hatches = style.hatches and copy_array(style.hatches) or nil,
    headhatch = style.headhatch,
    headhatches = style.headhatches and copy_array(style.headhatches) or nil,
    edgecolor = style.edgecolor,
    edgewidth = style.edgewidth,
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
    linestyle = style.linestyle,
    linejoin = style.linejoin,
    linecap = style.linecap,
    linejoins = style.linejoins and copy_array(style.linejoins) or nil,
    linecaps = style.linecaps and copy_array(style.linecaps) or nil,
    linealpha = style.linealpha,
    linealphas = style.linealphas and copy_array(style.linealphas) or nil,
    corners = style.corners and copy_array(style.corners) or nil,
    corner = style.corner,
    markevery = style.markevery and copy_array(style.markevery) or nil,
    markerfacecolor = style.markerfacecolor,
    markeredgecolor = style.markeredgecolor,
    markeredgewidth = style.markeredgewidth,
    radius = style.radius,
    width_fraction = style.width_fraction,
    capsize = style.capsize,
    capsizes = style.capsizes and copy_array(style.capsizes) or nil,
    elinewidth = style.elinewidth,
    ecolor = style.ecolor,
  }
end

local function expand(minimum, maximum)
  if minimum == maximum then
    local pad = math.abs(minimum) * 0.05
    if pad == 0 then pad = 0.5 end
    return minimum - pad, maximum + pad
  end
  local pad = (maximum - minimum) * 0.05
  return minimum - pad, maximum + pad
end

-- Log limits are padded multiplicatively so they stay strictly positive.
local function expand_log(minimum, maximum)
  local minimum_log = util.log10(minimum)
  local maximum_log = util.log10(maximum)
  local pad
  if minimum_log == maximum_log then
    pad = 0.05
  else
    pad = (maximum_log - minimum_log) * 0.05
  end
  return 10 ^ (minimum_log - pad), 10 ^ (maximum_log + pad)
end

local function update_xy_range(state, series)
  for index = 1, #series.x do
    local x, y = series.x[index], series.y[index]
    if state.xmin == nil or x < state.xmin then state.xmin = x end
    if state.xmax == nil or x > state.xmax then state.xmax = x end
    if state.ymin == nil or y < state.ymin then state.ymin = y end
    if state.ymax == nil or y > state.ymax then state.ymax = y end
  end
end

local function copy_annotation(annotation)
  local copy = {
    kind = "annotation",
    text = annotation.text,
    x = annotation.x,
    y = annotation.y,
    color = annotation.color,
    fontsize = annotation.fontsize,
    fontweight = annotation.fontweight or "normal",
    fontstyle = annotation.fontstyle or "normal",
    textalpha = annotation.textalpha or 1,
    halocolor = annotation.halocolor,
    halowidth = annotation.halowidth or 2.5,
    haloalpha = annotation.haloalpha or 1,
    align = annotation.align,
    rotation = annotation.rotation or 0,
    style = {
      color = annotation.color,
      fontsize = annotation.fontsize,
      fontweight = annotation.fontweight or "normal",
      fontstyle = annotation.fontstyle or "normal",
      textalpha = annotation.textalpha or 1,
      halocolor = annotation.halocolor,
      halowidth = annotation.halowidth or 2.5,
      haloalpha = annotation.haloalpha or 1,
      align = annotation.align,
      rotation = annotation.rotation or 0,
    },
  }

  if annotation.xytext ~= nil then
    local x, y = annotation.xytext[1], annotation.xytext[2]
    -- The numeric pair keeps the shape consistent with xlim/ylim; the named
    -- fields are a convenience for backends that prefer point tables.
    copy.xytext = { x, y, x = x, y = y }
  end

  if annotation.background ~= nil then
    copy.background = {
      color = annotation.background.color,
      edgecolor = annotation.background.edgecolor,
      edgealpha = annotation.background.edgealpha or 1,
      alpha = annotation.background.alpha,
      pad = annotation.background.pad,
      radius = annotation.background.radius or 2,
      linestyle = annotation.background.linestyle or "solid",
      linewidth = annotation.background.linewidth or 1,
      linejoin = annotation.background.linejoin or "miter",
      linecap = annotation.background.linecap or "butt",
      hatch = annotation.background.hatch,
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
      headhatch = annotation.arrow.headhatch,
      headalpha = annotation.arrow.headalpha or 1,
      headfillalpha = annotation.arrow.headfillalpha or 1,
      headedgealpha = annotation.arrow.headedgealpha or 1,
      shaftalpha = annotation.arrow.shaftalpha or 1,
    }
  end

  return copy
end

function M.from_figure(figure)
  if type(figure) ~= "table" then
    error("scene.from_figure expects a Figure", 2)
  end
  if figure._polar ~= nil then
    return require("luaplotlib.polar").to_scene(figure)
  end
  local scene = {
    version = 1,
    type = "luaplotlib",
    axes_style = {
      spinecolor = (figure._axes_style or {}).spinecolor or "#333333",
      spinelinewidth = (figure._axes_style or {}).spinelinewidth or 1,
      tickcolor = (figure._axes_style or {}).tickcolor or "#333333",
      tickwidth = (figure._axes_style or {}).tickwidth or 1,
      ticklength = (figure._axes_style or {}).ticklength or 5,
      spinelinstyles = (figure._axes_style or {}).spinelinstyles or "solid",
      minortickcolor = (figure._axes_style or {}).minortickcolor,
      minortickwidth = (figure._axes_style or {}).minortickwidth,
      minorticklength = (figure._axes_style or {}).minorticklength,
      ticklabelpad = (figure._axes_style or {}).ticklabelpad or 0,
      spinealpha = (figure._axes_style or {}).spinealpha or 1,
      tickalpha = (figure._axes_style or {}).tickalpha or 1,
      minortickalpha = (figure._axes_style or {}).minortickalpha or 1,
      tickcapstyle = (figure._axes_style or {}).tickcapstyle,
      spinecapstyle = (figure._axes_style or {}).spinecapstyle,
      spinejoinstyle = (figure._axes_style or {}).spinejoinstyle,
      minortickcapstyle = (figure._axes_style or {}).minortickcapstyle,
    },
    colorbar_style = {
      width = (figure._colorbar_style or {}).width or 16,
      ticksize = (figure._colorbar_style or {}).ticksize or 10,
      tickcolor = (figure._colorbar_style or {}).tickcolor or "#222222",
      labelsize = (figure._colorbar_style or {}).labelsize or 11,
      labelcolor = (figure._colorbar_style or {}).labelcolor or "#222222",
      framecolor = (figure._colorbar_style or {}).framecolor or "#333333",
      framelinewidth = (figure._colorbar_style or {}).framelinewidth or 1,
      framealpha = (figure._colorbar_style or {}).framealpha or 1,
      ticklength = (figure._colorbar_style or {}).ticklength or 4,
      labelpad = (figure._colorbar_style or {}).labelpad or 4,
      titlepad = (figure._colorbar_style or {}).titlepad or 14,
      tickformat = (figure._colorbar_style or {}).tickformat,
      tickweight = (figure._colorbar_style or {}).tickweight or "normal",
      tickfontstyle = (figure._colorbar_style or {}).tickfontstyle or "normal",
      tickalpha = (figure._colorbar_style or {}).tickalpha or 1,
      titleweight = (figure._colorbar_style or {}).titleweight or "normal",
      titlefontstyle = (figure._colorbar_style or {}).titlefontstyle or "normal",
      titlealpha = (figure._colorbar_style or {}).titlealpha or 1,
      titlebackgroundcolor = (figure._colorbar_style or {}).titlebackgroundcolor,
      titlebackgroundhatch = (figure._colorbar_style or {}).titlebackgroundhatch,
      titlebackgroundhatch = (figure._colorbar_style or {}).titlebackgroundhatch,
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
      tickbackgroundhatch = (figure._colorbar_style or {}).tickbackgroundhatch,
      tickbackgroundhatches = (figure._colorbar_style or {}).tickbackgroundhatches and
        copy_array((figure._colorbar_style or {}).tickbackgroundhatches) or nil,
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
      framelinestyle = (figure._colorbar_style or {}).framelinestyle or "solid",
      framelinejoin = (figure._colorbar_style or {}).framelinejoin or "miter",
      framelinecap = (figure._colorbar_style or {}).framelinecap or "butt",
      framecorner = (figure._colorbar_style or {}).framecorner or 0,
      tickrotation = (figure._colorbar_style or {}).tickrotation or 0,
    },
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
    title_backgroundhatch = figure._title_backgroundhatch,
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
    xlabel = figure._xlabel,
    ylabel = figure._ylabel,
    xlabel_pad = figure._xlabel_pad or 0,
    ylabel_pad = figure._ylabel_pad or 0,
    xlabel_fontsize = figure._xlabel_fontsize or 13,
    ylabel_fontsize = figure._ylabel_fontsize or 13,
    xlabel_color = figure._xlabel_color or "#222222",
    ylabel_color = figure._ylabel_color or "#222222",
    xlabel_fontweight = figure._xlabel_fontweight or "normal",
    ylabel_fontweight = figure._ylabel_fontweight or "normal",
    xlabel_fontstyle = figure._xlabel_fontstyle or "normal",
    ylabel_fontstyle = figure._ylabel_fontstyle or "normal",
    xlabel_alpha = figure._xlabel_alpha or 1,
    ylabel_alpha = figure._ylabel_alpha or 1,
    xlabel_backgroundcolor = figure._xlabel_backgroundcolor,
    xlabel_backgroundhatch = figure._xlabel_backgroundhatch,
    xlabel_backgroundalpha = figure._xlabel_backgroundalpha or 0.9,
    xlabel_backgroundpad = figure._xlabel_backgroundpad or 2,
    xlabel_backgroundcorner = figure._xlabel_backgroundcorner or 2,
    xlabel_backgroundedgecolor = figure._xlabel_backgroundedgecolor,
    xlabel_backgroundedgewidth = figure._xlabel_backgroundedgewidth or 1,
    xlabel_backgroundedgealpha = figure._xlabel_backgroundedgealpha or 1,
    xlabel_backgroundlinestyle = figure._xlabel_backgroundlinestyle or "solid",
    xlabel_backgroundlinejoin = figure._xlabel_backgroundlinejoin or "miter",
    xlabel_backgroundlinecap = figure._xlabel_backgroundlinecap or "butt",
    xlabel_halocolor = figure._xlabel_halocolor,
    xlabel_halowidth = figure._xlabel_halowidth or 2.5,
    xlabel_haloalpha = figure._xlabel_haloalpha or 1,
    ylabel_backgroundcolor = figure._ylabel_backgroundcolor,
    ylabel_backgroundhatch = figure._ylabel_backgroundhatch,
    ylabel_backgroundalpha = figure._ylabel_backgroundalpha or 0.9,
    ylabel_backgroundpad = figure._ylabel_backgroundpad or 2,
    ylabel_backgroundcorner = figure._ylabel_backgroundcorner or 2,
    ylabel_backgroundedgecolor = figure._ylabel_backgroundedgecolor,
    ylabel_backgroundedgewidth = figure._ylabel_backgroundedgewidth or 1,
    ylabel_backgroundedgealpha = figure._ylabel_backgroundedgealpha or 1,
    ylabel_backgroundlinestyle = figure._ylabel_backgroundlinestyle or "solid",
    ylabel_backgroundlinejoin = figure._ylabel_backgroundlinejoin or "miter",
    ylabel_backgroundlinecap = figure._ylabel_backgroundlinecap or "butt",
    ylabel_halocolor = figure._ylabel_halocolor,
    ylabel_halowidth = figure._ylabel_halowidth or 2.5,
    ylabel_haloalpha = figure._ylabel_haloalpha or 1,
    xscale = figure._xscale or "linear",
    yscale = figure._yscale or "linear",
    xtick_rotation = figure._xtick_rotation or 0,
    ytick_rotation = figure._ytick_rotation or 0,
    ticklabelsize = figure._ticklabelsize or 11,
    ticklabelcolor = figure._ticklabelcolor or "#222222",
    ticklabelweight = figure._ticklabelweight or "normal",
    ticklabel_fontstyle = figure._ticklabel_fontstyle or "normal",
    ticklabel_alpha = figure._ticklabel_alpha or 1,
    ticklabel_backgroundcolor = figure._ticklabel_backgroundcolor,
    ticklabel_backgroundalpha = figure._ticklabel_backgroundalpha or 0.9,
    ticklabel_backgroundpad = figure._ticklabel_backgroundpad or 2,
    ticklabel_backgroundcorner = figure._ticklabel_backgroundcorner or 2,
    ticklabel_backgroundedgecolor = figure._ticklabel_backgroundedgecolor,
    ticklabel_backgroundedgewidth = figure._ticklabel_backgroundedgewidth or 1,
    ticklabel_backgroundedgealpha = figure._ticklabel_backgroundedgealpha or 1,
    ticklabel_backgroundlinestyle =
      figure._ticklabel_backgroundlinestyle or "solid",
    ticklabel_backgroundlinejoin =
      figure._ticklabel_backgroundlinejoin or "miter",
    ticklabel_backgroundlinecap =
      figure._ticklabel_backgroundlinecap or "butt",
    ticklabel_halocolor = figure._ticklabel_halocolor,
    ticklabel_halowidth = figure._ticklabel_halowidth or 2.5,
    ticklabel_haloalpha = figure._ticklabel_haloalpha or 1,
    minorticks = figure._minorticks and figure._minorticks.enabled or false,
    minor_tick_axis = figure._minorticks and figure._minorticks.axis or "both",
    minor_subdivisions = figure._minorticks and
      figure._minorticks.subdivisions or 5,
    minor_grid = figure._grid_opts and figure._grid_opts.minor == true or false,
    grid = figure._grid and true or false,
    legend = figure._legend_requested and true or false,
    category_ticks = nil,
    series = {},
    annotations = {},
  }

  if figure._aspect ~= nil then
    scene.aspect = figure._aspect
    scene.aspect_mode = figure._aspect == 1 and "equal" or "numeric"
    scene.aspect_adjustable = "box"
  end

  if figure._grid then
    local major, minor = grid.styles(figure._grid_opts)
    scene.grid_style = {
      color = major.color,
      linewidth = major.linewidth,
      linestyle = major.linestyle,
      alpha = major.alpha,
      axis = major.axis,
      zorder = figure._grid_opts.zorder or "back",
      xcolor = figure._grid_opts.xcolor,
      ycolor = figure._grid_opts.ycolor,
      xalpha = figure._grid_opts.xalpha,
      yalpha = figure._grid_opts.yalpha,
      capstyle = figure._grid_opts.capstyle,
    }
    if figure._grid_opts and figure._grid_opts.minor then
      scene.minor_grid_style = {
        color = minor.color,
        linewidth = minor.linewidth,
        linestyle = minor.linestyle,
        alpha = minor.alpha,
        xcolor = figure._grid_opts.minor_xcolor or figure._grid_opts.xcolor,
        ycolor = figure._grid_opts.minor_ycolor or figure._grid_opts.ycolor,
        xalpha = figure._grid_opts.minor_xalpha or figure._grid_opts.xalpha,
        yalpha = figure._grid_opts.minor_yalpha or figure._grid_opts.yalpha,
        capstyle = figure._grid_opts.minor_capstyle or
          figure._grid_opts.capstyle,
      }
    end
  end

  if figure._legend_requested then
    local opts = figure._legend_opts or {}
    scene.legend_style = {
      loc = opts.loc or "upper right",
      frame = opts.frame ~= false,
      framealpha = opts.framealpha or 0.92,
      frameedgealpha = opts.frameedgealpha or 1,
      facecolor = opts.facecolor or "#ffffff",
      framehatch = opts.framehatch,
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
      handleedgecap = opts.handleedgecap or "butt",
      handleedgecaps = opts.handleedgecaps and
        copy_array(opts.handleedgecaps) or nil,
      framelinestyle = opts.framelinestyle or "solid",
      framelinejoin = opts.framelinejoin or "miter",
      framelinecap = opts.framelinecap or "butt",
      framecorner = opts.framecorner or 3,
      title_fontstyle = opts.title_fontstyle or "normal",
      title_backgroundcolor = opts.title_backgroundcolor,
      title_backgroundhatch = opts.title_backgroundhatch,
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
      labelbackgroundhatch = opts.labelbackgroundhatch,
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
      labelbackgroundlinejoin = opts.labelbackgroundlinejoin or "miter",
      labelbackgroundlinejoins = opts.labelbackgroundlinejoins and
        copy_array(opts.labelbackgroundlinejoins) or nil,
      labelbackgroundlinestyle = opts.labelbackgroundlinestyle or "solid",
      labelbackgroundlinestyles = opts.labelbackgroundlinestyles and
        copy_array(opts.labelbackgroundlinestyles) or nil,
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
      ncol = opts.ncol or 1,
      title = opts.title,
    }
  end

  if figure._pie ~= nil then
    scene.pie = {
      radius = figure._pie.radius,
      inner_radius = figure._pie.inner_radius,
      shadow = figure._pie.shadow and true or false,
      shadows = figure._pie.shadows and copy_array(figure._pie.shadows) or nil,
      shadow_color = figure._pie.shadow_color or "#000000",
      shadow_alpha = figure._pie.shadow_alpha or 0.18,
      shadow_dx = figure._pie.shadow_dx or 4,
      shadow_dy = figure._pie.shadow_dy or 4,
      shadow_colors = figure._pie.shadow_colors and
        copy_array(figure._pie.shadow_colors) or nil,
      shadow_alphas = figure._pie.shadow_alphas and
        copy_array(figure._pie.shadow_alphas) or nil,
      shadow_hatch = figure._pie.shadow_hatch,
      shadow_hatches = figure._pie.shadow_hatches and
        copy_array(figure._pie.shadow_hatches) or nil,
      shadow_offsets = figure._pie.shadow_offsets and
        copy_array(figure._pie.shadow_offsets) or nil,
      shadow_edgecolor = figure._pie.shadow_edgecolor,
      shadow_edgewidth = figure._pie.shadow_edgewidth or 0,
      shadow_edgealpha = figure._pie.shadow_edgealpha or 1,
      shadow_linejoin = figure._pie.shadow_linejoin or "miter",
      shadow_linejoins = figure._pie.shadow_linejoins and
        copy_array(figure._pie.shadow_linejoins) or nil,
      shadow_linecap = figure._pie.shadow_linecap or "butt",
      shadow_linecaps = figure._pie.shadow_linecaps and
        copy_array(figure._pie.shadow_linecaps) or nil,
      shadow_linestyle = figure._pie.shadow_linestyle or "solid",
      shadow_linestyles = figure._pie.shadow_linestyles and
        copy_array(figure._pie.shadow_linestyles) or nil,
      shadow_edgecolors = figure._pie.shadow_edgecolors and
        copy_array(figure._pie.shadow_edgecolors) or nil,
      shadow_edgewidths = figure._pie.shadow_edgewidths and
        copy_array(figure._pie.shadow_edgewidths) or nil,
      shadow_edgealphas = figure._pie.shadow_edgealphas and
        copy_array(figure._pie.shadow_edgealphas) or nil,
      edgecolor = figure._pie.edgecolor or "#ffffff",
      edgecolors = figure._pie.edgecolors and
        copy_array(figure._pie.edgecolors) or nil,
      linewidth = figure._pie.linewidth or 1.5,
      linewidths = figure._pie.linewidths and
        copy_array(figure._pie.linewidths) or nil,
      hatches = figure._pie.hatches and
        copy_array(figure._pie.hatches) or nil,
      labelsize = figure._pie.labelsize or 12,
      labelsizes = figure._pie.labelsizes and
        copy_array(figure._pie.labelsizes) or nil,
      labelcolor = figure._pie.labelcolor or "#222222",
      labelcolors = figure._pie.labelcolors and
        copy_array(figure._pie.labelcolors) or nil,
      labelweight = figure._pie.labelweight or "normal",
      labelweights = figure._pie.labelweights and
        copy_array(figure._pie.labelweights) or nil,
      labelalpha = figure._pie.labelalpha or 1,
      labelfontstyle = figure._pie.labelfontstyle or "normal",
      labelalphas = figure._pie.labelalphas and
        copy_array(figure._pie.labelalphas) or nil,
      labelbackgroundcolor = figure._pie.labelbackgroundcolor,
      labelbackgroundalpha = figure._pie.labelbackgroundalpha or 0.9,
      labelbackgroundpad = figure._pie.labelbackgroundpad or 2,
      labelbackgroundcorner = figure._pie.labelbackgroundcorner or 2,
      labelbackgroundedgecolor = figure._pie.labelbackgroundedgecolor,
      labelbackgroundedgewidth = figure._pie.labelbackgroundedgewidth or 1,
      labelbackgroundcolors = figure._pie.labelbackgroundcolors and
        copy_array(figure._pie.labelbackgroundcolors) or nil,
      labelbackgroundhatch = figure._pie.labelbackgroundhatch,
      labelbackgroundhatches = figure._pie.labelbackgroundhatches and
        copy_array(figure._pie.labelbackgroundhatches) or nil,
      labelbackgroundalphas = figure._pie.labelbackgroundalphas and
        copy_array(figure._pie.labelbackgroundalphas) or nil,
      labelbackgroundpads = figure._pie.labelbackgroundpads and
        copy_array(figure._pie.labelbackgroundpads) or nil,
      labelbackgroundcorners = figure._pie.labelbackgroundcorners and
        copy_array(figure._pie.labelbackgroundcorners) or nil,
      labelbackgroundedgecolors = figure._pie.labelbackgroundedgecolors and
        copy_array(figure._pie.labelbackgroundedgecolors) or nil,
      labelbackgroundedgewidths = figure._pie.labelbackgroundedgewidths and
        copy_array(figure._pie.labelbackgroundedgewidths) or nil,
      labelbackgroundedgealpha = figure._pie.labelbackgroundedgealpha or 1,
      labelbackgroundedgealphas = figure._pie.labelbackgroundedgealphas and
        copy_array(figure._pie.labelbackgroundedgealphas) or nil,
      labelbackgroundlinestyle = figure._pie.labelbackgroundlinestyle or "solid",
      labelbackgroundlinestyles = figure._pie.labelbackgroundlinestyles and
        copy_array(figure._pie.labelbackgroundlinestyles) or nil,
      labelbackgroundlinejoin = figure._pie.labelbackgroundlinejoin or "miter",
      labelbackgroundlinejoins = figure._pie.labelbackgroundlinejoins and
        copy_array(figure._pie.labelbackgroundlinejoins) or nil,
      labelbackgroundlinecap = figure._pie.labelbackgroundlinecap or "butt",
      labelbackgroundlinecaps = figure._pie.labelbackgroundlinecaps and
        copy_array(figure._pie.labelbackgroundlinecaps) or nil,
      labelfontstyles = figure._pie.labelfontstyles and
        copy_array(figure._pie.labelfontstyles) or nil,
      pctsize = figure._pie.pctsize or 12,
      pctsizes = figure._pie.pctsizes and
        copy_array(figure._pie.pctsizes) or nil,
      pctcolor = figure._pie.pctcolor or "#ffffff",
      pctcolors = figure._pie.pctcolors and
        copy_array(figure._pie.pctcolors) or nil,
      pctweight = figure._pie.pctweight or "normal",
      pctalpha = figure._pie.pctalpha or 1,
      pctfontstyle = figure._pie.pctfontstyle or "normal",
      pctalphas = figure._pie.pctalphas and
        copy_array(figure._pie.pctalphas) or nil,
      pctbackgroundcolor = figure._pie.pctbackgroundcolor,
      pctbackgroundalpha = figure._pie.pctbackgroundalpha or 0.9,
      pctbackgroundpad = figure._pie.pctbackgroundpad or 2,
      pctbackgroundcorner = figure._pie.pctbackgroundcorner or 2,
      pctbackgroundedgecolor = figure._pie.pctbackgroundedgecolor,
      pctbackgroundedgewidth = figure._pie.pctbackgroundedgewidth or 1,
      pctbackgroundcolors = figure._pie.pctbackgroundcolors and
        copy_array(figure._pie.pctbackgroundcolors) or nil,
      pctbackgroundhatch = figure._pie.pctbackgroundhatch,
      pctbackgroundhatches = figure._pie.pctbackgroundhatches and
        copy_array(figure._pie.pctbackgroundhatches) or nil,
      pctbackgroundalphas = figure._pie.pctbackgroundalphas and
        copy_array(figure._pie.pctbackgroundalphas) or nil,
      pctbackgroundpads = figure._pie.pctbackgroundpads and
        copy_array(figure._pie.pctbackgroundpads) or nil,
      pctbackgroundcorners = figure._pie.pctbackgroundcorners and
        copy_array(figure._pie.pctbackgroundcorners) or nil,
      pctbackgroundedgecolors = figure._pie.pctbackgroundedgecolors and
        copy_array(figure._pie.pctbackgroundedgecolors) or nil,
      pctbackgroundedgewidths = figure._pie.pctbackgroundedgewidths and
        copy_array(figure._pie.pctbackgroundedgewidths) or nil,
      pctbackgroundedgealpha = figure._pie.pctbackgroundedgealpha or 1,
      pctbackgroundedgealphas = figure._pie.pctbackgroundedgealphas and
        copy_array(figure._pie.pctbackgroundedgealphas) or nil,
      pctbackgroundlinestyle = figure._pie.pctbackgroundlinestyle or "solid",
      pctbackgroundlinestyles = figure._pie.pctbackgroundlinestyles and
        copy_array(figure._pie.pctbackgroundlinestyles) or nil,
      pctbackgroundlinejoin = figure._pie.pctbackgroundlinejoin or "miter",
      pctbackgroundlinejoins = figure._pie.pctbackgroundlinejoins and
        copy_array(figure._pie.pctbackgroundlinejoins) or nil,
      pctbackgroundlinecap = figure._pie.pctbackgroundlinecap or "butt",
      pctbackgroundlinecaps = figure._pie.pctbackgroundlinecaps and
        copy_array(figure._pie.pctbackgroundlinecaps) or nil,
      labelhalocolor = figure._pie.labelhalocolor,
      labelhalowidth = figure._pie.labelhalowidth or 2.5,
      pcthalocolor = figure._pie.pcthalocolor,
      pcthalowidth = figure._pie.pcthalowidth or 2.5,
      haloalpha = figure._pie.haloalpha or 1,
      labelhaloalphas = figure._pie.labelhaloalphas and
        copy_array(figure._pie.labelhaloalphas) or nil,
      pcthaloalphas = figure._pie.pcthaloalphas and
        copy_array(figure._pie.pcthaloalphas) or nil,
      labelhalocolors = figure._pie.labelhalocolors and
        copy_array(figure._pie.labelhalocolors) or nil,
      labelhalowidths = figure._pie.labelhalowidths and
        copy_array(figure._pie.labelhalowidths) or nil,
      pcthalocolors = figure._pie.pcthalocolors and
        copy_array(figure._pie.pcthalocolors) or nil,
      pcthalowidths = figure._pie.pcthalowidths and
        copy_array(figure._pie.pcthalowidths) or nil,
      haloalphas = figure._pie.haloalphas and
        copy_array(figure._pie.haloalphas) or nil,
      pctfontstyles = figure._pie.pctfontstyles and
        copy_array(figure._pie.pctfontstyles) or nil,
      edgealpha = figure._pie.edgealpha or 1,
      edgealphas = figure._pie.edgealphas and
        copy_array(figure._pie.edgealphas) or nil,
      linejoin = figure._pie.linejoin or "miter",
      linejoins = figure._pie.linejoins and
        copy_array(figure._pie.linejoins) or nil,
      linecap = figure._pie.linecap or "butt",
      linecaps = figure._pie.linecaps and
        copy_array(figure._pie.linecaps) or nil,
      linestyle = figure._pie.linestyle or "solid",
      linestyles = figure._pie.linestyles and
        copy_array(figure._pie.linestyles) or nil,
      counterclock = figure._pie.counterclock and true or false,
      alphas = figure._pie.alphas and copy_array(figure._pie.alphas) or nil,
      labeldistance = figure._pie.labeldistance or 1.08,
      labeldistances = figure._pie.labeldistances and
        copy_array(figure._pie.labeldistances) or nil,
      pctdistance = figure._pie.pctdistance or 0.64,
      pctdistances = figure._pie.pctdistances and
        copy_array(figure._pie.pctdistances) or nil,
      leader_color = figure._pie.leader_color or "#777777",
      leader_colors = figure._pie.leader_colors and
        copy_array(figure._pie.leader_colors) or nil,
      leader_width = figure._pie.leader_width or 1,
      leader_widths = figure._pie.leader_widths and
        copy_array(figure._pie.leader_widths) or nil,
      leader_linestyle = figure._pie.leader_linestyle or "solid",
      leader_capstyle = figure._pie.leader_capstyle,
      leader_capstyles = figure._pie.leader_capstyles and
        copy_array(figure._pie.leader_capstyles) or nil,
      leader_linejoin = figure._pie.leader_linejoin or "miter",
      leader_linejoins = figure._pie.leader_linejoins and
        copy_array(figure._pie.leader_linejoins) or nil,
      leader_styles = figure._pie.leader_styles and
        copy_array(figure._pie.leader_styles) or nil,
      leader_alpha = figure._pie.leader_alpha or 1,
      leader_alphas = figure._pie.leader_alphas and
        copy_array(figure._pie.leader_alphas) or nil,
      leader_visible = figure._pie.leader_visible ~= false,
      leader_visibles = figure._pie.leader_visibles and
        copy_array(figure._pie.leader_visibles) or nil,
      rotatelabels = figure._pie.rotatelabels and true or false,
      slices = {},
    }
    for index, slice in ipairs(figure._pie.slices) do
      scene.pie.slices[index] = {
        value = slice.value, percent = slice.percent,
        start_angle = slice.start_angle, end_angle = slice.end_angle,
        color = slice.color, label = slice.label,
        explode = slice.explode or 0,
      }
    end
    return scene
  end

  local state = {}
  for _, series in ipairs(figure._series or {}) do
    local copy = {
      kind = series.kind,
      style = copy_style(series.style or {}),
    }
    if series.kind == "line" or series.kind == "scatter" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      if series.style.radii then
        copy.radii = copy_array(series.style.radii)
      end
      if series.style.colors then
        copy.colors = {}
        for i, color in ipairs(series.style.colors) do copy.colors[i] = color end
      end
      if series.color_values ~= nil then
        copy.color_values = copy_array(series.color_values)
        copy.c = copy.color_values
        copy.vmin = series.vmin
        copy.vmax = series.vmax
        copy.colorbar = series.colorbar and true or false
        copy.colorbar_label = series.colorbar_label
        copy.colorbar_ticks = series.colorbar_ticks
        if series.colorbar_tick_values ~= nil then
          copy.colorbar_tick_values = copy_array(series.colorbar_tick_values)
        end
      end
      update_xy_range(state, copy)
    elseif series.kind == "quiver" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.u = copy_array(series.u)
      copy.v = copy_array(series.v)
      copy.scale = series.scale
      copy.scale_mode = series.scale == nil and "auto" or "explicit"
      copy.scale_unit = "screen_multiplier"
      copy.auto_length = 18
      copy.pivot = series.pivot
      copy.pivots = series.pivots and copy_array(series.pivots) or nil
      copy.scales = series.scales and copy_array(series.scales) or nil
      copy.max_arrows = series.max_arrows
      copy.normalize = series.normalize
      copy.angles = series.angles or "xy"
      local stride = math.max(1, math.ceil(#series.x / series.max_arrows))
      local drawn = 0
      for index = 1, #series.x, stride do
        local u, v = series.u[index], series.v[index]
        if math.sqrt(u * u + v * v) > 1e-12 then drawn = drawn + 1 end
      end
      copy.stride = stride
      copy.drawn = drawn
      update_xy_range(state, copy)
    elseif series.kind == "hist2d" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.cells = {}
      copy.counts = {}
      copy.values = {}
      for index, cell in ipairs(series.cells) do
        copy.cells[index] = {
          row = cell.row,
          column = cell.column,
          count = cell.count,
          value = cell.value,
          color_value = cell.color_value or cell.value,
          x0 = cell.x0,
          x1 = cell.x1,
          y0 = cell.y0,
          y1 = cell.y1,
        }
        copy.counts[index] = cell.count
        copy.values[index] = cell.value
      end
      copy.edges_x = copy_array(series.edges_x)
      copy.edges_y = copy_array(series.edges_y)
      copy.bins_x = series.bins_x
      copy.bins_y = series.bins_y
      copy.point_count = series.point_count
      copy.inside_count = series.inside_count
      copy.density = series.density and true or false
      copy.show_empty = series.show_empty and true or false
      copy.explicit_edges = series.explicit_edges and true or false
      copy.vmin = series.vmin
      copy.vmax = series.vmax
      copy.color_norm = series.color_norm or "linear"
      copy.color_vmin = series.color_vmin or series.vmin
      copy.color_vmax = series.color_vmax or series.vmax
      copy.colorbar = series.colorbar and true or false
      copy.colorbar_label = series.colorbar_label
      copy.colorbar_ticks = series.colorbar_ticks
      if series.colorbar_tick_values ~= nil then
        copy.colorbar_tick_values = copy_array(series.colorbar_tick_values)
      end
      local left = series.edges_x[1]
      local right = series.edges_x[#series.edges_x]
      local bottom = series.edges_y[1]
      local top = series.edges_y[#series.edges_y]
      if state.xmin == nil or left < state.xmin then state.xmin = left end
      if state.xmax == nil or right > state.xmax then state.xmax = right end
      if state.ymin == nil or bottom < state.ymin then state.ymin = bottom end
      if state.ymax == nil or top > state.ymax then state.ymax = top end

      if series.alphas ~= nil then
        copy.alphas = {}
        for row = 1, #series.alphas do
          copy.alphas[row] = copy_array(series.alphas[row])
        end
      end
      if series.linewidths ~= nil then
        copy.linewidths = {}
        for row = 1, #series.linewidths do
          copy.linewidths[row] = copy_array(series.linewidths[row])
        end
      end
      if series.edgecolors ~= nil then
        copy.edgecolors = {}
        for row = 1, #series.edgecolors do
          copy.edgecolors[row] = copy_array(series.edgecolors[row])
        end
      end
      if series.edgealphas ~= nil then
        copy.edgealphas = {}
        for row = 1, #series.edgealphas do
          copy.edgealphas[row] = copy_array(series.edgealphas[row])
        end
      end
      copy.corner = series.corner or 0
      if series.corners ~= nil then
        copy.corners = {}
        for row = 1, #series.corners do
          copy.corners[row] = copy_array(series.corners[row])
        end
      end
      if series.linestyles ~= nil then
        copy.linestyles = {}
        for row = 1, #series.linestyles do
          copy.linestyles[row] = copy_array(series.linestyles[row])
        end
      end
      copy.hatch = series.hatch
      if series.hatches ~= nil then
        copy.hatches = {}
        for row = 1, #series.hatches do
          copy.hatches[row] = copy_array(series.hatches[row])
        end
      end
elseif series.kind == "hexbin" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.cells = {}
      copy.counts = {}
      for index, cell in ipairs(series.cells) do
        copy.cells[index] = {
          row = cell.row,
          column = cell.column,
          x = cell.x,
          y = cell.y,
          count = cell.count,
          color_value = cell.color_value or cell.count,
        }
        copy.counts[index] = cell.count
        local left = cell.x - series.width / 2
        local right = cell.x + series.width / 2
        local bottom = cell.y - series.radius
        local top = cell.y + series.radius
        if state.xmin == nil or left < state.xmin then state.xmin = left end
        if state.xmax == nil or right > state.xmax then state.xmax = right end
        if state.ymin == nil or bottom < state.ymin then state.ymin = bottom end
        if state.ymax == nil or top > state.ymax then state.ymax = top end
      end
      copy.gridsize = series.gridsize
      copy.hatch = series.hatch
      copy.mincnt = series.mincnt
      copy.width = series.width
      copy.radius = series.radius
      copy.point_count = series.point_count
      copy.vmin = series.vmin
      copy.vmax = series.vmax
      copy.norm = series.norm or "linear"
      copy.color_vmin = series.color_vmin or series.vmin
      copy.color_vmax = series.color_vmax or series.vmax
      copy.colorbar = series.colorbar and true or false
      copy.colorbar_label = series.colorbar_label
      copy.colorbar_ticks = series.colorbar_ticks
      if series.colorbar_tick_values ~= nil then
        copy.colorbar_tick_values = copy_array(series.colorbar_tick_values)
      end
    elseif series.kind == "errorbar" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.errorevery = series.errorevery or 1
      if series.lolims ~= nil then copy.lolims = copy_array(series.lolims) end
      if series.uplims ~= nil then copy.uplims = copy_array(series.uplims) end
      if series.xlolims ~= nil then copy.xlolims = copy_array(series.xlolims) end
      if series.xuplims ~= nil then copy.xuplims = copy_array(series.xuplims) end
      copy.yerr = copy_array(series.yerr_upper or series.yerr)
      copy.yerr_lower = copy_array(series.yerr_lower or series.yerr)
      copy.yerr_upper = copy_array(series.yerr_upper or series.yerr)
      if series.yerr_asymmetric then copy.yerr_asymmetric = true end
      if series.xerr then
        copy.xerr = copy_array(series.xerr_upper or series.xerr)
        copy.xerr_lower = copy_array(series.xerr_lower or series.xerr)
        copy.xerr_upper = copy_array(series.xerr_upper or series.xerr)
        if series.xerr_asymmetric then copy.xerr_asymmetric = true end
      end
      local every = series.errorevery or 1
      for index = 1, #copy.x do
        local x, y = copy.x[index], copy.y[index]
        if (index - 1) % every == 0 then
          local xerr_lower = copy.xerr_lower and copy.xerr_lower[index] or 0
          local xerr_upper = copy.xerr_upper and copy.xerr_upper[index] or 0
          local yerr_lower = copy.yerr_lower[index]
          local yerr_upper = copy.yerr_upper[index]
          local left, right = x - xerr_lower, x + xerr_upper
          local lower, upper = y - yerr_lower, y + yerr_upper
          if state.xmin == nil or left < state.xmin then state.xmin = left end
          if state.xmax == nil or right > state.xmax then state.xmax = right end
          if state.ymin == nil or lower < state.ymin then state.ymin = lower end
          if state.ymax == nil or upper > state.ymax then state.ymax = upper end
        else
          if state.xmin == nil or x < state.xmin then state.xmin = x end
          if state.xmax == nil or x > state.xmax then state.xmax = x end
          if state.ymin == nil or y < state.ymin then state.ymin = y end
          if state.ymax == nil or y > state.ymax then state.ymax = y end
        end
      end
    elseif series.kind == "axline" then
      copy.x1 = series.x1
      copy.y1 = series.y1
      copy.x2 = series.x2
      copy.y2 = series.y2
      if state.xmin == nil or series.x1 < state.xmin then state.xmin = series.x1 end
      if state.xmin == nil or series.x2 < state.xmin then state.xmin = series.x2 end
      if state.xmax == nil or series.x1 > state.xmax then state.xmax = series.x1 end
      if state.xmax == nil or series.x2 > state.xmax then state.xmax = series.x2 end
      if state.ymin == nil or series.y1 < state.ymin then state.ymin = series.y1 end
      if state.ymin == nil or series.y2 < state.ymin then state.ymin = series.y2 end
      if state.ymax == nil or series.y1 > state.ymax then state.ymax = series.y1 end
      if state.ymax == nil or series.y2 > state.ymax then state.ymax = series.y2 end
    elseif series.kind == "axhline" then
      copy.y = series.y
      copy.xmin = series.xmin or 0
      copy.xmax = series.xmax or 1
      if state.ymin == nil or series.y < state.ymin then state.ymin = series.y end
      if state.ymax == nil or series.y > state.ymax then state.ymax = series.y end
    elseif series.kind == "axvline" then
      copy.x = series.x
      copy.ymin = series.ymin or 0
      copy.ymax = series.ymax or 1
      if state.xmin == nil or series.x < state.xmin then state.xmin = series.x end
      if state.xmax == nil or series.x > state.xmax then state.xmax = series.x end
    elseif series.kind == "fill" then
      copy.x = copy_array(series.x)
      copy.y1 = copy_array(series.y1)
      copy.y2 = copy_array(series.y2)
      copy.showline = series.showline ~= false
      copy.linecolor = series.linecolor
      copy.linewidth = series.style.linewidth or 0
      copy.linestyle = series.linestyle or "solid"
      copy.linealpha = series.linealpha or 1
      if series.stack_baseline ~= nil then
        copy.stack_baseline = series.stack_baseline
        copy.stack_index = series.stack_index
        copy.stack_shift = copy_array(series.stack_shift)
        copy.baseline = series.stack_baseline
      end
      if series.where ~= nil then
        copy.where = copy_array(series.where)
        copy.interpolate = series.interpolate == true
        copy.segments = {}
        for run_index, run in ipairs(area.segments(series)) do
          copy.segments[run_index] = {
            x = copy_array(run.x),
            y1 = copy_array(run.y1),
            y2 = copy_array(run.y2),
          }
        end
      end
      for _, run in ipairs(area.segments(series)) do
        for index = 1, #run.x do
          local x = run.x[index]
          local lower, upper = run.y1[index], run.y2[index]
          if state.xmin == nil or x < state.xmin then state.xmin = x end
          if state.xmax == nil or x > state.xmax then state.xmax = x end
          if state.ymin == nil or lower < state.ymin then state.ymin = lower end
          if state.ymin == nil or upper < state.ymin then state.ymin = upper end
          if state.ymax == nil or lower > state.ymax then state.ymax = lower end
          if state.ymax == nil or upper > state.ymax then state.ymax = upper end
        end
      end
    elseif series.kind == "fillx" then
      copy.y = copy_array(series.y)
      copy.x1 = copy_array(series.x1)
      copy.x2 = copy_array(series.x2)
      copy.showline = series.showline ~= false
      copy.linecolor = series.linecolor
      copy.linewidth = series.style.linewidth or 0
      copy.linestyle = series.linestyle or "solid"
      copy.linealpha = series.linealpha or 1
      if series.where ~= nil then
        copy.where = copy_array(series.where)
        copy.interpolate = series.interpolate == true
        copy.segments = {}
        for run_index, run in ipairs(area.segments(series)) do
          copy.segments[run_index] = {
            y = copy_array(run.y),
            x1 = copy_array(run.x1),
            x2 = copy_array(run.x2),
          }
        end
      end
      for _, run in ipairs(area.segments(series)) do
        for index = 1, #run.y do
          local y = run.y[index]
          local left, right = run.x1[index], run.x2[index]
          if state.ymin == nil or y < state.ymin then state.ymin = y end
          if state.ymax == nil or y > state.ymax then state.ymax = y end
          if state.xmin == nil or left < state.xmin then state.xmin = left end
          if state.xmin == nil or right < state.xmin then state.xmin = right end
          if state.xmax == nil or left > state.xmax then state.xmax = left end
          if state.xmax == nil or right > state.xmax then state.xmax = right end
        end
      end
    elseif series.kind == "eventplot" then
      copy.orientation = series.orientation or "vertical"
      copy.rows = {}
      for row = 1, #series.rows do
        copy.rows[row] = copy_array(series.rows[row])
      end
      if series.eventcolors ~= nil then
        copy.eventcolors = copy_array(series.eventcolors)
      end
      copy.lineoffsets = copy_array(series.lineoffsets)
      copy.linelengths = copy_array(series.linelengths)
      copy.eventlengths = series.eventlengths and
        copy_array(series.eventlengths) or nil
      copy.eventoffsets = series.eventoffsets and
        copy_array(series.eventoffsets) or nil
      copy.eventlinewidths = series.eventlinewidths and
        copy_array(series.eventlinewidths) or nil
      copy.eventlinestyles = series.eventlinestyles and
        copy_array(series.eventlinestyles) or nil
      copy.eventalphas = series.eventalphas and
        copy_array(series.eventalphas) or nil
      copy.eventcapstyles = series.eventcapstyles and
        copy_array(series.eventcapstyles) or nil
      copy.colors = series.colors and copy_array(series.colors) or nil
      copy.labels = series.labels and copy_array(series.labels) or nil
      local horizontal = copy.orientation == "horizontal"
      local event_index = 0
      for row = 1, #copy.rows do
        local row_offset = copy.lineoffsets[row]
        local row_length = copy.linelengths[row]
        for index = 1, #copy.rows[row] do
          event_index = event_index + 1
          local offset = copy.eventoffsets and
            copy.eventoffsets[event_index] or row_offset
          local length = copy.eventlengths and
            copy.eventlengths[event_index] or row_length
          local half = length / 2
          local value = copy.rows[row][index]
          if horizontal then
            if state.ymin == nil or value < state.ymin then state.ymin = value end
            if state.ymax == nil or value > state.ymax then state.ymax = value end
            if state.xmin == nil or offset - half < state.xmin then
              state.xmin = offset - half
            end
            if state.xmax == nil or offset + half > state.xmax then
              state.xmax = offset + half
            end
          else
            if state.xmin == nil or value < state.xmin then state.xmin = value end
            if state.xmax == nil or value > state.xmax then state.xmax = value end
            if state.ymin == nil or offset - half < state.ymin then
              state.ymin = offset - half
            end
            if state.ymax == nil or offset + half > state.ymax then
              state.ymax = offset + half
            end
          end
        end
      end
    elseif series.kind == "step" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.where = series.where
      copy.fill = series.fill and true or false
      copy.fillalpha = series.fillalpha or 0.2
      copy.fillcolor = series.fillcolor
      copy.fillhatch = series.fillhatch
      copy.filledgecolor = series.filledgecolor
      copy.filledgewidth = series.filledgewidth or 0
      copy.filledgealpha = series.filledgealpha or 1
      copy.filllinestyle = series.filllinestyle or "solid"
      copy.filllinejoin = series.filllinejoin or "miter"
      copy.filllinecap = series.filllinecap or "butt"
      if series.ecdf then
        copy.ecdf = true
        copy.complementary = series.complementary and true or false
      end
      update_xy_range(state, copy)
    elseif series.kind == "stem" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.base = series.base or 0
      copy.orientation = series.orientation or "vertical"
      copy.showbaseline = series.showbaseline and true or false
      copy.baselinecolor = series.baselinecolor or "#555555"
      copy.baselinelinewidth = series.baselinelinewidth or 1
      copy.baselinelinestyle = series.baselinelinestyle or "dashed"
      copy.baselinealpha = series.baselinealpha or 1
      if copy.orientation == "horizontal" then
        for index = 1, #copy.x do
          local value, position = copy.y[index], copy.x[index]
          if state.xmin == nil or value < state.xmin then state.xmin = value end
          if state.xmax == nil or value > state.xmax then state.xmax = value end
          if state.ymin == nil or position < state.ymin then state.ymin = position end
          if state.ymax == nil or position > state.ymax then state.ymax = position end
        end
        if state.xmin == nil or copy.base < state.xmin then state.xmin = copy.base end
        if state.xmax == nil or copy.base > state.xmax then state.xmax = copy.base end
      else
        update_xy_range(state, copy)
        if state.ymin == nil or copy.base < state.ymin then
          state.ymin = copy.base
        end
        if state.ymax == nil or copy.base > state.ymax then
          state.ymax = copy.base
        end
      end
    elseif series.kind == "image" then
      copy.rows = series.rows
      copy.cols = series.cols
      copy.values = {}
      for row = 1, series.rows do copy.values[row] = copy_array(series.values[row]) end
      if series.alphas ~= nil then
        copy.alphas = {}
        for row = 1, series.rows do
          copy.alphas[row] = copy_array(series.alphas[row])
        end
      end
      if series.linewidths ~= nil then
        copy.linewidths = {}
        for row = 1, series.rows do
          copy.linewidths[row] = copy_array(series.linewidths[row])
        end
      end
      if series.edgecolors ~= nil then
        copy.edgecolors = {}
        for row = 1, series.rows do
          copy.edgecolors[row] = copy_array(series.edgecolors[row])
        end
      end
      if series.edgealphas ~= nil then
        copy.edgealphas = {}
        for row = 1, series.rows do
          copy.edgealphas[row] = copy_array(series.edgealphas[row])
        end
      end
      copy.corner = series.corner or 0
      if series.corners ~= nil then
        copy.corners = {}
        for row = 1, series.rows do
          copy.corners[row] = copy_array(series.corners[row])
        end
      end
      if series.linestyles ~= nil then
        copy.linestyles = {}
        for row = 1, series.rows do
          copy.linestyles[row] = copy_array(series.linestyles[row])
        end
      end
      copy.hatch = series.hatch
      if series.hatches ~= nil then
        copy.hatches = {}
        for row = 1, series.rows do
          copy.hatches[row] = copy_array(series.hatches[row])
        end
      end
      copy.vmin = series.vmin
      copy.vmax = series.vmax
      copy.origin = series.origin or "upper"
      copy.colorbar = figure._colorbar and true or false
      copy.colorbar_label = series.colorbar_label
      copy.colorbar_ticks = series.colorbar_ticks
      if series.colorbar_tick_values ~= nil then
        copy.colorbar_tick_values = copy_array(series.colorbar_tick_values)
      end
      local left, right, bottom, top = 0, series.cols, 0, series.rows
      if series.extent ~= nil then
        left, right = series.extent[1], series.extent[2]
        bottom, top = series.extent[3], series.extent[4]
        copy.extent = { left, right, bottom, top }
      end
      if state.xmin == nil or left < state.xmin then state.xmin = left end
      if state.xmax == nil or right > state.xmax then state.xmax = right end
      if state.ymin == nil or bottom < state.ymin then state.ymin = bottom end
      if state.ymax == nil or top > state.ymax then state.ymax = top end
    elseif series.kind == "barh" then
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.height = series.height
      copy.heights = series.heights and copy_array(series.heights) or nil
      copy.lefts = series.lefts and copy_array(series.lefts) or nil
      copy.align = series.align or "center"
      if series.xerr_lower ~= nil then
        copy.xerr_lower = copy_array(series.xerr_lower)
        copy.xerr_upper = copy_array(series.xerr_upper)
        copy.xerr = copy_array(series.xerr_upper)
        copy.xerr_asymmetric = series.xerr_asymmetric and true or false
        copy.ecolor = series.ecolor
        copy.ecolors = series.ecolors and copy_array(series.ecolors) or nil
        copy.elinewidth = series.elinewidth
        copy.elinewidths = series.elinewidths and
          copy_array(series.elinewidths) or nil
        copy.capsize = series.capsize
        copy.capsizes = series.capsizes and copy_array(series.capsizes) or nil
        copy.errorevery = series.errorevery or 1
        copy.erroralpha = series.erroralpha or 1
        copy.erroralphas = series.erroralphas and
          copy_array(series.erroralphas) or nil
        copy.elinestyle = series.elinestyle or "solid"
        copy.elinestyles = series.elinestyles and
          copy_array(series.elinestyles) or nil
        copy.errorcapstyle = series.errorcapstyle or "round"
        copy.errorcapstyles = series.errorcapstyles and
          copy_array(series.errorcapstyles) or nil
      end
      copy.bar_colors = series.bar_colors and copy_array(series.bar_colors) or nil
      copy.show_values = series.show_values and true or false
      copy.valuecolor = series.valuecolor or "#222222"
      copy.valuesize = series.valuesize or 10
      copy.valueweight = series.valueweight or "normal"
      copy.valueoffset = series.valueoffset or 4
      copy.valueoffsets = series.valueoffsets and
        copy_array(series.valueoffsets) or nil
      copy.valuesizes = series.valuesizes and
        copy_array(series.valuesizes) or nil
      copy.valueweights = series.valueweights and
        copy_array(series.valueweights) or nil
      copy.valuealpha = series.valuealpha or 1
      copy.valuealphas = series.valuealphas and
        copy_array(series.valuealphas) or nil
      copy.valueformat = series.valueformat
      copy.valuerotation = series.valuerotation or 0
      copy.valuebackgroundcolor = series.valuebackgroundcolor
      copy.valuebackgroundalpha = series.valuebackgroundalpha or 0.85
      copy.valuebackgroundpad = series.valuebackgroundpad or 3
      copy.valuebackgroundcorner = series.valuebackgroundcorner or 3
      if copy.lefts == nil and (state.xmin == nil or 0 < state.xmin) then
        state.xmin = 0
      end
      for index = 1, #copy.x do
        local left = copy.lefts and copy.lefts[index] or 0
        local x = left + copy.x[index]
        if state.xmin == nil or left < state.xmin then state.xmin = left end
        if state.xmax == nil or x > state.xmax then state.xmax = x end
        if copy.xerr_lower ~= nil and
            (index - 1) % (copy.errorevery or 1) == 0 then
          local lower = x - copy.xerr_lower[index]
          local upper = x + copy.xerr_upper[index]
          if state.xmin == nil or lower < state.xmin then state.xmin = lower end
          if state.xmax == nil or upper > state.xmax then state.xmax = upper end
        end
        local y = copy.y[index]
        local bar_height = copy.heights and copy.heights[index] or copy.height
        local low, high
        if copy.align == "edge" then
          low, high = y - bar_height, y
        else
          low = y - bar_height / 2
          high = y + bar_height / 2
        end
        if state.ymin == nil or low < state.ymin then state.ymin = low end
        if state.ymax == nil or high > state.ymax then state.ymax = high end
      end
    elseif series.kind == "broken_barh" then
      copy.ranges = {}
      for index = 1, #series.ranges do
        copy.ranges[index] = copy_array(series.ranges[index])
      end
      copy.y = series.y
      copy.height = series.height
      for index = 1, #copy.ranges do
        local range = copy.ranges[index]
        if state.xmin == nil or range[1] < state.xmin then
          state.xmin = range[1]
        end
        if state.xmax == nil or range[1] + range[2] > state.xmax then
          state.xmax = range[1] + range[2]
        end
      end
      if state.ymin == nil or series.y < state.ymin then
        state.ymin = series.y
      end
      if state.ymax == nil or series.y + series.height > state.ymax then
        state.ymax = series.y + series.height
      end
    elseif series.kind == "violin" then
      copy.position = series.position
      copy.width = series.width
      copy.orientation = series.orientation or "vertical"
      copy.points = series.points
      copy.bandwidth = series.bandwidth
      copy.values = copy_array(series.values)
      copy.densities = copy_array(series.densities)
      copy.body_x = copy_array(series.body_x)
      copy.body_y = copy_array(series.body_y)
      copy.minimum = series.minimum
      copy.maximum = series.maximum
      copy.mean = series.mean
      copy.q1 = series.q1
      copy.median = series.median
      copy.q3 = series.q3
      copy.showextrema = series.showextrema and true or false
      copy.showmedians = series.showmedians and true or false
      copy.showquartiles = series.showquartiles and true or false
      copy.showmeans = series.showmeans and true or false
      copy.meanline = series.meanline and true or false
      local left, right = series.position - series.width / 2,
        series.position + series.width / 2
      if copy.orientation == "horizontal" then
        if state.ymin == nil or left < state.ymin then state.ymin = left end
        if state.ymax == nil or right > state.ymax then state.ymax = right end
        if state.xmin == nil or series.minimum < state.xmin then
          state.xmin = series.minimum
        end
        if state.xmax == nil or series.maximum > state.xmax then
          state.xmax = series.maximum
        end
      else
        if state.xmin == nil or left < state.xmin then state.xmin = left end
        if state.xmax == nil or right > state.xmax then state.xmax = right end
        if state.ymin == nil or series.minimum < state.ymin then
          state.ymin = series.minimum
        end
        if state.ymax == nil or series.maximum > state.ymax then
          state.ymax = series.maximum
        end
      end
    elseif series.kind == "box" then
      copy.position = series.position
      copy.width = series.width
      copy.orientation = series.orientation or "vertical"
      copy.mean = series.mean
      copy.showmeans = series.showmeans and true or false
      copy.meanline = series.meanline and true or false
      copy.q1 = series.q1
      copy.median = series.median
      copy.q3 = series.q3
      copy.showmedians = series.showmedians ~= false
      copy.flier_marker = series.flier_marker or "circle"
      copy.flier_size = series.flier_size or 3
      copy.flier_color = series.flier_color
      copy.flier_edgecolor = series.flier_edgecolor
      copy.flier_edgewidth = series.flier_edgewidth
      copy.flier_edgejoin = series.flier_edgejoin
      copy.flier_edgecap = series.flier_edgecap or "butt"
      copy.flier_edgelinestyle = series.flier_edgelinestyle
      copy.flier_alpha = series.flier_alpha or 1
      copy.flier_markerangle = series.flier_markerangle or 0
      copy.notch = series.notch and true or false
      copy.notch_low = series.notch_low
      copy.notch_high = series.notch_high
      copy.whis = series.whis or 1.5
      copy.showfliers = series.showfliers ~= false
      copy.showbox = series.showbox ~= false
      copy.showwhiskers = series.showwhiskers ~= false
      copy.showcaps = series.showcaps ~= false
      copy.low = series.low
      copy.high = series.high
      copy.outliers = copy_array(series.outliers)
      local low_edge, high_edge = series.position - series.width / 2,
        series.position + series.width / 2
      local horizontal = copy.orientation == "horizontal"
      if horizontal then
        if state.ymin == nil or low_edge < state.ymin then state.ymin = low_edge end
        if state.ymax == nil or high_edge > state.ymax then state.ymax = high_edge end
        if state.xmin == nil or series.low < state.xmin then state.xmin = series.low end
        if state.xmax == nil or series.high > state.xmax then state.xmax = series.high end
        if copy.showfliers then
          for _, value in ipairs(copy.outliers) do
            if value < state.xmin then state.xmin = value end
            if value > state.xmax then state.xmax = value end
          end
        end
      else
        if state.xmin == nil or low_edge < state.xmin then state.xmin = low_edge end
        if state.xmax == nil or high_edge > state.xmax then state.xmax = high_edge end
        if state.ymin == nil or series.low < state.ymin then state.ymin = series.low end
        if state.ymax == nil or series.high > state.ymax then state.ymax = series.high end
        if copy.showfliers then
          for _, value in ipairs(copy.outliers) do
            if value < state.ymin then state.ymin = value end
            if value > state.ymax then state.ymax = value end
          end
        end
      end
    elseif series.kind == "contour" then
      copy.segments = {}
      for index, segment in ipairs(series.segments) do
        copy.segments[index] = copy_array(segment)
      end
      copy.level = series.level
      copy.level_label = series.level_label
      copy.label_fontsize = series.label_fontsize or 10
      copy.label_color = series.label_color
      copy.label_format = series.label_format
      copy.label_rotation = series.label_rotation or 0
      copy.label_weight = series.label_weight or "normal"
      copy.label_fontstyle = series.label_fontstyle or "normal"
      copy.label_backgroundcolor = series.label_backgroundcolor
      copy.label_backgroundalpha = series.label_backgroundalpha or 1
      copy.label_backgroundpad = series.label_backgroundpad or 2
      copy.label_backgroundcorner = series.label_backgroundcorner or 2
      copy.label_backgroundedgecolor = series.label_backgroundedgecolor
      copy.label_backgroundedgewidth = series.label_backgroundedgewidth or 0
      copy.label_backgroundedgealpha = series.label_backgroundedgealpha or 1
      copy.label_backgroundlinestyle =
        series.label_backgroundlinestyle or "solid"
      copy.label_backgroundlinejoin =
        series.label_backgroundlinejoin or "miter"
      copy.label_backgroundlinecap =
        series.label_backgroundlinecap or "butt"
      copy.labelalpha = series.labelalpha or 1
      copy.label_halo_color = series.label_halo_color or "#ffffff"
      copy.label_halo_width = series.label_halo_width or 0
      copy.label_halo_alpha = series.label_halo_alpha or 1
      copy.rows = series.rows
      copy.cols = series.cols
      local xmin, xmax = 0, series.cols
      local ymin, ymax = 0, series.rows
      if series.x_coords ~= nil then
        copy.x = copy_array(series.x_coords)
        xmin, xmax = series.x_coords[1], series.x_coords[1]
        for _, value in ipairs(series.x_coords) do
          if value < xmin then xmin = value end
          if value > xmax then xmax = value end
        end
      end
      if series.y_coords ~= nil then
        copy.y = copy_array(series.y_coords)
        ymin, ymax = series.y_coords[1], series.y_coords[1]
        for _, value in ipairs(series.y_coords) do
          if value < ymin then ymin = value end
          if value > ymax then ymax = value end
        end
      end
      if state.xmin == nil or xmin < state.xmin then state.xmin = xmin end
      if state.xmax == nil or xmax > state.xmax then state.xmax = xmax end
      if state.ymin == nil or ymin < state.ymin then state.ymin = ymin end
      if state.ymax == nil or ymax > state.ymax then state.ymax = ymax end
    elseif series.kind == "bar" then
      local mode = series.mode or "single"
      local offset = series.offset or 0
      copy.x = copy_array(series.x)
      copy.y = copy_array(series.y)
      copy.width = series.width
      copy.widths = series.widths and copy_array(series.widths) or nil
      copy.align = series.align or "center"
      copy.category = series.category
      if series.bar_colors ~= nil then
        copy.bar_colors = copy_array(series.bar_colors)
      end
      copy.mode = mode
      copy.show_values = series.show_values and true or false
      copy.valuecolor = series.valuecolor or "#222222"
      copy.valuesize = series.valuesize or 10
      copy.valueweight = series.valueweight or "normal"
      copy.valueoffset = series.valueoffset or 4
      copy.valueoffsets = series.valueoffsets and
        copy_array(series.valueoffsets) or nil
      copy.valuesizes = series.valuesizes and
        copy_array(series.valuesizes) or nil
      copy.valueweights = series.valueweights and
        copy_array(series.valueweights) or nil
      copy.valuealpha = series.valuealpha or 1
      copy.valuealphas = series.valuealphas and
        copy_array(series.valuealphas) or nil
      copy.valueformat = series.valueformat
      copy.valuerotation = series.valuerotation or 0
      copy.valuebackgroundcolor = series.valuebackgroundcolor
      copy.valuebackgroundalpha = series.valuebackgroundalpha or 0.85
      copy.valuebackgroundpad = series.valuebackgroundpad or 3
      copy.valuebackgroundcorner = series.valuebackgroundcorner or 3
      if series.yerr_lower ~= nil then
        copy.yerr_lower = copy_array(series.yerr_lower)
        copy.yerr_upper = copy_array(series.yerr_upper)
        copy.yerr = copy_array(series.yerr_upper)
        copy.yerr_asymmetric = series.yerr_asymmetric and true or false
        copy.ecolor = series.ecolor
        copy.ecolors = series.ecolors and copy_array(series.ecolors) or nil
        copy.elinewidth = series.elinewidth
        copy.elinewidths = series.elinewidths and
          copy_array(series.elinewidths) or nil
        copy.capsize = series.capsize
        copy.capsizes = series.capsizes and copy_array(series.capsizes) or nil
        copy.erroralpha = series.erroralpha or 1
        copy.erroralphas = series.erroralphas and
          copy_array(series.erroralphas) or nil
        copy.errorevery = series.errorevery or 1
        copy.elinestyle = series.elinestyle or "solid"
        copy.elinestyles = series.elinestyles and
          copy_array(series.elinestyles) or nil
        copy.errorcapstyle = series.errorcapstyle or "round"
        copy.errorcapstyles = series.errorcapstyles and
          copy_array(series.errorcapstyles) or nil
      end
      copy.grouped = mode == "grouped"
      copy.stacked = mode == "stacked"
      if series.offset ~= nil then
        -- Keep the category centers in x and expose the grouped offset
        -- separately so non-SVG backends can reproduce the layout themselves.
        copy.offset = series.offset
        copy.x_offset = series.offset
        copy.offsets = {}
        for index = 1, #copy.x do copy.offsets[index] = series.offset end
      end
      if series.bottom ~= nil then
        copy.bottom = copy_array(series.bottom)
        copy.stack = copy_array(series.bottom)
        copy.top = {}
        for index = 1, #copy.x do
          copy.top[index] = copy.bottom[index] + copy.y[index]
        end
      end
      local include_zero = mode ~= "single" and scene.yscale ~= "log"
      for index = 1, #copy.x do
        local x = copy.x[index] + offset
        local y = copy.y[index]
        local width = copy.widths and copy.widths[index] or copy.width
        local left, right
        if copy.align == "edge" then
          left, right = x, x + width
        else
          left, right = x - width / 2, x + width / 2
        end
        if state.xmin == nil or left < state.xmin then state.xmin = left end
        if state.xmax == nil or right > state.xmax then state.xmax = right end
        if copy.bottom ~= nil then
          local bottom = copy.bottom[index]
          local top = copy.top[index]
          if include_zero then
            if state.ymin == nil or 0 < state.ymin then state.ymin = 0 end
            if state.ymax == nil or 0 > state.ymax then state.ymax = 0 end
          end
          if scene.yscale ~= "log" or bottom > 0 then
            if state.ymin == nil or bottom < state.ymin then state.ymin = bottom end
            if state.ymax == nil or bottom > state.ymax then state.ymax = bottom end
          end
          if state.ymin == nil or top < state.ymin then state.ymin = top end
          if state.ymax == nil or top > state.ymax then state.ymax = top end
        else
          if include_zero then
            if state.ymin == nil or 0 < state.ymin then state.ymin = 0 end
            if state.ymax == nil or 0 > state.ymax then state.ymax = 0 end
          end
          if state.ymin == nil or y < state.ymin then state.ymin = y end
          if state.ymax == nil or y > state.ymax then state.ymax = y end
        end
        if copy.yerr_lower ~= nil then
          local reference = copy.y[index]
          if copy.bottom ~= nil then
            reference = copy.bottom[index] + copy.y[index]
          end
          local lower = reference - copy.yerr_lower[index]
          local upper = reference + copy.yerr_upper[index]
          if state.ymin == nil or lower < state.ymin then state.ymin = lower end
          if state.ymax == nil or upper > state.ymax then state.ymax = upper end
        end
      end
    elseif series.kind == "hist" then
      copy.edges = copy_array(series.edges)
      copy.counts = copy_array(series.counts)
      copy.orientation = series.orientation or "vertical"
      copy.histtype = series.histtype or "bar"
      copy.rwidth = series.rwidth
      copy.rwidths = series.rwidths and copy_array(series.rwidths) or nil
      copy.show_values = series.show_values and true or false
      copy.valuecolor = series.valuecolor or "#222222"
      copy.valuesize = series.valuesize or 10
      copy.valueweight = series.valueweight or "normal"
      copy.valuecolors = series.valuecolors and
        copy_array(series.valuecolors) or nil
      copy.valuesizes = series.valuesizes and
        copy_array(series.valuesizes) or nil
      copy.valueweights = series.valueweights and
        copy_array(series.valueweights) or nil
      copy.valuealpha = series.valuealpha or 1
      copy.valuealphas = series.valuealphas and
        copy_array(series.valuealphas) or nil
      copy.valueoffset = series.valueoffset or 4
      copy.valueoffsets = series.valueoffsets and
        copy_array(series.valueoffsets) or nil
      copy.valueformat = series.valueformat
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
      if copy.orientation == "horizontal" then
        if scene.xscale ~= "log" then
          if state.xmin == nil or 0 < state.xmin then state.xmin = 0 end
        end
        for index = 1, #copy.counts do
          local x = copy.counts[index]
          if x > 0 then
            if state.xmin == nil or x < state.xmin then state.xmin = x end
            if state.xmax == nil or x > state.xmax then state.xmax = x end
          end
        end
        for index = 1, #copy.edges do
          local y = copy.edges[index]
          if state.ymin == nil or y < state.ymin then state.ymin = y end
          if state.ymax == nil or y > state.ymax then state.ymax = y end
        end
      else
        for index = 1, #copy.edges do
          local x = copy.edges[index]
          if state.xmin == nil or x < state.xmin then state.xmin = x end
          if state.xmax == nil or x > state.xmax then state.xmax = x end
        end
        if scene.yscale ~= "log" then
          if state.ymin == nil or 0 < state.ymin then state.ymin = 0 end
        end
        for index = 1, #copy.counts do
          local y = copy.counts[index]
          if state.ymax == nil or y > state.ymax then state.ymax = y end
        end
      end
    end
    scene.series[#scene.series + 1] = copy
  end

  for _, annotation in ipairs(figure._annotations or {}) do
    scene.annotations[#scene.annotations + 1] = copy_annotation(annotation)
  end

  if figure._xlim then
    scene.xlim = { figure._xlim[1], figure._xlim[2] }
  elseif state.xmin ~= nil then
    if scene.xscale == "log" and state.xmin > 0 and state.xmax > 0 then
      scene.xlim = { expand_log(state.xmin, state.xmax) }
    else
      scene.xlim = { expand(state.xmin, state.xmax) }
    end
  else
    scene.xlim = { 0, 1 }
  end
  if figure._ylim then
    scene.ylim = { figure._ylim[1], figure._ylim[2] }
  elseif state.ymin ~= nil then
    if scene.yscale == "log" and state.ymin > 0 and state.ymax > 0 then
      scene.ylim = { expand_log(state.ymin, state.ymax) }
    else
      scene.ylim = { expand(state.ymin, state.ymax) }
    end
  else
    scene.ylim = { 0, 1 }
  end

  if figure._twin ~= nil then
    local twin = figure._twin
    scene.twin = {
      ylabel = twin._ylabel,
      yscale = twin._yscale or "linear",
      ylim = twin._ylim and { twin._ylim[1], twin._ylim[2] } or nil,
      series = {},
    }
    for _, series in ipairs(twin._series or {}) do
      local copy = { kind = series.kind, style = copy_style(series.style or {}) }
      if series.kind == "line" or series.kind == "scatter" then
        copy.x = copy_array(series.x)
        copy.y = copy_array(series.y)
      elseif series.kind == "errorbar" then
        copy.x = copy_array(series.x)
        copy.y = copy_array(series.y)
        copy.yerr = copy_array(series.yerr_upper or series.yerr)
        copy.yerr_lower = copy_array(series.yerr_lower or series.yerr)
        copy.yerr_upper = copy_array(series.yerr_upper or series.yerr)
        if series.yerr_asymmetric then copy.yerr_asymmetric = true end
        if series.xerr then
          copy.xerr = copy_array(series.xerr_upper or series.xerr)
          copy.xerr_lower = copy_array(series.xerr_lower or series.xerr)
          copy.xerr_upper = copy_array(series.xerr_upper or series.xerr)
          if series.xerr_asymmetric then copy.xerr_asymmetric = true end
        end
      elseif series.kind == "bar" then
        copy.x = copy_array(series.x)
        copy.y = copy_array(series.y)
        copy.width = series.width
        copy.bottom = series.bottom and copy_array(series.bottom) or nil
      end
      scene.twin.series[#scene.twin.series + 1] = copy
    end
  end

  if figure._twiny ~= nil then
    local twiny = figure._twiny
    scene.twiny = {
      xlabel = twiny._xlabel,
      xscale = twiny._xscale or "linear",
      xlim = twiny._xlim and { twiny._xlim[1], twiny._xlim[2] } or nil,
      series = {},
    }
    for _, series in ipairs(twiny._series or {}) do
      local copy = { kind = series.kind, style = copy_style(series.style or {}) }
      if series.kind == "line" or series.kind == "scatter" then
        copy.x = copy_array(series.x)
        copy.y = copy_array(series.y)
      elseif series.kind == "errorbar" then
        copy.x = copy_array(series.x)
        copy.y = copy_array(series.y)
        copy.yerr = copy_array(series.yerr_upper or series.yerr)
        copy.yerr_lower = copy_array(series.yerr_lower or series.yerr)
        copy.yerr_upper = copy_array(series.yerr_upper or series.yerr)
        if series.yerr_asymmetric then copy.yerr_asymmetric = true end
        if series.xerr then
          copy.xerr = copy_array(series.xerr_upper or series.xerr)
          copy.xerr_lower = copy_array(series.xerr_lower or series.xerr)
          copy.xerr_upper = copy_array(series.xerr_upper or series.xerr)
          if series.xerr_asymmetric then copy.xerr_asymmetric = true end
        end
      end
      scene.twiny.series[#scene.twiny.series + 1] = copy
    end
  end

  scene.category_axis = figure._category_axis or "x"
  if figure._category_ticks then
    scene.category_ticks = {}
    for index, tick in ipairs(figure._category_ticks) do
      scene.category_ticks[index] = { position = tick.position, label = tick.label }
    end
  end

  return scene
end

return M
