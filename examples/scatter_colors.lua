-- Runnable numeric-color scatter example. Writes examples/output/scatter-colors.svg.
--
--   luajit examples/scatter_colors.lua

local script = (arg and arg[0]) or "examples/scatter_colors.lua"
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

local outdir = root .. "/examples/output"
local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end
local mkdir_status = os.execute("mkdir -p " .. shell_quote(outdir))
if mkdir_status == nil or mkdir_status == false
    or (type(mkdir_status) == "number" and mkdir_status ~= 0) then
  error("could not create output directory: " .. outdir)
end

local x, y, c = {}, {}, {}
for index = 1, 260 do
  local t = index * 0.12
  local radius = 0.7 + t / 9
  x[index] = radius * math.cos(t)
  y[index] = radius * math.sin(t) + 0.25 * math.cos(t * 2.3)
  c[index] = math.sin(t * 1.7) + 0.35 * math.cos(t * 0.6)
end

local marker_names = { "circle", "square", "triangle", "diamond" }
local edge_names = { "#ffffff", "#0f172a" }
local marker_angles = {}
local width_names = { 0.5, 1.2 }
local markers, alphas, edges, widths, marker_sizes = {}, {}, {}, {}, {}
local fill_alphas, edge_alphas = {}, {}
local scatter_hatches = {}
for index = 1, #x do
  markers[index] = marker_names[(index - 1) % #marker_names + 1]
  alphas[index] = 0.35 + 0.65 * (((index - 1) % 10) / 9)
  edges[index] = edge_names[(index - 1) % #edge_names + 1]
  widths[index] = width_names[(index - 1) % #width_names + 1]
  marker_sizes[index] = 3 + ((index - 1) % 3)
  marker_angles[index] = ((index - 1) % 8) * 15
  fill_alphas[index] = ({ 0.35, 0.55, 0.75, 0.95 })[(index - 1) % 4 + 1]
  edge_alphas[index] = ({ 0.4, 0.6, 0.8 })[(index - 1) % 3 + 1]
  scatter_hatches[index] = ({ "/", "\\", "+", "." })[(index - 1) % 4 + 1]
end

local fig = plt.figure({ width = 800, height = 540 })
fig:scatter(x, y, {
  c = c,
  vmin = -1.6,
  vmax = 1.6,
  size = 5.2,
  markers = markers,
  sizes = marker_sizes,
  alphas = alphas, hatches = scatter_hatches,
  fillalpha = 0.9, fillalphas = fill_alphas,
  edgealpha = 0.5, edgealphas = edge_alphas,
  markerangles = marker_angles,
  label = "phase-colored samples",
  colorbar = true,
  colorbar_label = "phase signal",
  colorbar_ticks = 5,
  markeredgecolors = edges, edgejoin = "round", edgecap = "round",
  edgelinestyle = "dashed",
  edgewidths = widths,
})
fig:title("luaplotlib: numeric scatter colors", {
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 4, backgroundcorner = 6,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1.5,
  backgroundedgealpha = 0.8,
})
fig:xlabel("x")
fig:ylabel("y")
fig:grid(true, { alpha = 0.35 })
fig:legend({
  loc = "upper right", title = "groups", title_fontstyle = "italic",
  title_backgroundcolor = "#fef3c7", title_backgroundalpha = 0.8,
  title_backgroundhatch = ".",
  title_backgroundpad = 3, title_backgroundcorner = 4,
  title_backgroundedgecolor = "#b45309", title_backgroundedgewidth = 1.5,
  title_backgroundedgealpha = 0.75,
  labelbackgroundcolor = "#f8fafc", labelbackgroundalpha = 0.8,
  labelbackgroundhatch = "/",
  labelbackgroundpad = 1, labelbackgroundcorner = 2,
  framelinestyle = "dashed", framecorner = 8,
  handleedgecolor = "#0f172a", handleedgewidth = 2, handleedgealpha = 0.6,
  handleedgecap = "round", handleedgecaps = { "square" },
})

local path = outdir .. "/scatter-colors.svg"
fig:savefig(path)
print("wrote " .. path)
