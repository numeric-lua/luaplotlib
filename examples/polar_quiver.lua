-- Runnable polar quiver example. Writes examples/output/polar-quiver.svg.
--
--   luajit examples/polar_quiver.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/polar_quiver.lua"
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

-- A vector field sampled on a polar grid.  u is the tangential component
-- (toward increasing theta) and v is the radial component; the renderer
-- projects both into the local arrow direction.  This field combines a swirl
-- with a weak two-lobed radial inflow/outflow.  The inner radius leaves the
-- center of the axes clear so the arrows do not crowd the radial tick labels.
local rings, sectors = 8, 20
local theta, r, u, v = {}, {}, {}, {}
local arrow_colors, arrow_widths, arrow_heads = {}, {}, {}
local arrow_headwidths = {}
local arrow_alphas = {}
local shaft_colors, head_colors = {}, {}
local head_edges, head_edge_widths = {}, {}
local shaft_alphas, head_fill_alphas, head_edge_alphas = {}, {}, {}
local arrow_capstyles = {}
local arrow_pivots = {}
local arrow_scales = {}
for ring = 1, rings do
  local radius = 1.5 + (5.2 - 1.5) * (ring - 1) / (rings - 1)
  for sector = 1, sectors do
    local angle = (sector - 1) * 2 * math.pi / sectors
    local index = #theta + 1
    theta[index] = angle
    r[index] = radius
    u[index] = 0.55 + 0.3 * math.sin(3 * angle)
    v[index] = 0.4 * math.cos(2 * angle) * (radius / 6)
    arrow_colors[index] = sector % 2 == 0 and "#1f77b4" or "#f28e2b"
    arrow_widths[index] = 0.8 + 0.15 * (ring % 3)
    arrow_heads[index] = 2 + (ring % 3)
    arrow_headwidths[index] = 1.0 + 0.1 * (ring % 3)
    arrow_alphas[index] = 0.45 + 0.1 * (ring % 6)
    shaft_colors[index] = sector % 2 == 0 and "#0c4a6e" or "#7c2d12"
    head_colors[index] = sector % 2 == 0 and "#38bdf8" or "#fbbf24"
    head_edges[index] = sector % 2 == 0 and "#082f49" or "#78350f"
    head_edge_widths[index] = 0.6 + 0.15 * (ring % 3)
    shaft_alphas[index] = 0.5 + 0.1 * (ring % 4)
    head_fill_alphas[index] = 0.6 + 0.1 * (ring % 3)
    head_edge_alphas[index] = 0.7 + 0.1 * (ring % 3)
    arrow_capstyles[index] = sector % 2 == 0 and "round" or "square"
    arrow_pivots[index] = ({ "middle", "tail", "tip" })[(index - 1) % 3 + 1]
    arrow_scales[index] = 0.75 + 0.15 * ((ring + sector) % 4)
  end
end

local fig = plt.figure({ width = 640, height = 640, dpi = 100 })
fig:polar_config({ rmax = 6 })
fig:polar_quiver(theta, r, u, v, {
  label = "swirling vector field",
  colors = arrow_colors,
  linewidths = arrow_widths,
  pivots = arrow_pivots,
  scales = arrow_scales,
  headhatch = "o",
  heads = arrow_heads,
  headwidths = arrow_headwidths,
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
})
fig:title("luaplotlib: polar quiver vector field")
fig:legend({ loc = "best" })
fig:savefig(outdir .. "/polar-quiver.svg")
print("wrote " .. outdir .. "/polar-quiver.svg")
