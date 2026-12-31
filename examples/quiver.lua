-- Runnable Cartesian vector-field example. Writes examples/output/quiver.svg.
--
-- Demonstrates data-coordinate quiver glyphs, automatic scaling, middle
-- pivots, decimation, and a legend swatch.
--
--   luajit examples/quiver.lua

local script = (arg and arg[0]) or "examples/quiver.lua"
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

local x, y, u, v = {}, {}, {}, {}
local arrow_colors = {}
local arrow_widths = {}
local arrow_heads = {}
local arrow_headwidths = {}
local arrow_alphas = {}
local shaft_colors, head_colors = {}, {}
local head_edges, head_edge_widths = {}, {}
local shaft_alphas, head_fill_alphas, head_edge_alphas = {}, {}, {}
local arrow_capstyles = {}
local arrow_pivots = {}
local arrow_scales = {}
local index = 0
for row = 0, 6 do
  for column = 0, 8 do
    index = index + 1
    local px = -2 + column * 0.5
    local py = -1.5 + row * 0.5
    x[index] = px
    y[index] = py
    u[index] = -py
    v[index] = px
    arrow_colors[index] = (row + column) % 2 == 0 and
      "#1f77b4" or "#f28e2b"
    arrow_widths[index] = 0.8 + 0.25 * ((row + column) % 3)
    arrow_heads[index] = 4 + ((row + column) % 4)
    arrow_headwidths[index] = 0.7 + 0.2 * ((row + column) % 4)
    arrow_alphas[index] = 0.45 + 0.1 * ((row + column) % 6)
    shaft_colors[index] = (row + column) % 2 == 0 and "#0c4a6e" or "#7c2d12"
    head_colors[index] = (row + column) % 2 == 0 and "#38bdf8" or "#fbbf24"
    head_edges[index] = (row + column) % 2 == 0 and "#082f49" or "#78350f"
    head_edge_widths[index] = 0.6 + 0.2 * ((row + column) % 3)
    shaft_alphas[index] = 0.5 + 0.1 * ((row + column) % 4)
    head_fill_alphas[index] = 0.6 + 0.1 * ((row + column) % 3)
    head_edge_alphas[index] = 0.7 + 0.1 * ((row + column) % 3)
    arrow_capstyles[index] = (row + column) % 2 == 0 and "round" or "square"
    arrow_pivots[index] = ({ "middle", "tail", "tip" })[(index - 1) % 3 + 1]
    arrow_scales[index] = 0.75 + 0.15 * ((row + column) % 4)
  end
end

local fig = plt.figure({ width = 820, height = 560 })
fig:quiver(x, y, u, v, {
  label = "rotation field",
  colors = arrow_colors,
  pivots = arrow_pivots,
  scales = arrow_scales,
  headhatch = "/",
  heads = arrow_heads,
  headwidths = arrow_headwidths,
  linewidths = arrow_widths,
  alphas = arrow_alphas,
  shaftcolors = shaft_colors,
  headcolors = head_colors,
  headedgecolors = head_edges,
  headedgewidths = head_edge_widths,
  shaftalphas = shaft_alphas,
  headalphas = head_fill_alphas,
  headedgealphas = head_edge_alphas,
  capstyle = "square", capstyles = arrow_capstyles,
  linestyle = "dashed",
  headlinejoin = "round", headlinestyle = "dashed",
  max_arrows = 128,
})
fig:title("luaplotlib: Cartesian quiver")
fig:xlabel("x")
fig:ylabel("y")
fig:xlim(-2.4, 2.4)
fig:ylim(-1.9, 1.9)
fig:grid(true, { alpha = 0.55 })
fig:legend({ loc = "upper right" })

local path = outdir .. "/quiver.svg"
fig:savefig(path)
print("wrote " .. path)
