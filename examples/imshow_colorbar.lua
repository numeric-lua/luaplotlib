-- Image colorbar controls example. Writes
-- examples/output/imshow-colorbar.svg.
--
--   luajit examples/imshow_colorbar.lua

local script = (arg and arg[0]) or "examples/imshow_colorbar.lua"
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

local rows, cols = 18, 26
local matrix, alpha_matrix, width_grid, edge_color_grid = {}, {}, {}, {}
local corner_grid, linestyle_grid = {}, {}
for row = 1, rows do
  matrix[row] = {}
  alpha_matrix[row] = {}
  width_grid[row] = {}
  edge_color_grid[row] = {}
  corner_grid[row] = {}
  linestyle_grid[row] = {}
  for col = 1, cols do
    local x = (col - 1) / (cols - 1)
    local y = (row - 1) / (rows - 1)
    matrix[row][col] = 0.5 + 0.5 * math.sin(6 * x) * math.cos(4 * y)
    alpha_matrix[row][col] = ((row + col) % 2 == 0) and 0.5 or 0.8
    width_grid[row][col] = ((row + col) % 3 == 0) and 0.6 or 1.2
    edge_color_grid[row][col] = ((row + col) % 2 == 0) and "#334155" or "#0f172a"
    corner_grid[row][col] = ((row + col) % 3 == 0) and 2 or 5
    linestyle_grid[row][col] = ((row + col) % 3 == 0) and "solid" or "dotted"
  end
end

local fig = plt.figure({ width = 820, height = 520 })
fig:imshow(matrix, {
  vmin = 0, vmax = 1,
  colorbar = true,
  colorbar_label = "response",
  colorbar_tick_values = { 0, 0.25, 0.5, 0.75, 1 },
  alpha = 0.8, alphas = alpha_matrix, linewidths = width_grid,
  edgecolors = edge_color_grid, edgealphas = alpha_matrix,
  corners = corner_grid, linestyles = linestyle_grid, hatch = ".",
  edgecolor = "#334155", linewidth = 1.2, edgealpha = 0.5,
  linestyle = "dotted", linejoin = "round",
})
fig:colorbar_style({
  width = 22, ticksize = 12, tickcolor = "#7c2d12", framecorner = 6,
  labelsize = 14, labelcolor = "#1f2937",
  framecolor = "#7c2d12", framelinewidth = 2, framealpha = 0.65,
  ticklength = 7, labelpad = 6, titlepad = 20,
  tickcolors = { "#7c2d12", "#b45309", "#1d4ed8", "#6d28d9", "#047857" },
  tickalphas = { 0.85, 0.75, 0.65, 0.55, 0.45 },
  ticklengths = { 7, 8, 9, 10, 11 },
  ticklinewidth = 2, tickcapstyle = "round",
  ticklinewidths = { 1, 3, 2, 3, 1 },
  tickcapstyles = { "round", "butt", "square", "butt", "round" },
  ticklinestyle = "dashed",
  ticklinestyles = { "solid", "dashed", "dotted", "solid", "dashed" },
  ticklinealpha = 0.35,
  ticklinealphas = { 0.85, 0.65, 0.45, 0.35, 0.25 },
  ticklabelalpha = 0.4,
  ticklabelalphas = { 0.85, 0.75, 0.6, 0.5, 0.45 },
  tickrotations = { -20, -15, -10, -5, 0 },
  labelpads = { 6, 7, 8, 9, 10 },
  tickfontstyles = { "italic", "normal", "italic", "normal", "italic" },
  tickweights = { "bold", "normal", "bold", "bold", "normal" },
  ticksizes = { 10, 11, 12, 11, 10 },
  tickformats = { "%.2f", "%.2f", "%.1f", "%.2f", "%.2f" },
  tickformat = "%.2f", tickweight = "bold",
  tickfontstyle = "italic", tickalpha = 0.85,
  titleweight = "bold", titlefontstyle = "italic", titlealpha = 0.9,
  framelinestyle = "dashed", framelinejoin = "round",
  framelinecap = "square",
  tickrotation = -20,
  titlebackgroundcolor = "#f8fafc", titlebackgroundalpha = 0.9,
  titlebackgroundhatch = ".",
  titlebackgroundpad = 3, titlebackgroundcorner = 5,
  titlebackgroundedgecolor = "#94a3b8", titlebackgroundedgewidth = 1.5,
  titlebackgroundedgealpha = 0.8, titlebackgroundlinestyle = "dotted",
  titlebackgroundlinejoin = "round", titlebackgroundlinecap = "square",
  tickbackgroundcolor = "#f8fafc", tickbackgroundalpha = 0.85,
  tickbackgroundhatch = ".",
  tickbackgroundpad = 1, tickbackgroundcorner = 2,
  tickbackgroundcolors = { "#f8fafc", "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7" },
  tickbackgroundalphas = { 0.85, 0.75, 0.65, 0.55, 0.45 },
  tickbackgroundpads = { 1, 2, 3, 4, 5 },
  tickbackgroundcorners = { 2, 3, 4, 5, 6 },
  tickbackgroundedgecolor = "#94a3b8",
  tickbackgroundedgecolors = { "#94a3b8", "#b45309", "#1d4ed8", "#6d28d9", "#047857" },
  tickbackgroundedgewidths = { 1, 1.5, 2, 2.5, 3 },
  tickbackgroundedgealpha = 0.62, tickbackgroundlinestyle = "solid",
  tickbackgroundlinestyles = { "dashed", "dotted", "dashed", "dotted", "dashed" },
  tickbackgroundlinejoin = "bevel",
  tickbackgroundlinejoins = { "round", "bevel", "round", "bevel", "round" },
  tickbackgroundlinecap = "round",
  tickhalocolor = "#ffffff", tickhalowidth = 1.5,
  tickhalocolors = { "#ffffff", "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7" },
  tickhalowidths = { 1.5, 2, 2.5, 3, 3.5 },
  tickhaloalphas = { 0.75, 0.8, 0.7, 0.6, 0.5 },
  tickhaloalpha = 0.75,
  titlehalocolor = "#ffffff", titlehalowidth = 2, titlehaloalpha = 0.85,
  haloalpha = 0.9,
})

fig:title("Image with explicit colorbar ticks")
fig:axis_label_style({
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  backgroundedgealpha = 0.75, backgroundlinestyle = "dashed",
  backgroundlinejoin = "round", backgroundlinecap = "round",
})
fig:xlabel("column")
fig:ylabel("row", { backgroundedgealpha = 0.7,
  backgroundlinestyle = "dotted", backgroundlinejoin = "bevel" })

local path = root .. "/examples/output/imshow-colorbar.svg"
fig:savefig(path)
print("wrote " .. path)
