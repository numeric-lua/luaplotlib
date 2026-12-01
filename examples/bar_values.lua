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
})
fig:title("Styled bar value labels")
fig:xlabel("sample")
fig:ylabel("score")
fig:ylim(0, 6.5)
fig:grid(true, { axis = "y", alpha = 0.35 })

local path = root .. "/examples/output/bar-values.svg"
fig:savefig(path)
print("wrote " .. path)
