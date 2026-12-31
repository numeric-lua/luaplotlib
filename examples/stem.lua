-- Runnable styled stem example. Writes examples/output/stem.svg.
--
--   luajit examples/stem.lua

local script = (arg and arg[0]) or "examples/stem.lua"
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

local x, y = {}, {}
for i = 1, 10 do
  x[i] = i
  y[i] = 4.5 * math.exp(-(i - 1) / 5) + 0.35 * math.sin(i)
end

local fig = plt.figure({ width = 800, height = 500 })
fig:stem(x, y, {
  base = 0.5, linealpha = 0.35,
  showbaseline = true, baselinecolor = "#0f766e",
  baselinelinewidth = 2, baselinelinestyle = "dotted",
  baselinealpha = 0.7,
  markers = {
    "diamond", "circle", "square", "triangle", "diamond",
    "circle", "square", "triangle", "diamond", "circle",
  },
  markersizes = { 3.5, 4, 4.5, 5, 5.5, 6, 5.5, 5, 4.5, 4 },
  markerfacecolors = {
    "#ffffff", "#fde68a", "#ffffff", "#fde68a", "#ffffff",
    "#fde68a", "#ffffff", "#fde68a", "#ffffff", "#fde68a",
  },
  markeredgecolors = {
    "#8c564b", "#b45309", "#8c564b", "#b45309", "#8c564b",
    "#b45309", "#8c564b", "#b45309", "#8c564b", "#b45309",
  },
  markeredgewidths = { 0.8, 1, 1.2, 1.4, 1.6, 1.4, 1.2, 1, 0.8, 0.6 },
  markeredgealphas = { 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 0.8, 0.7, 0.6, 0.5 },
  markerfillalphas = { 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.7, 0.6, 0.5, 0.4 },
  markerangles = { 0, 10, 20, 30, 40, 50, 60, 70, 80, 90 },
  markeredgejoin = "miter", markeredgecap = "round",
  markeredgejoins = {
    "round", "bevel", "round", "bevel", "round",
    "bevel", "round", "bevel", "round", "bevel",
  },
  markeredgelinestyle = "dashed",
  markeredgelinestyles = {
    "dashed", "dotted", "dashed", "dotted", "dashed",
    "dotted", "dashed", "dotted", "dashed", "dotted",
  },
  capstyle = "round",
  capstyles = { "round", "square", "butt", "round", "square", "butt", "round", "square", "butt", "round" },
  markerhatch = "/",
  linewidths = { 1, 1.4, 1.8, 2.2, 2.6, 2.2, 1.8, 1.4, 1, 0.8 },
  linestyles = {
    "solid", "dashed", "dotted", "solid", "dashed",
    "dotted", "solid", "dashed", "dotted", "solid",
  },
  colors = {
    "#1d4ed8", "#0ea5e9", "#14b8a6", "#84cc16", "#f59e0b",
    "#ef4444", "#a855f7", "#ec4899", "#0f766e", "#b45309",
  },
  alpha = { 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 0.9, 0.8, 0.7 },
  label = "samples",
})
fig:title("luaplotlib: styled stems")
fig:xlabel("sample")
fig:ylabel("value")
fig:ylim(-0.5, 5.5)
fig:grid(true, { alpha = 0.5 })
fig:legend({ loc = "upper right" })

local path = outdir .. "/stem.svg"
fig:savefig(path)
print("wrote " .. path)
