-- Horizontal bars with a hatch pattern. Writes examples/output/barh-hatch.svg.
--
--   luajit examples/barh_hatch.lua

local script = (arg and arg[0]) or "examples/barh_hatch.lua"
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

local fig = plt.figure({ width = 820, height = 460 })
fig:barh({ "Design", "Build", "Verify", "Ship" }, { 8, 14, 9, 5 }, {
  color = "#4c78a8",
  colors = { "#4c78a8", "#f58518", "#54a24b", "#b279a2" },
  edgecolor = "#1f2937",
  edgecolors = { "#1f2937", "#7c3aed", "#0f766e", "#b45309" },
  linewidths = { 1, 2, 3, 4 },
  hatches = { "/", false, ".", "none" },
  linestyle = "dashed",
  alphas = { 0.5, 0.65, 0.8, 0.95 },
  edgealpha = 0.65,
  linealpha = 0.4, linealphas = { 0.55, 0.65, 0.75, 0.85 },
  linejoin = "miter",
  linejoins = { "round", "bevel", "round", "bevel" },
  linecap = "round",
  linecaps = { "round", "butt", "square", "round" },
  corner = 3, corners = { 1, 2, 3, 4 },
  show_values = true,
  valueoffsets = { 2, 6, 3, 8 },
  valuesizes = { 8, 11, 9, 12 },
  valueweights = { "bold", "normal", "bold", "normal" },
  valuealphas = { 0.5, 0.8, 0.65, 0.95 },
  valuecolors = { "#1e3a8a", "#7c2d12", "#14532d", "#581c87" },
  valuerotation = 8,
  valuebackgroundcolor = "#f8fafc", valuebackgroundalpha = 0.9,
  valuebackgroundpad = 4, valuebackgroundcorner = 4,
  valuehalocolors = { "#ffffff", "#fef3c7", "#dcfce7", "#ede9fe" },
  valuehalowidths = { 1, 2, 3, 4 },
  valuehaloalphas = { 0.8, 0.7, 0.6, 0.5 }, valuehaloalpha = 0.8,
  valuebackgroundedgecolor = "#0f172a",
  valuebackgroundedgewidth = 1, valuebackgroundedgealpha = 0.75,
  valuebackgroundedgecolors = { "#0f172a", "#b45309", "#1d4ed8", "#6d28d9" },
  valuebackgroundedgewidths = { 1, 2, 3, 4 },
  valuebackgroundcolors = { "#f8fafc", "#fef3c7", "#e0f2fe", "#ede9fe" },
  valuebackgroundalphas = { 0.9, 0.8, 0.7, 0.6 },
  valuebackgroundpads = { 4, 5, 6, 7 },
  valuebackgroundcorners = { 4, 5, 6, 7 },
  valuebackgroundedgealphas = { 0.75, 0.65, 0.55, 0.45 },
  valuebackgroundlinestyle = "dashed",
  valuebackgroundlinejoin = "bevel", valuebackgroundlinecap = "square",
  heights = { 0.5, 0.8, 0.6, 0.9 },
  lefts = { 0, 0.5, 1, 0.2 },
  align = "edge",
  xerr = { 0.5, 1.0, 0.7, 0.4 },
  ecolor = { "#1f2937", "#7c2d12", "#0f766e", "#b45309" },
  elinewidth = { 1, 2, 1.5, 2.5 },
  capsize = { 3, 5, 4, 6 },
  errorevery = 2,
  erroralpha = { 0.5, 0.75, 0.6, 1 },
  elinestyle = "dotted",
  elinestyles = { "dotted", "dotted", "dashed", "dashed" },
  errorcapstyle = "butt",
  errorcapstyles = { "butt", "butt", "round", "round" },
  label = "effort",
})
fig:title("Horizontal bars with hatching")
fig:xlabel("effort")
fig:ylabel("phase")
fig:grid(true, { axis = "x", alpha = 0.35 })
fig:legend({ loc = "lower right" })

local path = root .. "/examples/output/barh-hatch.svg"
fig:savefig(path)
print("wrote " .. path)
