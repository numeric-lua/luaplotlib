-- Runnable field-coordinate examples. Writes:
--   examples/output/heatmap-extent.svg
--   examples/output/contour-coords.svg
--
-- The first figure maps a raster through a custom extent with a lower origin;
-- the second gives contour samples explicit x/y coordinates.
--
--   luajit examples/field_coordinates.lua

local script = (arg and arg[0]) or "examples/field_coordinates.lua"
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

-- A 6x9 field mapped onto longitude/latitude-like coordinates.
local field = {}
for row = 1, 6 do
  field[row] = {}
  for column = 1, 9 do
    field[row][column] = math.sin((column - 1) * 0.7) +
      0.6 * math.cos((row - 1) * 0.9)
  end
end

local raster = plt.figure({ width = 820, height = 520 })
raster:imshow(field, {
  extent = { 100, 280, 20, 70 },
  origin = "lower",
  colorbar = true,
  vmin = -1.5,
  vmax = 1.5,
  label = "field values",
})
raster:title("luaplotlib: imshow extent and lower origin")
raster:xlabel("longitude")
raster:ylabel("latitude")
raster:grid(false)

local raster_path = outdir .. "/heatmap-extent.svg"
raster:savefig(raster_path)
print("wrote " .. raster_path)

-- A Gaussian sampled on a non-uniform grid, contoured at explicit levels.
local rows, cols = 9, 13
local values = {}
for row = 1, rows do
  values[row] = {}
  for column = 1, cols do
    local x = -3 + (column - 1) * 0.5
    local y = -2 + (row - 1) * 0.5
    values[row][column] = math.exp(-(x * x + y * y) / 2.4)
  end
end
local xs, ys = {}, {}
for column = 1, cols do xs[column] = -3 + (column - 1) * 0.5 end
for row = 1, rows do ys[row] = -2 + (row - 1) * 0.5 end

local contour = plt.figure({ width = 820, height = 520 })
contour:contour(values, {
  x = xs,
  y = ys,
  levels = { 0.2, 0.4, 0.6, 0.8 },
  labels = true,
  label_fontsize = 11,
  label_color = "#7c2d12",
  label_format = "%.2f",
  label_rotation = -10, label_weight = "bold", label_fontstyle = "italic",
  label_backgroundcolor = "#f8fafc", label_backgroundalpha = 0.85,
  label_backgroundpad = 3,
  label_backgroundcolors = { "#eff6ff", "#f0fdfa", "#fff7ed", "#f5f3ff" },
  label_backgroundalphas = { 0.8, 0.85, 0.9, 0.95 },
  label_backgroundpads = { 2, 3, 4, 5 },
  label_backgroundedgecolors = { "#1d4ed8", "#0f766e", "#b45309", "#6d28d9" },
  label_backgroundedgewidths = { 1, 1.5, 2, 2.5 },
  label_backgroundcorner = 4,
  label_backgroundcorners = { 2, 4, 6, 3 },
  label_backgroundedgealpha = 0.5,
  label_backgroundedgealphas = { 0.2, 0.5, 0.8, 0.9 },
  label_backgroundlinestyle = "dotted",
  label_backgroundlinestyles = { "dashed", "dotted", "solid", "dashed" },
  label_backgroundlinejoin = "bevel",
  label_backgroundlinejoins = { "round", "bevel", "round", "bevel" },
  label_backgroundlinecap = "butt",
  label_backgroundlinecaps = { "round", "square", "round", "square" },
  labelalpha = 0.85, label_halo_color = "#f8fafc", label_halo_width = 1.5,
  label_colors = { "#1e3a8a", "#0f766e", "#92400e", "#4c1d95" },
  labelalphas = { 0.7, 0.8, 0.9, 1 },
  label_halo_colors = { "#dbeafe", "#ccfbf1", "#ffedd5", "#ede9fe" },
  label_halo_widths = { 1.5, 2, 2.5, 3 },
  label_halo_alphas = { 0.5, 0.6, 0.7, 0.8 },
  colors = { "#1d4ed8", "#0f766e", "#b45309", "#7c2d12" },
  alphas = { 0.6, 0.7, 0.8, 0.9 },
  linewidth = { 1, 1.5, 2, 2.5 },
  linestyle = { "solid", "dashed", "dotted", "solid" },
  color = "#2f5f8f",
})
contour:title("luaplotlib: contour x/y coordinates")
contour:xlabel("x")
contour:ylabel("y")
contour:grid(true, { alpha = 0.5 })

local contour_path = outdir .. "/contour-coords.svg"
contour:savefig(contour_path)
print("wrote " .. contour_path)
