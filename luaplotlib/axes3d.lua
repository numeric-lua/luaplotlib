-- Minimal true 3-D axes: orthographic projection, box, ticks, line/scatter.
local util = require("luaplotlib.util")
local markers = require("luaplotlib.markers")

local MARKERS = {
  circle = true, square = true, triangle = true, diamond = true,
  cross = true, x = true,
}
local LINESTYLES = { solid = true, dashed = true, dotted = true }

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
  return "hatch3d-" .. token .. "-" .. color:gsub("[^%w]", "")
end

local Axes3D = {}
Axes3D.__index = Axes3D

local function sequence(value, name)
  local data = require("luaplotlib.data")
  return data.sequence(value, name)
end

function Axes3D.new(opts)
  opts = opts or {}
  local dist = opts.dist or 1
  if type(dist) ~= "number" or dist <= 0 then
    error("figure3d dist must be positive")
  end
  local box_aspect = opts.box_aspect or { 1, 1, 1 }
  if type(box_aspect) ~= "table" or #box_aspect ~= 3 then
    error("figure3d box_aspect must contain three entries")
  end
  for index = 1, 3 do
    if type(box_aspect[index]) ~= "number" or box_aspect[index] <= 0 then
      error("figure3d box_aspect entries must be positive")
    end
  end
  local nticks = opts.nticks or 5
  if type(nticks) ~= "number" or nticks % 1 ~= 0 or nticks < 2 or
      nticks > 10 then
    error("figure3d nticks must be an integer in [2, 10]")
  end
  local showbox = opts.showbox
  if showbox == nil then showbox = true end
  if type(showbox) ~= "boolean" then
    error("figure3d showbox must be a boolean")
  end
  return setmetatable({
    width = opts.width or 720, height = opts.height or 520, dpi = opts.dpi or 100,
    elev = opts.elev or 30, azim = opts.azim or -60,
    dist = dist, _box_aspect = { box_aspect[1], box_aspect[2], box_aspect[3] },
    nticks = nticks, showbox = showbox,
    _title_fontsize = 18, _title_color = "#222222",
    _title_fontweight = "normal",
    _title_fontstyle = "normal", _title_alpha = 1,
    _label_fontsize = 12, _label_color = "#222222",
    _label_fontstyle = "normal", _label_fontweight = "normal",
    _label_alpha = 1,
    _tick_fontstyle = "normal", _tick_alpha = 1,
    _box_linestyle = "solid", _box_alpha = 1,
    _box_color = "#333333", _box_linewidth = 1,
    _tick_fontsize = 10, _tick_color = "#333333",
    _facecolor = "#ffffff",
    title = nil, _xlabel = "x", _ylabel = "y", _zlabel = "z",
    _series = {}, _xlim = nil, _ylim = nil, _zlim = nil,
  }, Axes3D)
end

function Axes3D:plot(x, y, z, opts)
  local xv, yv, zv = sequence(x, "plot3 x"), sequence(y, "plot3 y"),
    sequence(z, "plot3 z")
  if #xv ~= #yv or #xv ~= #zv then error("plot3 vectors must match") end
  opts = opts or {}
  local linewidth = opts.linewidth or 2
  if type(linewidth) ~= "number" or linewidth < 0 then
    error("plot3 linewidth must be non-negative")
  end
  local linestyle = opts.linestyle or "solid"
  if not LINESTYLES[linestyle] then
    error("plot3 linestyle must be solid, dashed, or dotted")
  end
  local linecap = opts.linecap
  if linecap ~= nil and linecap ~= "round" and linecap ~= "butt" and
      linecap ~= "square" then
    error("plot3 linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin
  if linejoin ~= nil and linejoin ~= "miter" and linejoin ~= "round" and
      linejoin ~= "bevel" then
    error("plot3 linejoin must be miter, round, or bevel")
  end
  local linecaps = opts.linecaps
  if linecaps ~= nil then
    if #linecaps ~= #xv then
      error("plot3 linecaps must have one entry per point")
    end
    for index = 1, #linecaps do
      if linecaps[index] ~= "round" and linecaps[index] ~= "butt" and
          linecaps[index] ~= "square" then
        error("plot3 linecaps must be round, butt, or square")
      end
    end
  end
  local linejoins = opts.linejoins
  if linejoins ~= nil then
    if #linejoins ~= #xv then
      error("plot3 linejoins must have one entry per point")
    end
    for index = 1, #linejoins do
      if linejoins[index] ~= "miter" and linejoins[index] ~= "round" and
          linejoins[index] ~= "bevel" then
        error("plot3 linejoins must be miter, round, or bevel")
      end
    end
  end
  local colors = opts.colors
  if colors ~= nil then
    if #colors ~= #xv then
      error("plot3 colors must have one entry per point")
    end
  end
  local linewidths = opts.linewidths
  if linewidths ~= nil then
    if #linewidths ~= #xv then
      error("plot3 linewidths must have one entry per point")
    end
    for index = 1, #linewidths do
      if type(linewidths[index]) ~= "number" or linewidths[index] < 0 then
        error("plot3 linewidths must be non-negative")
      end
    end
  end
  local linestyles = opts.linestyles
  if linestyles ~= nil then
    if #linestyles ~= #xv then
      error("plot3 linestyles must have one entry per point")
    end
    for index = 1, #linestyles do
      if not LINESTYLES[linestyles[index]] then
        error("plot3 linestyles must be solid, dashed, or dotted")
      end
    end
  end
  local alphas
  local alpha = opts.alpha or 1
  if opts.alphas ~= nil then alpha = opts.alphas end
  if type(alpha) == "table" then
    if #alpha ~= #xv then
      error("plot3 alpha must have one entry per point")
    end
    alphas = {}
    for index = 1, #alpha do
      local value = alpha[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("plot3 alpha must be in [0, 1]")
      end
      alphas[index] = value
    end
    alpha = alphas[1]
  elseif type(alpha) ~= "number" or alpha < 0 or alpha > 1 then
    error("plot3 alpha must be in [0, 1]")
  end
  local marker = opts.marker
  if marker ~= nil and not MARKERS[marker] then
    error("plot3 marker must be circle, square, triangle, diamond, cross, or x")
  end
  local markerfacecolor = opts.markerfacecolor
  if markerfacecolor ~= nil and type(markerfacecolor) ~= "table" then
    markerfacecolor = util.check_color(markerfacecolor, "plot3 markerfacecolor")
  end
  local linealpha = nil
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha, "plot3 linealpha")
  end
  local linealphas = opts.linealphas
  if linealphas ~= nil then
    if #linealphas ~= #xv then
      error("plot3 linealphas must have one entry per point")
    end
    for index = 1, #linealphas do
      linealphas[index] = util.check_alpha(linealphas[index],
        "plot3 linealphas[" .. index .. "]")
    end
    linealpha = linealphas[1]
  end
  local markerfillalpha = nil
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "plot3 markerfillalpha")
  end
  local markeralpha = nil
  if opts.markeralpha ~= nil then
    markeralpha = util.check_alpha(opts.markeralpha, "plot3 markeralpha")
  end
  local markerfacecolors = opts.markerfacecolors
  if markerfacecolors ~= nil then
    if #markerfacecolors ~= #xv then
      error("plot3 markerfacecolors must have one entry per point")
    end
    for index = 1, #markerfacecolors do
      markerfacecolors[index] = util.check_color(markerfacecolors[index],
        "plot3 markerfacecolors[" .. index .. "]")
    end
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #xv then
      error("plot3 markerfacecolor must have one entry per point")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "plot3 markerfacecolor[" .. index .. "]")
    end
    markerfacecolor = markerfacecolors[1]
  end
  local markerfillalphas = opts.markerfillalphas
  if markerfillalphas ~= nil then
    if #markerfillalphas ~= #xv then
      error("plot3 markerfillalphas must have one entry per point")
    end
    for index = 1, #markerfillalphas do
      markerfillalphas[index] = util.check_alpha(markerfillalphas[index],
        "plot3 markerfillalphas[" .. index .. "]")
    end
  end
  local markeralphas = opts.markeralphas
  if markeralphas ~= nil then
    if #markeralphas ~= #xv then
      error("plot3 markeralphas must have one entry per point")
    end
    for index = 1, #markeralphas do
      markeralphas[index] = util.check_alpha(markeralphas[index],
        "plot3 markeralphas[" .. index .. "]")
    end
  end
  local markers = opts.markers
  if markers ~= nil then
    if #markers ~= #xv then
      error("plot3 markers must have one entry per point")
    end
    for index = 1, #markers do
      if not MARKERS[markers[index]] then
        error("plot3 markers must be circle, square, triangle, diamond, cross, or x")
      end
    end
  end
  local markersize = opts.markersize or 3
  if type(markersize) ~= "number" or markersize <= 0 then
    error("plot3 markersize must be positive")
  end
  local markersizes = opts.markersizes
  if markersizes ~= nil then
    if #markersizes ~= #xv then
      error("plot3 markersizes must have one entry per point")
    end
    for index = 1, #markersizes do
      if type(markersizes[index]) ~= "number" or markersizes[index] <= 0 then
        error("plot3 markersizes must be positive")
      end
    end
  else
    markersizes = opts.sizes
    if markersizes ~= nil then
      if #markersizes ~= #xv then
        error("plot3 sizes must have one entry per point")
      end
      for index = 1, #markersizes do
        if type(markersizes[index]) ~= "number" or markersizes[index] <= 0 then
          error("plot3 sizes must be positive")
        end
      end
    end
  end
  local markerangle = opts.markerangle or 0
  if type(markerangle) ~= "number" then
    error("plot3 markerangle must be a number")
  end
  local markerangles = opts.markerangles
  if markerangles ~= nil then
    if #markerangles ~= #xv then
      error("plot3 markerangles must have one entry per point")
    end
    for index = 1, #markerangles do
      if type(markerangles[index]) ~= "number" then
        error("plot3 markerangles must be numbers")
      end
    end
    markerangle = markerangles[1]
  end
  local markeredgecolor = opts.markeredgecolor
  if markeredgecolor ~= nil and type(markeredgecolor) ~= "table" then
    markeredgecolor = util.check_color(markeredgecolor,
      "plot3 markeredgecolor")
  end
  local markeredgecolors = opts.markeredgecolors
  if markeredgecolors ~= nil then
    if #markeredgecolors ~= #xv then
      error("plot3 markeredgecolors must have one entry per point")
    end
  elseif type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= #xv then
      error("plot3 markeredgecolor must have one entry per point")
    end
    markeredgecolors = {}
    for index = 1, #xv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolor[index],
        "plot3 markeredgecolor[" .. index .. "]")
    end
    markeredgecolor = markeredgecolors[1]
  end
  local markeredgewidth = opts.markeredgewidth or 1
  local markeredgewidths = opts.markeredgewidths
  if markeredgewidths ~= nil then
    if #markeredgewidths ~= #xv then
      error("plot3 markeredgewidths must have one entry per point")
    end
    for index = 1, #markeredgewidths do
      if type(markeredgewidths[index]) ~= "number" or
          markeredgewidths[index] < 0 then
        error("plot3 markeredgewidths must be non-negative")
      end
    end
    markeredgewidth = markeredgewidths[1]
  elseif type(markeredgewidth) == "table" then
    markeredgewidths = {}
    if #markeredgewidth ~= #xv then
      error("plot3 markeredgewidth must have one entry per point")
    end
    for index = 1, #xv do
      local value = markeredgewidth[index]
      if type(value) ~= "number" or value < 0 then
        error("plot3 markeredgewidth must be non-negative")
      end
      markeredgewidths[index] = value
    end
    markeredgewidth = markeredgewidths[1]
  elseif type(markeredgewidth) ~= "number" or markeredgewidth < 0 then
    error("plot3 markeredgewidth must be non-negative")
  end
  local markeredgealphas = opts.markeredgealphas
  local markeredgealpha = 1
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "plot3 markeredgealpha")
  end
  if markeredgealphas ~= nil then
    if #markeredgealphas ~= #xv then
      error("plot3 markeredgealphas must have one entry per point")
    end
    for index = 1, #markeredgealphas do
      local value = markeredgealphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("plot3 markeredgealphas must be in [0, 1]")
      end
    end
    markeredgealpha = markeredgealphas[1]
  end
  local markeredgejoin = opts.markeredgejoin
  if markeredgejoin ~= nil and markeredgejoin ~= "miter" and
      markeredgejoin ~= "round" and markeredgejoin ~= "bevel" then
    error("plot3 markeredgejoin must be miter, round, or bevel")
  end
  local markeredgejoins = opts.markeredgejoins
  if markeredgejoins ~= nil then
    if #markeredgejoins ~= #xv then
      error("plot3 markeredgejoins must have one entry per point")
    end
    for index = 1, #markeredgejoins do
      local value = markeredgejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        error("plot3 markeredgejoins must be miter, round, or bevel")
      end
    end
  end
  local markeredgecap = opts.markeredgecap
  if markeredgecap ~= nil and markeredgecap ~= "round" and
      markeredgecap ~= "butt" and markeredgecap ~= "square" then
    error("plot3 markeredgecap must be round, butt, or square")
  end
  local markeredgecaps = opts.markeredgecaps
  if markeredgecaps ~= nil then
    if #markeredgecaps ~= #xv then
      error("plot3 markeredgecaps must have one entry per point")
    end
    for index = 1, #markeredgecaps do
      local value = markeredgecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        error("plot3 markeredgecaps must be round, butt, or square")
      end
    end
  end
  local markeredgelinestyle = opts.markeredgelinestyle or "solid"
  if markeredgelinestyle ~= "solid" and markeredgelinestyle ~= "dashed" and
      markeredgelinestyle ~= "dotted" and markeredgelinestyle ~= "none" then
    error("plot3 markeredgelinestyle must be solid, dashed, dotted, or none")
  end
  local markeredgelinestyles
  if opts.markeredgelinestyles ~= nil then
    if #opts.markeredgelinestyles ~= #xv then
      error("plot3 markeredgelinestyles must have one entry per point")
    end
    markeredgelinestyles = {}
    for index = 1, #opts.markeredgelinestyles do
      local value = opts.markeredgelinestyles[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" and
          value ~= "none" then
        error("plot3 markeredgelinestyles must be solid, dashed, dotted, or none")
      end
      markeredgelinestyles[index] = value
    end
  end
  local markerhatch_arg = opts.markerhatch
  if markerhatch_arg == nil then markerhatch_arg = opts.hatch end
  local markerhatch
  if markerhatch_arg ~= nil then
    if type(markerhatch_arg) ~= "string" or not HATCH_PATTERNS[markerhatch_arg] then
      error("plot3 markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    markerhatch = markerhatch_arg
  end
  local markerhatches_arg = opts.markerhatches
  if markerhatches_arg == nil then markerhatches_arg = opts.hatches end
  local markerhatches
  if markerhatches_arg ~= nil then
    if #markerhatches_arg ~= #xv then
      error("plot3 markerhatches must have one entry per point")
    end
    markerhatches = {}
    for index = 1, #xv do
      local value = markerhatches_arg[index]
      if type(value) ~= "string" or not HATCH_PATTERNS[value] then
        error("plot3 markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      markerhatches[index] = value
    end
  end
  self._series[#self._series + 1] = { kind = "line", x = xv, y = yv, z = zv,
    markerhatch = markerhatch, markerhatches = markerhatches,
    color = opts.color or "#1f77b4", label = opts.label,
    linewidth = linewidth, linestyle = linestyle, linecap = linecap,
    linejoin = linejoin, linecaps = linecaps, linejoins = linejoins, colors = colors, linewidths = linewidths, linestyles = linestyles,
    alpha = alpha, linealpha = linealpha, linealphas = linealphas,
    alphas = alphas, marker = marker, markers = markers,
    markerfacecolor = markerfacecolor, markerfillalpha = markerfillalpha,
    markeralpha = markeralpha, markerfacecolors = markerfacecolors,
    markerfillalphas = markerfillalphas, markeralphas = markeralphas,
    markersize = markersize, markersizes = markersizes,
    markerangle = markerangle, markerangles = markerangles,
    markeredgecolor = markeredgecolor,
    markeredgecolors = markeredgecolors,
    markeredgewidth = markeredgewidth, markeredgewidths = markeredgewidths,
    markeredgealpha = markeredgealpha,
    markeredgealphas = markeredgealphas,
    markeredgejoin = markeredgejoin, markeredgejoins = markeredgejoins,
    markeredgecap = markeredgecap, markeredgecaps = markeredgecaps,
    markeredgelinestyle = markeredgelinestyle,
    markeredgelinestyles = markeredgelinestyles }
  return self
end

function Axes3D:scatter(x, y, z, opts)
  local xv, yv, zv = sequence(x, "scatter3 x"), sequence(y, "scatter3 y"),
    sequence(z, "scatter3 z")
  if #xv ~= #yv or #xv ~= #zv then error("scatter3 vectors must match") end
  opts = opts or {}
  local markersize = opts.markersize or 3
  if type(markersize) ~= "number" or markersize <= 0 then
    error("scatter3 markersize must be positive")
  end
  local marker = opts.marker or "circle"
  if not MARKERS[marker] then
    error("scatter3 marker must be circle, square, triangle, diamond, cross, or x")
  end
  local markersizes = opts.markersizes
  if markersizes ~= nil then
    if #markersizes ~= #xv then
      error("scatter3 markersizes must have one entry per point")
    end
    for index = 1, #markersizes do
      if type(markersizes[index]) ~= "number" or markersizes[index] <= 0 then
        error("scatter3 markersizes must be positive")
      end
    end
  else
    markersizes = opts.sizes
    if markersizes ~= nil then
      if #markersizes ~= #xv then
        error("scatter3 sizes must have one entry per point")
      end
      for index = 1, #markersizes do
        if type(markersizes[index]) ~= "number" or markersizes[index] <= 0 then
          error("scatter3 sizes must be positive")
        end
      end
    end
  end
  local markers = opts.markers
  if markers ~= nil then
    if #markers ~= #xv then
      error("scatter3 markers must have one entry per point")
    end
    for index = 1, #markers do
      if not MARKERS[markers[index]] then
        error("scatter3 markers must be circle, square, triangle, diamond, cross, or x")
      end
    end
  end
  local colors = opts.colors
  if colors ~= nil then
    if #colors ~= #xv then
      error("scatter3 colors must have one entry per point")
    end
  end
  local markerfacecolor = opts.markerfacecolor
  if markerfacecolor ~= nil and type(markerfacecolor) ~= "table" then
    markerfacecolor = util.check_color(markerfacecolor,
      "scatter3 markerfacecolor")
  end
  local markerfacecolors = opts.markerfacecolors
  if markerfacecolors ~= nil then
    if #markerfacecolors ~= #xv then
      error("scatter3 markerfacecolors must have one entry per point")
    end
    for index = 1, #markerfacecolors do
      markerfacecolors[index] = util.check_color(markerfacecolors[index],
        "scatter3 markerfacecolors[" .. index .. "]")
    end
  elseif type(markerfacecolor) == "table" then
    if #markerfacecolor ~= #xv then
      error("scatter3 markerfacecolor must have one entry per point")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(markerfacecolor[index],
        "scatter3 markerfacecolor[" .. index .. "]")
    end
    markerfacecolor = markerfacecolors[1]
  end
  local alphas
  local alpha = opts.alpha or 1
  if opts.alphas ~= nil then alpha = opts.alphas end
  if type(alpha) == "table" then
    if #alpha ~= #xv then
      error("scatter3 alpha must have one entry per point")
    end
    alphas = {}
    for index = 1, #alpha do
      local value = alpha[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("scatter3 alpha must be in [0, 1]")
      end
      alphas[index] = value
    end
    alpha = alphas[1]
  elseif type(alpha) ~= "number" or alpha < 0 or alpha > 1 then
    error("scatter3 alpha must be in [0, 1]")
  end
  local edgecolors = opts.edgecolors
  local edgecolor = opts.edgecolor
  if edgecolors ~= nil then
    if #edgecolors ~= #xv then
      error("scatter3 edgecolors must have one entry per point")
    end
    edgecolor = edgecolors[1]
  end
  local edgewidths
  local edgewidth = opts.edgewidth or 1
  if opts.edgewidths ~= nil then edgewidth = opts.edgewidths end
  if type(edgewidth) == "table" then
    if #edgewidth ~= #xv then
      error("scatter3 edgewidth must have one entry per point")
    end
    edgewidths = {}
    for index = 1, #edgewidth do
      local value = edgewidth[index]
      if type(value) ~= "number" or value < 0 then
        error("scatter3 edgewidth must be non-negative")
      end
      edgewidths[index] = value
    end
    edgewidth = edgewidths[1]
  elseif type(edgewidth) ~= "number" or edgewidth < 0 then
    error("scatter3 edgewidth must be non-negative")
  end
  local markerangle = opts.markerangle or 0
  if type(markerangle) ~= "number" then
    error("scatter3 markerangle must be a number")
  end
  local markerangles = opts.markerangles
  if markerangles ~= nil then
    if #markerangles ~= #xv then
      error("scatter3 markerangles must have one entry per point")
    end
    for index = 1, #markerangles do
      if type(markerangles[index]) ~= "number" then
        error("scatter3 markerangles must be numbers")
      end
    end
    markerangle = markerangles[1]
  end
  local edgealphas
  local edgealpha
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "scatter3 edgealpha")
  end
  if opts.edgealphas ~= nil then
    if #opts.edgealphas ~= #xv then
      error("scatter3 edgealphas must have one entry per point")
    end
    edgealphas = {}
    for index = 1, #opts.edgealphas do
      local value = opts.edgealphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("scatter3 edgealphas must be in [0, 1]")
      end
      edgealphas[index] = value
    end
    edgealpha = edgealphas[1]
  end
  local edgejoin = opts.edgejoin
  if edgejoin ~= nil and edgejoin ~= "miter" and edgejoin ~= "round" and
      edgejoin ~= "bevel" then
    error("scatter3 edgejoin must be miter, round, or bevel")
  end
  local edgejoins = opts.edgejoins
  if edgejoins ~= nil then
    if #edgejoins ~= #xv then
      error("scatter3 edgejoins must have one entry per point")
    end
    for index = 1, #edgejoins do
      local value = edgejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        error("scatter3 edgejoins must be miter, round, or bevel")
      end
    end
  end
  local edgecap = opts.edgecap
  if edgecap ~= nil and edgecap ~= "round" and edgecap ~= "butt" and
      edgecap ~= "square" then
    error("scatter3 edgecap must be round, butt, or square")
  end
  local edgecaps = opts.edgecaps
  if edgecaps ~= nil then
    if #edgecaps ~= #xv then
      error("scatter3 edgecaps must have one entry per point")
    end
    for index = 1, #edgecaps do
      local value = edgecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        error("scatter3 edgecaps must be round, butt, or square")
      end
    end
  end
  local edgelinestyle = opts.edgelinestyle or "solid"
  if edgelinestyle ~= "solid" and edgelinestyle ~= "dashed" and
      edgelinestyle ~= "dotted" and edgelinestyle ~= "none" then
    error("scatter3 edgelinestyle must be solid, dashed, dotted, or none")
  end
  local edgelinestyles
  if opts.edgelinestyles ~= nil then
    if #opts.edgelinestyles ~= #xv then
      error("scatter3 edgelinestyles must have one entry per point")
    end
    edgelinestyles = {}
    for index = 1, #opts.edgelinestyles do
      local value = opts.edgelinestyles[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" and
          value ~= "none" then
        error("scatter3 edgelinestyles must be solid, dashed, dotted, or none")
      end
      edgelinestyles[index] = value
    end
  end
  local fillalphas
  local fillalpha
  if opts.fillalpha ~= nil then
    fillalpha = util.check_alpha(opts.fillalpha, "scatter3 fillalpha")
  end
  if opts.markerfillalpha ~= nil then
    fillalpha = util.check_alpha(opts.markerfillalpha,
      "scatter3 markerfillalpha")
  end
  if opts.fillalphas ~= nil then
    if #opts.fillalphas ~= #xv then
      error("scatter3 fillalphas must have one entry per point")
    end
    fillalphas = {}
    for index = 1, #opts.fillalphas do
      local value = opts.fillalphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("scatter3 fillalphas must be in [0, 1]")
      end
      fillalphas[index] = value
    end
    fillalpha = fillalphas[1]
  end
  if opts.markerfillalphas ~= nil then
    if #opts.markerfillalphas ~= #xv then
      error("scatter3 markerfillalphas must have one entry per point")
    end
    fillalphas = {}
    for index = 1, #opts.markerfillalphas do
      local value = opts.markerfillalphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("scatter3 markerfillalphas must be in [0, 1]")
      end
      fillalphas[index] = value
    end
    fillalpha = fillalphas[1]
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_PATTERNS[opts.hatch] then
      error("scatter3 hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches
  if opts.hatches ~= nil then
    if #opts.hatches ~= #xv then
      error("scatter3 hatches must have one entry per point")
    end
    hatches = {}
    for index = 1, #xv do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_PATTERNS[value] then
        error("scatter3 hatches must be /, \\, |, -, +, x, ., or o")
      end
      hatches[index] = value
    end
  end
  self._series[#self._series + 1] = { kind = "scatter", x = xv, y = yv,
    hatch = hatch, hatches = hatches,
    z = zv, color = opts.color or "#ff7f0e", label = opts.label,
    markersize = markersize, markersizes = markersizes, marker = marker,
    markers = markers, colors = colors,
    markerfacecolor = markerfacecolor,
    markerfacecolors = markerfacecolors, alpha = alpha, alphas = alphas,
    edgecolor = edgecolor, edgecolors = edgecolors, edgewidth = edgewidth,
    edgewidths = edgewidths, markerangle = markerangle,
    markerangles = markerangles, edgealpha = edgealpha,
    edgealphas = edgealphas, fillalpha = fillalpha, fillalphas = fillalphas,
    edgejoin = edgejoin, edgejoins = edgejoins,
    edgecap = edgecap, edgecaps = edgecaps,
    edgelinestyle = edgelinestyle, edgelinestyles = edgelinestyles }
  return self
end

function Axes3D:view(elev, azim)
  if type(elev) ~= "number" or type(azim) ~= "number" then
    error("view expects numeric elev and azim")
  end
  self.elev, self.azim = elev, azim
  return self
end

function Axes3D:set_dist(value)
  if type(value) ~= "number" or value <= 0 then
    error("figure3d set_dist expects a positive number")
  end
  self.dist = value
  return self
end

function Axes3D:box_aspect(x, y, z)
  if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" or
      x <= 0 or y <= 0 or z <= 0 then
    error("figure3d box_aspect expects three positive numbers")
  end
  self._box_aspect = { x, y, z }
  return self
end

function Axes3D:xlim(lo, hi) self._xlim = { lo, hi }; return self end
function Axes3D:ylim(lo, hi) self._ylim = { lo, hi }; return self end
function Axes3D:zlim(lo, hi) self._zlim = { lo, hi }; return self end

function Axes3D:surface(x, y, z, opts)
  local data = require("luaplotlib.data")
  local rows, cols, zz = data.matrix(z, "surface z")
  local xx = x
  local yy = y
  if type(x) ~= "table" or type(x[1]) ~= "table" then
    if #x < cols then
      error("surface x must have at least " .. cols .. " entries")
    end
    xx = {}
    for r = 1, rows do
      xx[r] = {}
      for c = 1, cols do xx[r][c] = x[c] end
    end
  end
  if type(y) ~= "table" or type(y[1]) ~= "table" then
    if #y < rows then
      error("surface y must have at least " .. rows .. " entries")
    end
    yy = {}
    for r = 1, rows do
      yy[r] = {}
      for c = 1, cols do yy[r][c] = y[r] end
    end
  end
  opts = opts or {}
  local linewidth = opts.linewidth or 1
  if type(linewidth) ~= "number" or linewidth < 0 then
    error("surface linewidth must be non-negative")
  end
  local alpha = opts.alpha or 1
  if type(alpha) ~= "number" or alpha < 0 or alpha > 1 then
    error("surface alpha must be in [0, 1]")
  end
  local showrows = opts.showrows
  if showrows == nil then showrows = true end
  if type(showrows) ~= "boolean" then
    error("surface showrows must be a boolean")
  end
  local showcols = opts.showcols
  if showcols == nil then showcols = true end
  if type(showcols) ~= "boolean" then
    error("surface showcols must be a boolean")
  end
  local wirecolor = opts.wirecolor
  if wirecolor ~= nil then
    wirecolor = util.check_color(wirecolor, "surface wirecolor")
  end
  local wirealpha = opts.wirealpha
  if wirealpha ~= nil then
    wirealpha = util.check_alpha(wirealpha, "surface wirealpha")
  end
  local wirelinestyle = opts.wirelinestyle or "solid"
  if not LINESTYLES[wirelinestyle] then
    error("surface wirelinestyle must be solid, dashed, or dotted")
  end
  local wirelinecap = opts.wirelinecap
  if wirelinecap ~= nil and wirelinecap ~= "round" and
      wirelinecap ~= "butt" and wirelinecap ~= "square" then
    error("surface wirelinecap must be round, butt, or square")
  end
  local wirelinejoin = opts.wirelinejoin
  if wirelinejoin ~= nil and wirelinejoin ~= "miter" and
      wirelinejoin ~= "round" and wirelinejoin ~= "bevel" then
    error("surface wirelinejoin must be miter, round, or bevel")
  end
  local wirewidth = opts.wirewidth
  if wirewidth ~= nil and (type(wirewidth) ~= "number" or wirewidth < 0) then
    error("surface wirewidth must be non-negative")
  end
  local colcolor = opts.colcolor
  if colcolor ~= nil then
    colcolor = util.check_color(colcolor, "surface colcolor")
  end
  local colalpha = opts.colalpha
  if colalpha ~= nil then
    colalpha = util.check_alpha(colalpha, "surface colalpha")
  end
  local colwidth = opts.colwidth
  if colwidth ~= nil and (type(colwidth) ~= "number" or colwidth < 0) then
    error("surface colwidth must be non-negative")
  end
  local collinestyle = opts.collinestyle or "solid"
  if not LINESTYLES[collinestyle] then
    error("surface collinestyle must be solid, dashed, or dotted")
  end
  local collinecap = opts.collinecap
  if collinecap ~= nil and collinecap ~= "round" and
      collinecap ~= "butt" and collinecap ~= "square" then
    error("surface collinecap must be round, butt, or square")
  end
  local collinejoin = opts.collinejoin
  if collinejoin ~= nil and collinejoin ~= "miter" and
      collinejoin ~= "round" and collinejoin ~= "bevel" then
    error("surface collinejoin must be miter, round, or bevel")
  end
  local wirecolors = opts.wirecolors
  if wirecolors ~= nil then
    if #wirecolors ~= rows then
      error("surface wirecolors must have one color per row")
    end
  end
  local wirewidths = opts.wirewidths
  if wirewidths ~= nil then
    if #wirewidths ~= rows then
      error("surface wirewidths must have one value per row")
    end
    for index = 1, #wirewidths do
      if type(wirewidths[index]) ~= "number" or wirewidths[index] < 0 then
        error("surface wirewidths must be non-negative")
      end
    end
  end
  local wirealphas = opts.wirealphas
  if wirealphas ~= nil then
    if #wirealphas ~= rows then
      error("surface wirealphas must have one value per row")
    end
    for index = 1, #wirealphas do
      local value = wirealphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("surface wirealphas must be in [0, 1]")
      end
    end
  end
  local wirelinestyles = opts.wirelinestyles
  if wirelinestyles ~= nil then
    if #wirelinestyles ~= rows then
      error("surface wirelinestyles must have one style per row")
    end
    for index = 1, #wirelinestyles do
      if not LINESTYLES[wirelinestyles[index]] then
        error("surface wirelinestyles must be solid, dashed, or dotted")
      end
    end
  end
  local wirelinecaps = opts.wirelinecaps
  if wirelinecaps ~= nil then
    if #wirelinecaps ~= rows then
      error("surface wirelinecaps must have one cap per row")
    end
    for index = 1, #wirelinecaps do
      local value = wirelinecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        error("surface wirelinecaps must be round, butt, or square")
      end
    end
  end
  local wirelinejoins = opts.wirelinejoins
  if wirelinejoins ~= nil then
    if #wirelinejoins ~= rows then
      error("surface wirelinejoins must have one join per row")
    end
    for index = 1, #wirelinejoins do
      local value = wirelinejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        error("surface wirelinejoins must be miter, round, or bevel")
      end
    end
  end
  local colcolors = opts.colcolors
  if colcolors ~= nil and #colcolors ~= cols then
    error("surface colcolors must have one color per column")
  end
  local colwidths = opts.colwidths
  if colwidths ~= nil then
    if #colwidths ~= cols then
      error("surface colwidths must have one value per column")
    end
    for index = 1, #colwidths do
      if type(colwidths[index]) ~= "number" or colwidths[index] < 0 then
        error("surface colwidths must be non-negative")
      end
    end
  end
  local colalphas = opts.colalphas
  if colalphas ~= nil then
    if #colalphas ~= cols then
      error("surface colalphas must have one value per column")
    end
    for index = 1, #colalphas do
      local value = colalphas[index]
      if type(value) ~= "number" or value < 0 or value > 1 then
        error("surface colalphas must be in [0, 1]")
      end
    end
  end
  local collinestyles = opts.collinestyles
  if collinestyles ~= nil then
    if #collinestyles ~= cols then
      error("surface collinestyles must have one style per column")
    end
    for index = 1, #collinestyles do
      if not LINESTYLES[collinestyles[index]] then
        error("surface collinestyles must be solid, dashed, or dotted")
      end
    end
  end
  local collinecaps = opts.collinecaps
  if collinecaps ~= nil then
    if #collinecaps ~= cols then
      error("surface collinecaps must have one cap per column")
    end
    for index = 1, #collinecaps do
      local value = collinecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        error("surface collinecaps must be round, butt, or square")
      end
    end
  end
  local collinejoins = opts.collinejoins
  if collinejoins ~= nil then
    if #collinejoins ~= cols then
      error("surface collinejoins must have one join per column")
    end
    for index = 1, #collinejoins do
      local value = collinejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        error("surface collinejoins must be miter, round, or bevel")
      end
    end
  end
  self._series[#self._series + 1] = {
    kind = "surface", x = xx, y = yy, z = zz, rows = rows, cols = cols,
    color = opts.color or "#1f77b4", label = opts.label,
    linewidth = linewidth, alpha = alpha,
    showrows = showrows, showcols = showcols,
    wirecolor = wirecolor, wirealpha = wirealpha,
    wirelinestyle = wirelinestyle, wirewidth = wirewidth,
    colcolor = colcolor, colalpha = colalpha,
    colwidth = colwidth, collinestyle = collinestyle,
    wirecolors = wirecolors, wirewidths = wirewidths,
    wirealphas = wirealphas, wirelinestyles = wirelinestyles,
    colcolors = colcolors, colwidths = colwidths,
    colalphas = colalphas, collinestyles = collinestyles,
    wirelinecap = wirelinecap, collinecap = collinecap,
    wirelinecaps = wirelinecaps, collinecaps = collinecaps,
    wirelinejoin = wirelinejoin, collinejoin = collinejoin,
    wirelinejoins = wirelinejoins, collinejoins = collinejoins,
  }
  return self
end

function Axes3D:mesh(x, y, z, opts)
  return self:surface(x, y, z, opts)
end

function Axes3D:title(text, opts)
  self._title = text
  if opts ~= nil then
    opts = util.check_options(opts, {
      fontsize = true, color = true, fontweight = true,
      fontstyle = true, alpha = true, backgroundcolor = true,
      backgroundalpha = true, backgroundpad = true, backgroundcorner = true,
      backgroundhatch = true,
      backgroundedgecolor = true, backgroundedgewidth = true,
      backgroundedgealpha = true, backgroundlinestyle = true,
      backgroundlinejoin = true, backgroundlinecap = true,
      halocolor = true, halowidth = true, haloalpha = true,
    }, "figure3d title")
    if opts.fontsize ~= nil then
      self._title_fontsize = util.check_number(opts.fontsize,
        "figure3d title fontsize", 0.1)
    end
    if opts.color ~= nil then
      self._title_color = util.check_color(opts.color,
        "figure3d title color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        error("figure3d title fontweight must be normal or bold")
      end
      self._title_fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        error("figure3d title fontstyle must be normal or italic")
      end
      self._title_fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      self._title_alpha = util.check_alpha(opts.alpha,
        "figure3d title alpha")
    end
  end
  if opts ~= nil and opts.backgroundcolor ~= nil then
    self._title_backgroundcolor = util.check_color(opts.backgroundcolor,
      "figure3d title backgroundcolor")
  end
  if opts ~= nil and opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_PATTERNS[opts.backgroundhatch] then
      error("figure3d title backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._title_backgroundhatch = opts.backgroundhatch
  end
  if opts ~= nil and opts.backgroundalpha ~= nil then
    self._title_backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "figure3d title backgroundalpha")
  end
  if opts ~= nil and opts.backgroundpad ~= nil then
    self._title_backgroundpad = util.check_number(opts.backgroundpad,
      "figure3d title backgroundpad", 0)
  end
  if opts ~= nil and opts.backgroundcorner ~= nil then
    self._title_backgroundcorner = util.check_number(opts.backgroundcorner,
      "figure3d title backgroundcorner", 0)
  end
  if opts ~= nil and opts.backgroundedgecolor ~= nil then
    self._title_backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "figure3d title backgroundedgecolor")
  end
  if opts ~= nil and opts.backgroundedgewidth ~= nil then
    self._title_backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "figure3d title backgroundedgewidth", 0)
  end
  if opts ~= nil and opts.backgroundedgealpha ~= nil then
    self._title_backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "figure3d title backgroundedgealpha")
  end
  if opts ~= nil and opts.backgroundlinestyle ~= nil then
    if opts.backgroundlinestyle ~= "solid" and
        opts.backgroundlinestyle ~= "dashed" and
        opts.backgroundlinestyle ~= "dotted" then
      error("figure3d title backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._title_backgroundlinestyle = opts.backgroundlinestyle
  end
  if opts ~= nil and opts.backgroundlinejoin ~= nil then
    if opts.backgroundlinejoin ~= "miter" and
        opts.backgroundlinejoin ~= "round" and
        opts.backgroundlinejoin ~= "bevel" then
      error("figure3d title backgroundlinejoin must be miter, round, or bevel")
    end
    self._title_backgroundlinejoin = opts.backgroundlinejoin
  end
  if opts ~= nil and opts.backgroundlinecap ~= nil then
    if opts.backgroundlinecap ~= "round" and
        opts.backgroundlinecap ~= "butt" and
        opts.backgroundlinecap ~= "square" then
      error("figure3d title backgroundlinecap must be round, butt, or square")
    end
    self._title_backgroundlinecap = opts.backgroundlinecap
  end
  if opts ~= nil and opts.halocolor ~= nil then
    self._title_halocolor = util.check_color(opts.halocolor,
      "figure3d title halocolor")
  end
  if opts ~= nil and opts.halowidth ~= nil then
    self._title_halowidth = util.check_number(opts.halowidth,
      "figure3d title halowidth", 0)
  end
  if opts ~= nil and opts.haloalpha ~= nil then
    self._title_haloalpha = util.check_alpha(opts.haloalpha,
      "figure3d title haloalpha")
  end
  return self
end

function Axes3D:xlabel(text) self._xlabel = text; return self end
function Axes3D:ylabel(text) self._ylabel = text; return self end
function Axes3D:zlabel(text) self._zlabel = text; return self end

function Axes3D:axes_label_style(opts)
  opts = util.check_options(opts, { fontsize = true, color = true,
      fontstyle = true, fontweight = true, alpha = true,
      backgroundcolor = true, backgroundalpha = true, backgroundpad = true,
      backgroundcorner = true, backgroundhatch = true,
      backgroundedgecolor = true,
      backgroundedgewidth = true, backgroundedgealpha = true,
      backgroundlinestyle = true, backgroundlinejoin = true,
      backgroundlinecap = true,
      halocolor = true, halowidth = true,
      haloalpha = true }, "figure3d axes label style")
  if opts.fontsize ~= nil then
    self._label_fontsize = util.check_number(opts.fontsize,
      "figure3d label fontsize", 0.1)
  end
  if opts.color ~= nil then
    self._label_color = util.check_color(opts.color,
      "figure3d label color")
  end
  if opts.fontstyle ~= nil then
    if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
      error("figure3d axes label fontstyle must be normal or italic")
    end
    self._label_fontstyle = opts.fontstyle
  end
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      error("figure3d axes label fontweight must be normal or bold")
    end
    self._label_fontweight = opts.fontweight
  end
  if opts.alpha ~= nil then
    self._label_alpha = util.check_alpha(opts.alpha,
      "figure3d axes label alpha")
  end
  if opts.backgroundcolor ~= nil then
    self._label_backgroundcolor = util.check_color(opts.backgroundcolor,
      "figure3d label backgroundcolor")
  end
  if opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_PATTERNS[opts.backgroundhatch] then
      error("figure3d label backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._label_backgroundhatch = opts.backgroundhatch
  end
  if opts.backgroundalpha ~= nil then
    self._label_backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "figure3d label backgroundalpha")
  end
  if opts.backgroundpad ~= nil then
    self._label_backgroundpad = util.check_number(opts.backgroundpad,
      "figure3d label backgroundpad", 0)
  end
  if opts.backgroundcorner ~= nil then
    self._label_backgroundcorner = util.check_number(opts.backgroundcorner,
      "figure3d label backgroundcorner", 0)
  end
  if opts.backgroundedgecolor ~= nil then
    self._label_backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "figure3d label backgroundedgecolor")
  end
  if opts.backgroundedgewidth ~= nil then
    self._label_backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "figure3d label backgroundedgewidth", 0)
  end
  if opts.backgroundedgealpha ~= nil then
    self._label_backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "figure3d label backgroundedgealpha")
  end
  if opts.backgroundlinestyle ~= nil then
    if opts.backgroundlinestyle ~= "solid" and
        opts.backgroundlinestyle ~= "dashed" and
        opts.backgroundlinestyle ~= "dotted" then
      error("figure3d label backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._label_backgroundlinestyle = opts.backgroundlinestyle
  end
  if opts.backgroundlinejoin ~= nil then
    if opts.backgroundlinejoin ~= "miter" and
        opts.backgroundlinejoin ~= "round" and
        opts.backgroundlinejoin ~= "bevel" then
      error("figure3d label backgroundlinejoin must be miter, round, or bevel")
    end
    self._label_backgroundlinejoin = opts.backgroundlinejoin
  end
  if opts.backgroundlinecap ~= nil then
    if opts.backgroundlinecap ~= "round" and
        opts.backgroundlinecap ~= "butt" and
        opts.backgroundlinecap ~= "square" then
      error("figure3d label backgroundlinecap must be round, butt, or square")
    end
    self._label_backgroundlinecap = opts.backgroundlinecap
  end
  if opts.halocolor ~= nil then
    self._label_halocolor = util.check_color(opts.halocolor,
      "figure3d label halocolor")
  end
  if opts.halowidth ~= nil then
    self._label_halowidth = util.check_number(opts.halowidth,
      "figure3d label halowidth", 0)
  end
  if opts.haloalpha ~= nil then
    self._label_haloalpha = util.check_alpha(opts.haloalpha,
      "figure3d label haloalpha")
  end
  return self
end

function Axes3D:box_style(opts)
  opts = util.check_options(opts, { color = true, linewidth = true,
      linestyle = true, alpha = true, capstyle = true, linejoin = true },
      "figure3d box style")
  if opts.color ~= nil then
    self._box_color = util.check_color(opts.color, "figure3d box color")
  end
  if opts.linewidth ~= nil then
    self._box_linewidth = util.check_number(opts.linewidth,
      "figure3d box linewidth", 0)
  end
  if opts.linestyle ~= nil then
    if opts.linestyle ~= "solid" and opts.linestyle ~= "dashed" and
        opts.linestyle ~= "dotted" then
      error("figure3d box linestyle must be solid, dashed, or dotted")
    end
    self._box_linestyle = opts.linestyle
  end
  if opts.alpha ~= nil then
    self._box_alpha = util.check_alpha(opts.alpha, "figure3d box alpha")
  end
  if opts.capstyle ~= nil then
    if opts.capstyle ~= "round" and opts.capstyle ~= "butt" and
        opts.capstyle ~= "square" then
      error("figure3d box capstyle must be round, butt, or square")
    end
    self._box_capstyle = opts.capstyle
  end
  if opts.linejoin ~= nil then
    if opts.linejoin ~= "miter" and opts.linejoin ~= "round" and
        opts.linejoin ~= "bevel" then
      error("figure3d box linejoin must be miter, round, or bevel")
    end
    self._box_linejoin = opts.linejoin
  end
  return self
end

function Axes3D:tick_style(opts)
  opts = util.check_options(opts, { fontsize = true, color = true,
      fontstyle = true, fontweight = true, alpha = true,
      backgroundcolor = true, backgroundalpha = true, backgroundpad = true,
      backgroundcorner = true, backgroundhatch = true,
      backgroundedgecolor = true,
      backgroundedgewidth = true, backgroundedgealpha = true,
      backgroundlinestyle = true, backgroundlinejoin = true,
      backgroundlinecap = true,
      halocolor = true, halowidth = true,
      haloalpha = true }, "figure3d tick style")
  if opts.fontsize ~= nil then
    self._tick_fontsize = util.check_number(opts.fontsize,
      "figure3d tick fontsize", 0.1)
  end
  if opts.color ~= nil then
    self._tick_color = util.check_color(opts.color,
      "figure3d tick color")
  end
  if opts.fontstyle ~= nil then
    if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
      error("figure3d tick fontstyle must be normal or italic")
    end
    self._tick_fontstyle = opts.fontstyle
  end
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      error("figure3d tick fontweight must be normal or bold")
    end
    self._tick_fontweight = opts.fontweight
  end
  if opts.alpha ~= nil then
    self._tick_alpha = util.check_alpha(opts.alpha,
      "figure3d tick alpha")
  end
  if opts.backgroundcolor ~= nil then
    self._tick_backgroundcolor = util.check_color(opts.backgroundcolor,
      "figure3d tick backgroundcolor")
  end
  if opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_PATTERNS[opts.backgroundhatch] then
      error("figure3d tick backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._tick_backgroundhatch = opts.backgroundhatch
  end
  if opts.backgroundalpha ~= nil then
    self._tick_backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "figure3d tick backgroundalpha")
  end
  if opts.backgroundpad ~= nil then
    self._tick_backgroundpad = util.check_number(opts.backgroundpad,
      "figure3d tick backgroundpad", 0)
  end
  if opts.backgroundcorner ~= nil then
    self._tick_backgroundcorner = util.check_number(opts.backgroundcorner,
      "figure3d tick backgroundcorner", 0)
  end
  if opts.backgroundedgecolor ~= nil then
    self._tick_backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "figure3d tick backgroundedgecolor")
  end
  if opts.backgroundedgewidth ~= nil then
    self._tick_backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "figure3d tick backgroundedgewidth", 0)
  end
  if opts.backgroundedgealpha ~= nil then
    self._tick_backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "figure3d tick backgroundedgealpha")
  end
  if opts.backgroundlinestyle ~= nil then
    if opts.backgroundlinestyle ~= "solid" and
        opts.backgroundlinestyle ~= "dashed" and
        opts.backgroundlinestyle ~= "dotted" then
      error("figure3d tick backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._tick_backgroundlinestyle = opts.backgroundlinestyle
  end
  if opts.backgroundlinejoin ~= nil then
    if opts.backgroundlinejoin ~= "miter" and
        opts.backgroundlinejoin ~= "round" and
        opts.backgroundlinejoin ~= "bevel" then
      error("figure3d tick backgroundlinejoin must be miter, round, or bevel")
    end
    self._tick_backgroundlinejoin = opts.backgroundlinejoin
  end
  if opts.backgroundlinecap ~= nil then
    if opts.backgroundlinecap ~= "round" and
        opts.backgroundlinecap ~= "butt" and
        opts.backgroundlinecap ~= "square" then
      error("figure3d tick backgroundlinecap must be round, butt, or square")
    end
    self._tick_backgroundlinecap = opts.backgroundlinecap
  end
  if opts.halocolor ~= nil then
    self._tick_halocolor = util.check_color(opts.halocolor,
      "figure3d tick halocolor")
  end
  if opts.halowidth ~= nil then
    self._tick_halowidth = util.check_number(opts.halowidth,
      "figure3d tick halowidth", 0)
  end
  if opts.haloalpha ~= nil then
    self._tick_haloalpha = util.check_alpha(opts.haloalpha,
      "figure3d tick haloalpha")
  end
  return self
end

function Axes3D:facecolor(color)
  self._facecolor = util.check_color(color, "figure3d facecolor")
  return self
end

local function bounds(axes)
  local b = { minx = math.huge, maxx = -math.huge, miny = math.huge,
    maxy = -math.huge, minz = math.huge, maxz = -math.huge }
  for _, s in ipairs(axes._series) do
    if s.kind == "surface" then
      for r = 1, s.rows do for c = 1, s.cols do
        b.minx = math.min(b.minx, s.x[r][c]); b.maxx = math.max(b.maxx, s.x[r][c])
        b.miny = math.min(b.miny, s.y[r][c]); b.maxy = math.max(b.maxy, s.y[r][c])
        b.minz = math.min(b.minz, s.z[r][c]); b.maxz = math.max(b.maxz, s.z[r][c])
      end end
    else
    for i = 1, #s.x do
      b.minx = math.min(b.minx, s.x[i]); b.maxx = math.max(b.maxx, s.x[i])
      b.miny = math.min(b.miny, s.y[i]); b.maxy = math.max(b.maxy, s.y[i])
      b.minz = math.min(b.minz, s.z[i]); b.maxz = math.max(b.maxz, s.z[i])
    end
    end
  end
  if b.minx == math.huge then
    b = { minx=0,maxx=1,miny=0,maxy=1,minz=0,maxz=1 }
  end
  local function pad(lo, hi)
    if lo == hi then return lo - 0.5, hi + 0.5 end
    local p = (hi - lo) * 0.1
    return lo - p, hi + p
  end
  local x0, x1 = pad(b.minx, b.maxx)
  local y0, y1 = pad(b.miny, b.maxy)
  local z0, z1 = pad(b.minz, b.maxz)
  b.minx = axes._xlim and axes._xlim[1] or x0
  b.maxx = axes._xlim and axes._xlim[2] or x1
  b.miny = axes._ylim and axes._ylim[1] or y0
  b.maxy = axes._ylim and axes._ylim[2] or y1
  b.minz = axes._zlim and axes._zlim[1] or z0
  b.maxz = axes._zlim and axes._zlim[2] or z1
  return b
end

function Axes3D:to_svg()
  local b = bounds(self)
  local cx, cy = self.width / 2, self.height / 2 + 20
  local scale = math.min(self.width, self.height) * 0.28 / (self.dist or 1)
  local aspect = self._box_aspect or { 1, 1, 1 }
  local yaw, pitch = math.rad(self.azim), math.rad(self.elev)
  local function project(x, y, z)
    local nx = ((x - b.minx) / (b.maxx - b.minx) * 2 - 1) * aspect[1]
    local ny = ((y - b.miny) / (b.maxy - b.miny) * 2 - 1) * aspect[2]
    local nz = ((z - b.minz) / (b.maxz - b.minz) * 2 - 1) * aspect[3]
    local rx = nx * math.cos(yaw) - ny * math.sin(yaw)
    local ry = nx * math.sin(yaw) + ny * math.cos(yaw)
    local sx = rx
    local sy = ry * math.cos(pitch) - nz * math.sin(pitch)
    return cx + sx * scale, cy - sy * scale
  end
  local out = {}
  local function add(v) out[#out + 1] = v end
  add('<?xml version="1.0" encoding="UTF-8"?>')
  add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" role="img" aria-label="%s">',
    self.width, self.height, self.width, self.height,
    util.escape_xml(self._title or "3-D plot")))
  add('<rect class="background" width="'..self.width..'" height="'..self.height..'" fill="'..util.escape_xml(self._facecolor or "#ffffff")..'"/>')
  local hatch_seen = {}
  local hatch_defs = {}
  for _, s in ipairs(self._series) do
    local has_hatch = (s.kind == "scatter" and (s.hatch or s.hatches)) or
      (s.kind == "line" and (s.markerhatch or s.markerhatches))
    if has_hatch then
      for i = 1, #s.x do
        local hatch
        if s.kind == "scatter" then
          hatch = s.hatches and s.hatches[i] or s.hatch
        else
          hatch = s.markerhatches and s.markerhatches[i] or s.markerhatch
        end
        if hatch then
          local fill
          if s.kind == "scatter" then
            fill = s.markerfacecolors and s.markerfacecolors[i] or
              s.markerfacecolor or s.colors and s.colors[i] or s.color
          else
            fill = s.markerfacecolors and s.markerfacecolors[i] or
              s.markerfacecolor or s.colors and s.colors[i] or s.color
          end
          local key = hatch .. fill
          if not hatch_seen[key] then
            hatch_seen[key] = true
            local spec = HATCH_PATTERNS[hatch]
            if spec then
              hatch_defs[#hatch_defs + 1] = string.format(
                '<pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
                hatch_id(hatch, fill),
                spec.transform and
                  (' patternTransform="' .. spec.transform .. '"') or "")
              hatch_defs[#hatch_defs + 1] = ' <rect width="6" height="6" fill="' ..
                fill .. '" fill-opacity="0.15"/>'
              hatch_defs[#hatch_defs + 1] = ' ' .. spec.body
              hatch_defs[#hatch_defs + 1] = '</pattern>'
            end
          end
        end
      end
    end
  end
  for _, item in ipairs({
    { self._title_backgroundhatch, self._title_backgroundcolor },
    { self._label_backgroundhatch, self._label_backgroundcolor },
    { self._tick_backgroundhatch, self._tick_backgroundcolor },
  }) do
    local hatch, fill = item[1], item[2]
    if hatch and fill then
      local key = hatch .. fill
      if not hatch_seen[key] then
        hatch_seen[key] = true
        local spec = HATCH_PATTERNS[hatch]
        if spec then
          hatch_defs[#hatch_defs + 1] = string.format(
            '<pattern id="%s" patternUnits="userSpaceOnUse" width="6" height="6"%s>',
            hatch_id(hatch, fill),
            spec.transform and
              (' patternTransform="' .. spec.transform .. '"') or "")
          hatch_defs[#hatch_defs + 1] = ' <rect width="6" height="6" fill="' ..
            fill .. '" fill-opacity="0.15"/>'
          hatch_defs[#hatch_defs + 1] = ' ' .. spec.body
          hatch_defs[#hatch_defs + 1] = '</pattern>'
        end
      end
    end
  end
  if #hatch_defs > 0 then
    add('<defs>' .. table.concat(hatch_defs) .. '</defs>')
  end
  if self._title then
    local weight = (self._title_fontweight or "normal") ~= "normal" and
      string.format(' font-weight="%s"', self._title_fontweight) or ""
    local style = (self._title_fontstyle or "normal") ~= "normal" and
      string.format(' font-style="%s"', self._title_fontstyle) or ""
    local alpha = (self._title_alpha or 1) < 1 and
      string.format(' fill-opacity="%s"', util.fmt(self._title_alpha)) or ""
    local title_halo = ""
    if self._title_halocolor ~= nil and (self._title_halowidth or 2.5) > 0 then
      local opacity = (self._title_haloalpha or 1) < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(self._title_haloalpha)) or ""
      title_halo = string.format(
        ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
        self._title_halocolor, util.fmt(self._title_halowidth or 2.5),
        opacity)
    end
    if self._title_backgroundcolor ~= nil then
      local pad = self._title_backgroundpad or 3
      local title_size = self._title_fontsize or 18
      local text_width = #self._title * title_size * 0.62
      local edge = ""
      if self._title_backgroundedgecolor ~= nil then
        local edge_alpha = self._title_backgroundedgealpha or 1
        local edge_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local bg_dash = ""
        if self._title_backgroundlinestyle == "dashed" then
          bg_dash = ' stroke-dasharray="6 4"'
        elseif self._title_backgroundlinestyle == "dotted" then
          bg_dash = ' stroke-dasharray="2 3"'
        end
        local bg_join = self._title_backgroundlinejoin ~= nil and
          self._title_backgroundlinejoin ~= "miter" and
          string.format(' stroke-linejoin="%s"',
            self._title_backgroundlinejoin) or ""
        local bg_cap = self._title_backgroundlinecap ~= nil and
          self._title_backgroundlinecap ~= "butt" and
          string.format(' stroke-linecap="%s"',
            self._title_backgroundlinecap) or ""
        edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
          self._title_backgroundedgecolor,
          util.fmt(self._title_backgroundedgewidth or 1), edge_opacity,
          bg_dash, bg_join, bg_cap)
      end
      local title_fill = self._title_backgroundcolor
      if self._title_backgroundhatch then
        title_fill = "url(#" ..
          hatch_id(self._title_backgroundhatch, title_fill) .. ")"
      end
      add(string.format('<rect class="title-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
        util.fmt(cx - text_width / 2 - pad),
        util.fmt(28 - title_size + 2 - pad),
        util.fmt(text_width + 2 * pad), util.fmt(title_size + 2 * pad),
        util.fmt(self._title_backgroundcorner or 3),
        title_fill,
        util.fmt(self._title_backgroundalpha or 0.9), edge))
    end
    add(string.format('<text x="%s" y="28" font-size="%s" fill="%s" text-anchor="middle"%s%s%s%s>%s</text>',
      cx, util.fmt(self._title_fontsize or 18),
      util.escape_xml(self._title_color or "#222222"), weight, style, alpha,
      title_halo, util.escape_xml(self._title)))
  end
  add(string.format('<g class="axes3d" data-dist="%s" data-box-aspect="%s,%s,%s" data-nticks="%d" data-showbox="%s" stroke="%s" stroke-width="%s" fill="none">', util.fmt(self.dist or 1), util.fmt(aspect[1]), util.fmt(aspect[2]), util.fmt(aspect[3]), self.nticks or 5, self.showbox == false and "false" or "true", util.escape_xml(self._box_color or "#333333"), util.fmt(self._box_linewidth or 1)))
  local corners = {}
  for _, x in ipairs({b.minx,b.maxx}) do for _, y in ipairs({b.miny,b.maxy}) do for _, z in ipairs({b.minz,b.maxz}) do
    corners[#corners+1] = {x,y,z}
  end end end
  local pairs = {
    {1,2},{3,4},{5,6},{7,8},{1,3},{2,4},{5,7},{6,8},{1,5},{2,6},{3,7},{4,8}
  }
  if self.showbox ~= false then
    local dash = ""
    if self._box_linestyle == "dashed" then
      dash = ' stroke-dasharray="6 4"'
    elseif self._box_linestyle == "dotted" then
      dash = ' stroke-dasharray="2 3"'
    end
    local opacity = (self._box_alpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(self._box_alpha)) or ""
    local cap = self._box_capstyle ~= nil and
      string.format(' stroke-linecap="%s"', self._box_capstyle) or ""
    local join = self._box_linejoin ~= nil and self._box_linejoin ~= "miter" and
      string.format(' stroke-linejoin="%s"', self._box_linejoin) or ""
    for _, p in ipairs(pairs) do
      local a, c = corners[p[1]], corners[p[2]]
      local x1,y1 = project(a[1],a[2],a[3]); local x2,y2=project(c[1],c[2],c[3])
      add(string.format('<line class="axes3d-box-line" x1="%s" y1="%s" x2="%s" y2="%s" stroke-width="%s"%s%s%s%s/>',x1,y1,x2,y2,util.fmt(self._box_linewidth or 1),dash,opacity,cap,join))
    end
  end
  add('</g>')
  local ordered = {}
  for _, s in ipairs(self._series) do ordered[#ordered+1] = s end
  table.sort(ordered, function(a, b)
    local function depth(s)
      local total, count = 0, 0
      if s.kind == "surface" then
        for r = 1, s.rows do
          for c = 1, s.cols do
            total = total + s.z[r][c]
            count = count + 1
          end
        end
      else
        for i = 1, #s.z do
          total = total + s.z[i]
          count = count + 1
        end
      end
      return count > 0 and total / count or 0
    end
    return depth(a) < depth(b)
  end)
  for _, s in ipairs(ordered) do
    if s.kind == "surface" then
      add(string.format('<g class="series series-surface" data-showrows="%s" data-showcols="%s">',
        s.showrows ~= false and "true" or "false",
        s.showcols ~= false and "true" or "false"))
      if s.showrows ~= false then
        for r = 1, s.rows do
          local color = s.wirecolors and s.wirecolors[r] or
            s.wirecolor or s.color
          local width = s.wirewidths and s.wirewidths[r] or
            s.wirewidth or s.linewidth or 1
          local row_alpha = s.wirealphas and s.wirealphas[r] or
            s.wirealpha or s.alpha
          local opacity = (row_alpha or 1) < 1 and
            string.format(' stroke-opacity="%s"', util.fmt(row_alpha)) or ""
          local row_style = s.wirelinestyles and s.wirelinestyles[r] or
            s.wirelinestyle or "solid"
          local dash = ""
          if row_style == "dashed" then
            dash = ' stroke-dasharray="6 4"'
          elseif row_style == "dotted" then
            dash = ' stroke-dasharray="2 3"'
          end
          local row_cap = s.wirelinecaps and s.wirelinecaps[r] or
            s.wirelinecap
          local cap = row_cap ~= nil and
            string.format(' stroke-linecap="%s"', row_cap) or ""
          local row_join = s.wirelinejoins and s.wirelinejoins[r] or
            s.wirelinejoin
          local join = row_join ~= nil and row_join ~= "miter" and
            string.format(' stroke-linejoin="%s"', row_join) or ""
          for c = 1, s.cols - 1 do
            local x1,y1 = project(s.x[r][c], s.y[r][c], s.z[r][c])
            local x2,y2 = project(s.x[r][c+1], s.y[r][c+1], s.z[r][c+1])
            add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',x1,y1,x2,y2,color,util.fmt(width),dash,opacity,cap,join))
          end
        end
      end
      if s.showcols ~= false then
        for c = 1, s.cols do
          local color = s.colcolors and s.colcolors[c] or
            s.colcolor or s.color
          local width = s.colwidths and s.colwidths[c] or
            s.colwidth or s.linewidth or 1
          local col_alpha = s.colalphas and s.colalphas[c] or
            s.colalpha or s.alpha
          local opacity = (col_alpha or 1) < 1 and
            string.format(' stroke-opacity="%s"', util.fmt(col_alpha)) or ""
          local col_style = s.collinestyles and s.collinestyles[c] or
            s.collinestyle or "solid"
          local dash = ""
          if col_style == "dashed" then
            dash = ' stroke-dasharray="6 4"'
          elseif col_style == "dotted" then
            dash = ' stroke-dasharray="2 3"'
          end
          local col_cap = s.collinecaps and s.collinecaps[c] or
            s.collinecap
          local cap = col_cap ~= nil and
            string.format(' stroke-linecap="%s"', col_cap) or ""
          local col_join = s.collinejoins and s.collinejoins[c] or
            s.collinejoin
          local join = col_join ~= nil and col_join ~= "miter" and
            string.format(' stroke-linejoin="%s"', col_join) or ""
          for r = 1, s.rows - 1 do
            local x1,y1 = project(s.x[r][c], s.y[r][c], s.z[r][c])
            local x2,y2 = project(s.x[r+1][c], s.y[r+1][c], s.z[r+1][c])
            add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',x1,y1,x2,y2,color,util.fmt(width),dash,opacity,cap,join))
          end
        end
      end
      add('</g>')
    else
    add('<g class="series series-'..s.kind..'">')
    for i=1,#s.x do
      local px,py=project(s.x[i],s.y[i],s.z[i])
      if s.kind=="scatter" then
        local color = s.markerfacecolors and s.markerfacecolors[i] or
          s.markerfacecolor or s.colors and s.colors[i] or s.color
        local hatch = s.hatches and s.hatches[i] or s.hatch
        if hatch then
          color = "url(#" .. hatch_id(hatch, color) .. ")"
        end
        local size = s.markersizes and s.markersizes[i] or s.markersize or 3
        local marker = s.markers and s.markers[i] or s.marker or "circle"
        local alpha = s.alphas and s.alphas[i] or s.alpha or 1
        local fill_alpha = s.fillalphas and s.fillalphas[i] or
          s.fillalpha or alpha
        local edge_alpha = s.edgealphas and s.edgealphas[i] or
          s.edgealpha or alpha
        local fill_opacity = fill_alpha < 1 and
          string.format(' fill-opacity="%s"', util.fmt(fill_alpha)) or ""
        local stroke_opacity = edge_alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
        local edge = s.edgecolors and s.edgecolors[i] or s.edgecolor
        local outline = ""
        local edge_style = s.edgelinestyles and s.edgelinestyles[i] or
          s.edgelinestyle or "solid"
        if edge ~= nil and edge_style ~= "none" then
          local join_style = s.edgejoins and s.edgejoins[i] or s.edgejoin
          local join = join_style ~= nil and join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', join_style) or ""
          local cap_style = s.edgecaps and s.edgecaps[i] or s.edgecap
          local cap = cap_style ~= nil and cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', cap_style) or ""
          local dash = ""
          if edge_style == "dashed" then
            dash = ' stroke-dasharray="6 4"'
          elseif edge_style == "dotted" then
            dash = ' stroke-dasharray="2 3"'
          end
          outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
            edge, util.fmt(s.edgewidths and s.edgewidths[i] or
              s.edgewidth or 1), stroke_opacity, join, cap, dash)
        end
        local angle = s.markerangles and s.markerangles[i] or
          s.markerangle or 0
        add(markers.svg(marker, "scatter3d-marker", px, py, size, color,
          fill_opacity, outline, angle))
      else
        local color = s.colors and s.colors[i] or s.color
        local width = s.linewidths and s.linewidths[i] or s.linewidth or 2
        local linestyle = s.linestyles and s.linestyles[i] or
          s.linestyle or "solid"
        local alpha = s.linealphas and s.linealphas[i] or
          s.linealpha or s.alphas and s.alphas[i] or s.alpha or 1
        local opacity = alpha < 1 and
          string.format(' stroke-opacity="%s"', util.fmt(alpha)) or ""
        if i > 1 then
          local qx,qy=project(s.x[i-1],s.y[i-1],s.z[i-1])
          local dash = ""
          if linestyle == "dashed" then dash = ' stroke-dasharray="6 4"'
          elseif linestyle == "dotted" then dash = ' stroke-dasharray="1.5 3"' end
          local cap_style = s.linecaps and s.linecaps[i] or s.linecap
          local cap = cap_style ~= nil and cap_style ~= "butt" and
            string.format(' stroke-linecap="%s"', cap_style) or ""
          local join_style = s.linejoins and s.linejoins[i] or s.linejoin
          local join = join_style ~= nil and join_style ~= "miter" and
            string.format(' stroke-linejoin="%s"', join_style) or ""
          add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s%s%s%s/>',qx,qy,px,py,color,util.fmt(width),dash,opacity,cap,join))
        end
        if s.markers ~= nil or s.marker ~= nil then
          local marker_alpha = s.markerfillalphas and
            s.markerfillalphas[i] or s.markerfillalpha or
            s.markeralphas and s.markeralphas[i] or s.markeralpha or alpha
          local fill_opacity = marker_alpha < 1 and
            string.format(' fill-opacity="%s"', util.fmt(marker_alpha)) or ""
          local marker_size = s.markersizes and s.markersizes[i] or
            s.markersize or 3
          local marker_angle = s.markerangles and s.markerangles[i] or
            s.markerangle or 0
          local edge = s.markeredgecolors and s.markeredgecolors[i] or
            s.markeredgecolor
          local outline = ""
          local edge_style = s.markeredgelinestyles and
            s.markeredgelinestyles[i] or s.markeredgelinestyle or "solid"
          if edge ~= nil and edge_style ~= "none" then
            local edge_alpha = s.markeredgealphas and
              s.markeredgealphas[i] or s.markeredgealpha or
              s.markeralphas and s.markeralphas[i] or s.markeralpha or 1
            local edge_opacity = edge_alpha < 1 and
              string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
            local join_style = s.markeredgejoins and
              s.markeredgejoins[i] or s.markeredgejoin
            local join = join_style ~= nil and join_style ~= "miter" and
              string.format(' stroke-linejoin="%s"', join_style) or ""
            local cap_style = s.markeredgecaps and
              s.markeredgecaps[i] or s.markeredgecap
            local cap = cap_style ~= nil and cap_style ~= "butt" and
              string.format(' stroke-linecap="%s"', cap_style) or ""
            local dash = ""
            if edge_style == "dashed" then
              dash = ' stroke-dasharray="6 4"'
            elseif edge_style == "dotted" then
              dash = ' stroke-dasharray="2 3"'
            end
            outline = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
              edge, util.fmt(s.markeredgewidths and
                s.markeredgewidths[i] or s.markeredgewidth or 1),
              edge_opacity, join, cap, dash)
          end
          local marker_fill = s.markerfacecolors and
            s.markerfacecolors[i] or s.markerfacecolor or color
          local marker_hatch = s.markerhatches and
            s.markerhatches[i] or s.markerhatch
          if marker_hatch then
            marker_fill = "url(#" .. hatch_id(marker_hatch, marker_fill) .. ")"
          end
          add(markers.svg(s.markers and s.markers[i] or s.marker,
            "line3d-marker", px, py,
            marker_size, marker_fill, fill_opacity, outline,
            marker_angle))
        end
      end
    end
    add('</g>')
  end
  end
  local function tick(value, lo, hi)
    local p = (value - lo) / (hi - lo)
    if p < 0 then p = 0 elseif p > 1 then p = 1 end
    return p
  end
  local function ticks_for(lo, hi)
    local result = {}
    local count = self.nticks or 5
    for i = 0, count - 1 do
      result[#result+1] = lo + (hi - lo) * i / (count - 1)
    end
    return result
  end
  if self.showbox ~= false then
  local tick_style = (self._tick_fontstyle or "normal") ~= "normal" and
    string.format(' font-style="%s"', self._tick_fontstyle) or ""
  local tick_alpha = (self._tick_alpha or 1) < 1 and
    string.format(' fill-opacity="%s" stroke-opacity="%s"',
      util.fmt(self._tick_alpha), util.fmt(self._tick_alpha)) or ""
  local tick_weight = (self._tick_fontweight or "normal") ~= "normal" and
    string.format(' font-weight="%s"', self._tick_fontweight) or ""
  local tick_halo_attr = ""
  if self._tick_halocolor ~= nil and (self._tick_halowidth or 2.5) > 0 then
    local opacity = (self._tick_haloalpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(self._tick_haloalpha)) or ""
    tick_halo_attr = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      self._tick_halocolor, util.fmt(self._tick_halowidth or 2.5), opacity)
  end
  local tick_stroke_attr = tick_halo_attr == "" and ' stroke="none"' or ""
  add(string.format('<g class="axes3d-ticks" font-size="%s" fill="%s" stroke="%s"%s%s%s>', util.fmt(self._tick_fontsize or 10), util.escape_xml(self._tick_color or "#333333"), util.escape_xml(self._tick_color or "#333333"), tick_style, tick_alpha, tick_weight))
  local function tick_background(text, x, y, anchor)
    if self._tick_backgroundcolor == nil then return end
    local pad = self._tick_backgroundpad or 2
    local tick_size = self._tick_fontsize or 10
    local text_width = #text * tick_size * 0.62
    local box_left = x - pad
    if anchor == "middle" then
      box_left = x - text_width / 2 - pad
    elseif anchor == "end" then
      box_left = x - text_width - pad
    end
    local edge = ""
    if self._tick_backgroundedgecolor ~= nil then
      local edge_alpha = self._tick_backgroundedgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local bg_dash = ""
      if self._tick_backgroundlinestyle == "dashed" then
        bg_dash = ' stroke-dasharray="6 4"'
      elseif self._tick_backgroundlinestyle == "dotted" then
        bg_dash = ' stroke-dasharray="2 3"'
      end
      local bg_join = self._tick_backgroundlinejoin ~= nil and
        self._tick_backgroundlinejoin ~= "miter" and
        string.format(' stroke-linejoin="%s"',
          self._tick_backgroundlinejoin) or ""
      local bg_cap = self._tick_backgroundlinecap ~= nil and
        self._tick_backgroundlinecap ~= "butt" and
        string.format(' stroke-linecap="%s"',
          self._tick_backgroundlinecap) or ""
      edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        self._tick_backgroundedgecolor,
        util.fmt(self._tick_backgroundedgewidth or 1), edge_opacity,
        bg_dash, bg_join, bg_cap)
    end
    local tick_fill = self._tick_backgroundcolor
    if self._tick_backgroundhatch then
      tick_fill = "url(#" ..
        hatch_id(self._tick_backgroundhatch, tick_fill) .. ")"
    end
    add(string.format('<rect class="tick-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
      util.fmt(box_left), util.fmt(y - tick_size + 2 - pad),
      util.fmt(text_width + 2 * pad), util.fmt(tick_size + 2 * pad),
      util.fmt(self._tick_backgroundcorner or 2),
      tick_fill,
      util.fmt(self._tick_backgroundalpha or 0.9), edge))
  end
  for _, value in ipairs(ticks_for(b.minx, b.maxx)) do
    local p = tick(value, b.minx, b.maxx)
    local x1, y1 = project(value, b.miny, b.minz)
    local x2, y2 = project(value, b.miny - (b.maxy-b.miny)*0.04, b.minz)
    add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s"/>',x1,y1,x2,y2))
    local tick_text = util.fmt_tick(value)
    tick_background(tick_text, x2, y2 + 12, "middle")
    add(string.format('<text x="%s" y="%s" text-anchor="middle"%s%s>%s</text>',x2,y2+12,tick_stroke_attr,tick_halo_attr,tick_text))
  end
  for _, value in ipairs(ticks_for(b.miny, b.maxy)) do
    local x1, y1 = project(b.minx, value, b.minz)
    local x2, y2 = project(b.minx - (b.maxx-b.minx)*0.04, value, b.minz)
    add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s"/>',x1,y1,x2,y2))
    local tick_text = util.fmt_tick(value)
    tick_background(tick_text, x2 - 4, y2 + 4, "end")
    add(string.format('<text x="%s" y="%s" text-anchor="end"%s%s>%s</text>',x2-4,y2+4,tick_stroke_attr,tick_halo_attr,tick_text))
  end
  for _, value in ipairs(ticks_for(b.minz, b.maxz)) do
    local x1, y1 = project(b.minx, b.miny, value)
    local x2, y2 = project(b.minx, b.miny - (b.maxy-b.miny)*0.04, value)
    add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s"/>',x1,y1,x2,y2))
    local tick_text = util.fmt_tick(value)
    tick_background(tick_text, x2, y2 + 12, "middle")
    add(string.format('<text x="%s" y="%s" text-anchor="middle"%s%s>%s</text>',x2,y2+12,tick_stroke_attr,tick_halo_attr,tick_text))
  end
  add('</g>')
  end
  local label_size = util.fmt(self._label_fontsize or 12)
  local label_color = util.escape_xml(self._label_color or "#222222")
  local label_style = (self._label_fontstyle or "normal") ~= "normal" and
    string.format(' font-style="%s"', self._label_fontstyle) or ""
  local label_weight = (self._label_fontweight or "normal") ~= "normal" and
    string.format(' font-weight="%s"', self._label_fontweight) or ""
  local label_alpha = (self._label_alpha or 1) < 1 and
    string.format(' fill-opacity="%s"', util.fmt(self._label_alpha)) or ""
  local label_halo_attr = ""
  if self._label_halocolor ~= nil and (self._label_halowidth or 2.5) > 0 then
    local opacity = (self._label_haloalpha or 1) < 1 and
      string.format(' stroke-opacity="%s"', util.fmt(self._label_haloalpha)) or ""
    label_halo_attr = string.format(
      ' paint-order="stroke" stroke="%s" stroke-width="%s"%s',
      self._label_halocolor, util.fmt(self._label_halowidth or 2.5), opacity)
  end
  local label_attrs = label_style .. label_weight .. label_alpha .. label_halo_attr
  local function label_background(text, x, y)
    if self._label_backgroundcolor == nil then return end
    local pad = self._label_backgroundpad or 2
    local text_width = #text * label_size * 0.62
    local edge = ""
    if self._label_backgroundedgecolor ~= nil then
      local edge_alpha = self._label_backgroundedgealpha or 1
      local edge_opacity = edge_alpha < 1 and
        string.format(' stroke-opacity="%s"', util.fmt(edge_alpha)) or ""
      local bg_dash = ""
      if self._label_backgroundlinestyle == "dashed" then
        bg_dash = ' stroke-dasharray="6 4"'
      elseif self._label_backgroundlinestyle == "dotted" then
        bg_dash = ' stroke-dasharray="2 3"'
      end
      local bg_join = self._label_backgroundlinejoin ~= nil and
        self._label_backgroundlinejoin ~= "miter" and
        string.format(' stroke-linejoin="%s"',
          self._label_backgroundlinejoin) or ""
      local bg_cap = self._label_backgroundlinecap ~= nil and
        self._label_backgroundlinecap ~= "butt" and
        string.format(' stroke-linecap="%s"',
          self._label_backgroundlinecap) or ""
      edge = string.format(' stroke="%s" stroke-width="%s"%s%s%s%s',
        self._label_backgroundedgecolor,
        util.fmt(self._label_backgroundedgewidth or 1), edge_opacity,
        bg_dash, bg_join, bg_cap)
    end
    local label_fill = self._label_backgroundcolor
    if self._label_backgroundhatch then
      label_fill = "url(#" ..
        hatch_id(self._label_backgroundhatch, label_fill) .. ")"
    end
    add(string.format('<rect class="axis-label-background" x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" fill-opacity="%s"%s/>',
      util.fmt(x - text_width / 2 - pad),
      util.fmt(y - label_size + 2 - pad),
      util.fmt(text_width + 2 * pad), util.fmt(label_size + 2 * pad),
      util.fmt(self._label_backgroundcorner or 2),
      label_fill,
      util.fmt(self._label_backgroundalpha or 0.9), edge))
  end
  local xlabel_text = self._xlabel or "x"
  local ylabel_text = self._ylabel or "y"
  local zlabel_text = self._zlabel or "z"
  label_background(xlabel_text, cx, self.height - 46)
  label_background(ylabel_text, cx - 180, self.height - 70)
  label_background(zlabel_text, cx + 180, self.height - 70)
  add(string.format('<text class="xlabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s>%s</text>',cx,self.height-46,label_size,label_color,label_attrs,util.escape_xml(xlabel_text)))
  add(string.format('<text class="ylabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s>%s</text>',cx-180,self.height-70,label_size,label_color,label_attrs,util.escape_xml(ylabel_text)))
  add(string.format('<text class="zlabel" x="%s" y="%s" font-size="%s" fill="%s" text-anchor="middle"%s>%s</text>',cx+180,self.height-70,label_size,label_color,label_attrs,util.escape_xml(zlabel_text)))
  add('</svg>')
  return table.concat(out,"\n").."\n"
end

function Axes3D:savefig(path)
  if type(path) ~= "string" or path == "" then
    error("fig3d:savefig path must be a non-empty string", 2)
  end
  local lower = path:lower()
  if lower:sub(-4) == ".png" then
    return require("luaplotlib.export").png(self:to_svg(), path)
  elseif lower:sub(-4) == ".pdf" then
    return require("luaplotlib.export").pdf(self:to_svg(), path)
  elseif lower:sub(-4) ~= ".svg" then
    error("fig3d:savefig supports .svg, .png, and .pdf paths", 2)
  end
  local f=assert(io.open(path,"wb")); f:write(self:to_svg()); f:close(); return path
end

local function copy1d(values)
  local copy = {}
  for i = 1, #values do copy[i] = values[i] end
  return copy
end

local function copy2d(values, rows, cols)
  local copy = {}
  for r = 1, rows do
    copy[r] = {}
    for c = 1, cols do copy[r][c] = values[r][c] end
  end
  return copy
end

function Axes3D:to_scene()
  local b = bounds(self)
  local series = {}
  for _, item in ipairs(self._series) do
    local copy = { kind = item.kind, color = item.color, label = item.label,
      style = item.style, linewidth = item.linewidth, markersize = item.markersize,
      markersizes = item.markersizes, linestyle = item.linestyle,
      linecap = item.linecap, linejoin = item.linejoin,
      linecaps = item.linecaps and copy1d(item.linecaps) or nil,
      linejoins = item.linejoins and copy1d(item.linejoins) or nil,
      marker = item.marker, markerfacecolor = item.markerfacecolor,
      markerfillalpha = item.markerfillalpha or 1,
      markeralpha = item.markeralpha or 1,
      markerfacecolors = item.markerfacecolors and
        copy1d(item.markerfacecolors) or nil,
      markerfillalphas = item.markerfillalphas and
        copy1d(item.markerfillalphas) or nil,
      markeralphas = item.markeralphas and
        copy1d(item.markeralphas) or nil,
      markerfacecolors = item.markerfacecolors and
        copy1d(item.markerfacecolors) or nil,
      markerfillalphas = item.markerfillalphas and
        copy1d(item.markerfillalphas) or nil,
      markeralphas = item.markeralphas and
        copy1d(item.markeralphas) or nil,
      markers = item.markers, colors = item.colors,
      linewidths = item.linewidths, linestyles = item.linestyles,
      alpha = item.alpha, linealpha = item.linealpha,
      linealphas = item.linealphas and copy1d(item.linealphas) or nil,
      alphas = item.alphas, edgecolor = item.edgecolor,
      edgecolors = item.edgecolors, edgewidth = item.edgewidth,
      edgewidths = item.edgewidths and copy1d(item.edgewidths) or nil,
      markerangle = item.markerangle or 0,
      markerangles = item.markerangles and copy1d(item.markerangles) or nil,
      edgealpha = item.edgealpha or 1,
      edgealphas = item.edgealphas and copy1d(item.edgealphas) or nil,
      edgejoin = item.edgejoin,
      edgejoins = item.edgejoins and copy1d(item.edgejoins) or nil,
      edgecap = item.edgecap,
      edgecaps = item.edgecaps and copy1d(item.edgecaps) or nil,
      edgelinestyle = item.edgelinestyle,
      edgelinestyles = item.edgelinestyles and
        copy1d(item.edgelinestyles) or nil,
      fillalpha = item.fillalpha or 1,
      fillalphas = item.fillalphas and copy1d(item.fillalphas) or nil,
      markersizes = item.markersizes and copy1d(item.markersizes) or nil,
      hatch = item.hatch,
      hatches = item.hatches and copy1d(item.hatches) or nil,
      markerhatch = item.markerhatch,
      markerhatches = item.markerhatches and
        copy1d(item.markerhatches) or nil,
      markerangle = item.markerangle or 0,
      markerangles = item.markerangles and copy1d(item.markerangles) or nil,
      markeredgecolor = item.markeredgecolor,
      markeredgecolors = item.markeredgecolors and
        copy1d(item.markeredgecolors) or nil,
      markeredgewidth = item.markeredgewidth or 1,
      markeredgewidths = item.markeredgewidths and
        copy1d(item.markeredgewidths) or nil,
      markeredgealpha = item.markeredgealpha or 1,
      markeredgealphas = item.markeredgealphas and
        copy1d(item.markeredgealphas) or nil,
      markeredgejoin = item.markeredgejoin,
      markeredgejoins = item.markeredgejoins and
        copy1d(item.markeredgejoins) or nil,
      markeredgecap = item.markeredgecap,
      markeredgecaps = item.markeredgecaps and
        copy1d(item.markeredgecaps) or nil,
      markeredgelinestyle = item.markeredgelinestyle,
      markeredgelinestyles = item.markeredgelinestyles and
        copy1d(item.markeredgelinestyles) or nil }
    if item.kind == "surface" then
      copy.rows = item.rows; copy.cols = item.cols
      copy.x = copy2d(item.x, item.rows, item.cols)
      copy.y = copy2d(item.y, item.rows, item.cols)
      copy.z = copy2d(item.z, item.rows, item.cols)
      copy.showrows = item.showrows ~= false
      copy.showcols = item.showcols ~= false
      copy.wirecolor = item.wirecolor
      copy.wirealpha = item.wirealpha
      copy.wirelinestyle = item.wirelinestyle or "solid"
      copy.wirewidth = item.wirewidth
      copy.colcolor = item.colcolor
      copy.colalpha = item.colalpha
      copy.colwidth = item.colwidth
      copy.collinestyle = item.collinestyle or "solid"
      copy.wirecolors = item.wirecolors and copy1d(item.wirecolors) or nil
      copy.wirewidths = item.wirewidths and copy1d(item.wirewidths) or nil
      copy.wirealphas = item.wirealphas and copy1d(item.wirealphas) or nil
      copy.wirelinestyles = item.wirelinestyles and
        copy1d(item.wirelinestyles) or nil
      copy.colcolors = item.colcolors and copy1d(item.colcolors) or nil
      copy.colwidths = item.colwidths and copy1d(item.colwidths) or nil
      copy.colalphas = item.colalphas and copy1d(item.colalphas) or nil
      copy.collinestyles = item.collinestyles and
        copy1d(item.collinestyles) or nil
      copy.wirelinecap = item.wirelinecap
      copy.collinecap = item.collinecap
      copy.wirelinecaps = item.wirelinecaps and
        copy1d(item.wirelinecaps) or nil
      copy.collinecaps = item.collinecaps and
        copy1d(item.collinecaps) or nil
      copy.wirelinejoin = item.wirelinejoin
      copy.collinejoin = item.collinejoin
      copy.wirelinejoins = item.wirelinejoins and
        copy1d(item.wirelinejoins) or nil
      copy.collinejoins = item.collinejoins and
        copy1d(item.collinejoins) or nil
    else
      copy.x = copy1d(item.x); copy.y = copy1d(item.y); copy.z = copy1d(item.z)
    end
    series[#series + 1] = copy
  end
  return {
    version = 1, type = "luaplotlib3d", width = self.width,
    height = self.height, elev = self.elev, azim = self.azim,
    dist = self.dist or 1, box_aspect = copy1d(self._box_aspect or {1,1,1}),
    nticks = self.nticks or 5, showbox = self.showbox ~= false,
    title_fontsize = self._title_fontsize or 18,
    title_color = self._title_color or "#222222",
    title_fontweight = self._title_fontweight or "normal",
    title_fontstyle = self._title_fontstyle or "normal",
    title_alpha = self._title_alpha or 1,
    title_backgroundcolor = self._title_backgroundcolor,
    title_backgroundhatch = self._title_backgroundhatch,
    title_backgroundalpha = self._title_backgroundalpha or 0.9,
    title_backgroundpad = self._title_backgroundpad or 3,
    title_backgroundcorner = self._title_backgroundcorner or 3,
    title_backgroundedgecolor = self._title_backgroundedgecolor,
    title_backgroundedgewidth = self._title_backgroundedgewidth or 1,
    title_backgroundedgealpha = self._title_backgroundedgealpha or 1,
    title_backgroundlinestyle = self._title_backgroundlinestyle or "solid",
    title_backgroundlinejoin = self._title_backgroundlinejoin or "miter",
    title_backgroundlinecap = self._title_backgroundlinecap or "butt",
    title_halocolor = self._title_halocolor,
    title_halowidth = self._title_halowidth or 2.5,
    title_haloalpha = self._title_haloalpha or 1,
    label_fontsize = self._label_fontsize or 12,
    label_color = self._label_color or "#222222",
    label_fontstyle = self._label_fontstyle or "normal",
    label_fontweight = self._label_fontweight or "normal",
    label_alpha = self._label_alpha or 1,
    label_backgroundcolor = self._label_backgroundcolor,
    label_backgroundhatch = self._label_backgroundhatch,
    label_backgroundalpha = self._label_backgroundalpha or 0.9,
    label_backgroundpad = self._label_backgroundpad or 2,
    label_backgroundcorner = self._label_backgroundcorner or 2,
    label_backgroundedgecolor = self._label_backgroundedgecolor,
    label_backgroundedgewidth = self._label_backgroundedgewidth or 1,
    label_backgroundedgealpha = self._label_backgroundedgealpha or 1,
    label_backgroundlinestyle = self._label_backgroundlinestyle or "solid",
    label_backgroundlinejoin = self._label_backgroundlinejoin or "miter",
    label_backgroundlinecap = self._label_backgroundlinecap or "butt",
    label_halocolor = self._label_halocolor,
    label_halowidth = self._label_halowidth or 2.5,
    label_haloalpha = self._label_haloalpha or 1,
    box_color = self._box_color or "#333333",
    box_linewidth = self._box_linewidth or 1,
    box_linestyle = self._box_linestyle or "solid",
    box_alpha = self._box_alpha or 1,
    box_capstyle = self._box_capstyle,
    box_linejoin = self._box_linejoin or "miter",
    tick_fontsize = self._tick_fontsize or 10,
    tick_fontstyle = self._tick_fontstyle or "normal",
    tick_fontweight = self._tick_fontweight or "normal",
    tick_alpha = self._tick_alpha or 1,
    tick_backgroundcolor = self._tick_backgroundcolor,
    tick_backgroundhatch = self._tick_backgroundhatch,
    tick_backgroundalpha = self._tick_backgroundalpha or 0.9,
    tick_backgroundpad = self._tick_backgroundpad or 2,
    tick_backgroundcorner = self._tick_backgroundcorner or 2,
    tick_backgroundedgecolor = self._tick_backgroundedgecolor,
    tick_backgroundedgewidth = self._tick_backgroundedgewidth or 1,
    tick_backgroundedgealpha = self._tick_backgroundedgealpha or 1,
    tick_backgroundlinestyle = self._tick_backgroundlinestyle or "solid",
    tick_backgroundlinejoin = self._tick_backgroundlinejoin or "miter",
    tick_backgroundlinecap = self._tick_backgroundlinecap or "butt",
    tick_halocolor = self._tick_halocolor,
    tick_halowidth = self._tick_halowidth or 2.5,
    tick_haloalpha = self._tick_haloalpha or 1,
    tick_color = self._tick_color or "#333333",
    facecolor = self._facecolor or "#ffffff",
    xlim = { b.minx, b.maxx }, ylim = { b.miny, b.maxy },
    zlim = { b.minz, b.maxz }, xlabel = self._xlabel,
    ylabel = self._ylabel, zlabel = self._zlabel, title = self._title,
    series = series,
  }
end

return Axes3D
