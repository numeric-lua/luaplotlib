-- Runnable line/scatter example. Writes examples/output/line.svg.
--
--   luajit examples/line.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/line.lua"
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

local x, sin_x, cos_x = {}, {}, {}
for i = 1, 121 do
  x[i] = (i - 1) * 2 * math.pi / 120
  sin_x[i] = math.sin(x[i])
  cos_x[i] = math.cos(x[i])
end

local marker_shapes, marker_sizes, marker_angles = {}, {}, {}
local marker_fill_alphas, marker_edge_alphas = {}, {}
local marker_faces, marker_edges, marker_widths = {}, {}, {}
for i = 1, #x do
  marker_shapes[i] = ({ "circle", "square", "diamond" })[(i - 1) % 3 + 1]
  marker_sizes[i] = 3 + ((i - 1) % 3)
  marker_angles[i] = (math.floor((i - 1) / 8) % 4) * 10
  marker_fill_alphas[i] = 0.55 + 0.45 * ((i - 1) % 3) / 2
  marker_edge_alphas[i] = 0.65 + 0.35 * ((i - 1) % 3) / 2
  local band = math.floor((i - 1) / 8) % 2
  marker_faces[i] = band == 0 and "#ffffff" or "#fef3c7"
  marker_edges[i] = band == 0 and "#1f77b4" or "#b45309"
  marker_widths[i] = band == 0 and 1.2 or 2.2
end

local fig = plt.figure({ width = 800, height = 500, dpi = 100 })
fig:plot(x, sin_x, {
  label = "sin(x)",
  color = "#1f77b4",
  linewidth = 2.5, linealpha = 0.55,
  linecap = "round", linejoin = "bevel", markerhatch = "/",
  markers = marker_shapes, markersizes = marker_sizes,
  markerangles = marker_angles,
  markerfillalphas = marker_fill_alphas,
  markeredgealphas = marker_edge_alphas,
  markevery = 8,
  markerfacecolors = marker_faces,
  markeredgecolors = marker_edges,
  markeredgejoin = "round", markeredgecap = "square",
  markeredgelinestyle = "dashed",
  markeredgewidths = marker_widths,
})
fig:plot(x, cos_x, {
  label = "cos(x)",
  color = "#ff7f0e",
  linewidth = 2,
  linestyle = "dashed",
})
fig:title("luaplotlib: line plot", {
  fontsize = 20,
  color = "#0f172a",
  fontweight = "bold",
  fontstyle = "italic", alpha = 0.9,
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.9,
  backgroundcolor = "#f8fafc", backgroundedgecolor = "#94a3b8",
  backgroundedgewidth = 1, backgroundlinestyle = "dashed",
  backgroundlinejoin = "round", backgroundlinecap = "square",
})
fig:xlabel("x (radians)", {
  labelpad = 10, halocolor = "#ffffff", halowidth = 2,
})
fig:ylabel("value", {
  labelpad = 8, halocolor = "#ffffff", halowidth = 2,
})
fig:axis_label_style({
  fontsize = 15, color = "#334155", fontweight = "bold",
  fontstyle = "italic", alpha = 0.8,
  backgroundcolor = "#f8fafc", backgroundedgecolor = "#94a3b8",
  backgroundlinecap = "round",
})
fig:xlim(0, 2 * math.pi)
fig:ylim(-1.25, 1.25)
fig:tick_label_style({
  fontsize = 12, color = "#334155", fontweight = "bold",
  fontstyle = "italic", alpha = 0.8,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.85,
  backgroundpad = 1, backgroundcorner = 2,
  backgroundedgecolor = "#94a3b8", backgroundedgealpha = 0.7,
  backgroundlinestyle = "dotted", backgroundlinejoin = "bevel",
  backgroundlinecap = "square",
  halocolor = "#ffffff", halowidth = 1.5, haloalpha = 0.8,
})
fig:axes_style({
  spinecolor = "#475569", spinelinewidth = 1.5, spinelinstyles = "dashed",
  tickcolor = "#64748b", tickwidth = 1.4, ticklength = 7,
  minortickcolor = "#94a3b8", minortickwidth = 1.2, minorticklength = 4,
  ticklabelpad = 3, spinealpha = 0.75, tickalpha = 0.8,
  minortickalpha = 0.6, tickcapstyle = "round",
  minortickcapstyle = "square", spinecapstyle = "round",
  spinejoinstyle = "bevel",
})
fig:minorticks(true)
fig:grid(true, { minor = true })
fig:legend({
  loc = "upper center",
  framealpha = 0.85,
  frameedgealpha = 0.7,
  facecolor = "#f8fafc", framehatch = ".",
  edgecolor = "#94a3b8",
  borderpad = 11,
  handlelength = 26,
  fontsize = 13,
  ncol = 1,
  labelspacing = 14,
  columnspacing = 24,
  handletextpad = 12,
  borderaxespad = 16,
  titlepad = 6,
  title = "series",
  title_fontsize = 15,
  title_fontweight = "normal",
  title_align = "center",
  markerfirst = false,
  fontweight = "bold",
  fontstyle = "italic",
  labelcolor = "#0f172a",
  labelcolors = { "#7f1d1d", "#1e3a8a" },
  labelalpha = 0.85,
  labelalphas = { 0.85, 0.95 },
  titlecolor = "#1f2937",
  titlealpha = 0.9,
  title_backgroundcolor = "#f8fafc",
  title_backgroundedgecolor = "#94a3b8", title_backgroundedgewidth = 1,
  title_backgroundlinestyle = "dashed",
  title_backgroundlinejoin = "round", title_backgroundlinecap = "round",
  labelbackgroundlinestyle = "dotted",
  labelbackgroundlinestyles = { "dashed", "dotted" },
  labelbackgroundlinejoin = "bevel",
  labelbackgroundlinejoins = { "round", "bevel" },
  labelbackgroundlinecap = "square",
  labelbackgroundlinecaps = { "round", "square" },
  labelbackgroundcolors = { "#fff7ed", "#eff6ff" },
  labelbackgroundalphas = { 0.7, 0.8 },
  labelbackgroundpads = { 1, 2 },
  labelbackgroundcorners = { 2, 3 },
  labelbackgroundedgecolors = { "#b45309", "#1d4ed8" },
  labelbackgroundedgewidths = { 1, 2 },
  labelbackgroundedgealpha = 0.8,
  labelbackgroundedgealphas = { 0.6, 0.9 },
  labelhalocolors = { "#ffffff", "#cbd5e1" },
  labelhalowidths = { 2, 3 },
  labelhaloalphas = { 0.6, 0.9 },
  titlehalocolor = "#ffffff", titlehalowidth = 2, titlehaloalpha = 0.85,
  haloalpha = 0.9,
  framelinewidth = 2, framelinejoin = "round", framelinecap = "round",
  handlelinewidth = 4,
  handlealpha = 0.8,
  handlealphas = { 0.7, 0.9 },
  handlecolors = { "#7c2d12", "#1d4ed8" },
  handlelinewidths = { 3, 5 },
  handlelinecap = "round", handlelinecaps = { "round", "square" },
  handlelinejoin = "round", handlelinejoins = { "bevel", "round" },
  handleedgejoin = "bevel",
  handleheights = { 6, 12 },
  handleedgecolor = "#0f172a",
  handleedgecolors = { "#7c2d12", "#1d4ed8" },
  handleedgealphas = { 0.6, 0.8 },
  handleedgewidths = { 1, 2 },
})

local path = outdir .. "/line.svg"
fig:savefig(path)
print("wrote " .. path)
