-- Per-bar widths, floating bottoms, and edge alignment.
--
--   luajit examples/bar_layout.lua

local script = (arg and arg[0]) or "examples/bar_layout.lua"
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

local fig = plt.figure({ width = 840, height = 520 })
fig:bar({ 1, 2, 3, 4 }, { 3.2, 4.6, 2.8, 5.1 }, {
  widths = { 0.35, 0.65, 0.45, 0.8 },
  bottoms = { 0.5, 1.2, 0.2, 0.9 },
  show_values = true,
  valueoffsets = { 2, 6, 4, 8 },
  valuesizes = { 9, 12, 10, 14 },
  valueweights = { "normal", "bold", "normal", "bold" },
  valuealphas = { 0.45, 0.75, 0.6, 0.9 },
  align = "edge",
  color = "#2f6f9f",
  edgecolor = "#12354d",
  linewidth = 1.2,
})
fig:title("Per-bar widths, bottoms, and edge alignment")
fig:xlabel("x")
fig:ylabel("value")
fig:xlim(0.5, 4.9)
fig:ylim(0, 6.8)
fig:grid(true, { axis = "y", alpha = 0.35 })

local path = root .. "/examples/output/bar-layout.svg"
fig:savefig(path)
print("wrote " .. path)
