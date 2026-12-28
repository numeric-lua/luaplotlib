-- Horizontal eventplot layout example. Writes
-- examples/output/eventplot-layout.svg.
--
--   luajit examples/eventplot_layout.lua

local script = (arg and arg[0]) or "examples/eventplot_layout.lua"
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
fig:eventplot({
  { 0.4, 1.1, 1.8, 2.7 },
  { 0.8, 1.4, 2.1, 2.9 },
  { 0.2, 1.6, 2.3, 2.5 },
}, {
  orientation = "horizontal",
  lineoffsets = { 1, 4, 7 },
  linelengths = { 0.7, 1.0, 0.55 },
  labels = { "fast", "nominal", "slow" },
  colors = { "#2ca02c", "#d62728", "#9467bd" },
  eventcolors = {
    "#166534", "#4ade80", "#166534", "#4ade80",
    "#991b1b", "#f87171", "#991b1b", "#f87171",
    "#5b21b6", "#a78bfa", "#5b21b6", "#a78bfa",
  },
  eventlengths = { 0.35, 0.5, 0.65, 0.8, 0.7, 0.9, 0.6, 0.75, 0.4, 0.55, 0.7, 0.85 },
  eventoffsets = { 1, 1, 1, 1, 4, 4, 4, 4, 7, 7, 7, 7 },
  eventlinewidths = { 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4 },
  eventlinestyles = { "solid", "dashed", "dotted", "solid",
    "dashed", "dotted", "solid", "dashed", "dotted", "solid", "dashed", "dotted" },
  eventalphas = { 0.45, 0.55, 0.65, 0.75, 0.5, 0.6, 0.7, 0.8, 0.55, 0.65, 0.75, 0.85 },
  eventcapstyles = { "round", "square", "round", "square",
    "round", "square", "round", "square", "round", "square", "round", "square" },
  linewidths = { 2, 3, 4 },
  alphas = { 0.5, 0.75, 1 },
  linestyles = { "dashed", "dotted", "solid" },
  label = "events",
  capstyles = { "round", "square", "round" },
})
fig:title("Horizontal event lanes")
fig:xlabel("lane offset")
fig:ylabel("event coordinate")
fig:grid(true, { axis = "y" })
fig:legend({ loc = "lower right" })

local path = root .. "/examples/output/eventplot-layout.svg"
fig:savefig(path)
print("wrote " .. path)
