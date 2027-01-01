-- Runnable polar bar example. Writes examples/output/polar-bars.svg.
--
--   luajit examples/polar_bars.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/polar_bars.lua"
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

local sectors = 12
local theta, radius, colors = {}, {}, {}
local edge_colors, line_widths, alphas = {}, {}, {}
local line_styles, edge_alphas, line_alphas, value_colors = {}, {}, {}, {}
local value_rotations, value_bg_colors, value_bg_alphas = {}, {}, {}
local value_offsets = {}
local value_sizes, value_weights = {}, {}
local value_alphas = {}
local bar_hatches = {}
local value_bg_pads, value_bg_corners = {}, {}
local value_bg_edges, value_bg_edge_widths, value_bg_edge_alphas = {}, {}, {}
local value_halo_colors, value_halo_widths, value_halo_alphas = {}, {}, {}
local bg_palette = { "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7" }
local palette = { "#1f77b4", "#ff7f0e", "#2ca02c", "#d62728" }
local edges = { "#0c4a6e", "#7c2d12", "#14532d", "#7f1d1d" }
for i = 1, sectors do
  theta[i] = (i - 1) * 2 * math.pi / sectors
  radius[i] = 2 + 2 * math.abs(math.sin(2 * theta[i]))
  colors[i] = palette[(i - 1) % #palette + 1]
  edge_colors[i] = edges[(i - 1) % #edges + 1]
  line_widths[i] = 1 + ((i - 1) % 3)
  alphas[i] = 0.65 + 0.35 * ((i - 1) % 4) / 3
  value_offsets[i] = 2 + (i - 1) % 3
  value_sizes[i] = (i % 3 == 0) and 10 or 9
  value_weights[i] = (i % 4 == 0) and "normal" or "bold"
  value_alphas[i] = 0.55 + 0.1 * ((i - 1) % 4)
  bar_hatches[i] = ({ ".", "o", "|" })[(i - 1) % 3 + 1]
  line_styles[i] = ({ "solid", "dashed", "dotted" })[(i - 1) % 3 + 1]
  edge_alphas[i] = 0.55 + 0.45 * ((i - 1) % 3) / 2
  line_alphas[i] = edge_alphas[i]
  value_colors[i] = "#1f2937"
  value_rotations[i] = ((i - 1) % 5 - 2) * 5
  value_bg_colors[i] = bg_palette[(i - 1) % #bg_palette + 1]
  value_bg_alphas[i] = 0.75 + 0.2 * ((i - 1) % 3) / 2
  value_bg_pads[i] = 1 + ((i - 1) % 3)
  value_bg_corners[i] = 1 + ((i - 1) % 4)
  value_bg_edges[i] = edges[(i - 1) % #edges + 1]
  value_bg_edge_widths[i] = 1 + ((i - 1) % 3)
  value_bg_edge_alphas[i] = 0.75 - ((i - 1) % 4) * 0.1
  value_halo_colors[i] = "#ffffff"
  value_halo_widths[i] = 1 + ((i - 1) % 3)
  value_halo_alphas[i] = 0.8 - ((i - 1) % 4) * 0.1
end

local fig = plt.figure({ width = 620, height = 620, dpi = 100 })
fig:polar_bar(theta, radius, {
  widths = 2 * math.pi / sectors * 0.9,
  hatches = bar_hatches,
  colors = colors,
  label = "radial bars",
  edgecolors = edge_colors,
  linewidths = line_widths,
  linestyle = "dashed", linestyles = line_styles,
  linejoin = "round", linecap = "round", linealpha = 0.55,
  linealphas = line_alphas,
  edgealpha = 0.9, edgealphas = edge_alphas,
  alphas = alphas,
  show_values = true,
  valuecolors = value_colors,
  valuealphas = value_alphas,
  valueoffsets = value_offsets,
  valuerotations = value_rotations,
  valuebackgroundcolors = value_bg_colors,
  valuebackgroundalphas = value_bg_alphas,
  valuebackgroundpads = value_bg_pads,
  valuebackgroundcorners = value_bg_corners,
  valuebackgroundedgecolor = "#0f172a",
  valuebackgroundedgewidth = 1,
  valuebackgroundedgealpha = 0.75,
  valuebackgroundedgecolors = value_bg_edges,
  valuebackgroundedgewidths = value_bg_edge_widths,
  valuebackgroundedgealphas = value_bg_edge_alphas,
  valuebackgroundlinestyle = "dotted",
  valuebackgroundlinejoin = "round", valuebackgroundlinecap = "round",
  valuehalocolors = value_halo_colors, valuehalowidths = value_halo_widths,
  valuehaloalphas = value_halo_alphas, valuehaloalpha = 0.8,
  valuecolor = "#1f2937",
  valuesizes = value_sizes,
  valueweights = value_weights,
  valueformat = "%.1f",
})
fig:title("luaplotlib: polar bars")
fig:savefig(outdir .. "/polar-bars.svg")
print("wrote " .. outdir .. "/polar-bars.svg")
