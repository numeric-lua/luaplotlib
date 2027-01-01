-- Per-bin histogram fill, hatch, outline, and opacity styles.
--
--   luajit examples/hist_bin_styles.lua

local script = (arg and arg[0]) or "examples/hist_bin_styles.lua"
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

local fig = plt.figure({ width = 800, height = 500 })
fig:hist({ 1.1, 1.3, 1.6, 2.2, 2.4, 3.1, 3.4, 3.8, 4.2, 4.8, 5.2 },
  {
    bins = { 1, 2, 3, 4, 5, 6 },
    colors = {
      "#1d4ed8", "#0ea5e9", "#14b8a6", "#84cc16", "#f59e0b",
    },
    hatches = { "/", false, "|", false, "+" },
    linestyle = "dotted",
    linestyles = { "solid", "dashed", "dotted", "solid", "dashed" },
    linejoin = "round",
    linejoins = { "round", "bevel", "round", "bevel", "round" },
    linecap = "round",
    linecaps = { "round", "butt", "square", "round", "butt" },
    corner = 2, corners = { 1, 2, 3, 4, 5 },
    linealpha = 0.4,
    linealphas = { 0.25, 0.65, 0.45, 0.55, 0.75 },
    alphas = { 0.35, 0.45, 0.55, 0.65, 0.75 },
    edgealpha = 0.65,
    edgecolor = "#1f2937",
    linewidths = { 1, 1.5, 2, 2.5, 3 },
    show_values = true, valueformat = "%d",
    valuecolors = { "#1f2937", "#1d4ed8", "#047857", "#b45309", "#7c3aed" },
    valuesizes = { 11, 10, 12, 10, 11 },
    valueweights = { "bold", "normal", "bold", "normal", "bold" },
    valuealphas = { 0.45, 0.8, 0.55, 0.9, 0.35 },
    rwidths = { 0.6, 0.75, 0.85, 0.7, 1 },
    valueoffsets = { 4, 6, 4, 8, 5 },
    valuerotations = { 0, -10, 10, -20, 20 },
    valuebackgroundcolors = {
      "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7", "#fce7f3",
    },
    valuebackgroundalphas = { 0.8, 0.85, 0.9, 0.95, 1 },
    valuebackgroundpads = { 2, 3, 4, 5, 6 },
    valuebackgroundcorners = { 2, 3, 4, 5, 6 },
    valuehalocolors = { "#ffffff", "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7" },
    valuehalowidths = { 1, 2, 3, 4, 5 },
    valuehaloalphas = { 0.8, 0.7, 0.6, 0.5, 0.4 }, valuehaloalpha = 0.8,
    valuebackgroundedgecolor = "#0f172a",
    valuebackgroundedgewidth = 2,
    valuebackgroundedgealpha = 0.75,
    valuebackgroundedgecolors = { "#0f172a", "#b45309", "#1d4ed8", "#6d28d9", "#047857" },
    valuebackgroundedgewidths = { 1, 2, 3, 4, 5 },
    valuebackgroundedgealphas = { 0.55, 0.65, 0.5, 0.45, 0.75 },
    valuebackgroundlinestyle = "dotted",
    valuebackgroundlinestyles = { "solid", "dashed", "dotted", "solid", "dashed" },
    valuebackgroundlinejoin = "bevel",
    valuebackgroundlinejoins = { "round", "bevel", "round", "bevel", "round" },
    valuebackgroundlinecap = "round",
    valuebackgroundlinecaps = { "round", "square", "round", "square", "round" },
  })
fig:title("Per-bin histogram styling")
fig:xlabel("value")
fig:ylabel("count")
fig:grid(true, { axis = "y", alpha = 0.35 })

local path = root .. "/examples/output/hist-bin-styles.svg"
fig:savefig(path)
print("wrote " .. path)
