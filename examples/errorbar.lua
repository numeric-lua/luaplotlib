-- Runnable error-bar example. Writes examples/output/errorbar.svg.
--
--   luajit examples/errorbar.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/errorbar.lua"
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

local x = { 1, 2, 3, 4, 5, 6 }
local y = { 2.1, 3.8, 6.2, 7.9, 10.1, 12.2 }
local yerr = {
  lower = { 0.2, 0.3, 0.25, 0.4, 0.35, 0.3 },
  upper = { 0.45, 0.6, 0.5, 0.8, 0.7, 0.55 },
}
local xerr = {
  lower = { 0.08, 0.08, 0.08, 0.08, 0.08, 0.08 },
  upper = { 0.16, 0.16, 0.16, 0.16, 0.16, 0.16 },
}

local fig = plt.figure({ width = 800, height = 500 })
fig:errorbar(x, y, yerr, xerr, {
  label = "measurement",
  color = "#1f77b4", linealpha = 0.45,
  linecap = "butt", linejoin = "bevel",
  ecolors = {
    "#d62728", "#d62728", "#7c3aed", "#7c3aed", "#d62728", "#d62728",
  },
  capsizes = { 4, 6, 5, 8, 4, 7 },
  markers = { "circle", "square", "diamond", "circle", "square", "diamond" },
  markerhatch = ".",
  markersizes = { 4, 6, 5, 7, 4, 6 },
  elinewidths = { 1, 1, 2, 2, 3, 3 },
  markerfacecolors = {
    "#ffffff", "#fef3c7", "#fef3c7", "#dbeafe", "#dbeafe", "#dcfce7",
  },
  markeredgecolors = {
    "#1f77b4", "#b45309", "#b45309", "#1d4ed8", "#1d4ed8", "#15803d",
  },
  markeredgewidths = { 0.8, 1, 1.2, 1.4, 1.6, 1.8 },
  markeredgejoin = "round",
  markeredgejoins = { "round", "bevel", "round", "bevel", "round", "bevel" },
  markeredgecap = "butt",
  markeredgecaps = { "round", "square", "round", "square", "round", "square" },
  markeredgelinestyle = "dashed",
  markeredgelinestyles = { "dashed", "dotted", "dashed", "dotted", "dashed", "dotted" },
  markeredgealpha = 0.8,
  markeredgealphas = { 0.4, 0.5, 0.6, 0.7, 0.8, 0.9 },
  markerfillalphas = { 0.3, 0.4, 0.5, 0.6, 0.7, 0.8 },
  elinestyle = "dashed",
  errorcapstyle = "square",
  erroralpha = 0.75,
  elinestyles = { "solid", "dashed", "dotted", "solid", "dashed", "dotted" },
  errorcapstyles = { "round", "square", "butt", "round", "square", "butt" },
  erroralphas = { 0.4, 0.5, 0.6, 0.7, 0.8, 0.9 },
  caplinecolor = { "#991b1b", "#991b1b", "#5b21b6", "#5b21b6", "#991b1b", "#991b1b" },
  caplinewidth = { 1, 1.5, 2, 2.5, 3, 3.5 },
  caplinealpha = 0.5,
  caplinealphas = { 0.4, 0.45, 0.6, 0.65, 0.8, 0.85 },
  caplinecapstyle = "round",
  caplinecapstyles = { "round", "square", "butt", "round", "square", "butt" },
  caplinelestyle = "dashed",
  caplinelestyles = { "dashed", "dotted", "dashed", "dotted", "dashed", "dotted" },
  errorevery = 2,
  lolims = { true, false, true, false, false, false },
  uplims = { false, false, false, false, true, false },
  xlolims = { true, false, false, false, false, false },
  xuplims = { false, false, false, false, true, false },
})
fig:title("luaplotlib: error bars")
fig:xlabel("sample")
fig:ylabel("value")
fig:grid(true)
fig:legend()

local path = outdir .. "/errorbar.svg"
fig:savefig(path)
print("wrote " .. path)
