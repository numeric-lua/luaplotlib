-- 3-D camera, box aspect, curve width, scatter size, and surface wire width.
--
--   luajit examples/axes3d.lua

local script = (arg and arg[0]) or "examples/axes3d.lua"
local normalized = script:gsub("\\", "/")
local dir = normalized:match("^(.*)/[^/]+$") or "."
local root
if dir == "." then
  root = ".."
elseif dir == "examples" or dir == "./examples" then
  root = "."
elseif dir:match("/examples$") then
  root = dir:gsub("/examples$", "")
  if root == "" then root = "." end
else
  root = dir
end

package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path
local plt = require("luaplotlib")

local fig = plt.figure3d({
  width = 760, height = 560,
  elev = 28, azim = -52,
  dist = 1.5,
  box_aspect = { 1.25, 1, 0.8 },
  nticks = 3,
})
fig:facecolor("#f8fafc")
fig:title("luaplotlib: 3-D camera and series styles", {
  fontsize = 20, color = "#1f2937", fontweight = "bold",
  fontstyle = "italic", alpha = 0.9,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9, backgroundhatch = ".",
  backgroundpad = 4, backgroundcorner = 6,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1.5,
  backgroundedgealpha = 0.75, backgroundlinestyle = "dashed",
  backgroundlinejoin = "round", backgroundlinecap = "round",
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.9,
})
fig:axes_label_style({ fontsize = 13, color = "#334155",
  fontstyle = "italic", fontweight = "bold", alpha = 0.85,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9, backgroundhatch = "/",
  backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  backgroundedgealpha = 0.8, backgroundlinestyle = "dotted",
  backgroundlinejoin = "bevel", backgroundlinecap = "square",
  halocolor = "#ffffff", halowidth = 2, haloalpha = 0.8 })
fig:box_style({ color = "#64748b", linewidth = 1.2,
  linestyle = "dashed", alpha = 0.7, capstyle = "round",
  linejoin = "bevel" })
fig:tick_style({ fontsize = 11, color = "#475569",
  fontstyle = "italic", fontweight = "bold", alpha = 0.75,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.85, backgroundhatch = "|",
  backgroundpad = 1, backgroundcorner = 2,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  backgroundedgealpha = 0.7, backgroundlinestyle = "dashed",
  backgroundlinejoin = "round", backgroundlinecap = "round",
  halocolor = "#ffffff", halowidth = 1.5, haloalpha = 0.7 })

local rows, cols = 7, 9
local xs, ys, zs = {}, {}, {}
for c = 1, cols do xs[c] = -1.5 + (c - 1) * 0.375 end
for r = 1, rows do ys[r] = -1.2 + (r - 1) * 0.4 end
for r = 1, rows do
  zs[r] = {}
  for c = 1, cols do
    local x, y = xs[c], ys[r]
    zs[r][c] = 0.45 * math.sin(2.2 * x) * math.cos(1.6 * y)
  end
end
local wire_colors, wire_widths, wire_alphas, wire_styles = {}, {}, {}, {}
local col_colors, col_widths, col_alphas, col_styles = {}, {}, {}, {}
local wire_palette = {
  "#1d4ed8", "#0ea5e9", "#14b8a6", "#84cc16", "#f59e0b", "#ef4444", "#a855f7",
}
for r = 1, rows do
  wire_colors[r] = wire_palette[(r - 1) % #wire_palette + 1]
  wire_widths[r] = 0.7 + 0.1 * (r % 4)
  wire_alphas[r] = 0.5 + 0.4 * (r - 1) / (rows - 1)
  wire_styles[r] = ({ "solid", "dashed", "dotted" })[(r - 1) % 3 + 1]
end
for c = 1, cols do
  col_colors[c] = wire_palette[(c - 1) % #wire_palette + 1]
  col_widths[c] = 0.6 + 0.1 * (c % 3)
  col_alphas[c] = 0.55 + 0.35 * (c - 1) / (cols - 1)
  col_styles[c] = ({ "solid", "dotted", "dashed" })[(c - 1) % 3 + 1]
end
fig:surface(xs, ys, zs, {
  color = "#94a3b8", linewidth = 0.8, alpha = 0.65,
  wirecolor = "#b91c1c", wirewidth = 1.1,
  wirealpha = 0.55, wirelinestyle = "dashed", wirelinecap = "round",
  wirelinejoin = "bevel",
  colcolor = "#0f766e", colwidth = 1.4, colalpha = 0.75,
  collinestyle = "dotted", collinecap = "square",
  collinejoin = "round",
})

local hx, hy, hz = {}, {}, {}
for i = 1, 64 do
  local t = (i - 1) / 63 * 4 * math.pi
  hx[i] = 1.15 * math.cos(t)
  hy[i] = 1.15 * math.sin(t)
  hz[i] = 1.1 + 0.35 * math.sin(2 * t)
end
local curve_colors = {
  "#1d4ed8", "#0ea5e9", "#14b8a6", "#84cc16",
  "#f59e0b", "#ef4444", "#a855f7",
}
local colors, widths, styles, alphas = {}, {}, {}, {}
for i = 1, #hx do
  local fraction = (i - 1) / (#hx - 1)
  colors[i] = curve_colors[(i - 1) % #curve_colors + 1]
  widths[i] = 2 + 2 * fraction
  styles[i] = i % 3 == 0 and "dotted" or
    (i % 2 == 0 and "dashed" or "solid")
  alphas[i] = 0.45 + 0.55 * fraction
end
fig:plot(hx, hy, hz, {
  colors = colors, linewidths = widths,
  linestyles = styles, alpha = alphas, linecap = "round",
  linejoin = "bevel",
  marker = "circle", markerfacecolor = "#fca5a5", markerhatch = ".",
  markerfillalpha = 0.4,
  markeredgecolor = "#7f1d1d",
  markeredgealpha = 0.6, markeredgewidth = 1.5,
  markeredgejoin = "round", markeredgelinestyle = "dashed",
})
fig:plot({ -1.2, -0.6, 0, 0.6 }, { 1.15, 1.2, 1.25, 1.3 },
  { 0.2, 0.5, 0.8, 1.1 }, {
    colors = { "#b91c1c", "#c2410c", "#4d7c0f", "#0f766e" },
    linewidths = { 1, 2, 3, 4 },
    linestyles = { "solid", "dashed", "dotted", "solid" },
    linecaps = { "round", "square", "round", "square" },
    linejoins = { "round", "bevel", "round", "bevel" },
    alphas = { 0.55, 0.7, 0.85, 1 },
    linealphas = { 0.4, 0.55, 0.7, 0.85 },
    markers = { "circle", "square", "diamond", "triangle" },
    markerhatch = ".",
    markersize = 4, markersizes = { 2, 7, 5, 9 },
    markerfacecolor = { "#fecaca", "#fed7aa", "#d9f99d", "#99f6e4" },
    markerfillalphas = { 0.5, 0.6, 0.7, 0.8 },
    markeralpha = 0.9,
    markeralphas = { 0.3, 0.4, 0.5, 0.6 },
    markeredgecolor = { "#7f1d1d", "#9a3412", "#3f6212", "#115e59" },
    markeredgewidth = { 1, 2, 3, 4 },
    markeredgejoins = { "round", "bevel", "round", "bevel" },
    markeredgecap = "butt",
    markeredgecaps = { "round", "square", "round", "square" },
    markeredgelinestyles = { "dashed", "dotted", "solid", "dashed" },
    markeredgealphas = { 0.4, 0.6, 0.8, 1 },
    markerangles = { 0, 15, 30, 45 },
  })
fig:scatter({ -0.6, 0, 0.6 }, { -0.6, 0, 0.6 }, { 0.7, 1.1, 1.4 }, {
  colors = { "#d62728", "#f59e0b", "#10b981" },
  markerfacecolor = { "#111827", "#7c2d12", "#0f766e" },
  markersizes = { 5, 10, 7 },
  markers = { "square", "circle", "diamond" },
  alphas = { 0.65, 0.9, 1 },
  edgecolors = { "#7f1d1d", "#92400e", "#065f46" },
  edgewidths = { 1, 2, 3 },
  edgealphas = { 0.5, 0.75, 1 },
  edgejoin = "round", edgejoins = { "round", "bevel", "round" },
  edgecap = "butt", edgecaps = { "round", "square", "round" },
  edgelinestyle = "dotted",
  edgelinestyles = { "dotted", "dashed", "solid" },
  markerfillalphas = { 0.4, 0.6, 0.9 },
  markerangles = { 0, 15, 30 },
})

local path = root .. "/examples/output/axes3d.svg"
fig:savefig(path)
print("wrote " .. path)

local clean = plt.figure3d({
  width = 620, height = 440, elev = 24, azim = -45,
  dist = 1.35, nticks = 3, showbox = false,
})
clean:title("3-D series without the box")
clean:plot(hx, hy, hz, { color = "#0f766e", linewidth = 3 })
clean:scatter({ 0 }, { 0 }, { 1.1 }, {
  color = "#be123c", markersize = 9, marker = "diamond", hatch = ".",
})
local clean_path = root .. "/examples/output/axes3d-clean.svg"
clean:savefig(clean_path)
print("wrote " .. clean_path)
