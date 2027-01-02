-- Runnable polar example. Writes examples/output/polar.svg.
--
--   luajit examples/polar.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/polar.lua"
local normalized = script:gsub("\\", "/")
local dir = normalized:match("^(.*)/[^/]+$") or "."
local root
if dir == "." then
  -- Invoked from inside examples/.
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

local outdir = root .. "/examples/output"
local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end
local mkdir_status = os.execute("mkdir -p " .. shell_quote(outdir))
if mkdir_status == nil or mkdir_status == false
    or (type(mkdir_status) == "number" and mkdir_status ~= 0) then
  error("could not create output directory: " .. outdir)
end

local theta, radius = {}, {}
for i = 1, 181 do
  theta[i] = (i - 1) * 2 * math.pi / 180
  radius[i] = 3 + math.sin(4 * theta[i])
end

local fig = plt.figure({ width = 620, height = 620, dpi = 100 })
fig:polar(theta, radius, {
  label = "3 + sin(4*theta)", linewidth = 2.5, linealpha = 0.55,
  linecap = "square", linejoin = "bevel",
})

local mark_theta, mark_radius = {}, {}
local mark_markers, mark_sizes, mark_angles = {}, {}, {}
local mark_colors, mark_edges, mark_widths = {}, {}, {}
local mark_alphas = {}
for i = 1, 8 do
  mark_theta[i] = (i - 1) * 2 * math.pi / 8
  mark_radius[i] = 3 + math.sin(4 * mark_theta[i])
  mark_markers[i] = ({ "circle", "square", "diamond" })[(i - 1) % 3 + 1]
  mark_sizes[i] = 3 + ((i - 1) % 3)
  mark_angles[i] = ((i - 1) % 8) * 45
  mark_colors[i] = ({ "#d62728", "#1d4ed8", "#047857" })[(i - 1) % 3 + 1]
  mark_edges[i] = ({ "#000000", "#334155" })[(i - 1) % 2 + 1]
  mark_widths[i] = ({ 1, 2 })[(i - 1) % 2 + 1]
  mark_alphas[i] = 0.45 + 0.05 * (i - 1)
end
fig:polar_scatter(mark_theta, mark_radius, {
  size = 5, label = "samples",
  markerfacecolors = mark_colors, markeredgecolors = mark_edges,
  markeredgewidths = mark_widths,
  markers = mark_markers, sizes = mark_sizes,
  markerangles = mark_angles, alphas = mark_alphas,
  edgecap = "round", fillalpha = 0.7, edgealpha = 0.5, hatch = ".",
})
fig:polar({ 0, math.pi / 3, 2 * math.pi / 3 }, { 1.6, 2.4, 1.8 }, {
  label = "styled markers", linewidth = 1.5,
  markers = { "square", "diamond", "triangle" },
  markersizes = { 5, 7, 9 },
  markeredgecolor = { "#7c2d12", "#065f46", "#1e3a8a" },
  markeredgewidth = { 1, 2, 3 }, markeredgecap = "round",
  markerfacecolor = { "#ffffff", "#fef3c7", "#dbeafe" },
  markerfillalpha = 0.8, markerfillalphas = { 0.5, 0.7, 0.9 },
  markeredgealpha = 0.75, markeredgealphas = { 0.4, 0.6, 0.8 },
  markerangles = { 0, 15, 30 },
})
fig:title("luaplotlib: polar plot")
fig:legend({
  handlemarkers = { "circle", "diamond", "square" },
  handlemarkerangles = { 0, 30, 0 },
  handlelinestyles = { "dashed", "solid", "dotted" },
  handlemarkerfillalphas = { 0.9, 0.5, 0.8 },
  handleedgelinestyles = { "solid", "dashed", "dotted" },
  handleedgecolor = "#0f172a",
})
fig:savefig(outdir .. "/polar.svg")
print("wrote " .. outdir .. "/polar.svg")
