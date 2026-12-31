-- Complementary empirical CDF. Writes examples/output/ecdf-complementary.svg.
--
--   luajit examples/ecdf_complementary.lua

local script = (arg and arg[0]) or "examples/ecdf_complementary.lua"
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

local values = {}
local state = 17
for index = 1, 140 do
  state = (1103515245 * state + 12345) % 2147483648
  local u1 = (state / 2147483648) + 1e-12
  state = (1103515245 * state + 12345) % 2147483648
  local u2 = state / 2147483648
  local z = math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
  values[index] = 5 + 1.4 * z
end

local ecdf_markers, ecdf_sizes, ecdf_edges = {}, {}, {}
local ecdf_faces = {}
local ecdf_widths, ecdf_angles = {}, {}
local ecdf_edge_alphas, ecdf_fill_alphas = {}, {}
for index = 1, #values do
  ecdf_markers[index] = index % 2 == 0 and "square" or "circle"
  ecdf_sizes[index] = 2 + (index % 2)
  ecdf_edges[index] = index % 2 == 0 and "#7c2d12" or "#991b1b"
  ecdf_faces[index] = index % 2 == 0 and "#fef3c7" or "#ffffff"
  ecdf_widths[index] = 1 + (index % 2)
  ecdf_angles[index] = (index % 2) * 15
  ecdf_edge_alphas[index] = index % 2 == 0 and 0.9 or 0.5
  ecdf_fill_alphas[index] = index % 2 == 0 and 0.9 or 0.6
end

local fig = plt.figure({ width = 780, height = 480 })
fig:ecdf(values, {
  complementary = true,
  label = "P(X > x)",
  color = "#d62728",
  linewidth = 2.5, linecap = "square", linejoin = "bevel",
  linealpha = 0.5,
  markeredgejoin = "round", markeredgecap = "round",
  markeredgelinestyle = "dashed",
  markers = ecdf_markers, markersize = ecdf_sizes,
  markerfacecolors = ecdf_faces, markeredgecolor = ecdf_edges,
  markeredgewidth = ecdf_widths, markerangles = ecdf_angles,
  markeredgealpha = 0.8, markeredgealphas = ecdf_edge_alphas,
  markerfillalpha = 0.85, markerfillalphas = ecdf_fill_alphas,
  markerhatch = ".",
})
fig:title("Complementary empirical CDF")
fig:xlabel("x")
fig:ylabel("exceedance probability")
fig:ylim(0, 1.05)
fig:grid(true, { axis = "y", alpha = 0.35 })
fig:legend({ loc = "upper right" })

local path = root .. "/examples/output/ecdf-complementary.svg"
fig:savefig(path)
print("wrote " .. path)
