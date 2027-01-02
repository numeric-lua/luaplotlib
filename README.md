# luaplotlib

**A small, pure-Lua, matplotlib-inspired plotting library with an SVG backend.**

luaplotlib turns numeric data into standalone, dependency-free SVG files. It is
designed for the LuaJIT/numeric-lua ecosystem, but the basic path accepts plain
Lua tables and has no required runtime dependencies: no Lua rocks, no C
libraries, no GUI toolkit, and no network access.

```lua
local plt = require("luaplotlib")

local x, y = {}, {}
for i = 1, 120 do
  x[i] = (i - 1) * 2 * math.pi / 119
  y[i] = math.sin(x[i])
end

local fig = plt.figure({ width = 800, height = 500 })
fig:plot(x, y, { label = "sin(x)" })
fig:title("Sine wave")
fig:xlabel("x")
fig:ylabel("sin(x)")
fig:grid(true)
fig:legend()
fig:savefig("line.svg")
```

## Requirements

- LuaJIT 2.1 (the primary target). The library uses only standard Lua 5.1/LuaJIT
  features and has also been smoke-tested with PUC Lua 5.5.
- PNG/PDF export optionally uses the system `rsvg-convert`; SVG/HTML remain dependency-free.
- A browser or converter is only needed to *view* the SVG; luaplotlib itself
  never renders or displays images interactively.

## Install / LUA_PATH

This repository is `numeric-lua/luaplotlib`. To use it from the checkout, add
the repository root to `LUA_PATH`:

```sh
# run these from the repository root
export LUA_PATH="$PWD/?.lua;$PWD/?/init.lua;;"

luajit examples/line.lua
luajit examples/histogram.lua
luajit examples/errorbar.lua
luajit examples/ecdf_complementary.lua
luajit examples/annotations.lua
luajit examples/axline.lua
luajit examples/cartesian_controls.lua
luajit examples/histogram_horizontal.lua
luajit examples/stem.lua
luajit examples/stem_horizontal.lua
luajit examples/quiver.lua
luajit examples/quiver_uv.lua
luajit examples/hexbin.lua
luajit examples/field_coordinates.lua
luajit examples/aspect.lua
luajit examples/bars.lua
luajit examples/bar_linewidth.lua
luajit examples/barh_hatch.lua
luajit examples/broken_barh.lua
luajit examples/pie_explode.lua
luajit examples/pie_rotated.lua
luajit examples/pie_counterclock.lua
luajit examples/heatmap.lua
luajit examples/minor_subdivisions.lua
luajit examples/eventplot_layout.lua
luajit examples/hist_styles.lua
luajit examples/hist_edges.lua
luajit examples/step_fill.lua
luajit examples/violinplot.lua
luajit examples/violin_horizontal.lua
luajit examples/boxplot_horizontal.lua
luajit examples/imshow_colorbar.lua
luajit examples/subplots.lua
luajit examples/polar.lua
luajit examples/polar_bars.lua
luajit examples/polar_annotations.lua
luajit examples/polar_heatmap.lua
luajit examples/polar_contour.lua
luajit examples/polar_quiver.lua
luajit examples/polar_streamplot.lua
```

The trailing `;;` preserves the interpreter's default module path. The same
tree can be copied or symlinked to any directory on `LUA_PATH`; there is no
build step.

Install from LuaRocks:

```sh
luarocks --lua-version=5.1 install luaplotlib
```

The examples write SVGs to `examples/output/`, which is gitignored.

## Quick start

Save this as `quick.lua` in the repository root, or adapt the examples:

```lua
local plt = require("luaplotlib")

local x, y1, y2 = {}, {}, {}
for i = 1, 101 do
  x[i] = (i - 1) / 10
  y1[i] = math.sin(x[i])
  y2[i] = math.cos(x[i])
end

local fig = plt.figure({ width = 720, height = 480, dpi = 100 })
fig:plot(x, y1, { label = "sin", color = "#1f77b4" })
fig:plot(x, y2, { label = "cos", color = "#ff7f0e", linestyle = "dashed" })
fig:scatter({ 0, 1, 2 }, { 0, 0.84, 0.91 }, { color = "#d62728", label = "samples" })
fig:title("Line and scatter")
fig:xlabel("x")
fig:ylabel("value")
fig:grid(true)
fig:legend()
fig:savefig("quick.svg")
```

The SVG can also be kept in memory:

```lua
local svg = fig:to_svg()
```

Logarithmic axes use base-10 scaling and automatically generate decade ticks:

```lua
local fig = plt.figure({ width = 720, height = 480 })
fig:plot({ 1, 10, 100, 1000 }, { 1, 100, 10000, 1000000 })
fig:xscale("log")
fig:yscale("log")
fig:grid(true)
fig:savefig("log.svg")
```

Log axes require strictly positive values; zero or negative data raises a
`luaplotlib:` error when the figure is rendered. The scales can also be set in
the figure options: `plt.figure({ xscale = "log", yscale = "log" })`.

Minor ticks, decimated markers, rotated y labels, and clipped infinite
reference lines are available without changing existing plots:

```lua
fig:plot(x, y, {
  markers = { "circle", "square", "diamond" }, markersizes = { 3, 4, 5 },
  markerangles = { 0, 15, 30 }, markevery = 5, label = "sampled",
  markerfillalphas = { 0.6, 0.8, 1 },
  markeredgealphas = { 0.5, 0.75, 1 },
})
fig:minorticks(true)
fig:grid(true, { minor = true })
fig:ytick_rotation(30)
fig:axline(0, 0, 1, 1, { label = "y = x", linestyle = "dashed" })
```

`markevery` accepts a positive integer stride or a table of 1-based point
indices; it decimates markers while keeping every line vertex. Plot markers
accept per-point `markers`, `markersizes`, `markerangles`,
`markerfillalphas`, and `markeredgealphas`; `markerangle` provides a shared
rotation fallback. Minor ticks
subdivide linear major intervals into five parts by default (2–10 with
`minorticks(..., { subdivisions = n })`) and use the 2–9 mantissas on log axes,
and `fig:grid(true, { minor = true })` adds their fainter grid. An `axline` is
clipped to the plot rectangle and participates in automatic ranging only
through its two defining points.

Cartesian controls are additive and keep the existing defaults:

```lua
-- Reference lines can be limited to axes fractions (0..1).
fig:axhline(0.5, { xmin = 0.10, xmax = 0.60 })
fig:axvline(2.0, { ymin = 0.20, ymax = 0.90 })

-- A boolean mask splits a filled band; interpolation joins the cut edges.
fig:fill_between(x, lower, upper, { where = mask, interpolate = true })

-- Major and minor grids accept independent color, width, dash, and alpha.
fig:grid(true, {
  alpha = 0.7,
  xcolor = "#94a3b8", ycolor = "#cbd5e1",
  xalpha = 0.55, yalpha = 0.7, capstyle = "round",
  minor = true,
  minor_color = "#e2e8f0",
  minor_linestyle = "dotted",
  minor_alpha = 0.4,
  minor_xcolor = "#f1f5f9", minor_ycolor = "#e2e8f0",
  minor_xalpha = 0.2, minor_yalpha = 0.35,
  minor_capstyle = "square",
})

-- Histograms can grow horizontally, and stems can use a custom base/marker.
fig:hist(values, { orientation = "horizontal" })
fig:stem(x, samples, { base = 0.5, marker = "diamond", linestyle = "dashed" })
```

A `where` mask must be a table with one boolean per band sample. With
`interpolate = true`, each visible run gains a midpoint where it meets a hidden
sample. Reference spans, fill runs, horizontal bins, and stem bases participate
in automatic ranging as expected.

Axis, event, histogram, box, and image controls remain additive:

```lua
-- Subdivide each linear major interval into four minor parts.
fig:minorticks(true, { subdivisions = 4 })

-- Flatten event rows into horizontal lanes with per-row offsets and lengths.
fig:eventplot({ { 0.4, 1.1, 1.8 }, { 0.8, 1.4, 2.1 } }, {
  orientation = "horizontal",
  lineoffsets = { 1, 4 },
  linelengths = { 0.7, 1.0 },
})

-- Outline or fill the same histogram bins.
fig:hist(values, { histtype = "step" })       -- "bar" (default), "stepfilled"
fig:boxplot(samples, { orientation = "horizontal", labels = names })
fig:imshow(matrix, {
  colorbar_label = "value",
  colorbar_tick_values = { 0, 0.25, 0.5, 0.75, 1 },
})
```

`subdivisions` applies to linear minor tick marks and minor grid lines; log
axes keep their 2–9 mantissa ticks. Eventplot values are vertical (default) or
horizontal, and the scalar or per-row `lineoffsets`/`linelengths` control lane
placement. Horizontal boxplots put category labels on y. Image colorbars now
mirror the other heat-style colorbars: a title, uniform `colorbar_ticks`, or
explicit `colorbar_tick_values` (mutually exclusive).

Distribution means, per-row event colors, bar outlines, and image opacity are
also additive:

```lua
fig:eventplot(rows, { colors = { "#2ca02c", "#d62728", "#9467bd" } })
fig:boxplot(samples, { showmeans = true })            -- mean marker
fig:boxplot(samples, { showmeans = true, meanline = true })
fig:violinplot(samples, { showmeans = true })         -- or meanline = true
fig:bar(roles, scores, { linewidth = 3 })             -- also barh
fig:imshow(matrix, { alpha = 0.8 })
```

`colors` supplies one event color per lane. `showmeans` adds a mean marker,
and `meanline` replaces it with a dashed line across the box or violin;
`to_scene()` exports the mean and both flags. `linewidth` sets the bar outline
stroke, and image `alpha` fades every heatmap cell while leaving the colorbar
fully opaque.

Schedules, event labels, pie offsets, histogram outlines, and title alignment
round out the Cartesian controls:

```lua
-- One rectangle per {start, width} range at a fixed y interval.
fig:broken_barh({ { 0, 3 }, { 5, 2 } }, { 2, 0.6 }, { label = "build" })

-- Label event lanes; horizontal labels become x categories, vertical y.
fig:eventplot(rows, { labels = { "fast", "nominal", "slow" } })

-- Shift slices outward and draw soft shadows behind them.
fig:pie(values, { explode = { 0.08, 0, 0.12 }, shadow = true })

-- Thicker histogram outlines work for bar, step, and stepfilled styles.
fig:hist(values, { histtype = "step", linewidth = 2.5 })

fig:title("Aligned left", { loc = "left" })
```

`explode` accepts one offset or one per slice in [0, 0.5] of the radius.
`shadow` draws behind each wedge. `broken_barh` participates in automatic
ranging and legend/scene export, and histogram `linewidth` resolves through the
series style. `title` accepts `loc = "left"`, `"center"` (default), or
`"right"` for Figures, SubplotFigures, pies, and polar figures; scenes export
`title_align`. Axis labels accept `fontsize` and `color`; both values are
exported in scenes. Legend `borderpad` and `handlelength` tune frame padding
and swatch width on Cartesian and polar figures.

Legends, markers, error bars, and ECDF curves add the final control set:

```lua
fig:legend({
  loc = "center right",     -- also upper/lower center, center left/right
  framealpha = 0.75, frameedgealpha = 0.7, framelinejoin = "round",
  facecolor = "#f8fafc",
  edgecolor = "#94a3b8",
})

fig:plot(x, y, {
  marker = "circle",
  markerfacecolor = "#ffffff",
  markeredgecolor = "#1f77b4",
  markeredgejoin = "round", markeredgelinestyle = "dashed",
  markeredgewidth = 1.2,
})

fig:errorbar(x, y, yerr, { errorevery = 3 })
fig:ecdf(values, {
  complementary = true,
  markers = { "circle", "square" }, markersizes = { 3, 4 },
  markerfacecolor = "#ffffff",
  markeredgecolors = { "#991b1b", "#7c2d12" },
  markeredgewidths = { 1, 2 }, markerangles = { 0, 15 },
  markeredgealpha = 0.8, markeredgealphas = { 0.5, 0.9 },
  markeredgejoin = "round", markeredgejoins = { "round", "bevel" },
  markeredgelinestyle = "dashed",
  markeredgelinestyles = { "dashed", "dotted" },
  alpha = 0.8, linealpha = 0.5,
  markerfillalpha = 0.85, markerfillalphas = { 0.6, 0.9 },
})
```

`center` and the four edge-centre legend locations work on Cartesian and polar
figures, and the frame accepts opacity plus face/edge colors. Marker face and
edge options apply to filled marker shapes. `errorevery` keeps every line
vertex and marker but draws error bars only at the first point and every Nth
point after it. `ecdf(..., { complementary = true })` plots `1 - F_n(x)`. ECDF markers accept
the shared `marker`, `markersize`, `markerfacecolor`, `markeredgecolor`, and
`markeredgewidth` options; plural `markers`, `markersizes`,
`markeredgecolors`, `markeredgewidths`, and `markerangles` arrays apply one
value per point. Marker opacity can be set independently for fill and outline
with `markerfillalpha(s)` and `markeredgealpha(s)`; `markerangle` provides a
shared rotation fallback.

Per-bar color lists, annotation boxes, label padding, pie distances, and empty
hist2d cells are also available:

```lua
fig:bar(quarters, { product, services }, {
  bar_colors = {
    { "#9ecae1", "#6baed6", "#4292c6", "#2171b5" },
    { "#fdae6b", "#fd8d3c", "#f16913", "#d94801" },
  },
})

fig:annotate("peak", 2.5, 4.1, {
  backgroundcolor = "#ffffff",
  backgroundedgecolor = "#d62728",
  backgroundalpha = 0.9,
  backgroundpad = 4,
  backgroundradius = 8, backgroundlinestyle = "dashed",
  backgroundlinewidth = 2, backgroundlinejoin = "round",
  backgroundlinecap = "square",
  fontstyle = "italic", textalpha = 0.85,
})

fig:xlabel("x", { labelpad = 10 })
fig:ylabel("y", { labelpad = 8 })

fig:pie(values, { labeldistance = 1.14, pctdistance = 0.55 })
fig:hist2d(x, y, { show_empty = true })
```

`bar_colors` now accepts one flat list for a single series or one list per
series for grouped/stacked bars. Annotation backgrounds use approximate
Helvetica/Arial metrics to size the box; `backgroundpad` expands it around the
text, `backgroundradius` rounds it, and `backgroundlinestyle`/`backgroundlinewidth`/`backgroundlinejoin`/`backgroundlinecap`
style its edge. `fontstyle = "italic"` and `textalpha` style the annotation text. Axis label padding increases the corresponding layout margin, moving the
plot box away from the label. Pie distances are radius multipliers, and
`hist2d` includes zero-count cells when `show_empty` is true.

Markers, annotations, events, and horizontal hatches add more styling:

```lua
fig:scatter(x, y, { marker = { "circle", "square", "triangle", "diamond" } })
fig:annotate("slope", 1.2, 2.4, { rotation = -12 })
fig:errorbar(x, y, yerr, {
  markerfacecolor = "#ffffff", markeredgecolor = "#1f77b4",
})
fig:stem(x, y, {
  markerfacecolor = "#ffffff", markeredgecolor = "#8c564b",
  capstyle = "round", markeredgejoin = "round",
  markeredgelinestyle = "dashed",
})
fig:eventplot(rows, { linestyle = "dashed" })
fig:barh(phases, effort, { hatch = "/" })
```

`scatter` accepts one marker or one marker per point (Cartesian and polar).
`rotation` applies to Cartesian and polar annotation text around its anchor.
Errorbar and stem markers now accept the same face/edge styling as line
markers. Eventplot lines support solid, dashed, dotted, and hidden styles, and
`barh` supports the shared hatch patterns. Scenes export per-point markers and
hatch styles.

Stems also accept per-point colors, styles, markers, opacity, and outlines:

```lua
fig:stem(x, y, {
  colors = { "#1d4ed8", "#0ea5e9", "#14b8a6" },
  linestyles = { "solid", "dashed", "dotted" },
  markers = { "diamond", "circle", "square" },
  alpha = { 0.5, 0.75, 1 },
  markeredgecolors = { "#8c564b", "#b45309", "#0f766e" },
  showbaseline = true, baselinecolor = "#0f766e",
  baselinelinewidth = 2, baselinelinestyle = "dotted",
  baselinealpha = 0.7,
})
```

Each array must match the point count. `showbaseline` draws a styled baseline
across the plot; `baselinecolor`, `baselinelinewidth`, `baselinelinestyle`, and
`baselinealpha` control it.

Horizontal violins, rotated pie labels and per-slice text/edge opacity, fill/step hatches and boundaries, and styled titles
complete the layout controls:

```lua
fig:violinplot(samples, { orientation = "horizontal", labels = names })
fig:pie(values, {
  labels = names, rotatelabels = true,
  labelfontstyles = { "italic", "normal", "italic" },
  labelalphas = { 1, 0.8, 0.9 },
  pctfontstyles = { "normal", "italic", "normal" },
  pctalphas = { 0.85, 0.9, 0.8 },
  edgealphas = { 0.4, 0.6, 0.8 },
})
fig:fill_between(x, lower, upper, {
  hatch = "/", showline = true, linecolor = "#1d4ed8",
  linewidth = 2, linestyle = "dashed", edgealpha = 0.8,
  linejoin = "round", linecap = "square",
})
fig:axhspan(-0.2, 0.2, {
  hatch = ".", edgecolor = "#b45309", edgewidth = 2,
  edgealpha = 0.7, linestyle = "dashed", linejoin = "round",
})
fig:title("Styled title", { fontsize = 20, color = "#0f172a" })
```

Horizontal violins put cohort labels on y and measured values on x. Rotated pie
labels follow their slice angle, staying upright on the left half. Pie labels
and percentages accept scalar or per-slice `fontstyle`/`alpha` via
`labelfontstyle(s)`, `labelalpha(s)`, `pctfontstyle(s)`, and `pctalpha(s)`;
`edgealpha(s)` fades wedge outlines. Fill bands
and shaded spans use the shared hatch patterns. `fill_between` and
`fill_betweenx` can outline their boundaries with `showline`, `linecolor`,
`linewidth`, `linestyle`, `linealpha`, `edgealpha`, `linejoin`, and `linecap`; the width defaults to zero for
`fill_between` and one for `fill_betweenx`. `title` now accepts
`fontsize`/`color` for Cartesian, pie, polar, and subplot titles; scenes export
the resolved style.

Axis-label typography, legend metrics, x limit arrows, scatter outline widths,
and logarithmic hexbin counts are additive:

```lua
fig:xlabel("x", { fontsize = 15, color = "#334155" })
fig:ylabel("y", { fontsize = 15, color = "#334155" })
fig:legend({ borderpad = 11, handlelength = 26 })
fig:errorbar(x, y, yerr, xerr, { xlolims = true, xuplims = { false, true } })
fig:scatter(x, y, { edgecolor = "#0f172a", linewidth = { 0.5, 1.2 } })
fig:hexbin(x, y, { norm = "log", colorbar = true })
```

`borderpad` expands the legend frame, and `handlelength` sets the swatch run
length. `xlolims`/`xuplims` replace horizontal caps with arrowheads. Scatter
`linewidth` may be one value or one per point. Hexbin `norm = "log"` colors by
`log(1 + count)` while colorbar labels remain counts.

Wedge outlines, per-point scatter edges, limit arrows, filled steps, and
explicit histogram edges are also additive:

```lua
fig:pie(values, { edgecolor = "#1f2937", linewidth = 1.2 })
fig:scatter(x, y, { edgecolor = { "#ffffff", "#0f172a" } })
fig:errorbar(x, y, yerr, {
  lolims = { true, false, false }, uplims = { false, true, false },
})
fig:step(x, y, {
  fill = true, fillalpha = 0.28, fillcolor = "#14b8a6",
  fillhatch = "/", filledgecolor = "#0f766e", filledgewidth = 2,
  filledgealpha = 0.6, filllinestyle = "dashed",
  filllinejoin = "round", filllinecap = "square",
  linejoin = "bevel", linecap = "square",
})
fig:hist(values, { bins = { 0, 1, 2.5, 4, 6 } })
```

`edgecolor` on scatter may be a per-point array. Errorbar `lolims`/`uplims`
replace the corresponding caps with arrowheads. Filled steps draw an area to
the zero baseline; `fillcolor`, `fillhatch`, `filledgecolor`,
`filledgewidth`, `filledgealpha`, `filllinestyle`, `filllinejoin`, and
`filllinecap` style that area independently from the step line. Histogram `bins` may be a count or an explicit increasing
edge list; density accounts for each bin's actual width.

Scatter alpha, horizontal stems, quiver projection, tick styling, and histogram
hatches are also additive:

```lua
fig:scatter(x, y, { alpha = { 0.3, 0.6, 0.9 } })
fig:stem(positions, values, { orientation = "horizontal", base = 0.5 })
fig:quiver(x, y, u, v, { angles = "uv" })
fig:ticklabelsize(12)
fig:ticklabelcolor("#334155")
fig:hist(values, { histtype = "stepfilled", hatch = "/" })
```

Per-point alpha arrays work on Cartesian and polar scatter and export through
the scene style. Horizontal stems read values from `y` and positions from `x`,
growing from a base on the x axis. Quiver `angles = "uv"` draws directions in
screen space instead of through the data-axis transforms. Tick label size/color
adjust the Cartesian layout margins automatically, and histogram hatches work
for `bar` and `stepfilled` styles.

Box notches, per-arrow and per-event colors/styles, pie text styling, and logarithmic
2-D histogram colors are also available:

```lua
fig:boxplot(samples, { notch = true, showmeans = true })
fig:quiver(x, y, u, v, { color = { "#1f77b4", "#f28e2b" } })
fig:eventplot(rows, {
  eventcolors = per_event_colors,
  eventlengths = per_event_lengths, eventoffsets = per_event_offsets,
  eventlinewidths = per_event_widths,
  eventlinestyles = per_event_styles, eventalphas = per_event_alphas,
})
fig:pie(values, {
  labels = names, autopct = true,
  labelsize = 14, labelcolor = "#1f2937",
  pctsize = 11, pctcolor = "#f8fafc",
})
fig:hist2d(x, y, { color_norm = "log", colorbar = true })
```

Boxplot notches narrow the box around the median using the 1.57 * IQR / sqrt(n)
interval. Quiver `color` and eventplot `eventcolors` accept one color per
vector/event. Eventplot also accepts per-event lengths, offsets, widths, line
styles, and opacity through the corresponding `event*` arrays. Pie `labelsize`/`labelcolor` and `pctsize`/`pctcolor` style slice
and percentage text independently. Hist2d `color_norm = "log"` colors cells by
`log(1 + value)` while colorbar labels remain values.

Whisker controls, pie direction, explicit 2-D bin edges, per-point error colors,
and legend typography are additive:

```lua
fig:boxplot(samples, { whis = 1.0, showfliers = false })
fig:pie(values, { counterclock = true, startangle = 0 })
fig:hist2d(x, y, { bins = { x_edges, y_edges } })
fig:errorbar(x, y, yerr, { ecolor = { "#d62728", "#7c3aed" } })
fig:legend({ fontsize = 13 })
```

`whis` scales the IQR fences and `showfliers = false` hides outlier markers.
`counterclock` reverses pie slice order. Hist2d `bins` accepts explicit x/y edge
tables (or one edge table plus one count) and computes density with each cell's
actual area. Errorbar `ecolor` may contain one color per point. Legend
`fontsize` scales text and frame geometry on Cartesian and polar figures.

Per-sample box/violin widths, per-point errorbar sizes, and per-row event widths
are additive:

```lua
fig:boxplot(samples, {
  width = { 0.45, 0.62, 0.52 },
  boxlinestyles = { "dashed", "dotted", "solid" },
  medianlinestyles = { "dotted", "solid", "dashed" },
  whiskerlinestyles = { "dashed", "dotted", "solid" },
  caplinestyles = { "solid", "dashed", "dotted" },
  boxalphas = { 0.2, 0.3, 0.4 },
})
fig:violinplot(samples, { width = { 0.55, 0.68, 0.60 } })
fig:errorbar(x, y, yerr, {
  markersize = { 4, 6, 5 },
  elinewidth = { 1, 2, 3 },
})
fig:eventplot(rows, { linewidth = { 2, 3, 4 } })
```

Box and violin widths accept one value per sample. Boxplot
`boxlinestyle`, `medianlinestyle`, `whiskerlinestyle`, and `caplinestyle`
override the shared `linestyle` per component; `boxalpha` sets the box fill
opacity independently from the outline alpha. The plural forms
`boxlinestyles`, `medianlinestyles`, `whiskerlinestyles`, `caplinestyles`, and
`boxalphas` accept one value per sample. Errorbar `markersize` and
`elinewidth` accept one value per point, applied to marker radii and error
strokes/caps. Eventplot `linewidth` accepts one value per row.

Error strokes and marker colors can vary independently:

```lua
fig:errorbar(x, y, yerr, {
  elinestyle = "dashed", errorcapstyle = "square", erroralpha = 0.75,
  elinestyles = { "solid", "dashed", "dotted" },
  errorcapstyles = { "round", "square", "butt" },
  erroralphas = { 0.4, 0.6, 0.8 },
  caplinecolor = per_cap_colors, caplinewidth = per_cap_widths,
  caplinealpha = 0.5, caplinealphas = per_cap_alphas,
  caplinecapstyle = "round", caplinecapstyles = per_cap_capstyles,
  caplinelestyle = "dashed", caplinelestyles = per_cap_styles,
  markerfacecolor = { "#ffffff", "#fef3c7" },
  markeredgecolor = { "#1f77b4", "#b45309" },
})
```

`elinestyle`/`errorcapstyle` style error strokes and caps; `erroralpha` fades
them. Cartesian and polar errorbars also accept per-point `elinestyles`,
`errorcapstyles`, and `erroralphas`, plus independent cap colors/widths via
`caplinecolor`/`caplinewidth` (scalar or per-point arrays). `markerfacecolor` and
`markeredgecolor` accept one color per point. Errorbar markers also accept
`markeredgealpha(s)`, `markerfillalpha(s)`, and `markerangles`; the same
options are available for `polar_errorbar`.

Box component visibility, quiver head shape, legend titles, and per-bar/bin
outline colors are additive:

```lua
fig:boxplot(samples, { showbox = true, showwhiskers = true, showcaps = false })
fig:quiver(x, y, u, v, { head = 7, headwidth = 1.4 })
fig:legend({ title = "series", title_fontsize = 15 })
fig:bar(labels, values, { edgecolors = { "#1f2937", "#7c3aed" } })
fig:barh(labels, values, { edgecolors = per_bar_colors })
fig:hist(values, { edgecolors = per_bin_colors })
```

`showbox`, `showwhiskers`, and `showcaps` toggle boxplot components. Quiver
`headwidth` controls the full head width relative to `head`. Quiver shafts and
heads can be styled independently; `shaftalphas`, `headfillalpha(s)`, and
`headedgealpha(s)` control opacity without changing vector alpha. Scalar
`shaftcolor`, `headcolor`, `headedgecolor`, `shaftalpha`, and `headalpha`
provide fallbacks for the per-vector arrays. The same controls are available
on `polar_quiver`.

```lua
fig:quiver(x, y, u, v, {
  shaftcolors = per_arrow_shafts,
  headcolors = per_arrow_heads,
  headedgecolors = per_arrow_edges,
  headedgewidth = per_arrow_edge_widths,
  shaftalphas = per_shaft_alphas,
  headfillalphas = per_head_fill_alphas,
  headedgealphas = per_head_edge_alphas,
  capstyle = "square",
})
```
 Legend
`title_fontsize` styles the title independently from `fontsize`. `edgecolors`
supplies one outline color per bar, per horizontal bar, or per histogram bin.

Box outlines, medians, mean lines, and caps can be styled per sample:

```lua
fig:boxplot(samples, {
  linewidth = { 1, 2, 2.5 },
  linestyle = { "solid", "dashed", "dotted" },
  mediancolor = { "#dc2626", "#ea580c", "#ca8a04" },
  meanlinecolor = { "#1d4ed8", "#0f766e", "#7c3aed" },
  meanlinewidth = 2,
  meanlinewidths = { 1.5, 2.5, 3.5 },
  meanlinealpha = 0.6, meanlinealphas = { 0.4, 0.6, 0.8 },
  meanlinecap = "round",
  meanlinestyle = "dotted",
  meanlinestyles = { "dotted", "dashed", "solid" },
  meanlinewidth = 2,
  meanlinewidths = { 1.5, 2.5, 3.5 },
  meanlinealpha = 0.6,
  meanlinealphas = { 0.4, 0.6, 0.8 },
  meanlinecap = "round",
  boxlinejoin = "miter",
  boxlinejoins = { "round", "bevel", "round" },
  whiskerlinecap = "butt",
  whiskerlinecaps = { "round", "square", "round" },
  capstyle = { "round", "square", "butt" },
})
```

`linewidth`/`linestyle` style box bodies and whiskers; `mediancolor` and
`meanlinecolor` override the median and mean-line colors; `capstyle` controls
whisker end caps. `medianwidth`, `whiskerwidth`, and `capwidth` set those
strokes independently; `meanmarker` and `meansize` shape the mean marker when
`meanline = false`. Mean markers also accept per-sample
`meanmarkeredgecolors`, `meanmarkeredgewidths`, `meanmarkeralphas`, and
`meanmarkerangles`, plus a scalar `meanmarkerangle` fallback.

Violin outlines and summary marks accept the same per-sample treatment:

```lua
fig:violinplot(samples, {
  linewidth = { 1, 2, 3 },
  linestyle = { "solid", "dashed", "dotted" },
  mediancolor = { "#dc2626", "#ea580c", "#ca8a04" },
  meanlinecolor = { "#1d4ed8", "#0f766e", "#7c3aed" },
  quartilecolor = { "#111827", "#374151", "#6b7280" },
  medianlinestyles = { "dotted", "solid", "dashed" },
  quartilelinestyles = { "solid", "dashed", "dotted" },
  centerlinestyles = { "dashed", "dotted", "solid" },
  meanlinestyles = { "dotted", "solid", "dashed" },
  bodyalphas = { 0.45, 0.55, 0.65 },
  bodylinejoin = "miter",
  bodylinejoins = { "round", "bevel", "round" },
  medianlinecap = "square", quartilelinecap = "round",
  centerlinecap = "square",
})
```

`linewidth`/`linestyle` style body outlines; `mediancolor`, `meanlinecolor`,
and `quartilecolor` style the corresponding summary lines. The component line
styles override the body `linestyle`; `bodyalpha` overrides only the body fill
opacity. The plural forms `medianlinestyles`, `quartilelinestyles`,
`centerlinestyles`, `meanlinestyles`, and `bodyalphas` accept one value per
sample.

Violin center lines and extrema marks are configurable too:

```lua
fig:violinplot(samples, {
  centercolor = { "#7f1d1d", "#065f46" },
  centerwidth = { 1, 2 },
  extremacolor = { "#b91c1c", "#047857" },
  extremasize = { 2, 5 },
  extremamarker = { "circle", "square", "diamond" },
  extremaedgecolors = { "#7f1d1d", "#065f46", "#4c1d95" },
  extremaedgejoin = "miter",
  extremaedgejoins = { "round", "bevel", "round" },
  extremaedgelinestyle = "dashed",
  extremaedgelinestyles = { "dashed", "dotted", "solid" },
  extremaalphas = { 0.6, 0.8, 1 },
  meancolor = { "#1d4ed8", "#0f766e" },
  meanmarkeredgecolors = { "#0f172a", "#1e293b", "#334155" },
  meanmarkeredgejoin = "round",
  meanmarkeredgejoins = { "round", "bevel", "round" },
  meanmarkerangles = { 0, 15, 30 },
})
```

`centercolor`/`centerwidth` style the min-to-max center line;
`extremacolor`/`extremasize` style the extrema markers; `meancolor` styles the
mean marker when `meanline = false`. Extrema markers also accept
`extremamarker`, `extremaedgecolors`, and `extremaalphas`; mean markers accept
`meanmarkeredgecolors` and `meanmarkerangles`. `medianwidth`, `quartilewidth`, and
`extremaedgewidth` set summary stroke widths, while `meanmarker`/`meansize`
shape the mean marker.

Per-sample box colors/opacity, violin opacity, quiver widths, and event opacity
are also available:

```lua
fig:boxplot(samples, {
  colors = { "#4c78a8", "#f58518", "#54a24b" },
  alpha = { 0.75, 0.6, 0.9 },
})
fig:violinplot(samples, { alpha = { 0.45, 0.6, 0.75 } })
fig:quiver(x, y, u, v, { linewidth = arrow_widths })
fig:eventplot(rows, { alpha = { 0.5, 0.75, 1 } })
```

Box `colors` accepts one color per sample, and `alpha` scales each box body
between fully transparent and the normal quarter-opacity fill. Violin
`alpha` accepts one body opacity per sample. Quiver `linewidth` may contain one
width per vector, and eventplot `alpha` one opacity per row.

Per-bar/bin outline widths, per-sample box/violin edges, and pie opacity are
also available:

```lua
fig:bar(labels, values, { linewidth = { 1, 2, 3, 4 } })
fig:barh(labels, values, { linewidth = per_bar_widths })
fig:hist(values, { bins = edges, linewidth = per_bin_widths })
fig:boxplot(samples, { edgecolors = { "#1e3a8a", "#7c2d12", "#14532d" } })
fig:violinplot(samples, { edgecolors = per_sample_edges })
fig:pie(values, { alpha = { 0.65, 0.75, 0.85, 0.95, 1 } })
```

Bar `linewidth` accepts one value per bar or one list per series, barh and hist
accept one value per bar/bin, and `hist` restricts width arrays to
`histtype = "bar"`. Box/violin `edgecolors` accept one outline color per
sample. Pie `alpha` accepts one value per slice.

Histogram bins can also vary fill, hatch, outline style, and opacity:

```lua
fig:hist(values, {
  bins = edges, histtype = "bar",
  colors = per_bin_colors,
  hatches = { "/", false, "|", "none", "+" },
  linestyles = { "solid", "dashed", "dotted" },
  alpha = per_bin_alphas,
  edgealpha = 0.65, edgealphas = per_bin_edge_alphas,
})
```

`hatches` accepts a pattern, `false`, or `"none"` per bin. All per-bin options
require `histtype = "bar"`; scalar `edgealpha` is a fallback for the outline
opacity, `linestyle` styles bin outlines/steps, `linejoin` rounds or bevels
bar corners, and `linecap` caps step strokes.

Histogram bins can show value labels:

```lua
fig:hist(values, {
  show_values = true, valueformat = "%d",
  valuecolor = "#1f2937", valuesize = 11, valueweight = "bold",
  valuerotations = per_bin_rotations,
  valuebackgroundcolors = per_bin_bg_colors,
  valuebackgroundalphas = per_bin_bg_alphas,
  valuebackgroundpads = per_bin_bg_pads,
  valuebackgroundcorners = per_bin_bg_corners,
})
```

`valueformat` accepts a `string.format` pattern or a function. Histogram and
polar bar value labels can rotate and carry background boxes through
`valuerotation`, `valuebackgroundcolor`, `valuebackgroundalpha`,
`valuebackgroundpad`, and `valuebackgroundcorner`. Histograms additionally
accept one value per bin via `valuerotations`, `valuebackgroundcolors`,
`valuebackgroundalphas`, `valuebackgroundpads`, `valuebackgroundcorners`,
`valuehalocolors`, `valuehalowidths`, and `valuehaloalphas`;
`valuehalocolor`/`valuehalowidth`/`valuehaloalpha` provide halo fallbacks.

Stacked layers can be styled independently:

```lua
fig:stackplot(x, series, {
  alphas = { 0.55, 0.68, 0.82 },
  edgecolors = { "#1e3a8a", "#7c2d12", "#14532d" },
  edgealpha = 0.85, edgealphas = { 0.55, 0.7, 0.9 },
  linejoin = "miter", linejoins = { "round", "bevel", "round" },
  linecap = "butt", linecaps = { "round", "butt", "square" },
  linealpha = 0.5, linealphas = { 0.55, 0.7, 0.9 },
  linewidth = 2, linewidths = { 1, 2, 3 },
  linestyle = "solid", linestyles = { "solid", "dashed", "dotted" },
  hatch = "/", hatches = { "/", false, "." },
})
```

`alphas` (or an `alpha` array), `edgecolors`, `edgealphas`, `linewidths`,
`linestyles`, `linejoins`, `linecaps`, `linealphas`, and `hatches` accept one
value per stacked series; hatch entries may be `false` or `"none"`. Scalar
`edgealpha`, `linejoin`, `linecap`, `linealpha`, `linewidth`, `linestyle`, and
`hatch` provide per-series fallbacks.

Polar error/vector arrays, bold titles/labels, and legend layout controls are
also available:

```lua
fig:polar_errorbar(theta, r, rerr, {
  ecolor = per_point_colors, markersize = sizes, elinewidth = widths,
})
fig:polar_quiver(theta, r, u, v, {
  color = arrow_colors, linewidth = arrow_widths,
})
fig:title("Bold title", {
  fontweight = "bold", fontstyle = "italic", alpha = 0.9,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 4, backgroundcorner = 6,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1.5,
  backgroundedgealpha = 0.75,
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.9,
})
fig:xlabel("x", { fontweight = "bold", fontstyle = "italic", alpha = 0.8 })
fig:ylabel("y", { fontweight = "bold", fontstyle = "italic", alpha = 0.8 })
fig:legend({ markerfirst = false, fontstyle = "italic" })
```

Polar errorbars accept per-point `ecolor`, `markersize`, and `elinewidth`
arrays; polar quiver accepts per-vector `color` and `linewidth` arrays. Figure
titles also accept `backgroundcolor`, `backgroundalpha`, `backgroundpad`,
`backgroundcorner`, `backgroundedgecolor`, `backgroundedgewidth`,
`backgroundlinestyle`, `backgroundlinejoin`, and `backgroundlinecap`.
Cartesian tick and axis label boxes, polar tick boxes, colorbar tick/title
boxes, legend labels/titles, pie label/percent boxes, polar bar value boxes,
bar/hist/barh value boxes, 3-D title/label/tick boxes, legend/colorbar frames,
and polar frame/grid lines also accept their line-cap equivalents. 3-D curves
accept per-point `linecaps`/`linejoins`; polar streamplots accept `linealpha`,
`headedgealpha`, and `headlinestyle`; contour label boxes accept
`label_backgroundlinecap`/`label_backgroundlinecaps`, pie slices/shadows accept
`linecap`/`linecaps` and `shadow_linecap`/`shadow_linecaps`, pie leaders accept
`leader_linejoin`/`leader_linejoins`, scatter markers accept
`edgecap`/`edgecaps` in Cartesian, polar, and 3-D plots, line-family markers
accept `markeredgecap`/`markeredgecaps` (including ECDF, boxplot/violin mean
markers, and boxplot fliers), and 3-D box lines accept `linejoin`.
`fig:scatter` and `fig:polar_scatter` also accept plural `sizes`; boxplot
fliers accept plural `flier_markers`/`flier_colors`; quiver/polar quiver accept
plural `headwidths`/`linewidths`, errorbars accept per-point `markers`,
quiver accepts plural `heads`/`headalphas`/`headedgewidths`, errorbar accepts
`linecap`/`linejoin` and plural `ecolors`/`capsizes`/`elinewidths`, quiver
accepts plural `colors`/`alphas`, eventplot accepts plural
`linewidths`/`alphas`/`linestyles`/`capstyles`, boxplot mean markers accept
`meanmarkers`/`meansizes`, violin mean markers accept `meansizes`, barh
accepts `colors`, plot3 accepts `linealpha`/`linealphas`, imshow accepts
per-cell `alphas`, hist/polar bars and scatter accept `alphas` aliases, and
hist2d/polar heatmap accept `alphas` matrices, violin/boxplot accept plural
`linewidths`/`linestyles`, stem accepts `linewidths`, and bar/barh/polar_bar/
boxplot/violin accept `widths`/`heights` aliases; bar/barh accept
`bottoms`/`lefts`, violin accepts `bandwidths`, pie accepts
`labeldistances`/`pctdistances`, imshow/hist2d/polar heatmap accept
`linewidths` matrices, bar/barh/polar_bar accept `valueoffsets`, and hist value
labels accept `valuecolors`/`valuesizes`/`valueweights`/`valueoffsets`, plot
and reference lines accept `linecap`/`linejoin` (with reference `linecap` alias),
spans accept `linewidth` as an `edgewidth` alias, heatmaps accept
`edgecolors`/`edgealphas` matrices, imshow accepts `corner`/`corners`/`linestyles`, hist2d accepts
`corner`/`corners`/`linestyles`, polar heatmap accepts `linestyles`, and
plot3/scatter3 accept `alphas`/`edgewidths` aliases, imshow/hist2d/polar heatmap accept
`hatch`/`hatches`, hexbin accepts `hatch`, violin/boxplot accept `hatch`/`hatches`, polar_bar
accepts `hatch`/`hatches`, quiver heads accept `headhatch`/`headhatches`, and scatter/polar scatter accept
`hatch`/`hatches`, 3-D scatter accepts `hatch`/`hatches`, and plot/errorbar/stem/ecdf/plot3 markers accept `markerhatch`/`markerhatches`
(plot3 also accepts `hatch`/`hatches` aliases),
stem accepts `capstyles`, pie shadows accept `shadow_hatch`/`shadow_hatches`,
bar/barh/polar_bar accept `valuesizes`/`valueweights`, and bar/barh accept
`valuealpha`/`valuealphas` (polar_bar accepts `valuealphas`), hist accepts
`valuealpha`/`valuealphas`, title/xlabel/ylabel/annotations/legend backgrounds
accept `backgroundhatch`, and `axis_label_style` accepts `backgroundhatch`; annotation arrow heads accept
`headhatch` and `colorbar_style` accepts `titlebackgroundhatch` and
`tickbackgroundhatch`/`tickbackgroundhatches`; pie label/percent backgrounds
accept `labelbackgroundhatch`/`labelbackgroundhatches` and
`pctbackgroundhatch`/`pctbackgroundhatches`, and legend frames accept
`framehatch`; 3-D title/label/tick backgrounds and polar axis tick
backgrounds accept `backgroundhatch` / tick background hatches; hist accepts
`rwidth`/`rwidths`, hist2d accepts `norm`, hexbin accepts `color_norm`, and
scatter/polar scatter accept `markerfacecolor`/`markerfacecolors`,
`markeredgecolor(s)`, `markeredgewidth(s)`, and `edgewidth(s)` aliases;
quiver/polar_quiver accept per-vector `pivots`/`scales`. Figure
titles and axis labels accept `halocolor`, `halowidth`, and `haloalpha` text
halos. Titles and axis labels accept `fontweight = "normal" | "bold"`; figure
titles and axis
labels on Cartesian, pie, and polar figures also accept `fontstyle =
"normal" | "italic"` and `alpha`. Subplot titles currently expose
`fontweight` only. Legend `markerfirst = false` places labels before swatches
and `fontstyle` italicizes legend labels on Cartesian and polar figures.

Axis labels accept optional background boxes through `backgroundcolor`,
`backgroundalpha`, `backgroundpad`, `backgroundcorner`,
`backgroundedgecolor`, and `backgroundedgewidth`. Both axis labels can share
one style call:

```lua
fig:xlabel("x", {
  labelpad = 10, backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  halocolor = "#ffffff", halowidth = 2,
})
fig:ylabel("y", { labelpad = 8 })
fig:axis_label_style({
  fontsize = 15, color = "#334155", fontweight = "bold",
  fontstyle = "italic", alpha = 0.8,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  backgroundedgealpha = 0.75, backgroundlinestyle = "dashed",
  backgroundlinejoin = "round",
  backgroundlinejoin = "round",
})
```

`axis_label_style` updates the same resolved fields as `xlabel`/`ylabel`,
including optional shared background boxes. Tick labels share an equivalent style call and accept optional background
boxes through `backgroundcolor`, `backgroundalpha`, `backgroundpad`,
`backgroundcorner`, `backgroundedgecolor`, and `backgroundedgewidth`, plus
`halocolor`, `halowidth`, and `haloalpha` text halos:

```lua
fig:tick_label_style({
  fontsize = 12, color = "#334155", fontweight = "bold",
  fontstyle = "italic", alpha = 0.8,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.85,
  backgroundpad = 1, backgroundcorner = 2,
  halocolor = "#ffffff", halowidth = 1.5, haloalpha = 0.8,
})
```

Polar bar outlines/opacity, pie text weights, and legend title alignment are
also available:

```lua
fig:polar_bar(theta, r, {
  edgecolors = per_bar_edges,
  linewidth = per_bar_widths,
  alpha = per_bar_alphas,
})
fig:pie(values, {
  labels = names, autopct = true,
  labelweight = "bold", pctweight = "bold",
})
fig:legend({ title = "series", title_align = "center" })
```

Polar bars accept one outline color, width, and opacity per bar. Pie
`labelweight`/`pctweight` style label and percentage text independently. Legend
`title_align = "left" | "center" | "right"` aligns the title within the frame.

Polar bars can label their radial values:

```lua
fig:polar_bar(theta, r, {
  show_values = true,
  valuecolor = "#1f2937", valuesize = 9,
  valueweight = "bold", valueformat = "%.1f",
  valuerotations = per_bar_rotations,
  valuebackgroundcolors = per_bar_bg_colors,
  valuebackgroundalphas = per_bar_bg_alphas,
  valuebackgroundpads = per_bar_bg_pads,
  valuebackgroundcorners = per_bar_bg_corners,
  valuebackgroundedgecolor = "#0f172a",
  valuebackgroundedgewidth = 1, valuebackgroundedgealpha = 0.75,
  valuebackgroundedgecolors = per_bar_bg_edges,
  valuebackgroundedgewidths = per_bar_bg_edge_widths,
  valuebackgroundedgealphas = per_bar_bg_edge_alphas,
  valuebackgroundlinestyle = "dashed",
  valuebackgroundlinestyles = per_bar_bg_line_styles,
  valuebackgroundlinejoin = "round",
  valuebackgroundlinejoins = per_bar_bg_line_joins,
  valuehalocolors = per_bar_halo_colors,
  valuehalowidths = per_bar_halo_widths,
  valuehaloalphas = per_bar_halo_alphas,
  valuehaloalpha = 0.8,
})
```

`valueformat` accepts a `string.format` pattern or a function. Value labels
accept `valuehalocolor`/`valuehalowidth`/`valuehaloalpha` and per-bar
`valuehalocolors`/`valuehalowidths`/`valuehaloalphas` text halos; value boxes
accept `valuebackgroundedgecolor`/`valuebackgroundedgewidth`/
`valuebackgroundedgealpha` and per-bar `valuebackgroundcolors`/`valuebackgroundalphas`/
`valuebackgroundpads`/`valuebackgroundcorners`/`valuebackgroundedgecolors`/
`valuebackgroundedgewidths`/`valuebackgroundedgealphas`; outline dashes use
`valuebackgroundlinestyle`/`valuebackgroundlinestyles`.

Polar bar outlines and labels can also vary per bar:

```lua
fig:polar_bar(theta, r, {
  show_values = true,
  linestyle = "dashed", linestyles = { "solid", "dashed", "dotted" },
  linejoin = "round",
  edgealpha = 0.85, edgealphas = per_bar_edge_alphas,
  valuebackgroundedgealphas = per_bar_bg_edge_alphas,
  valuebackgroundlinestyle = "dotted",
  valuebackgroundlinestyles = per_bar_bg_line_styles,
  valuebackgroundlinejoin = "bevel",
  valuebackgroundlinejoins = per_bar_bg_line_joins,
  valuecolors = per_bar_label_colors,
  valuealpha = 0.9, valueoffset = 2,
})
```

Tick/annotation/legend weights, per-bar heights, and per-row event styles are
also available:

```lua
fig:ticklabelweight("bold")
fig:annotate("peak", 2.5, 4.1, { fontweight = "bold" })
fig:legend({ fontweight = "bold" })
fig:barh(labels, values, { height = { 0.5, 0.8, 0.6, 0.9 } })
fig:eventplot(rows, { linestyle = { "dashed", "dotted", "solid" } })
```

Cartesian tick labels accept `ticklabelweight = "normal" | "bold"`. Annotations
accept `fontweight`, and legend labels can be bold independently of the bold
legend title. `barh` accepts one height per bar, and eventplot accepts one line
style per row, including hidden rows with `"none"`.

Grid layering, contour labels, marker rotation, box medians, and legend title
weight are also additive:

```lua
fig:grid(true, { minor = true, zorder = "front" })
fig:contour(values, {
  labels = true, label_fontsize = 11,
  label_color = "#7c2d12", label_format = "%.2f",
  labelalpha = 0.85, label_halo_color = "#f8fafc",
  label_halo_width = 1.5, label_halo_alpha = 0.8,
  label_colors = per_level_label_colors,
  labelalphas = per_level_label_alphas,
  label_halo_colors = per_level_halo_colors,
  label_halo_widths = per_level_halo_widths,
  label_halo_alphas = per_level_halo_alphas,
  label_backgroundcolors = per_level_bg_colors,
  label_backgroundalphas = per_level_bg_alphas,
  label_backgroundpads = per_level_bg_pads,
  label_backgroundedgecolors = per_level_bg_edges,
  label_backgroundedgewidths = per_level_bg_widths,
  label_backgroundedgealpha = 0.5,
  label_backgroundedgealphas = { 0.75, 0.6, 0.85, 0.7 },
  label_backgroundlinestyle = "dotted",
  label_backgroundlinestyles = { "dashed", "dotted", "solid", "dashed" },
  label_backgroundlinejoin = "bevel",
  label_backgroundlinejoins = { "round", "bevel", "round", "bevel" },
  label_backgroundcorner = 4,
  label_backgroundcorners = { 2, 4, 6, 3 },
  label_backgroundedgealpha = 0.5,
  label_backgroundedgealphas = { 0.2, 0.5, 0.8, 0.9 },
  label_backgroundlinestyle = "dotted",
  label_backgroundlinestyles = { "dashed", "dotted", "solid", "dashed" },
  label_backgroundlinejoin = "bevel",
  label_backgroundlinejoins = { "round", "bevel", "round", "bevel" },
  colors = per_level_colors, alphas = per_level_alphas,
})
fig:scatter(x, y, { marker = "square", markerangle = per_point_angles })
fig:boxplot(samples, { showmedians = false })
fig:legend({
  title = "series", title_fontweight = "normal",
  title_fontstyle = "italic", framelinestyle = "dashed", framecorner = 8,
  title_backgroundcolor = "#fef3c7", title_backgroundalpha = 0.8,
  title_backgroundpad = 3, title_backgroundcorner = 4,
  title_backgroundedgecolor = "#b45309", title_backgroundedgewidth = 1.5,
  title_backgroundlinestyle = "dashed", title_backgroundlinejoin = "round",
  labelbackgroundcolors = { "#fff7ed", "#eff6ff" },
  labelbackgroundalphas = { 0.7, 0.8 },
  labelbackgroundpads = { 1, 2 },
  labelbackgroundcorners = { 2, 3 },
  labelbackgroundedgecolors = { "#b45309", "#1d4ed8" },
  labelbackgroundedgewidths = { 1, 2 },
  labelbackgroundedgealpha = 0.8,
  labelbackgroundedgealphas = { 0.6, 0.9 },
  labelbackgroundlinestyle = "solid",
  labelbackgroundlinestyles = { "dashed", "dotted" },
  labelbackgroundlinejoin = "bevel",
  labelbackgroundlinejoins = { "round", "bevel" },
  labelhalocolors = { "#ffffff", "#cbd5e1" },
  labelhalowidths = { 2, 3 },
  labelcolors = { "#7f1d1d", "#1e3a8a" },
  labelalphas = { 0.85, 0.95 },
  labelhaloalphas = per_entry_halo_alphas,
  titlehalocolor = "#ffffff", titlehalowidth = 2, titlehaloalpha = 0.85,
  haloalpha = 0.9,
  handlealphas = { 0.7, 0.9 },
  handlecolors = { "#7c2d12", "#1d4ed8" },
  handlelinewidths = { 3, 5 },
  handlelinecap = "round", handlelinecaps = { "round", "square" },
  handlelinejoin = "round", handlelinejoins = { "bevel", "round" },
  handleedgejoin = "bevel",
  handleedgejoins = { "bevel", "round" },
  handleheights = { 6, 12 },
  handleedgecolor = "#0f172a",
  handleedgecolors = { "#7c2d12", "#1d4ed8" },
  handleedgealphas = { 0.6, 0.8 },
  handleedgewidths = { 1, 2 },
  handlemarkers = { "circle", "square" },
  handlemarkerangles = { 0, 30 },
  handlelinestyles = { "solid", "dashed" },
  handlemarkerfillalphas = { 0.8, 0.5 },
  handleedgelinestyles = { "solid", "dotted" },
})
```

Grid `zorder = "front"` draws grid lines above series but below annotations and
axes. Contour labels accept `label_fontsize`, `label_color`, and a
`label_format` string, plus `label_rotation`, `label_weight`,
`label_backgroundcolor`, `label_backgroundalpha`, and `label_backgroundpad`;
`labelalpha`, `label_halo_color`, `label_halo_width`, and
`label_halo_alpha` add text opacity and a paint-order halo. Their plural array
forms (`label_colors`, `labelalphas`, `label_halo_colors`,
`label_halo_widths`, `label_halo_alphas`) apply one value per level; so do
`colors`/`alphas`. Label backgrounds similarly accept
`label_backgroundcolors`, `label_backgroundalphas`, `label_backgroundpads`,
`label_backgroundedgecolors`, `label_backgroundedgewidths`,
`label_backgroundedgealphas`, `label_backgroundlinestyles`, and
`label_backgroundlinejoins` (`label_backgroundedgecolor`/
`label_backgroundedgewidth`/`label_backgroundedgealpha`/
`label_backgroundlinestyle`/`label_backgroundlinejoin` are scalar fallbacks). Scatter `markerangle` accepts one angle or one per point
for non-circular markers. Boxplot `showmedians = false` hides median lines.
Legend `title_fontweight` styles only the title; `title_fontstyle`,
`framelinestyle`, and `framecorner` style the title and frame.
`handleedgewidth`/`handleedgealpha` style swatch outlines independently from
`handlealpha`. Legend titles can carry a background box through
`title_backgroundcolor`, `title_backgroundalpha`, `title_backgroundpad`,
`title_backgroundcorner`, `title_backgroundedgecolor`, and
`title_backgroundedgewidth` and `title_backgroundlinestyle`. Entry labels accept
the parallel scalar/per-entry `labelbackground*` options, including
`labelbackgroundlinestyle`/`labelbackgroundlinestyles` and
`labelbackgroundlinejoin`/`labelbackgroundlinejoins`. `labelhalocolor`/`labelhalowidth` and `titlehalocolor`/
`titlehalowidth` add text halos with shared `haloalpha`.

Subplot spacing/margins, per-vector quiver heads, and per-point stem widths are
also available:

```lua
plt.subplots(2, 2, {
  wspace = 18, hspace = 24,
  left = 34, right = 22, top = 14, bottom = 34,
})
fig:title("Grid", { fontstyle = "italic", alpha = 0.85 })
fig:xlabel("shared x")
fig:ylabel("shared y")
fig:axis_label_style({ fontsize = 13, color = "#334155",
  fontweight = "bold", fontstyle = "italic", alpha = 0.8 })
fig:quiver(x, y, u, v, { head = { 4, 6, 8 } })
fig:stem(x, y, { linewidth = { 1, 1.5, 2, 2.5 } })
```

`wspace`/`hspace` add extra horizontal/vertical gaps between subplot cells.
`left`, `right`, `top`, and `bottom` override the uniform subplot margin.
Subplot figures also support a shared `title` with `fontstyle`/`alpha`,
`xlabel`/`ylabel`, and `axis_label_style`; leave enough bottom/left margin for
the shared labels.
Quiver `head` accepts one length per vector, and stem `linewidth` one width per
point.

Per-vector and per-point styling now also covers quiver heads/head widths,
errorbar caps/styles, and stem marker sizes:

```lua
fig:quiver(x, y, u, v, { head = { 4, 6 }, headwidth = { 0.8, 1.4 } })
fig:polar_quiver(theta, r, u, v, { head = { 3, 5 }, headwidth = 1.2 })
fig:errorbar(x, y, yerr, nil, { capsize = { 3, 6, 9 } })
fig:stem(x, y, { markersize = { 3, 4.5, 6 } })
```

`head` and `headwidth` accept scalars or one value per vector in both quiver
variants. `errorbar.capsize` and `stem.markersize` accept scalars or one value
per point.

Both quiver variants can style shafts and heads independently:

```lua
fig:polar_quiver(theta, r, u, v, {
  shaftcolors = per_arrow_shafts,
  headcolors = per_arrow_heads,
  headedgecolors = per_arrow_edges,
  headedgewidth = per_arrow_edge_widths,
  capstyle = "square",
})
```

Polar error caps, marker outlines, and marker fills also accept per-point
arrays:

```lua
fig:polar_errorbar(theta, r, rerr, { capsize = { 3, 5, 8 } })
fig:polar_quiver(theta, r, u, v, { headwidth = { 0.8, 1.2 } })
fig:errorbar(x, y, yerr, nil, {
  markeredgewidth = { 0.8, 1.4, 2 },
  markeredgealpha = 0.8, markeredgealphas = { 0.5, 0.7, 1 },
  markerfillalpha = 0.7, markerfillalphas = { 0.4, 0.6, 0.9 },
  markerangles = { 0, 15, 30 },
})
fig:stem(x, y, {
  markeredgewidth = { 0.8, 1.2, 1.8 },
  markeredgealpha = 0.8, markeredgealphas = { 0.5, 0.7, 0.9 },
  markerfillalpha = 0.7, markerfillalphas = { 0.4, 0.6, 0.8 },
  markerangles = { 0, 15, 30 },
  markerfacecolor = { "#ffffff", "#fde68a" },
})
```

Polar errorbar `capsize`, Cartesian errorbar `markeredgewidth`, and stem
`markeredgewidth`/`markerfacecolor` accept scalars or one value per point.
Errorbar markers also accept `markeredgealpha(s)`, `markerfillalpha(s)`, and
`markerangles`. Stem markers also accept `markeredgealpha(s)`, `markerfillalpha(s)`, and
`markerangle(s)` for independent outline/fill opacity and rotation.
Polar quiver `headwidth` accepts one ratio per vector.

Bar layout controls are additive:

```lua
fig:bar({ 1, 2, 3 }, values, {
  width = { 0.35, 0.6, 0.8 },
  bottom = { 0.5, 1.2, 0 },
  align = "edge",
})
fig:barh(labels, values, {
  left = { 0, 0.5, 1 },
  align = "edge",
})
```

`bar.width` accepts one fraction per bar for a single, non-grouped series.
`bar.bottom` and `barh.left` accept a scalar or one origin per bar.
`bar.align`/`barh.align` choose center or edge anchoring.

Horizontal bars now support horizontal uncertainty:

```lua
fig:barh(labels, values, {
  xerr = { 0.5, 1.0, 0.7 },
  ecolor = { "#1f2937", "#7c2d12", "#0f766e" },
  elinewidth = { 1, 2, 1.5 },
  capsize = { 3, 5, 4 },
  errorevery = 2,
})
```

`xerr` supports symmetric/asymmetric forms. `ecolor`, `elinewidth`, and
`capsize` accept one value per bar; `errorevery` decimates the drawn errors.

Vertical bar errors expose the same per-bar styling:

```lua
fig:bar(x, heights, {
  yerr = { 0.4, 0.6, 0.3 },
  ecolor = { "#1f2937", "#7c2d12", "#14532d" },
  elinewidth = { 1, 1.5, 2 },
  capsize = { 3, 5, 4 },
  erroralpha = { 0.5, 0.75, 1 },
  errorevery = 2,
})
```

`ecolor`, `elinewidth`, `capsize`, and `erroralpha` accept flat per-bar arrays
for vertical bars; `errorevery` decimates them. Error strokes can also be
styled directly:

```lua
fig:bar(x, heights, {
  yerr = 0.4, elinestyle = "dashed", errorcapstyle = "square",
})
fig:barh(labels, values, {
  xerr = 0.4, elinestyle = "dotted", errorcapstyle = "butt",
  erroralpha = { 0.5, 0.8 },
})
```

`elinestyle` accepts solid/dashed/dotted and `errorcapstyle` accepts
round/butt/square for both bar variants. `barh.erroralpha` accepts one value
per bar.

Colorbars can be styled once per figure:

```lua
fig:colorbar_style({
  width = 22, ticksize = 12, tickcolor = "#7c2d12",
  labelsize = 14, labelcolor = "#1f2937",
  framecolor = "#7c2d12", framelinewidth = 2,
  framelinestyle = "dashed",
  ticklength = 7, labelpad = 6, titlepad = 20,
  tickfontstyle = "italic", tickalpha = 0.85,
  titlefontstyle = "italic", titlealpha = 0.9,
  titlebackgroundcolor = "#f8fafc", titlebackgroundalpha = 0.9,
  titlebackgroundpad = 3, titlebackgroundcorner = 5,
  titlebackgroundedgecolor = "#94a3b8", titlebackgroundedgewidth = 1.5,
  titlebackgroundedgealpha = 0.8, titlebackgroundlinestyle = "dotted",
  titlebackgroundlinejoin = "round",
  tickbackgroundcolor = "#f8fafc", tickbackgroundalpha = 0.85,
  tickbackgroundpad = 1, tickbackgroundcorner = 2,
  tickbackgroundcolors = per_tick_bg_colors,
  tickbackgroundalphas = per_tick_bg_alphas,
  tickbackgroundpads = per_tick_bg_pads,
  tickbackgroundcorners = per_tick_bg_corners,
  tickbackgroundedgecolors = per_tick_bg_edges,
  tickbackgroundedgewidths = per_tick_bg_edge_widths,
  tickbackgroundedgealphas = per_tick_bg_edge_alphas,
  tickhalocolors = per_tick_halo_colors,
  tickhalowidths = per_tick_halo_widths,
  tickhaloalphas = per_tick_halo_alphas,
  tickcolors = per_tick_colors,
  tickalphas = per_tick_alphas,
  ticklengths = per_tick_lengths,
  tickrotations = per_tick_rotations,
  labelpads = per_tick_label_pads,
  tickfontstyles = per_tick_font_styles,
  tickweights = per_tick_weights,
  ticksizes = per_tick_sizes,
  tickformats = per_tick_formats,
  tickhalocolor = "#ffffff", tickhalowidth = 1.5,
  titlehalocolor = "#ffffff", titlehalowidth = 2, titlehaloalpha = 0.85,
  tickhaloalpha = 0.75, haloalpha = 0.9,
})
```

`width` controls the bar thickness and reserved margin; `ticksize`/`tickcolor`
style tick labels and marks; `labelsize`/`labelcolor` style the colorbar title.
`framecolor`/`framelinewidth` style its frame; `ticklength`, `labelpad`, and
`titlepad` control tick and title spacing. The colorbar title can carry a
background box through `titlebackgroundcolor`, `titlebackgroundalpha`,
`titlebackgroundpad`, `titlebackgroundcorner`, `titlebackgroundedgecolor`, and
`titlebackgroundedgewidth`, `titlebackgroundedgealpha`, and
`titlebackgroundlinestyle`/`titlebackgroundlinejoin`. Tick labels accept the
parallel `tickbackground*` options, including
`tickbackgroundlinestyle`/`tickbackgroundlinestyles` and
`tickbackgroundlinejoin`/`tickbackgroundlinejoins`;
options; the plural `tickbackgroundcolors`, `tickbackgroundalphas`,
`tickbackgroundpads`, `tickbackgroundcorners`, and
`tickbackgroundedgecolors`, `tickbackgroundedgewidths`,
`tickbackgroundedgealphas`, `tickhalocolors`, `tickhalowidths`, and
`tickhaloalphas`, `tickcolors`, `tickalphas`, `ticklengths`,
`tickrotations`, `labelpads`, `tickfontstyles`, `tickweights`, `ticksizes`,
and `tickformats` apply one value per rendered tick. `titlehalocolor`/`titlehalowidth` and `tickhalocolor`/`tickhalowidth`
add text halos with shared `haloalpha`. The same settings apply to Cartesian and polar colorbars. `tickformat` (string/function), `tickweight`, and
`tickrotation` style labels; `titleweight` styles the title and `framealpha`
fades the frame. `tickfontstyle`/`tickalpha` and
`titlefontstyle`/`titlealpha` add italic/opacity, and `framelinestyle` accepts
solid/dashed/dotted.

Legend text and frame styling are also configurable:

```lua
fig:legend({
  title = "series",
  labelcolor = "#0f172a", labelalpha = 0.85,
  titlecolor = "#1f2937", titlealpha = 0.9,
  framelinewidth = 2,
})
```

`labelcolor`/`labelalpha` style entry labels; `titlecolor`/`titlealpha` style
the legend title; `framelinewidth` controls the frame stroke. The options work
for Cartesian and polar legends.

Legend swatches can be styled independently from the series:

```lua
fig:legend({
  handleheight = 14, handlelinewidth = 4, handlemarkersize = 6,
  handlealpha = 0.75, handleedgecolor = "#0f172a",
})
```

`handleheight` controls patch swatch height; `handlelinewidth` controls line and
arrow swatches; `handlemarkersize` controls scatter swatches; `handlealpha`
fades swatches; `handleedgecolor` outlines patch and marker swatches.

Legend layout spacing is configurable:

```lua
fig:legend({
  ncol = 2,
  labelspacing = 14, columnspacing = 24,
  handletextpad = 12, borderaxespad = 16, titlepad = 6,
})
```

`labelspacing` adds vertical space between rows, `columnspacing` separates
columns, `handletextpad` separates swatches from labels, `borderaxespad` sets
the inset from the axes, and `titlepad` adds space below the title.

Bar value labels are configurable for both orientations:

```lua
fig:bar(x, heights, {
  show_values = true, valueformat = "%.1f%%",
  valuecolor = "#0f172a", valuesize = 13,
  valueweight = "bold", valueoffset = 8,
})
```

`valuecolor`, `valuesize`, and `valueweight` style the labels;
`valueoffset` controls the gap from the bar; `valueformat` accepts a
`string.format` string or a function.

Bar fills, outlines, and value labels can vary per bar:

```lua
fig:bar(labels, values, {
  show_values = true,
  valuecolors = per_bar_value_colors,
  hatches = { "/", false, ".", "none" },
  linestyles = { "solid", "dashed", "dotted", "solid" },
  alphas = per_bar_alphas,
  edgealphas = per_bar_edge_alphas,
})
```

Flat lists apply to one series; for grouped/stacked bars, pass one list per
series. `hatches` entries may be `false` or `"none"`.

Bar value labels can rotate and carry a background box:

```lua
fig:bar(x, heights, {
  show_values = true, valuerotation = -12,
  valuebackgroundcolor = "#f8fafc", valuebackgroundalpha = 0.9,
  valuebackgroundpad = 4, valuebackgroundcorner = 4,
  valuehalocolors = per_bar_halo_colors,
  valuehalowidths = per_bar_halo_widths,
  valuehaloalphas = per_bar_halo_alphas, valuehaloalpha = 0.8,
})
```

`valuerotation` is in degrees; the background options apply to bar and barh.
Bar and barh value labels accept `valuehalocolor`/`valuehalowidth`/
`valuehaloalpha` and per-bar `valuehalocolors`/`valuehalowidths` text halos.

`barh` accepts the same per-bar `hatches`, `linestyles`, `alphas`,
`edgealphas`, `valuebackgroundedgealphas`, and `valuecolors` lists.
`edgealpha` provides a scalar fallback for bar/barh/hist/polar-bar outlines,
and `linestyle` supplies a scalar fallback for bar/barh outlines. Bar and barh
error strokes accept per-bar `elinestyles` and `errorcapstyles`.

Broken horizontal bars accept per-range fills and outlines:

```lua
fig:broken_barh(ranges, { y, height }, {
  colors = per_range_colors,
  edgecolors = per_range_edge_colors,
  edgealpha = 0.85, edgealphas = per_range_edge_alphas,
  linestyle = "dotted", linestyles = { "solid", "dashed", "dotted" },
  linejoin = "round", linejoins = { "round", "bevel", "round" },
  linecap = "round",
  linealpha = 0.5, linealphas = { 0.85, 0.65, 0.45 },
  corner = 3, corners = { 3, 1, 5 },
  hatches = { "/", false, "." },
  alphas = per_range_alphas,
})
```

KDE bandwidth, contour styles, and vector opacity are also array-aware:

```lua
fig:violinplot(samples, { bandwidth = { 0.25, 0.5, 0.35 } })
fig:contour(values, {
  levels = { 0.2, 0.5, 0.8 },
  linewidth = { 1, 1.8, 2.6 },
  linestyle = { "solid", "dashed", "dotted" },
})
fig:quiver(x, y, u, v, { alpha = { 0.4, 0.7, 1 } })
fig:polar_quiver(theta, r, u, v, { alpha = { 0.4, 0.7, 1 } })
```

Violin `bandwidth` accepts one value per sample. Contour `linewidth` and
`linestyle` accept one value per level; `linecap` and `linejoin` style
contour strokes. Cartesian and polar quiver `alpha`
accept one value per vector.

Polar contours and boxplot fliers are array-aware too:

```lua
fig:polar_contour(values, {
  levels = { -0.6, 0.2, 0.6 },
  linewidth = { 1, 1.8, 2.6 },
  linestyle = { "solid", "dashed", "dotted" },
  labels = true, label_backgroundcolor = "#ffffff",
  label_backgroundalpha = 0.75, label_backgroundpad = 3,
  label_backgroundedgecolor = "#111111", label_backgroundedgewidth = 1.5,
  label_backgroundcolors = per_level_bg_colors,
  label_backgroundalphas = per_level_bg_alphas,
  label_backgroundpads = per_level_bg_pads,
  label_backgroundedgecolors = per_level_bg_edges,
  label_backgroundedgewidths = per_level_bg_widths,
})
fig:boxplot(samples, {
  flier_marker = { "circle", "square", "diamond" },
  flier_markersize = { 3, 5, 7 },
  flier_color = { "#1e3a8a", "#7c2d12", "#14532d" },
  flier_edgecolors = { "#0f172a", "#991b1b", "#065f46" },
  flier_edgewidth = { 1, 2, 3 },
  flier_edgejoin = "miter",
  flier_edgejoins = { "round", "bevel", "round" },
  flier_edgelinestyle = "dashed",
  flier_edgelinestyles = { "dashed", "dotted", "dashed" },
  flier_alphas = { 0.5, 0.75, 1 },
  flier_markerangles = { 0, 15, 30 },
})
```

Polar contour `linewidth`/`linestyle` accept one value per level. Boxplot
`flier_marker`, `flier_markersize`, and `flier_color` accept one value per
sample.

The basic 3-D renderer also exposes camera and series sizing controls:

```lua
local fig = plt.figure3d({
  elev = 28, azim = -52, dist = 1.2,
  box_aspect = { 1.2, 1, 0.8 },
})
fig:plot(x, y, z, { linewidth = 3 })
fig:scatter(x, y, z, { markersize = 6 })
fig:surface(x, y, z, { linewidth = 0.8 })
```

`dist` scales the projected scene without changing data limits; larger values
zoom out. `box_aspect` scales x/y/z independently. `plot`, `scatter`, and
`surface` accept their per-series line width, marker size, and wireframe width.

3-D curves, markers, surfaces, and axes are configurable:

```lua
local fig = plt.figure3d({ nticks = 3, showbox = false })
fig:plot(x, y, z, { linestyle = "dashed", linewidth = 3 })
fig:scatter(x, y, z, { marker = "square", markersize = 6 })
fig:surface(x, y, z, { linewidth = 0.8, alpha = 0.6 })
```

`plot` accepts solid/dashed/dotted line styles, `scatter` accepts the shared
marker names, and `surface` accepts opacity. `showbox = false` hides the box
and ticks; `nticks` controls the tick count on all three axes.

Surface wireframes expose row/column visibility and independent wire styles:

```lua
fig:surface(x, y, z, {
  showrows = true, showcols = false,
  wirecolor = "#b91c1c", wirewidth = 1.1,
  wirealpha = 0.55, wirelinestyle = "dashed", wirelinecap = "round",
  wirelinejoin = "bevel",
  colcolor = "#0f766e", colwidth = 1.4, colalpha = 0.75,
  collinestyle = "dotted",
  wirecolors = per_row_colors, wirewidths = per_row_widths,
  wirealphas = per_row_alphas, wirelinestyles = per_row_styles,
  colcolors = per_col_colors, colwidths = per_col_widths,
  colalphas = per_col_alphas, collinestyles = per_col_styles,
})
```

`showrows`/`showcols` toggle the two wire directions. Scalar `wirecolor`,
`wirewidth`, `wirealpha`, `wirelinestyle`, `wirelinecap`, `wirelinejoin`,
`colcolor`, `colwidth`, `colalpha`, `collinestyle`, `collinecap`,
`collinejoin`,
and `collinestyle` provide fallbacks
before the per-row/per-column arrays; colors default to the series color and
widths to `linewidth`. The row and column arrays must match the surface
dimensions.

3-D scatter styles can vary per point:

```lua
fig:scatter(x, y, z, {
  colors = { "#d62728", "#f59e0b", "#10b981" },
  sizes = { 5, 10, 7 },
  markers = { "square", "circle", "diamond" },
  alpha = { 0.65, 0.9, 1 },
  edgecolors = { "#7f1d1d", "#92400e", "#065f46" },
  edgewidth = { 1, 2, 3 },
  edgealphas = { 0.5, 0.75, 1 },
  fillalphas = { 0.4, 0.6, 0.9 },
  markerangles = { 0, 15, 30 },
})
```

`colors`/`markerfacecolors`, `sizes`, `markers`, `alpha`, `edgecolors`, `edgewidth`,
`edgealphas`, `fillalphas`, and `markerangles` accept one value per point;
`edgealpha` and `fillalpha` set scalar opacity fallbacks, and `markerangle`
sets the shared marker rotation.

3-D curves accept per-point segment styles and optional markers, including
per-point marker sizes, outlines, opacity, and rotation:

```lua
fig:plot(x, y, z, {
  colors = { "#1d4ed8", "#0ea5e9", "#14b8a6" },
  linewidths = { 2, 3, 4 },
  linestyles = { "solid", "dashed", "dotted" },
  alpha = { 0.55, 0.7, 0.85 },
  sizes = { 2, 5, 8 },
  marker = "circle", markerfacecolor = "#fca5a5",
  markerfillalpha = 0.4, markerfacecolors = per_point_faces,
  markerfillalphas = per_point_fill_alphas,
  markeralpha = 0.8, markeralphas = per_point_marker_alphas,
  markeredgecolor = "#7f1d1d", markeredgealpha = 0.6,
  markeredgecolors = { "#7f1d1d", "#9a3412", "#3f6212" },
  markeredgewidths = { 1, 2, 3 },
  markeredgealphas = { 0.4, 0.6, 0.8 },
  markerangles = { 0, 15, 30 },
  markers = { "circle", "square", "diamond" },
  markersize = 4,
})
```

Each segment uses the style at its end point; `markers` draws one marker per
point and must match the point count. `marker` supplies a scalar shape,
`markeredgecolor` a scalar outline color, `markeredgealpha` a scalar outline
opacity, `markerfacecolor`/`markerfillalpha` marker fill color and opacity,
`markeralpha`/`markeralphas` shared/per-point marker opacity fallbacks,
each overridden by its per-point array (`markerfacecolors`,
`markerfillalphas`, `markeralphas`).

3-D text, box, and canvas styling are configurable:

```lua
fig:title("3-D", { fontsize = 20, color = "#1f2937", fontweight = "bold",
  fontstyle = "italic", alpha = 0.9,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 4, backgroundcorner = 6,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1.5,
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.9 })
fig:axes_label_style({ fontsize = 13, color = "#334155",
  fontstyle = "italic", fontweight = "bold", alpha = 0.85,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  halocolor = "#ffffff", halowidth = 2 })
fig:box_style({ color = "#64748b", linewidth = 1.2,
  linestyle = "dashed", alpha = 0.7 })
fig:tick_style({ fontsize = 11, color = "#475569",
  fontstyle = "italic", fontweight = "bold", alpha = 0.75,
  backgroundcolor = "#f8fafc", backgroundalpha = 0.85,
  backgroundpad = 1, backgroundcorner = 2,
  halocolor = "#ffffff", halowidth = 1.5 })
fig:facecolor("#f8fafc")
```

`title` accepts `fontsize`/`color`/`fontweight`/`fontstyle`/`alpha` and the
`background*` box options; `axes_label_style` styles all axis labels, including
`fontweight`/`fontstyle`/`alpha` and shared `background*` box options (including
`backgroundlinestyle`/`backgroundlinejoin`); `box_style` styles the frame with solid/dashed/dotted
`linestyle`, `alpha`, and `capstyle`; `tick_style` adds
`fontweight`/`fontstyle`/`alpha` and shared background boxes to ticks; `facecolor` sets the canvas color.

Cartesian spines and tick marks can be styled together:

```lua
fig:axes_style({
  spinecolor = "#475569", spinelinewidth = 1.5, spinealpha = 0.75,
  tickcolor = "#64748b", tickwidth = 1.4, ticklength = 7,
  tickalpha = 0.8, minortickalpha = 0.6,
  tickcapstyle = "round", minortickcapstyle = "square",
  spinecapstyle = "round", spinejoinstyle = "bevel",
})
```

`spinecolor`/`spinelinewidth` style the axes spines;
`tickcolor`/`tickwidth` style major and minor tick marks; `ticklength`
controls major tick length and label offsets. `spinelinstyles` accepts
solid/dashed/dotted. `minortickcolor`/`minortickwidth`/`minorticklength`
override minor ticks independently, and `ticklabelpad` adds extra label gap.
`spinealpha`, `tickalpha`, and `minortickalpha` fade each element;
`tickcapstyle` and `minortickcapstyle` accept round/butt/square, while
`spinecapstyle` and `spinejoinstyle` style spine ends/corners.

Polar frames, grids, and tick labels have their own styling:

```lua
fig:polar_axes_style({
  frame_color = "#0f766e", frame_width = 2, frame_linestyle = "dashed",
  frame_alpha = 0.8,
  grid_color = "#94a3b8", grid_width = 1.2, grid_linestyle = "dotted",
  grid_alpha = 0.7, theta_grid_color = "#cbd5e1", r_grid_color = "#94a3b8",
  theta_grid_alpha = 0.5, r_grid_alpha = 0.7, grid_capstyle = "round",
  theta_grid_width = 2, r_grid_width = 1,
  theta_grid_linestyle = "dashed", r_grid_linestyle = "dotted",
  tick_color = "#334155", tick_fontsize = 12, tick_weight = "bold",
  theta_tick_fontsize = 13, r_tick_fontsize = 11,
  theta_tick_weight = "bold", r_tick_weight = "normal",
  tick_fontstyle = "italic",
  theta_tick_color = "#0f766e", r_tick_color = "#b45309",
  tick_alpha = 0.85, theta_tick_alpha = 0.95, r_tick_alpha = 0.75,
  tick_backgroundcolor = "#f8fafc", tick_backgroundalpha = 0.85,
  tick_backgroundpad = 2, tick_backgroundcorner = 3,
  tick_backgroundedgecolor = "#94a3b8", tick_backgroundedgewidth = 1,
  theta_tick_backgroundcolor = "#f8fafc", theta_tick_backgroundalpha = 0.85,
  theta_tick_backgroundlinestyle = "dashed",
  theta_tick_backgroundlinejoin = "bevel",
  r_tick_backgroundcolor = "#fef3c7", r_tick_backgroundalpha = 0.75,
  r_tick_backgroundlinestyle = "dotted",
  r_tick_backgroundlinejoin = "round",
  theta_tick_backgroundpad = 2, theta_tick_backgroundcorner = 3,
  theta_tick_backgroundedgewidth = 1,
  r_tick_backgroundpad = 4, r_tick_backgroundcorner = 5,
  r_tick_backgroundedgewidth = 2,
  tick_halocolor = "#ffffff", tick_halowidth = 1.5, tick_haloalpha = 0.85,
  theta_tick_halocolor = "#f8fafc", theta_tick_halowidth = 2,
  theta_tick_haloalpha = 0.65,
  r_tick_halocolor = "#fef3c7", r_tick_halowidth = 2.5,
  r_tick_haloalpha = 0.75,
})
```

`frame_color`/`frame_width` style the outer circle;
`grid_color`/`grid_width` style spokes and radial circles; `tick_color` styles
angular and radial tick labels. `frame_linestyle` and `grid_linestyle` accept
solid/dashed/dotted, `grid_alpha` fades the grid, and
`theta_grid_color`/`r_grid_color` with `theta_grid_alpha`/`r_grid_alpha`,
`theta_grid_width`/`r_grid_width`, and `theta_grid_linestyle`/
`r_grid_linestyle` override spokes and rings while `grid_capstyle` sets their
line cap;
`tick_fontsize`/`tick_weight` style tick typography; `tick_backgroundcolor`,
`tick_backgroundalpha`, `tick_backgroundpad`, `tick_backgroundcorner`,
`tick_backgroundedgecolor`, `tick_backgroundedgewidth`, and
`tick_backgroundedgealpha`/`tick_backgroundlinestyle`/
`tick_backgroundlinejoin` and per-axis line-join overrides through
`theta_tick_backgroundlinejoin`/`r_tick_backgroundlinejoin`, plus per-axis
`theta_tick_background*`/`r_tick_background*` color, alpha, edge-alpha,
line-style, padding, corner, and edge-width overrides add optional boxes behind
theta and radial ticks; `tick_halocolor`, `tick_halowidth`, and
`tick_haloalpha` add text halos.

Pie slice styling and label distances also accept per-slice arrays:

```lua
fig:pie(values, {
  edgecolors = { "#12354d", "#7c2d12", "#14532d" },
  linewidth = { 1, 2, 3 },
  hatch = { "/", ".", "x" },
  labeldistance = { 1.1, 1.25, 1.4 },
  pctdistance = { 0.45, 0.55, 0.65 },
})
```

`edgecolors`, `linewidth`, `hatch`, `labeldistance`, and `pctdistance` accept
one value per slice. Hatch patterns are generated per slice color.

Leader lines can be styled per slice:

```lua
fig:pie(values, {
  leader_color = { "#1f2937", "#7c2d12", "#14532d" },
  leader_width = { 1, 2, 1.5 },
  leader_linestyle = { "solid", "dashed", "dotted" },
  leader_capstyle = { "round", "butt", "square" },
  leader_alpha = { 0.5, 0.75, 1 },
  leader_visible = { true, true, false },
})
```

`leader_color`, `leader_width`, `leader_linestyle`, `leader_capstyle`,
`leader_alpha`, and `leader_visible` accept one value per slice.

Pie shadows are configurable too:

```lua
fig:pie(values, {
  shadow = { true, true, false },
  shadow_color = "#334155", shadow_alpha = 0.25,
  shadow_dx = 6, shadow_dy = 6,
  shadow_edgecolor = "#020617", shadow_edgewidth = 1,
  shadow_edgealpha = 0.6, shadow_linejoin = "round",
  shadow_linejoins = { "round", "bevel", "round", "bevel" },
  shadow_linestyle = "dotted",
  shadow_linestyles = { "dashed", "dotted", "solid", "dashed" },
  shadow_colors = per_slice_shadow_colors,
  shadow_alphas = per_slice_shadow_alphas,
  shadow_offsets = per_slice_shadow_offsets,
  shadow_edgecolors = per_slice_shadow_edges,
  shadow_edgewidths = per_slice_shadow_widths,
  shadow_edgealphas = per_slice_shadow_edge_alphas,
})
```

`shadow` accepts one boolean per slice; `shadow_color`, `shadow_alpha`,
`shadow_dx`, and `shadow_dy` control appearance and offset. Per-slice arrays
`shadow_colors`, `shadow_alphas`, `shadow_offsets`, `shadow_edgecolors`,
`shadow_edgewidths`, and `shadow_edgealphas` override those values;
`shadow_edgecolor`, `shadow_edgewidth`, and `shadow_edgealpha` provide scalar
outline fallbacks.

Slice text can also vary independently:

```lua
fig:pie(values, {
  labelsize = { 12, 14, 16 },
  labelcolor = { "#1f2937", "#7c2d12", "#14532d" },
  labelweight = { "normal", "bold", "normal" },
  pctsize = { 10, 12, 14 },
  pctcolor = { "#f8fafc", "#1f2937", "#f8fafc" },
  labelbackgroundcolors = { "#f8fafc", "#fef3c7", "#e0f2fe", "#ede9fe" },
  labelbackgroundalphas = { 0.85, 0.8, 0.75, 0.9 },
  labelbackgroundpads = { 2, 3, 4, 5 },
  labelbackgroundcorners = { 3, 4, 5, 6 },
  labelbackgroundedgecolors = { "#0f172a", "#b45309", "#1d4ed8", "#6d28d9" },
  labelbackgroundedgewidths = { 1, 2, 3, 4 },
  pctbackgroundcolor = "#0f172a", pctbackgroundalpha = 0.55,
  pctbackgroundpad = 2, pctbackgroundcorner = 3,
  labelhalocolors = { "#ffffff", "#fef3c7", "#dcfce7" },
  labelhalowidths = { 1, 2, 3 },
  pcthalocolors = { "#0f172a", "#1e293b", "#334155" },
  pcthalowidths = { 2, 3, 4 }, haloalphas = { 0.5, 0.7, 0.9 },
})
```

`labelsize`, `labelcolor`, `labelweight`, `pctsize`, and `pctcolor` accept one
value per slice. Outer labels can carry background boxes through
`labelbackgroundcolor`, `labelbackgroundalpha`, `labelbackgroundpad`,
`labelbackgroundcorner`, `labelbackgroundedgecolor`, and
`labelbackgroundedgewidth` and `labelbackgroundlinestyle`; their plural `labelbackgroundcolors`,
`labelbackgroundalphas`, `labelbackgroundpads`, `labelbackgroundcorners`, and
`labelbackgroundedgecolors`, `labelbackgroundedgewidths`,
`labelbackgroundedgealphas`, `labelbackgroundlinestyles`,
`labelbackgroundlinejoins`, `pctbackgroundlinestyles`,
`pctbackgroundlinejoins`, `pctbackgroundedgealphas`, `labelhaloalphas`,
and `pcthaloalphas` apply one value per slice; scalar
`labelbackgroundedgealpha`/`pctbackgroundedgealpha` set outline fallback
opacity. Percentages accept the
parallel `pctbackground*`
options. Text halos are available through `labelhalocolor`/`labelhalowidth`,
`pcthalocolor`/`pcthalowidth`, and shared `haloalpha`; their plural
`labelhalocolors`, `labelhalowidths`, `pcthalocolors`, `pcthalowidths`, and
`haloalphas` apply one value per slice.

Annotation leader arrows now expose their full stroke styling:

```lua
fig:annotate("peak", 2.5, 3.1, {
  xytext = { 3.4, 4.2 },
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.8,
  arrow = {
    head = 9, headwidth = 0.8, linestyle = "dashed",
    alpha = 0.75, capstyle = "square", shrink = 4,
    headcolor = "#fca5a5", headalpha = 0.8,
    headfillalpha = 0.55, headedgealpha = 0.6, shaftalpha = 0.7,
    headedgecolor = "#7f1d1d", headedgewidth = 1.5,
  },
})
```

`headwidth` scales the arrowhead width relative to `head`; `linestyle`,
`alpha`, `capstyle`, and `headlinejoin` style the leader/head; `shrink` leaves a gap before the
target point. Text halos use `halocolor`/`halowidth`/`haloalpha`, and
`headedgecolor`/`headedgewidth` outline the arrow head, `headcolor`,
`headalpha`, `headfillalpha`, `headedgealpha`, and `shaftalpha` control head
and shaft styling, and `backgroundedgealpha` fades the background outline.

Cartesian vector fields, hexagonal binning, explicit field coordinates, and
aspect constraints are also additive:

```lua
-- u/v are data-coordinate components; the largest glyph is auto-scaled.
fig:quiver(x, y, u, v, { pivot = "middle", max_arrows = 256, label = "flow" })

-- Count points per hexagon and add a labeled count colorbar.
fig:hexbin(x, y, {
  gridsize = 20,
  mincnt = 2,
  colorbar = true,
  colorbar_label = "points per cell",
})

-- Map a raster onto data coordinates and place row 1 at the bottom.
fig:imshow(values, { extent = { 100, 280, 20, 70 }, origin = "lower" })

-- Contours accept explicit column/row coordinates instead of matrix indices.
fig:contour(values, { levels = { 0.2, 0.4, 0.8 }, x = xs, y = ys })

-- Equal data units make one unit circle round on a rectangular canvas.
fig:aspect("equal")   -- or a positive number, or "auto" to reset
```

`gridsize` is the number of hexagons across x; rows are derived to keep regular
hexagons. Contour `x`/`y` vectors must match the matrix columns/rows. Aspect
constraints shrink and center the plot box inside the normal label margins;
extreme ratios that leave too little drawing area raise an error at render
time.

Error bars can use independent lower and upper errors:

```lua
fig:errorbar({ 1, 2, 3 }, { 10, 12, 11 }, {
  lower = { 0.5, 0.8, 0.6 },
  upper = { 1.2, 1.5, 1.0 },
}, { label = "asymmetric uncertainty" })
```

Symmetric numbers and flat arrays continue to work exactly as before.

Polar plots use radians for theta and accept negative radii, which are drawn on
the opposite side of the origin:

```lua
local theta, r = {}, {}
for i = 1, 181 do
  theta[i] = (i - 1) * 2 * math.pi / 180
  r[i] = 3 + math.sin(4 * theta[i])
end

local fig = plt.figure({ width = 620, height = 620 })
fig:polar(theta, r, { label = "3 + sin(4*theta)" })
fig:title("Polar rose")
fig:savefig("polar.svg")
```

`plt.polar(theta, r, opts)` is a shorthand that returns a figure with the
default 640x480 canvas. Polar lines accept per-point `markers`, `markersize`,
`markeredgecolors`, `markeredgewidths`, and `markerangle(s)`. Polar figures draw concentric radial grid circles and
angular spokes with degree labels; the radial limit automatically covers the
largest absolute radius, including error-bar extents. `fig:polar_scatter` adds
polar markers with per-point sizes and colors, `fig:polar_bar` draws radial bar
wedges with optional per-bar widths and colors, and
`fig:polar_errorbar(theta, r, rerr, opts)` draws radial and optional angular
uncertainty. `fig:polar_quiver(theta, r, u, v, opts)` draws a vector field:
`u` is the local tangential component toward increasing theta and `v` is the
radial component, and both are projected into arrow glyphs whose lengths use
`scale` (or an automatic scale). Large fields are capped with `max_arrows`
(512 by default) and the SVG exposes `data-drawn`/`data-stride` metadata.
`fig:polar_streamplot(theta, r, u, v, opts)` integrates the same local-basis
field into curved streamlines: `theta` and `r` are strictly increasing grid
coordinates and `u`/`v` are rows-by-columns matrices sampled at every grid
node. Integration uses a fixed physical step (`step`, or an automatic step
from the radial span) with deterministic seeding, closed-orbit detection, and
`density`/`max_lines`/`max_points` caps. A grid whose theta span is one full
turn is treated as periodic, so lines wrap continuously across theta=0; a
partial sector stops at its edges. `linestyle` supports solid, dashed, dotted,
and hidden paths, and the single directional arrow is anchored by arc length:
`arrow_fraction` (0.5 by default, constrained to [0.05, 0.95]) moves it along
the integrated line. Arrow triangles are built in screen space, so a large
`head` or a late `arrow_fraction` can push a vertex past the polar circle; the
renderer projects such vertices back onto the circle and reports the result.
The series exposes `data-lines`, `data-points`, `data-step`, `data-periodic`,
`data-truncated`, `data-linestyle`, `data-arrow-fraction`,
`data-closed-lines`, `data-clip="polar-circle"`, and
`data-clipped-arrow-count`; each line carries
`data-points`/`data-arrows`/`data-clipped-arrows`/`data-closed` plus its seed
and `data-arc-length`, and each arrow carries `data-angle`, `data-fraction`,
and `data-clipped`. `to_scene()` exports the matching `cols`/`rows`,
`arrow_count`, `clipped_arrow_count`, `clip`, and per-line/per-arrow clipping
fields.
`fig:polar_heatmap(values, opts)` (alias `polar_pcolormesh`)
projects a rows-by-columns matrix as annular cells between `rmin`/`rmax` and
`theta_min`/`theta_max`; it renders beneath the other series, so lines and
annotations can be overlaid. Pass `colorbar = true` to a heatmap to add a
vertical colorbar with `colorbar_label`; `colorbar_ticks` chooses an even tick
count, while `colorbar_tick_values` accepts explicit (for example "nice")
values and exposes `data-value`/`data-fraction` metadata plus matching scene
arrays.
`fig:polar_contour(values, opts)` draws marching-squares isolines of the same
matrix, projected as curved paths; explicit or automatic `levels`, `labels`,
and the shared heatmap extent options keep contours aligned with the field.
Contour labels follow the local tangent, stay inside the circular clip, avoid
earlier labels and annotations, and are skipped rather than overlapped when the
frame is crowded. `label_fontsize`, `label_color`, `label_format`,
`label_weight`, and `label_halo_color` style and format them; `labelalpha`,
`label_halo_width`, and `label_halo_alpha` add opacity and halo control. Their
plural array forms (`label_colors`, `labelalphas`, `label_halo_colors`,
`label_halo_widths`, `label_halo_alphas`) apply one value per level.
`colors`/`alphas` apply one value per level.
`fig:polar_annotate` (or `fig:annotate` on a polar figure) places text and
leader arrows at `(theta, r)` coordinates.
Annotation target radii extend the automatic `rmax`; with an explicit limit, a
target outside it raises an error. Annotation text may sit outside the circle
but is shifted back inside the canvas when it would leave the viewport.
`fig:polar_config` sets the zero location (`"E"`, `"N"`, `"W"`, `"S"`),
clockwise/counterclockwise direction, explicit `rmax`, and custom
angular/radial grids; pass `degrees = true` to any polar series method to
supply theta in degrees. Labelled polar series, quivers, streamplots, heatmaps,
and contours participate in `fig:legend()`, which is placed so it does not cover
the angular
tick labels or the reserved colorbar column (`loc = "best"` searches for the
least obstructed spot). Heatmap legend swatches are stepped gradients.
Legend columns and titles are sized from UTF-8-aware Helvetica/Arial advance
widths, so wide glyphs reserve more room than narrow ones. `fig:to_scene()`
exports the polar grid, series (including vector fields), heatmaps, contours,
colorbar, annotations, and legend entries for non-SVG backends.
A figure cannot mix Cartesian and polar content.

```lua
fig:polar_errorbar({ 0, math.pi / 4 }, { 3.5, 3.8 }, { 0.35, 0.4 }, {
  thetaerr = { 0.12, 0.1 },
  label = "uncertainty",
})
fig:polar_annotate("maximum", math.pi / 2, 4.2, {
  xytext = { 1.85, 5.3 },
  align = "center",
  arrow = true,
})
local field = {
  { 0.2, 0.7, 0.4 },
  { 0.6, 1.0, 0.8 },
}
fig:polar_heatmap(field, {
  rmax = 6,
  label = "projected field",
  colorbar = true,
  colorbar_label = "value",
  colorbar_tick_values = { 0.2, 0.6, 1.0 },
})
fig:polar_contour(field, {
  levels = { 0.4, 0.8 },
  color = "#111111",
  labels = true, label_fontsize = 11, label_color = "#7c2d12",
  label_format = "%.2f", label_weight = "bold",
  label_halo_color = "#f8fafc", labelalpha = 0.85,
  label_halo_width = 3, label_halo_alpha = 0.8,
  label_colors = per_level_label_colors,
  labelalphas = per_level_label_alphas,
  label_halo_colors = per_level_halo_colors,
  label_halo_widths = per_level_halo_widths,
  label_halo_alphas = per_level_halo_alphas,
  colors = per_level_colors, alphas = per_level_alphas,
  label = "isolines",
})
fig:polar_quiver({ 0, math.pi / 2 }, { 3, 3 }, { 1, 0 }, { 0, 1 }, {
  label = "flow",
})

-- Grid-sampled vector field: theta and r are coordinates, u and v are
-- rows-by-columns matrices of tangential/radial components at every node.
local theta_grid = { 0, math.pi, 2 * math.pi }
local r_grid = { 1, 2, 3 }
fig:polar_streamplot(theta_grid, r_grid, {
  { 1, 1, 1 },
  { 1, 1, 1 },
  { 1, 1, 1 },
}, {
  { 0.3, 0.3, 0.3 },
  { 0, 0, 0 },
  { -0.3, -0.3, -0.3 },
}, {
  label = "streamlines", density = 0.8, arrow_fraction = 0.6,
  arrowcolor = "#7c2d12", arrowalpha = 0.8, headwidth = 0.8,
  headedgecolor = "#0f172a", headedgewidth = 1.5,
  linecap = "butt", linejoin = "bevel", headlinejoin = "round",
})
```

Streamplot arrows accept `arrowcolor`, `arrowalpha`, `headwidth`,
`headedgecolor`, and `headedgewidth` independently from the streamline style.

Annotations use data coordinates and can include a leader arrow:

```lua
fig:annotate("local maximum", 2.5, 4.1, {
  xytext = { 3.5, 5.0 },
  align = "center",
  arrow = { color = "#d62728", linewidth = 1.5, head = 8 },
})
```

The label is drawn above the series and clipped to the Cartesian plot area.
Pass `arrow = true` for the default leader style, or omit `arrow` for plain
text. On polar figures `fig:annotate` accepts `(theta, r)` and isn't clipped to
the circle.

Bars accept several value series in one call. Grouped bars share category
centers, while stacked bars accumulate positive and negative values separately:

```lua
local quarters = { "Q1", "Q2", "Q3", "Q4" }
local fig = plt.figure()
fig:bar(quarters, {
  { 14, 18, 16, 22 },
  { 9, 11, 13, 12 },
}, { labels = { "Product", "Services" }, grouped = true })

local stacked = plt.figure()
stacked:bar(quarters, {
  { 14, 18, 16, 22 },
  { 9, 11, 13, 12 },
  { 2, -3, -2, 4 },
}, { labels = { "Product", "Services", "Adjustment" }, stacked = true })
```

`labels` (or a `label` in each series descriptor) adds one legend entry per
series. Series descriptors can also set `color`, `edgecolor`, and `alpha`.

## What works (MVP)

- `figure({width, height, dpi, xscale, yscale})` and `fig:to_svg()` /
  `fig:savefig(path)`
- Line plots with colors, dashes, marker face/edge styling, labels, and alpha
- Scatter plots with per-point markers, rotations, colors, edge colors,
  outline widths, sizes, and alpha, or numeric `c` values mapped through the heat palette and
  an optional colorbar
- Histograms with configurable counts/ranges or explicit bin edges,
  `bar`/`step`/`stepfilled` outlines, widths, and hatches, plus rectangular
  `hist2d` counts/densities with explicit grids, optional empty cells, value
  limits, and colorbars
- Vertical and horizontal bars with numeric positions or categorical labels,
  including multi-series grouped and stacked bars, per-bar color lists,
  configurable outline widths and hatches, and symmetric/asymmetric error bars;
  vertical and horizontal bars support per-bar error colors, widths, caps,
  opacity, decimation, and styled/formatted value labels
- Pie and donut charts with exploded slices, soft shadows, per-slice opacity,
  configurable clockwise/counterclockwise direction, per-slice wedge colors,
  outlines/widths, hatches, per-slice label/percentage typography, weights,
  rotations, and distances
- Empirical CDFs with post-step rendering and an optional complementary curve
- Vertical or horizontal box-and-whisker plots with optional notches, mean
  markers, or mean lines
- Vertical or horizontal Gaussian-kernel violin plots with per-sample widths,
  colors, edge colors, and opacity, per-sample bandwidths, positions,
  quartiles, medians, extrema, and optional mean marks
- Vertical or horizontal event lanes with per-row offsets, lengths, colors,
  axis labels, line styles, and scene export
- Horizontal broken bars for schedules and Gantt-style intervals
- Polar line, scatter, bar, error-bar, quiver, heatmap, and contour plots with
  circular grid, theta/r ticks, configurable orientation and limits, rotated
  collision-aware contour labels, explicit colorbar ticks, measured-text
  label-aware legends, polar annotations with canvas clamping, and polar scene
  export
- Text annotations with optional styled leader arrows, rotation, and
  background boxes at Cartesian or polar data coordinates
- Symmetric or asymmetric vertical/horizontal error bars with independent lower
  and upper extents, optional `errorevery` decimation, configurable caps, and
  lower/upper and left/right limit arrowheads plus per-point error colors,
  cap sizes, marker sizes/outline widths, and error line widths; polar
  errorbars support per-point caps, colors, sizes, and widths
- Linear or base-10 logarithmic `xscale` / `yscale` with automatic decade ticks
  and optional minor tick marks
- Auto-ranging, 5% data margins, and "nice" 1/2/2.5/5 based linear ticks
- Explicit `xlim` / `ylim`, optional major/minor grid with back/front layering,
  aligned and styled
  titles, axis labels, tick labels, annotations, and legend labels with
  configurable weight, label padding/size/color, and legends with nine
  locations, frame alpha/colors, border padding, configurable handle lengths,
  independent label/title font sizes, marker-first ordering, and
  left/center/right title alignment
- Clipped infinite `axline` reference lines, full or fractional
  `axhline`/`axvline` spans, and marker decimation through `markevery`
- Masked or interpolated `fill_between`/`fill_betweenx` bands with optional
  hatch fills, plus outlined and hatched `axhspan`/`axvspan` bands
- Histograms with optional hatch fills, per-bin outline colors/widths, and
  styled stems with custom bases,
  markers, marker face/edge styling, vertical or horizontal orientation,
  per-point stem widths and baselines, and optional median lines
- Stacked areas with `zero`, `sym`, and `wiggle` baselines
- Cartesian and polar quiver vector fields with data-space or screen-space
  (`uv`) angles, automatic/explicit scaling, pivots, adjustable head width,
  per-vector colors/line widths/opacity/head lengths/head widths,
  normalization,
  deterministic arrow caps, and legend/scene metadata
- Hexagonal and rectangular 2-D binning with minimum counts, value limits,
  explicit or count-based rectangular edges, linear or log count colors,
  explicit or uniform colorbar ticks, and renderer-agnostic cell/count export
- Image `extent`/`origin` mapping, image colorbar titles and explicit or
  uniform ticks, cell alpha, and explicit contour column/row coordinates
- Optional equal or numeric data-unit aspect ratios that center the plot box
- Independent major/minor grid color, width, dash, and opacity
- X/y tick-label rotation, size, and color, including twin axes
- XML-escaped text, no scripts, no external references, standalone SVG 1.1
- Plain Lua tables, plus optional duck-typed 1-D tensor/array inputs
  (luatorch/numlua style); neither library is required

See [docs/api.md](docs/api.md) for the full API and option tables.

## Tests

The suite is dependency-free and checks the generated SVG as text. It does not
need luatorch, numlua, xmllint, Python, or an image library.

```sh
./scripts/test.sh
# equivalent:
luajit tests/run.lua
# or:
make test
```

For an optional visual check, `scripts/visual-qa.sh` runs every example, checks
polar/colorbar/quiver metadata, verifies the Cartesian minor-tick,
marker-decimation, asymmetric-error, rotated-label, `axline`, fractional-span,
masked-fill, horizontal-histogram, styled-stem, grid-style, Cartesian-quiver,
hexbin-count, image-extent/origin, contour-coordinate, minor-subdivision,
horizontal-event, histogram-step, horizontal-box, image-colorbar, event-color,
event-label, distribution-mean, bar-outline, broken-bar, pie-explode,
histogram-outline, title-align, legend-location, legend-frame, marker-style,
errorbar-stride, ecdf marker arrays/opacity/complementary, per-bar-color, annotation-background,
label-padding, pie-distance, hist2d-empty, scatter-marker, annotation-rotation,
error-stem-marker, event-linestyle, barh-hatch, scatter-alpha, stem-horizontal,
quiver-uv, tick-style, hist-hatch, violin-horizontal, pie-rotation,
fill-hatch, span-hatch, title-style, pie-edge, scatter-edge, errorbar-limit,
step-fill, hist-edges, label/legend styling, errorbar x limits, scatter
outline widths, log hexbin/hist2d counts, notched/whisker boxplots,
counterclockwise pie direction, per-arrow/event/error colors,
box/violin/error/event size arrays, pie text styling, legend title sizing,
box component visibility/colors/opacity/edges, violin edges, quiver
head/line widths, per-bar/bin outline colors/widths, pie opacity, polar error/vector arrays, bold titles/labels,
legend marker ordering, polar bar outlines/opacity/label boxes, pie text weight, legend
title alignment, tick/annotation/legend weights, per-bar heights,
per-row event line styles, grid layering, contour per-level label/line/background styling, marker
rotation, box median visibility, legend title weight, subplot spacing/margins and shared text,
per-vector quiver heads/head widths, per-point error caps/marker outlines and
stem widths/marker sizes/fills, bar widths/bottoms/alignment, barh left
origins/alignment, violin bandwidths, contour level styles, quiver opacity,
boxplot flier styles, pie slice styles/distances/typography/leaders/shadows, annotation arrow styles, 3-D camera/aspect and series
sizes, event
opacity, image-alpha, and equal-aspect metadata, and confirms that Cartesian
examples stay Cartesian.
When
`rsvg-convert` is installed it also rasterizes the polar SVGs and the affected
Cartesian examples for manual inspection. Rasterized files stay under the
ignored `examples/output/` directory.

To run the examples through the Makefile:

```sh
make examples
# examples/output/line.svg
# examples/output/histogram.svg
# examples/output/errorbar.svg
# examples/output/ecdf-complementary.svg
# examples/output/annotations.svg
# examples/output/axline.svg
# examples/output/cartesian-controls.svg
# examples/output/histogram-horizontal.svg
# examples/output/stem.svg
# examples/output/stem-horizontal.svg
# examples/output/quiver.svg
# examples/output/quiver-uv.svg
# examples/output/hexbin.svg
# examples/output/hist2d.svg
# examples/output/scatter-colors.svg
# examples/output/violinplot.svg
# examples/output/violin-horizontal.svg
# examples/output/stack-baseline.svg
# examples/output/bar-errors.svg
# examples/output/bar-linewidth.svg
# examples/output/barh-hatch.svg
# examples/output/broken-barh.svg
# examples/output/pie-explode.svg
# examples/output/pie-rotated.svg
# examples/output/pie-counterclock.svg
# examples/output/heatmap-extent.svg
# examples/output/contour-coords.svg
# examples/output/aspect.svg
# examples/output/minor-subdivisions.svg
# examples/output/eventplot-layout.svg
# examples/output/hist-styles.svg
# examples/output/hist-edges.svg
# examples/output/step-fill.svg
# examples/output/boxplot-horizontal.svg
# examples/output/imshow-colorbar.svg
# examples/output/bars-grouped.svg
# examples/output/bars-stacked.svg
# examples/output/polar.svg
# examples/output/polar-bars.svg
# examples/output/polar-annotations.svg
# examples/output/polar-heatmap.svg
# examples/output/polar-contour.svg
# examples/output/polar-quiver.svg
# examples/output/polar-streamplot.svg
# examples/output/polar-streamplot-styles.svg
# examples/output/polar-streamplot-clip.svg
```

Generated output and scratch files are ignored. There are no committed SVGs.

## Status

`4.34.0`. The SVG/HTML backend supports line/scatter/histogram/hist2d/bar/barh/
fill/step/stem/stack/fillx/pcolormesh/hexbin/violin/pie/donut/error-bar/box/
heatmap/contour/contourf plots, Cartesian quiver fields, image extents/origins,
explicit
contour coordinate grids, equal or numeric aspect ratios, polar
line/scatter/bar/error-bar/quiver/streamplot/heatmap/contour plots with
configurable orientation and grids, polar heatmap colorbars with explicit nice
ticks, rotated collision-aware polar contour labels, polar annotations with
canvas clamping, measured-text polar legends, annotations, asymmetric error
bars, linear/log/date axes, twin x/y axes, configurable minor subdivisions,
per-row event colors, event lane labels, box/violin means, broken horizontal
bars, pie explode/shadow, configurable bar/histogram outlines, marker
face/edge styling, per-point scatter markers/alpha/edges, annotation
rotation/backgrounds, horizontal stems, quiver uv angles, tick/title label
styling, horizontal violins, rotated pie labels, pie wedge outlines,
fill/span/step hatches and fills, errorbar x/y limit arrows, explicit
histogram edges, explicit 2-D edges, log hexbin/hist2d colors, box
notches/whisker controls, per-sample box/violin widths, counterclockwise pies,
per-arrow/event/error colors, per-point error marker/line sizes, per-row event
widths, box colors/opacity/edges and component visibility, violin
opacity/edges, quiver head widths/line widths, event opacity, bar/bin outline
colors/widths, pie opacity,
pie text styling, axis-label/legend typography/frames/text boxes/halos, independent legend title sizes,
legend spacing, per-point scatter outline widths,
error-bar and stem marker styling, event line styles, barh/hist hatches, per-bin/per-bar histogram value-label boxes, bar/barh/broken-barh, and stack styles,
error-bar decimation, complementary ECDFs, per-bar
multi-series colors, label padding, pie label/pct
distances, hist2d empty cells, image alpha, aligned titles, expanded legend
locations and frame styling, minor ticks and minor grids, clipped `axline`
reference lines, marker
decimation, x/y tick-label rotation, 3-D
line/scatter/surface/mesh, subplots, custom ticks, per-bar colors, value labels,
legends, reference lines, axis-specific grid lines, fractional reference
spans, masked fill bands, horizontal histograms, styled stems, independently
styled minor grids, 3-D scene export, per-point scatter sizes/colors, numeric
scatter color mapping with colorbars, rectangular 2-D histogram grids, KDE
violins, horizontal boxplots, box/violin mean marks, step/stepfilled
histograms, horizontal event lanes with per-row colors, configurable stack
baselines, bar error bars and outline widths, histogram density, image
colorbar titles, explicit ticks and cell alpha, multi-column legends, marker
shapes, shaded spans, log helpers, optional PNG/PDF export, and scene export.
See
[docs/stability.md](docs/stability.md) for the API policy.

## Limitations

- **SVG primary; PNG/PDF optional.** PNG/PDF export requires the system
  `rsvg-convert`; there is no interactive window or display server integration.
- **Polar axes are focused.** Polar figures support line, scatter, bar,
  error-bar, quiver, streamplot, heatmap, and contour projections plus
  annotations, with
  automatic or explicit radial limits, configurable zero location/direction,
  custom angular and radial grids, one vertical heatmap colorbar per figure with
  uniform or explicit tick values, rotated collision-aware contour labels, and
  measured-text label-aware legends; Cartesian and polar content cannot share
  a figure. Quiver glyphs are screen-space arrows capped at `max_arrows` (512
  by default), not data-unit extents. Polar twin axes are not implemented,
  contour labels may be skipped when the frame is too crowded, and contour
  levels that exactly equal a matrix sample can miss that degenerate contour
  branch. Streamlines use a fixed integration step rather than vector
  magnitude as speed, and their screen-space arrow glyphs are clipped to the
  polar frame circle.
- **Linear, log, and date-x axes.** Twin axes are supported.
- **3-D is basic.** Line, scatter, surface, and mesh rendering are available
  with orthographic elevation/azimuth, camera distance, box aspect, tick count,
  optional box/ticks, and per-series line/marker/wire styles; lighting and
  perspective controls are not. 3-D typography/box styles apply to the whole
  axes rather than individual ticks or spines. Per-point 3-D line/scatter options
  require arrays matching the point count; line segment `i` uses the style at
  point `i`. Cartesian `axes_style` and polar
  `polar_axes_style` styling are figure-wide. Polar tick font size applies to
  both angular and radial labels.
- **Basic layout.** Margins are adaptive, `xtick_rotation`/`ytick_rotation`
  help crowded labels, minor ticks subdivide major intervals, custom
  ticks/formatters are available, and subplot gap/margin are configurable.
  There is no full text-measurement layout engine yet. `aspect` centers a
  constrained plot box but does not change data limits or support
  `adjustable = "datalim"`.
- **Cartesian quiver glyphs are screen-space.** `scale` is a multiplier on the
  projected component displacement, `normalize` replaces magnitudes with unit
  directions, and arrow tips can be clipped at the axes rectangle. `angles =
  "uv"` uses screen-space components instead of data-axis transforms. The input
  `x`/`y` anchors define automatic ranging.
- **Distribution/color helpers are focused.** `violinplot` uses a Gaussian KDE
  (no alternate kernels, split violins, or per-sample bandwidth arrays), and
  numeric scatter colors always use the shared heat palette. `hist2d` omits
  empty cells unless `show_empty = true`, and bar `yerr` takes one error
  specification per value series rather than a freely mixed per-bar error
  matrix. Histogram hatching is unavailable for stepped outlines, which have no
  fill, and explicit histogram edges cannot be combined with `range`.
  Fill/span hatches use one shared pattern per series; rotated pie labels may
  still need a larger canvas or label distance for crowded slices. Axis-label
  font sizes and legend padding/handle length alter layout, but very large
  values can still crowd or clip within a fixed canvas. Box notches use the
  normal-approximation interval and clamp to the quartiles for small samples.
  Hidden fliers stay in scene `outliers` but no longer affect automatic
  ranges. Per-element widths, colors, opacity, outlines, and marker sizes must
  match the sample/point/row/bin count, and very large marker sizes can overlap
  neighboring points. Box `alpha` scales the filled body only; outlines and
  median/whisker marks remain fully opaque. Histogram width arrays are
  restricted to `histtype = "bar"`. Font weight supports normal/bold only;
  marker-first reversal uses estimated/measured label widths and can leave
  extra space in sparse columns. Polar bar arrays must match the full bar
  count, pie/text weights support normal/bold only, `barh` height arrays must
  match the full bar count, marker rotation affects only non-circular marker
  shapes, subplot spacing/margins must leave at least 40 pixels per cell, and
  quiver/errorbar/stem style arrays must match their full vector/point count,
  and stem marker face/edge arrays apply to marker shapes only. Bar width
  arrays require a single, non-grouped series; `bar.bottom` cannot be combined
  with `stacked = true`. `bar`/`barh` error style arrays must match the full bar count.
  Error line styles/caps are shared by all bars in a call. Colorbar styling is
  figure-wide rather than per-colorbar. Legend label/title colors apply to all
  entries in a call. Spacing values are absolute SVG user units.
  Bar value labels use estimated text metrics for positive/negative offsets. Violin bandwidth, contour style, and quiver alpha
  arrays must match their full sample/level/vector count, including boxplot
  flier and pie slice style arrays; hidden leader lines also remove only the connector,
  not the label. Pie shadows are flat offset copies without blur. Annotation arrows are straight leaders;
  curved connection styles are not implemented.
- **Hexbin uses a regular x-grid.** `gridsize` is a single integer across x and
  rows are derived to keep regular cells; tuple grids, log-count normalization,
  and callback reductions are not supported.
- **Reference lines are clipped, not data series.** `axline` never expands the
  axes beyond its two defining points, and logarithmic axes draw it straight in
  transformed space. `axhline`/`axvline` fractional spans only change their
  screen extent; their data coordinate still defines automatic ranging. Minor
  ticks use 2–10 linear subdivisions (five by default) and skip logarithmic
  spans wider than 12 decades.
- **Fill masks are boolean tables.** `where` does not accept a callback or a
  numeric alpha mask, and interpolation uses the midpoint between adjacent
  samples. Horizontal histograms still use the same bin/density/cumulative
  calculation as vertical ones.
- **Bar color granularity.** `bar` accepts per-bar lists for each series, but
  categorical series with different label sets still share one categorical
  x-axis; `barh` remains single-series and accepts one hatch per call.
- **Heuristic tensor interop.** luatorch/numlua-style one-dimensional objects
  are detected from accessor methods (`dim`, `numel`, `get`, `totable`,
  `nDimension`, `nElement`, `size`, etc.). Multi-dimensional data must be
  flattened by the caller.
- **DPI is mostly metadata.** `dpi` determines the default 6.4 x 4.8 inch canvas
  and is emitted as `data-dpi`; explicit `width`/`height` are SVG user units and
  are not rescaled.
- **No font embedding.** SVG text uses a generic Helvetica/Arial/sans-serif
  stack and depends on the viewer's fonts.

## License

BSD-3-Clause. See [LICENSE](LICENSE).


## Renderer-agnostic scene export

`luaplotlib.scene.from_figure(figure)` (also `figure:to_scene()`) converts a
figure into plain JSON-compatible tables for non-SVG backends:

```lua
local figure = luaplotlib.figure()
figure:plot({1, 2, 3}, {2, 4, 3}, { label = "line" })
local scene = figure:to_scene()
-- scene.series, scene.xlim, scene.ylim, scene.title, ...
```

The scene contains series geometry, styles, axes labels, scales, explicit
limits, category ticks, and annotation geometry/styles. Cartesian scenes also
export asymmetric error extents, clipped `axline` anchors, fractional
`axhline`/`axvline` spans, normalized `markevery` lists, masked fill runs,
horizontal histogram orientation, stem bases, tick rotations, and resolved
major/minor grid styles. Cartesian quiver scenes add component arrays, scale
mode, pivot, decimation, and drawn counts; hexbin scenes add filtered cells,
counts, value limits, and colorbar settings; image scenes add `extent`/`origin`;
contour scenes add explicit coordinate arrays; and aspect-constrained roots add
`aspect`, `aspect_mode`, and `aspect_adjustable`. Polar figures export a
`polar` block with resolved theta/r ticks, series (including error bars and
vector fields), heatmap cells and value ranges, annotations, and legend entries
under `orientation = "polar"`. Streamplot lines add `closed`, `seed_theta`,
`seed_r`, and `arc_length`, while each arrow exports its anchor `index`,
arc-length `fraction`, direction `angle`, and data position. The export does not
depend on LÖVR or any graphics toolkit.
