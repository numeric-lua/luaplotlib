-- Per-bar value label styling and formatting.
--
--   luajit examples/bar_values.lua

local script = (arg and arg[0]) or "examples/bar_values.lua"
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

local fig = plt.figure({ width = 760, height = 480 })
fig:bar({ 1, 2, 3, 4 }, { 3.2, 4.8, 2.6, 5.4 }, {
  color = "#4c78a8",
  edgecolor = "#1f2937",
  show_values = true,
  valueformat = "%.1f%%",
  valuesize = 13,
  valueweight = "bold",
  valuecolor = "#0f172a",
  valueoffset = 8,
  valuecolors = { "#7f1d1d", "#92400e", "#065f46", "#1e3a8a" },
  valuerotation = -12,
  valuebackgroundcolor = "#f8fafc", valuebackgroundalpha = 0.9,
  valuebackgroundpad = 4, valuebackgroundcorner = 4,
  valuehalocolors = { "#ffffff", "#fef3c7", "#dcfce7", "#dbeafe" },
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
  valuebackgroundlinestyle = "solid",
  valuebackgroundlinestyles = { "solid", "dashed", "dotted", "solid" },
  valuebackgroundlinejoin = "round",
  valuebackgroundlinejoins = { "round", "bevel", "round", "bevel" },
  valuebackgroundlinecap = "butt",
  valuebackgroundlinecaps = { "round", "square", "round", "square" },
  hatches = { "/", false, ".", false },
  linestyles = { "solid", "dashed", "dotted", "solid" },
  alphas = { 0.45, 0.65, 0.8, 0.95 },
  edgealphas = { 1, 0.8, 0.6, 1 },
})
fig:title("Styled bar value labels")
fig:xlabel("sample")
fig:ylabel("score")
fig:ylim(0, 6.5)
fig:grid(true, { axis = "y", alpha = 0.35 })

local path = root .. "/examples/output/bar-values.svg"
fig:savefig(path)
print("wrote " .. path)
