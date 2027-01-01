-- Runnable polar annotations and error-bar example.
-- Writes examples/output/polar-annotations.svg.
--
--   luajit examples/polar_annotations.lua
--
-- The SVG output path is gitignored.

local script = (arg and arg[0]) or "examples/polar_annotations.lua"
local normalized = script:gsub("\\", "/")
local dir = normalized:match("^(.*)/[^/]+$") or "."
local root
if dir == "." then
  -- Invoked from inside examples/.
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

local theta, radius = {}, {}
for i = 1, 181 do
  theta[i] = (i - 1) * 2 * math.pi / 180
  radius[i] = 3 + math.sin(4 * theta[i])
end

local fig = plt.figure({ width = 620, height = 620, dpi = 100 })
fig:polar(theta, radius, { label = "3 + sin(4*theta)", linewidth = 2.5 })

-- Radial and angular uncertainty at three sampled angles.
local marks = { 0, math.pi / 4, math.pi / 2 }
local values = { 3.5, 3.8, 4.2 }
fig:polar_errorbar(marks, values, { 0.35, 0.4, 0.3 }, {
  thetaerr = { 0.12, 0.1, 0.15 },
  ecolors = { "#555555", "#7c3aed", "#0f766e" },
  markersizes = { 3, 5, 7 },
  elinewidths = { 1, 2, 3 },
  capsizes = { 3, 5, 8 },
  linecap = "butt", linejoin = "bevel",
  elinestyle = "dashed", errorcapstyle = "square", erroralpha = 0.75,
  elinestyles = { "solid", "dashed", "dotted" },
  errorcapstyles = { "round", "square", "butt" },
  erroralphas = { 0.45, 0.6, 0.8 },
  caplinecolor = { "#b45309", "#1d4ed8", "#15803d" },
  caplinewidth = { 1, 2, 3 },
  caplinealpha = 0.5,
  caplinealphas = { 0.45, 0.6, 0.8 },
  caplinecapstyle = "round",
  caplinecapstyles = { "round", "square", "butt" },
  caplinelestyle = "dotted",
  caplinelestyles = { "dashed", "dotted", "dashed" },
  markerfacecolors = { "#fef3c7", "#dbeafe", "#dcfce7" },
  markeredgecolors = { "#b45309", "#1d4ed8", "#15803d" },
  markeredgewidths = { 1.5, 1.5, 1.5 },
  markers = { "diamond", "square", "diamond" },
  markeredgealpha = 0.8, markerhatch = ".", markeredgecap = "square",
  markeredgealphas = { 0.4, 0.6, 0.9 },
  markerfillalphas = { 0.3, 0.5, 0.8 },
  markerangles = { 0, 15, 30 },
  label = "uncertainty",
})

fig:polar_annotate("maximum", math.pi / 2, 4.2, {
  xytext = { 1.85, 5.3 },
  align = "center",
  color = "#d62728",
  fontsize = 13,
  arrow = { color = "#d62728", linewidth = 1.5, head = 9, headhatch = "/" },
  backgroundcolor = "#fef3c7", backgroundhatch = ".",
})

fig:polar_axes_style({
  frame_color = "#0f766e", frame_width = 2, frame_linestyle = "dashed",
  frame_alpha = 0.8, frame_capstyle = "round",
  grid_color = "#94a3b8", grid_width = 1.2, grid_linestyle = "dotted",
  grid_alpha = 0.7, theta_grid_color = "#cbd5e1", r_grid_color = "#94a3b8",
  theta_grid_alpha = 0.5, r_grid_alpha = 0.7, grid_capstyle = "round",
  theta_grid_capstyle = "square", r_grid_capstyle = "round",
  theta_grid_width = 2, r_grid_width = 1,
  theta_grid_linestyle = "dashed", r_grid_linestyle = "dotted",
  tick_color = "#334155", tick_fontsize = 12, tick_weight = "bold",
  theta_tick_fontsize = 13, r_tick_fontsize = 11,
  theta_tick_weight = "bold", r_tick_weight = "normal",
  tick_fontstyle = "italic",
  theta_tick_color = "#0f766e", r_tick_color = "#b45309",
  tick_alpha = 0.85, theta_tick_alpha = 0.95, r_tick_alpha = 0.75,
  tick_backgroundcolor = "#f8fafc", tick_backgroundalpha = 0.85,
  tick_backgroundhatch = ".", theta_tick_backgroundhatch = "/",
  r_tick_backgroundhatch = "|",
  tick_backgroundpad = 2, tick_backgroundcorner = 3,
  tick_backgroundedgecolor = "#94a3b8", tick_backgroundedgewidth = 1,
  tick_backgroundedgealpha = 0.7, tick_backgroundlinestyle = "dashed",
  tick_backgroundlinejoin = "round",
  tick_backgroundlinecap = "square",
  theta_tick_backgroundedgealpha = 0.5,
  r_tick_backgroundedgealpha = 0.9,
  theta_tick_backgroundcolor = "#f8fafc", theta_tick_backgroundalpha = 0.85,
  theta_tick_backgroundlinestyle = "dashed",
  theta_tick_backgroundlinejoin = "bevel",
  theta_tick_backgroundlinecap = "round",
  r_tick_backgroundcolor = "#fef3c7", r_tick_backgroundalpha = 0.75,
  r_tick_backgroundlinestyle = "dotted",
  r_tick_backgroundlinejoin = "round",
  r_tick_backgroundlinecap = "square",
  theta_tick_backgroundpad = 2, theta_tick_backgroundcorner = 3,
  theta_tick_backgroundedgewidth = 1,
  theta_tick_backgroundedgecolor = "#94a3b8",
  r_tick_backgroundpad = 4, r_tick_backgroundcorner = 5,
  r_tick_backgroundedgewidth = 2,
  r_tick_backgroundedgecolor = "#b45309",
  tick_halocolor = "#ffffff", tick_halowidth = 1.5, tick_haloalpha = 0.85,
  theta_tick_halocolor = "#f8fafc", theta_tick_halowidth = 2,
  theta_tick_haloalpha = 0.65,
  r_tick_halocolor = "#fef3c7", r_tick_halowidth = 2.5,
  r_tick_haloalpha = 0.75,
})
fig:title("luaplotlib: polar annotations and error bars")
fig:legend({ loc = "best" })
fig:savefig(outdir .. "/polar-annotations.svg")
print("wrote " .. outdir .. "/polar-annotations.svg")
