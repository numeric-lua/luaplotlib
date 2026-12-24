-- Runnable polar contour example. Writes examples/output/polar-contour.svg.
--
--   luajit examples/polar_contour.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/polar_contour.lua"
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

-- A smooth angular/radial field: 18 radial bands and 48 angular sectors.
local radial_bands, angular_sectors = 18, 48
local values = {}
for row = 1, radial_bands do
  values[row] = {}
  local radius = 6 * row / radial_bands
  for col = 1, angular_sectors do
    local theta = (col - 0.5) * 2 * math.pi / angular_sectors
    values[row][col] = 0.8 * math.sin(3 * theta) +
      0.35 * math.cos(2 * theta) + 0.15 * math.sin(radius)
  end
end

local fig = plt.figure({ width = 700, height = 640, dpi = 100 })
fig:polar_config({ rmax = 6 })
fig:polar_heatmap(values, {
  label = "temperature anomaly",
  colorbar = true,
  colorbar_label = "anomaly",
  -- Explicit nice ticks read better than an even split of an arbitrary range.
  colorbar_tick_values = { -1.0, -0.5, 0, 0.5, 1.0 },
})
fig:polar_contour(values, {
  levels = { -0.6, -0.2, 0.2, 0.6 },
  color = "#111111",
  colors = { "#0f766e", "#1d4ed8", "#b45309", "#7c2d12" },
  alphas = { 0.6, 0.7, 0.8, 0.9 },
  linewidth = { 1.0, 1.4, 2.0, 2.6 },
  linestyle = { "solid", "dashed", "dotted", "solid" },
  linecap = "butt", linejoin = "bevel",
  linecaps = { "round", "butt", "square", "round" },
  linejoins = { "miter", "bevel", "bevel", "round" },
  labels = true,
  label_backgroundcolor = "#ffffff",
  label_backgroundalpha = 0.75,
  label_backgroundpad = 3,
  label_backgroundedgecolor = "#111111",
  label_backgroundedgewidth = 1.5,
  label_backgroundcolors = { "#ffffff", "#fef3c7", "#e0f2fe", "#ede9fe" },
  label_backgroundalphas = { 0.75, 0.6, 0.8, 0.7 },
  label_backgroundpads = { 3, 2, 4, 5 },
  label_backgroundedgecolors = { "#111111", "#b45309", "#1d4ed8", "#6d28d9" },
  label_backgroundedgewidths = { 1.5, 1, 2, 2.5 },
  label_backgroundcorner = 4,
  label_backgroundcorners = { 2, 4, 6, 3 },
  label_backgroundedgealpha = 0.5,
  label_backgroundedgealphas = { 0.75, 0.6, 0.85, 0.7 },
  label_backgroundlinestyle = "dotted",
  label_backgroundlinestyles = { "dashed", "dotted", "solid", "dashed" },
  label_backgroundlinejoin = "bevel",
  label_backgroundlinejoins = { "round", "bevel", "round", "bevel" },
  label_backgroundlinecap = "butt",
  label_backgroundlinecaps = { "square", "round", "square", "round" },
  label_fontsize = 11, label_color = "#7c2d12",
  label_format = "%.2f", label_weight = "bold", label_fontstyle = "italic",
  label_halo_color = "#f8fafc", labelalpha = 0.85,
  label_halo_width = 3, label_halo_alpha = 0.8,
  label_colors = { "#7c2d12", "#1e3a8a", "#92400e", "#4c1d95" },
  labelalphas = { 0.7, 0.8, 0.9, 1 },
  label_halo_colors = { "#fef3c7", "#dbeafe", "#ffedd5", "#ede9fe" },
  label_halo_widths = { 2, 3, 4, 5 },
  label_halo_alphas = { 0.5, 0.6, 0.7, 0.8 },
  label = "isolines",
})
fig:colorbar_style({
  width = 20, ticksize = 12, tickcolor = "#0f766e",
  labelsize = 13, labelcolor = "#7c2d12",
  framecolor = "#0f766e", framelinewidth = 2,
  ticklength = 8, labelpad = 6, titlepad = 18,
})
fig:title("luaplotlib: polar contours and colorbar")
fig:legend({ loc = "best" })
fig:savefig(outdir .. "/polar-contour.svg")
print("wrote " .. outdir .. "/polar-contour.svg")
