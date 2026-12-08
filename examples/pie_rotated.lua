-- Pie with labels rotated along their slices. Writes
-- examples/output/pie-rotated.svg.
--
--   luajit examples/pie_rotated.lua

local script = (arg and arg[0]) or "examples/pie_rotated.lua"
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
fig:pie({ 31, 24, 21, 14, 10 }, {
  labels = { "Design", "Build", "Verify", "Ship", "Buffer" },
  startangle = 110,
  radius = 0.24,
  labeldistance = 1.16,
  edgecolor = "#1f2937",
  linewidth = 1.2,
  edgealphas = { 0.4, 0.6, 0.8, 0.5, 0.7 },
  labelfontstyles = { "italic", "normal", "italic", "normal", "italic" },
  labelalphas = { 1, 0.8, 0.9, 0.75, 1 },
  pctfontstyles = { "normal", "italic", "normal", "italic", "normal" },
  pctalphas = { 0.85, 0.9, 0.8, 0.95, 0.9 },
  labelsize = { 12, 14, 16, 13, 15 },
  labelcolor = { "#1f2937", "#7c2d12", "#14532d", "#581c87", "#0f766e" },
  labelweight = { "normal", "bold", "normal", "bold", "normal" },
  pctsize = { 10, 11, 12, 13, 14 },
  pctcolor = { "#f8fafc", "#1f2937", "#f8fafc", "#1f2937", "#f8fafc" },
  pctweight = "bold",
  rotatelabels = true,
  autopct = true,
})
fig:title("Rotated pie labels")

local path = root .. "/examples/output/pie-rotated.svg"
fig:savefig(path)
print("wrote " .. path)
