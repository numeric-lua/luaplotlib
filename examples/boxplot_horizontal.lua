-- Horizontal boxplot example. Writes examples/output/boxplot-horizontal.svg.
--
--   luajit examples/boxplot_horizontal.lua

local script = (arg and arg[0]) or "examples/boxplot_horizontal.lua"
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

local fig = plt.figure({ width = 820, height = 480 })
fig:boxplot({
  { 4.1, 4.4, 4.8, 5.0, 5.3, 5.7, 6.0, 6.4, 9.2 },
  { 3.2, 3.8, 4.1, 4.6, 5.0, 5.4, 6.1, 8.9, 10.4 },
  { 5.2, 5.5, 5.9, 6.2, 6.5, 6.8, 7.1, 7.6, 9.5 },
}, {
  labels = { "control", "treatment", "follow-up" },
  orientation = "horizontal",
  colors = { "#4c78a8", "#f58518", "#54a24b" },
  edgecolors = { "#1e3a8a", "#7c2d12", "#14532d" },
  alpha = { 0.75, 0.6, 0.9 },
  widths = { 0.45, 0.62, 0.52 },
  hatches = { "o", "+", "x" },
  showmeans = true,
  notch = true,
  whis = 1.0,
  showfliers = true,
  flier_markers = { "circle", "square", "diamond" },
  flier_markersizes = { 3, 5, 7 },
  flier_colors = { "#1e3a8a", "#7c2d12", "#14532d" },
  flier_edgecolors = { "#0f172a", "#991b1b", "#065f46" },
  flier_edgewidths = { 1, 2, 3 },
  flier_edgejoin = "miter",
  flier_edgejoins = { "round", "bevel", "round" },
  flier_edgelinestyle = "dashed",
  flier_edgelinestyles = { "dashed", "dotted", "dashed" },
  flier_edgecap = "butt",
  flier_edgecaps = { "round", "square", "round" },
  flier_alphas = { 0.5, 0.75, 1 },
  flier_markerangles = { 0, 15, 30 },
  linewidths = { 1.2, 2, 2.8 },
  linestyles = { "solid", "dashed", "dotted" },
  boxlinestyles = { "dashed", "dotted", "solid" },
  medianlinestyles = { "dotted", "solid", "dashed" },
  whiskerlinestyles = { "dashed", "dotted", "solid" },
  caplinestyles = { "solid", "dashed", "dotted" },
  boxalphas = { 0.2, 0.3, 0.4 },
  mediancolors = { "#dc2626", "#ea580c", "#ca8a04" },
  meanline = true,
  meanlinecolors = { "#1d4ed8", "#0f766e", "#7c3aed" },
  meanlinestyle = "dotted",
  meanlinestyles = { "dotted", "dashed", "solid" },
  meanlinewidth = 2,
  meanlinewidths = { 1.5, 2.5, 3.5 },
  meanlinealpha = 0.6,
  meanlinealphas = { 0.4, 0.6, 0.8 },
  meanlinecap = "round",
  meanlinecaps = { "round", "square", "round" },
  medianlinecap = "square",
  medianlinecaps = { "round", "square", "butt" },
  boxlinejoin = "miter",
  boxlinejoins = { "round", "bevel", "round" },
  whiskerlinecap = "butt",
  whiskerlinecaps = { "round", "square", "round" },
  capstyle = { "round", "square", "butt" },
  medianwidths = { 2, 3, 4 },
  whiskerwidths = { 1, 2, 3 },
  capwidths = { 3, 4, 5 },
  showcaps = true,
  showmedians = true,
})
fig:title("Horizontal box-and-whisker summary")
fig:xlabel("measured value")
fig:ylabel("cohort")
fig:grid(true, { axis = "x" })

local path = root .. "/examples/output/boxplot-horizontal.svg"
fig:savefig(path)
print("wrote " .. path)

local mean_caps = plt.figure({ width = 480, height = 320 })
mean_caps:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, {
  showmeans = true, meanline = false,
  meanmarkers = { "circle", "square" },
  meansizes = { 3, 5 },
  meanmarkeredgecolor = "#1d4ed8",
  meanmarkeredgewidth = 2,
  meancolors = { "#fee2e2", "#dbeafe" },
  meanmarkeralpha = 0.6,
  meanmarkeredgealpha = 0.4,
  meanmarkeredgealphas = { 0.3, 0.5 },
  meanmarkeredgecap = "butt",
  meanmarkeredgecaps = { "round", "square" },
})
local mean_caps_path = root .. "/examples/output/boxplot-mean-caps.svg"
mean_caps:savefig(mean_caps_path)
print("wrote " .. mean_caps_path)
