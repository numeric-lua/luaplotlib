-- Exploded pie with a soft shadow. Writes examples/output/pie-explode.svg.
--
--   luajit examples/pie_explode.lua

local script = (arg and arg[0]) or "examples/pie_explode.lua"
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

local fig = plt.figure({ width = 760, height = 520 })
fig:pie({ 34, 26, 22, 18 }, {
  labels = { "Design", "Build", "Verify", "Ship" },
  colors = { "#4c78a8", "#f58518", "#54a24b", "#b279a2" },
  startangle = 90,
  radius = 0.24,
  explode = { 0.08, 0.04, 0.0, 0.12 },
  shadow = { true, true, false, true },
  shadow_hatches = { ".", "o", "/", "|" },
  shadow_color = "#334155", shadow_alpha = 0.25,
  shadow_dx = 6, shadow_dy = 6,
  shadow_colors = { "#0f172a", "#334155", "#475569", "#1e293b" },
  shadow_alphas = { 0.2, 0.3, 0.4, 0.5 },
  shadow_offsets = { { 4, 4 }, { 6, 6 }, { 5, 7 }, { 8, 5 } },
  shadow_edgecolor = "#020617", shadow_edgewidth = 1,
  shadow_edgealpha = 0.6, shadow_linejoin = "round",
  shadow_linejoins = { "round", "bevel", "round", "bevel" },
  shadow_linecap = "round",
  shadow_linecaps = { "round", "square", "round", "square" },
  shadow_linestyle = "dotted",
  shadow_linestyles = { "dashed", "dotted", "solid", "dashed" },
  shadow_edgecolors = { "#020617", "#1e293b", "#334155", "#0f172a" },
  shadow_edgewidths = { 1, 2, 3, 4 },
  shadow_edgealphas = { 0.6, 0.7, 0.8, 0.9 },
  autopct = true,
  labeldistances = { 1.12, 1.22, 1.16, 1.3 },
  pctdistances = { 0.4, 0.5, 0.45, 0.6 },
  edgecolors = { "#12354d", "#7c2d12", "#14532d", "#581c87" },
  linewidth = { 1, 2, 3, 4 },
  hatch = { "/", ".", "x", "/" },
  labelbackgroundcolors = { "#f8fafc", "#fef3c7", "#e0f2fe", "#ede9fe" },
  labelbackgroundhatch = ".",
  labelbackgroundalphas = { 0.85, 0.8, 0.75, 0.9 },
  labelbackgroundpads = { 2, 3, 4, 5 },
  labelbackgroundcorners = { 3, 4, 5, 6 },
  labelbackgroundedgecolors = { "#0f172a", "#b45309", "#1d4ed8", "#6d28d9" },
  labelbackgroundedgewidths = { 1, 2, 3, 4 },
  labelbackgroundedgealpha = 0.9,
  labelbackgroundedgealphas = { 1, 0.9, 0.8, 0.7 },
  linejoin = "round",
  linecap = "butt",
  linecaps = { "round", "square", "round", "square" },
  linejoins = { "round", "bevel", "round", "bevel" },
  linestyle = "dashed",
  linestyles = { "solid", "dashed", "dotted", "solid" },
  labelbackgroundlinestyle = "solid",
  labelbackgroundlinestyles = { "solid", "dashed", "dotted", "solid" },
  labelbackgroundlinejoin = "round",
  labelbackgroundlinejoins = { "round", "bevel", "round", "bevel" },
  labelbackgroundlinecap = "square",
  labelbackgroundlinecaps = { "round", "square", "round", "square" },
  pctbackgroundcolors = { "#0f172a", "#1e293b", "#334155", "#475569" },
  pctbackgroundhatch = "/",
  pctbackgroundalphas = { 0.55, 0.6, 0.65, 0.7 },
  pctbackgroundpads = { 1, 2, 3, 4 },
  pctbackgroundcorners = { 2, 3, 4, 5 },
  pctbackgroundedgecolors = { "#020617", "#0f172a", "#1e293b", "#334155" },
  pctbackgroundedgewidths = { 1, 2, 3, 4 },
  pctbackgroundedgealpha = 0.9,
  pctbackgroundedgealphas = { 1, 0.85, 0.7, 0.55 },
  pctbackgroundlinestyle = "dashed",
  pctbackgroundlinestyles = { "dashed", "dotted", "dashed", "dotted" },
  pctbackgroundlinejoin = "bevel",
  pctbackgroundlinejoins = { "bevel", "round", "bevel", "round" },
  pctbackgroundlinecap = "round",
  pctbackgroundlinecaps = { "square", "round", "square", "round" },
  labelhalocolors = { "#ffffff", "#fef3c7", "#dcfce7", "#ede9fe" },
  labelhalowidths = { 1, 2, 3, 4 },
  pcthalocolors = { "#0f172a", "#1e293b", "#334155", "#475569" },
  pcthalowidths = { 2, 3, 4, 5 },
  haloalphas = { 0.5, 0.65, 0.8, 0.9 },
  labelhaloalphas = { 0.5, 0.65, 0.75, 0.85 },
  pcthaloalphas = { 0.5, 0.6, 0.7, 0.8 },
  leader_colors = { "#1f2937", "#7c2d12", "#14532d", "#581c87" },
  leader_widths = { 1, 2, 1.5, 2.5 },
  leader_linestyles = { "solid", "dashed", "dotted", "solid" },
  leader_capstyles = { "round", "butt", "square", "round" },
  leader_linejoin = "miter",
  leader_linejoins = { "round", "bevel", "round", "bevel" },
  leader_alphas = { 0.5, 0.75, 0.6, 1 },
  leader_visibles = { true, true, true, true },
})
fig:title("Effort by phase")

local path = root .. "/examples/output/pie-explode.svg"
fig:savefig(path)
print("wrote " .. path)
