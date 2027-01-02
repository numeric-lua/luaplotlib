# luaplotlib API

Version: `4.34.0`. This document describes the public Lua API implemented
by `luaplotlib.lua` and the modules under `luaplotlib/`.

```lua
local plt = require("luaplotlib")
```

The module exposes:

- `plt.figure(opts)` → `Figure`
- `plt.subplots(rows, cols, opts)` → `SubplotFigure, axes`
- `plt.polar(theta, r, opts)` → `Figure`
- `plt.Figure` — the Figure class table
- `plt._VERSION` — currently `"4.34.0"`

Requiring `luaplotlib` does not load luatorch, numlua, C libraries, or a GUI.

## Data inputs

The basic path accepts a non-empty, one-based Lua array of finite numbers:

```lua
local x = { 0, 1, 2, 3 }
local y = { 0, 1, 4, 9 }
```

Optional interop also accepts one-dimensional tensor/array objects with
luatorch-style accessors (`dim`/`numel`/`get`/`totable`/`shape`),
Torch7-style accessors (`nDimension`/`nElement`/`size`), or common
`n`/`size`/`shape` + `data` wrappers. Values are copied into a Lua table at
call time. Multi-dimensional objects are rejected with an error; flatten them
before plotting.

Category labels for `bar` are ordinary one-based tables containing strings
and/or finite numbers.

All data values must be finite. Empty data, `NaN`, infinities, and mismatched
x/y lengths raise errors.

## `plt.figure(opts)`

```lua
local fig = plt.figure({ width = 800, height = 500, dpi = 100 })
```

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `width` | number > 0 | `6.4 * dpi` | SVG canvas width in user units (pixels) |
| `height` | number > 0 | `4.8 * dpi` | SVG canvas height in user units (pixels) |
| `dpi` | number > 0 | `100` | Metadata and default-canvas scale |
| `xscale` | `"linear"` or `"log"` | `"linear"` | X-axis scale |
| `yscale` | `"linear"` or `"log"` | `"linear"` | Y-axis scale |

The default canvas is 640×480 at 100 dpi. `width` and `height` are explicit
SVG user units; `dpi` does not rescale an explicitly sized canvas. The SVG root
contains matching `width`, `height`, and `viewBox="0 0 width height"`
attributes plus `data-dpi`.

A figure that is too small to leave a usable plot area raises an error when
rendered.

## Figure methods

All configuration/drawing methods return the figure for chaining, except
`to_svg()` and `savefig()`.

### `fig:plot(x, y, opts)`

Draw a connected line series.

| Option | Type | Default |
| --- | --- | --- |
| `color` | `#RGB`, `#RRGGBB`, or CSS color name | next palette color |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 | `2` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, `"none"` | `"solid"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `marker` | marker name, `true`/`false`, or array of marker names | `false` |
| `markersize` | number > 0 | `4` |
| `markevery` | positive integer stride or table of 1-based point indices | draw every marker |
| `markerfacecolor` | color string or per-point array | series color |
| `markerfacecolors` | one face color per point | `markerfacecolor` |
| `markeredgecolor` | color string or per-point array | no outline |
| `markeredgewidth` | number ≥ 0 or per-point array | `1` when an outline is present |
| `markers` | one marker name per point | `marker` |
| `markersizes` | one size per point | `markersize` |
| `markeredgecolors` | one outline color per point | `markeredgecolor` |
| `markeredgewidths` | one width per point | `markeredgewidth` |
| `markeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `markeredgejoins` | one outline join per point | `markeredgejoin` |
| `markeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `markeredgecaps` | one outline cap per point | `markeredgecap` |
| `markeredgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `markeredgelinestyles` | one outline style per point | `markeredgelinestyle` |
| `markerangle` | number, degrees | `0` |
| `markerangles` | one angle per point, degrees | `markerangle` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `markeredgealpha` | number in [0, 1] | `alpha` |
| `markeredgealphas` | one outline opacity per point | `markeredgealpha` |
| `markerfillalpha` | number in [0, 1] | `alpha` |
| `markerfillalphas` | one fill opacity per point | `markerfillalpha` |
| `linealpha` | number in [0, 1] | `alpha` |
| `alpha` | number in [0, 1] | `1` |

`markevery` decimates markers without dropping line vertices. An integer draws
the first point and then every Nth point; a table lists the 1-based point
indices to mark. Index tables are sorted and duplicate entries are ignored.
The line group exposes `data-marker-count` and, when decimation is requested,
`data-markevery="true"`. A single-point line still renders its point.
`markerfacecolor` fills filled marker shapes (circle, square, triangle,
diamond), while `markeredgecolor`/`markeredgewidth` add their outline. Cross and
x markers are stroke-only and use the marker color for their strokes. Per-point
marker shape, size, rotation, fill opacity, and outline opacity arrays apply
independently; scenes export the resolved marker fields through the series
style.

Unknown options, invalid colors, and malformed data raise errors.

### `fig:pie(values[, opts])` / `fig:donut(values[, opts])`

Pie and donut charts. Values must be non-negative with a positive total.
`donut` defaults `inner_radius` to 0.55.

| Option | Type | Default |
| --- | --- | --- |
| `labels` | one label per value | `slice N` |
| `colors` | one color per value | palette |
| `startangle` | finite number, degrees | `90` |
| `counterclock` | boolean | `false` |
| `radius` | number in [0.05, 0.5] | `0.34` |
| `inner_radius` | number in [0, 0.95] | `0` (`0.55` for donut) |
| `explode` | number or per-slice array in [0, 0.5] | `0` |
| `shadow` | boolean or one boolean per slice | `false` |
| `shadow_color` | color string | `#000000` |
| `shadow_alpha` | number in [0, 1] | `0.18` |
| `shadow_dx` | number, SVG user units | `4` |
| `shadow_dy` | number, SVG user units | `4` |
| `shadow_colors` | one shadow color per slice | `shadow_color` |
| `shadow_alphas` | one opacity per slice | `shadow_alpha` |
| `shadow_hatch` | shared hatch pattern for shadows | none |
| `shadow_hatches` | one shadow hatch pattern per slice | `shadow_hatch` |
| `shadow_offsets` | one `{dx, dy}` per slice | `shadow_dx`/`shadow_dy` |
| `shadow_edgecolor` | color string | no outline |
| `shadow_edgewidth` | number ≥ 0 | `0` |
| `shadow_edgealpha` | number in [0, 1] | `1` |
| `shadow_linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `shadow_linejoins` | one line join per slice | `shadow_linejoin` |
| `shadow_linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `shadow_linecaps` | one line cap per slice | `shadow_linecap` |
| `shadow_linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `shadow_linestyles` | one line style per slice | `shadow_linestyle` |
| `shadow_edgecolors` | one outline color per slice | `shadow_edgecolor` |
| `shadow_edgewidths` | one outline width per slice | `0` |
| `alpha` | number or one value per slice in [0, 1] | `1` |
| `edgecolor` | color string | `#ffffff` |
| `edgecolors` | one outline color per slice | `edgecolor` |
| `linewidth` | number ≥ 0 or one value per slice | `1.5` |
| `edgealpha` | number in [0, 1] | `1` |
| `edgealphas` | one opacity per slice | `edgealpha` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linejoins` | per-slice wedge line joins | `linejoin` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linecaps` | per-slice wedge line caps | `linecap` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linestyles` | per-slice wedge line styles | `linestyle` |
| `hatch` | hatch string or one per slice | none |
| `labelsize` | number > 0 or one per slice | `12` |
| `labelcolor` | color string or one per slice | `#222222` |
| `labelweight` | `"normal"`/`"bold"` or one per slice | `"normal"` |
| `labelfontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `labelalpha` | number in [0, 1] | `1` |
| `labelbackgroundcolor` | color string | no background |
| `labelbackgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `labelbackgroundhatches` | one hatch pattern per slice | `labelbackgroundhatch` |
| `labelbackgroundalpha` | number in [0, 1] | `0.9` |
| `labelbackgroundpad` | number ≥ 0 | `2` |
| `labelbackgroundcorner` | number ≥ 0 | `2` |
| `labelbackgroundedgecolor` | color string | no outline |
| `labelbackgroundedgewidth` | number ≥ 0 | `1` |
| `labelbackgroundcolors` | one background color per entry | `labelbackgroundcolor` |
| `labelbackgroundalphas` | one background opacity per entry | `labelbackgroundalpha` |
| `labelbackgroundpads` | one padding per entry | `labelbackgroundpad` |
| `labelbackgroundcorners` | one corner radius per entry | `labelbackgroundcorner` |
| `labelbackgroundedgecolors` | one outline color per entry | `labelbackgroundedgecolor` |
| `labelbackgroundcolors` | one background color per slice | `labelbackgroundcolor` |
| `labelbackgroundalphas` | one background opacity per slice | `labelbackgroundalpha` |
| `labelbackgroundpads` | one padding per slice | `labelbackgroundpad` |
| `labelbackgroundcorners` | one corner radius per slice | `labelbackgroundcorner` |
| `labelbackgroundedgecolors` | one outline color per slice | `labelbackgroundedgecolor` |
| `labelbackgroundedgewidths` | one outline width per slice | `labelbackgroundedgewidth` |
| `labelbackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `labelbackgroundlinestyles` | one outline style per entry | `labelbackgroundlinestyle` |
| `labelbackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `labelbackgroundlinejoins` | one outline join per entry | `labelbackgroundlinejoin` |
| `labelbackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `labelbackgroundlinecaps` | one outline cap per entry | `labelbackgroundlinecap` |
| `labelbackgroundedgealpha` | number in [0, 1] | `1` |
| `labelbackgroundedgealphas` | one outline opacity per slice | `labelbackgroundedgealpha` |
| `labelbackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `labelbackgroundlinestyles` | one outline style per slice | `labelbackgroundlinestyle` |
| `labelbackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `labelbackgroundlinejoins` | one outline join per slice | `labelbackgroundlinejoin` |
| `labelbackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `labelbackgroundlinecaps` | one outline cap per slice | `labelbackgroundlinecap` |
| `labelbackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `labelbackgroundlinestyles` | one outline style per label | `labelbackgroundlinestyle` |
| `labelhalocolor` | color string | no halo |
| `labelhalowidth` | number ≥ 0 | `2.5` |
| `titlehalocolor` | color string | no halo |
| `titlehalowidth` | number ≥ 0 | `2.5` |
| `haloalpha` | number in [0, 1] | `1` |
| `labelhalocolors` | one halo color per slice | `labelhalocolor` |
| `labelhalowidths` | one halo width per slice | `labelhalowidth` |
| `pcthalocolors` | one halo color per slice | `pcthalocolor` |
| `pcthalowidths` | one halo width per slice | `pcthalowidth` |
| `haloalphas` | shared halo opacity per slice | `haloalpha` |
| `labelhaloalphas` | label halo opacity per slice | `haloalphas` |
| `pcthaloalphas` | percentage halo opacity per slice | `haloalphas` |
| `labelfontstyles` | one style per slice | `labelfontstyle` |
| `labelalphas` | one opacity per slice | `labelalpha` |
| `labelbackgroundcolor` | color string | no background |
| `labelbackgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `labelbackgroundhatches` | one hatch pattern per slice | `labelbackgroundhatch` |
| `labelbackgroundalpha` | number in [0, 1] | `0.9` |
| `labelbackgroundpad` | number ≥ 0 | `2` |
| `labelbackgroundcorner` | number ≥ 0 | `2` |
| `labelbackgroundedgecolor` | color string | no outline |
| `labelbackgroundedgewidth` | number ≥ 0 | `1` |
| `pctsize` | number > 0 or one per slice | `12` |
| `pctcolor` | color string or one per slice | `#ffffff` |
| `pctweight` | `"normal"` or `"bold"` | `"normal"` |
| `pctfontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `pctalpha` | number in [0, 1] | `1` |
| `pctfontstyles` | one style per slice | `pctfontstyle` |
| `pctalphas` | one opacity per slice | `pctalpha` |
| `pctbackgroundcolor` | color string | no background |
| `pctbackgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `pctbackgroundhatches` | one hatch pattern per slice | `pctbackgroundhatch` |
| `pctbackgroundalpha` | number in [0, 1] | `0.9` |
| `pctbackgroundpad` | number ≥ 0 | `2` |
| `pctbackgroundcorner` | number ≥ 0 | `2` |
| `pctbackgroundedgecolor` | color string | no outline |
| `pctbackgroundedgewidth` | number ≥ 0 | `1` |
| `pctbackgroundcolors` | one background color per slice | `pctbackgroundcolor` |
| `pctbackgroundalphas` | one background opacity per slice | `pctbackgroundalpha` |
| `pctbackgroundpads` | one padding per slice | `pctbackgroundpad` |
| `pctbackgroundcorners` | one corner radius per slice | `pctbackgroundcorner` |
| `pctbackgroundedgecolors` | one outline color per slice | `pctbackgroundedgecolor` |
| `pctbackgroundedgewidths` | one outline width per slice | `pctbackgroundedgewidth` |
| `pctbackgroundedgealpha` | number in [0, 1] | `1` |
| `pctbackgroundedgealphas` | one outline opacity per slice | `pctbackgroundedgealpha` |
| `pctbackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `pctbackgroundlinestyles` | one outline style per slice | `pctbackgroundlinestyle` |
| `pctbackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `pctbackgroundlinejoins` | one outline join per slice | `pctbackgroundlinejoin` |
| `pctbackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `pctbackgroundlinecaps` | one outline cap per slice | `pctbackgroundlinecap` |
| `labelhalocolor` | color string | no halo |
| `labelhalowidth` | number ≥ 0 | `2.5` |
| `pcthalocolor` | color string | no halo |
| `pcthalowidth` | number ≥ 0 | `2.5` |
| `haloalpha` | number in [0, 1] | `1` |
| `labeldistance` | number or one value per slice in [0.01, 2] | `1.08` |
| `labeldistances` | one label distance per slice | `labeldistance` |
| `pctdistance` | number or one value per slice in [0.01, 2] | `0.64` |
| `pctdistances` | one percentage distance per slice | `pctdistance` |
| `leader_color` | color string or one per slice | `#777777` |
| `leader_colors` | one leader color per slice | `leader_color` |
| `leader_width` | number ≥ 0 or one per slice | `1` |
| `leader_widths` | one leader width per slice | `leader_width` |
| `leader_linestyle` | style or one per slice | `"solid"` |
| `leader_linestyles` | one leader style per slice | `leader_linestyle` |
| `leader_capstyle` | `"round"`, `"butt"`, or `"square"` or one per slice | SVG default |
| `leader_capstyles` | one leader cap per slice | `leader_capstyle` |
| `leader_linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `leader_linejoins` | one leader line join per slice | `leader_linejoin` |
| `leader_alpha` | number or one per slice in [0, 1] | `1` |
| `leader_alphas` | one leader opacity per slice | `leader_alpha` |
| `leader_visible` | boolean or one per slice | `true` |
| `leader_visibles` | one visibility flag per slice | `leader_visible` |
| `rotatelabels` | boolean | `false` |
| `autopct` | `false`, `true`, or a format string | `false` |
| `legend` | boolean | `true` |

`counterclock = true` lays slices out in increasing-angle order; the default
keeps the existing clockwise order. `alpha` applies per-slice fill opacity. `explode` shifts each wedge outward by that
fraction of the radius along its mid-angle, and `shadow` draws an offset wedge
behind each slice. `shadow` may provide one boolean per slice;
`shadow_color`, `shadow_alpha`, `shadow_dx`, and `shadow_dy` control that
offset copy; their plural array forms apply one value per slice, and
`shadow_edgecolors`/`shadow_edgewidths`/`shadow_edgealphas` outline the
shadows, with scalar `shadow_edgecolor`/`shadow_edgewidth`/`shadow_edgealpha`
fallbacks. Scenes export `shadows`, `shadow_color`, `shadow_alpha`,
`shadow_dx`, and `shadow_dy`. Exploded
wedges keep their labels, leader lines, and percentage text attached to the
shifted slice. `edgecolor`/`edgecolors` and `linewidth` style wedge outlines,
defaulting to the existing white 1.5-pixel stroke; each slice may use its own
outline color and width. `hatch` accepts one pattern per slice and generates a
pattern per slice color. `labelsize`/`labelcolor` style slice
labels, while `pctsize`/`pctcolor` style percentage annotations independently.
`labelfontstyle`/`labelalpha` and `pctfontstyle`/`pctalpha` add italic and
opacity controls; their plural array forms apply one value per slice.
`edgealpha`/`edgealphas` fade wedge outlines without changing their fill.
`labelsize`, `labelcolor`, `labelweight`, `pctsize`, and `pctcolor` accept one
value per slice; `pctweight` remains a shared normal/bold choice. Outer labels
can carry a background box through `labelbackgroundcolor`,
`labelbackgroundalpha`, `labelbackgroundpad`, `labelbackgroundcorner`,
`labelbackgroundedgecolor`, and `labelbackgroundedgewidth`; their plural array
forms apply one value per slice. Percentages accept the parallel scalar/per-slice
`pctbackground*` options. `labelhalocolor`/`labelhalowidth` and
`pcthalocolor`/`pcthalowidth` add paint-order halos, with shared `haloalpha`;
their plural array forms apply one value per slice.
Scenes export the corresponding arrays.
`labeldistance`/`pctdistance` place the slice labels and percentage text as
radius multipliers and accept one value per slice. Leader lines accept
per-slice color, width, style, opacity, and visibility; hiding a leader removes
only the connector. Scenes export `edgecolors`, `linewidths`, `hatches`,
`labeldistances`, `pctdistances`, and the leader arrays. `rotatelabels = true` rotates each label
to its slice angle while keeping left-half labels upright. `to_scene()` exports
`pie.shadow`, the two distances, `rotatelabels`, `counterclock`, and each
slice's `explode` value.

### `plt.polar(theta, r[, opts])` / `fig:polar(theta, r[, opts])`

Draw a polar line series. `theta` is in radians; negative `r` values are drawn
on the opposite side of the origin. Both arrays must be non-empty, finite, and
the same length. Options are `color`, `label`, `linewidth`, `linestyle`,
`linecap`, `linejoin`, `marker`, `markers`, `markersize`, `markersizes`, `size`,
`s`, `markerangle`, `markerangles`,
`markerfacecolor`, `markerfacecolors`, `markeredgecolor`,
`markeredgecolors`, `markeredgewidth`, `markeredgewidths`, `markeredgejoin`,
`markeredgejoins`, `markeredgecap`, `markeredgecaps`, `markeredgelinestyle`,
`markeredgelinestyles`, `markerfillalpha`, `markerfillalphas`,
`markeredgealpha`, `markeredgealphas`, `linealpha`, and `alpha`, with the same
validation as `plot`.
`degrees = true` (or `theta_unit = "degrees"`) interprets the theta values as
degrees and converts them to radians immediately; the two options cannot be
combined. Per-point `markers`, `markersize`, `markeredgecolors`,
`markeredgewidths`, and `markerangles` arrays must match the number of points.

`plt.polar` creates a default 640x480 figure and returns it. `fig:polar` adds a
series to an existing figure; calling it more than once adds more polar line
series. A figure cannot contain both Cartesian and polar series. Polar figures
draw eight angular spokes at 45-degree intervals with degree labels, concentric
radial grid circles, and an automatically chosen radial limit covering the
largest absolute radius (including radial error bars when present). `to_svg`,
`to_html`, and `savefig` work as usual.

### `fig:polar_scatter(theta, r, opts)`

Draw one marker per polar point. `theta` and `r` must be the same length and
finite. `marker` selects circle (the default), square, triangle, diamond, cross,
or x. `size` (or its `markersize`/`s` aliases) is a marker radius in SVG user
units and may be a single number or an array with one radius per point. `color`
may be a single color or an array with one fill color per point; `alpha`,
`fillalpha`, `fillalphas`, `edgealpha`, `edgealphas`, `edgecolor`, `edgecolors`,
`colors`, `linewidths`, `edgejoin`,
`edgejoins`, `edgecap`, `edgecaps`, `edgelinestyle`, `edgelinestyles`,
`markers`, `markerangles`, `markersizes`, `sizes`, `linewidth`, `hatch`,
`hatches`, and the `markerfacecolor`/`markerfacecolors`,
`markeredgecolor`/`markeredgecolors`, `markeredgewidth`/`markeredgewidths`,
and `edgewidth`/`edgewidths` aliases behave like Cartesian `scatter`. Sizes and color
arrays must match the number of points. `degrees`/`theta_unit` are accepted as
in `fig:polar`.

Polar line, scatter, bar, error-bar, and heatmap entries with labels
participate in `fig:legend()`. The polar legend supports the same `loc`,
`frame`, `ncol`, and `title` options as the Cartesian renderer, plus
`loc = "best"`. Placement is label-aware: the renderer estimates the angular
and radial tick-label boxes and prefers a frame position that covers none of
them, falling back to the least obstructed candidate when the canvas is too
small. Column, frame, and title widths use estimated Helvetica/Arial advance
widths for each UTF-8 codepoint instead of counting characters, so wide glyphs
(`M`, `W`, `m`, `w`) reserve more space than narrow ones (`i`, `l`, `.`). The
legend group exposes `data-x`, `data-y`, `data-width`, `data-height`,
`data-text-width`, `data-loc`, and `data-placement` (`"inside"` or
`"outside"`) so tests and tooling can inspect the resolved box. `data-text-width`
is the widest measured entry label at the legend font size. For Cartesian
figures `"best"` currently resolves to the upper-right corner.

### `fig:polar_bar(theta, r, opts)`

Draw radial bar wedges. `theta` and `r` must be the same length; `r` values must
be non-negative. `width`/`widths` is the angular span of each bar in radians and defaults
to `0.8`; it may be a single number or an array with one width per bar. Widths
must be greater than zero and at most `2*pi`; a full-turn bar is rendered as a
disk. `colors` may provide one fill color per bar, `hatch`/`hatches` enable shared
or per-bar hatch patterns, while `color` and `label`
behave like Cartesian bars. `edgecolors`, `linewidth`/`linewidths`, `alpha`/`alphas`, `edgealpha`, and
`edgealphas` may be one value or one per bar; `color` and `colors` cannot be combined.
`show_values` labels each positive bar at its mid-angle. `valuecolor`,
`valuesize`/`valuesizes`, and `valueweight`/`valueweights` style those labels;
`valueformat` accepts a
`string.format` pattern or a function. `valuecolors`, `valuealpha`, and
`valueoffset`/`valueoffsets` vary label color/opacity per bar and move labels radially in SVG
units. `valuerotation`, `valuebackgroundcolor`, `valuebackgroundalpha`,
`valuebackgroundpad`, and `valuebackgroundcorner` rotate labels and add
axis-aligned background boxes. Their plural forms `valuerotations`,
`valuebackgroundcolors`, `valuebackgroundalphas`, `valuebackgroundpads`, and
`valuebackgroundcorners` apply one value per bar. Value labels accept text
halos through `valuehalocolor`, `valuehalowidth`, `valuehaloalpha`, and
per-bar `valuehalocolors`/`valuehalowidths`/`valuehaloalphas`. Value boxes
accept outlines through `valuebackgroundedgecolor`,
`valuebackgroundedgewidth`, `valuebackgroundedgealpha`, and per-bar
`valuebackgroundedgecolors`/`valuebackgroundedgewidths`/`valuebackgroundedgealphas`;
value-box dashes use `valuebackgroundlinestyle`/`valuebackgroundlinestyles`,
joins use `valuebackgroundlinejoin`/`valuebackgroundlinejoins`, and caps use
`valuebackgroundlinecap`/`valuebackgroundlinecaps`.
`linestyle`/`linestyles`, `linejoin`/`linejoins`,
`linecap`/`linecaps`, `linealpha`/`linealphas`, `edgealpha`, and `edgealphas`
vary outlines per bar. Scenes export the
resolved style and label options. `degrees`/`theta_unit` are accepted as in `fig:polar`.

### `fig:polar_heatmap(values, opts)` / `fig:polar_pcolormesh(values, opts)`

Project a rectangular value matrix onto the polar axes as annular cells. The
matrix is a non-empty 2-D table (or a 2-D tensor with `totable()`); `rows` map
linearly from `rmin` to `rmax` and `cols` map linearly from `theta_min` to
`theta_max`. Rows increase outward and columns increase with data theta, so
`theta_direction` and `theta_zero` rotate the projected field together with
the grid. Cells use the same viridis-like palette as Cartesian heatmaps.

| Option | Type | Default |
| --- | --- | --- |
| `vmin` | finite number | matrix minimum |
| `vmax` | finite number | matrix maximum |
| `rmin` | number ≥ 0 | `0` |
| `rmax` | number > `rmin` | configured polar `rmax`, else `rows` |
| `theta_min` | finite number | `0` (`0` degrees) |
| `theta_max` | finite number, span ≤ `2*pi` | `2*pi` (`360` degrees) |
| `degrees` / `theta_unit` | boolean / `"radians"` or `"degrees"` | radians |
| `alpha` | number in [0, 1] | `1` |
| `alphas` | matrix matching `values` shape in [0, 1] | `alpha` |
| `linewidths` | matrix matching `values` shape, widths ≥ 0 | `linewidth` |
| `edgecolors` | matrix matching `values` shape of colors | `edgecolor` |
| `edgealphas` | matrix matching `values` shape in [0, 1] | `edgealpha` |
| `edgecolor` | color string | per-cell heat color |
| `linewidth` | number ≥ 0 | `0.35` |
| `edgealpha` | number in [0, 1] | `alpha` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linestyles` | matrix matching `values` shape of line styles | `linestyle` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | matrix matching `values` shape of hatch patterns | `hatch` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `label` | string | no legend entry |
| `colorbar` | boolean | `false` |
| `colorbar_label` | string | no colorbar title |
| `colorbar_ticks` | integer in [2, 9] | `3` |
| `colorbar_tick_values` | strictly increasing number array, 2–12 entries within `vmin`/`vmax` | evenly spaced `colorbar_ticks` values |

The optional `rmax` fixes the heatmap's own outer radius. If it is omitted, a
configured `polar_config.rmax` is used; without either, each matrix row is one
radial unit. Heatmaps render beneath line/scatter/bar/error-bar series, so a
curve or annotation can be overlaid. A full-turn heatmap is drawn as a disk
for its innermost band and as annuli otherwise; partial sweeps draw sector
cells. Heatmaps participate in `fig:legend()` with a stepped gradient swatch
and in scene export under `polar.heatmaps`. Explicit `rmax` values that do not
cover a heatmap or data extent raise an error when rendered.

`colorbar = true` reserves a canvas column to the right of the polar circle and
draws a vertical `polar-colorbar` group with a stepped palette, a frame, tick
marks, and an optional rotated `colorbar_label`. Ticks are evenly spaced from
`vmin` to `vmax` by default, or placed at explicit `colorbar_tick_values` (for
example `{ -1, -0.5, 0, 0.5, 1 }`) when supplied; `colorbar_ticks` and
`colorbar_tick_values` cannot be combined. Tick labels use three significant
digits, and the SVG exposes `data-value`/`data-fraction` on each tick and label
plus `data-tick-source = "uniform" | "explicit"` on the group. The polar circle
is reduced to make room, and the legend planner treats the colorbar column as
occupied. At most one heatmap per polar figure can request a colorbar;
`fig:to_scene()` exports it as `polar.colorbar` with exact tick values, labels,
and fractions.

### `fig:polar_contour(values, opts)`

Draw isolines of a rectangular matrix over the polar axes. The matrix has the
same orientation as `fig:polar_heatmap` (rows run outward, columns sweep with
data theta) and must be at least 2x2. Marching squares runs over the matrix
corners, so a contour from the same matrix overlays the heatmap extent. The
projected segments are sampled in `(theta, r)` space and rendered as curved
paths, clipped to the polar circle. `linewidth` and `linestyle` may provide one
value per level; scenes export the resolved `linewidth`/`linestyle` on each
level. Contours render above heatmaps and below
line/scatter/bar/error-bar series.

| Option | Type | Default |
| --- | --- | --- |
| `levels` | positive integer ≤ 50 or non-empty number array | `5` |
| `color` | color string | next palette color |
| `colors` | one color per level | `color` |
| `alphas` | one opacity per level | `alpha` |
| `linewidth` | number ≥ 0 or one value per level | `1.5` |
| `linestyle` | style or one style per level | `"solid"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"round"` |
| `linecaps` | one cap style per level | `linecap` |
| `linejoins` | one join style per level | `linejoin` |
| `alpha` | number in [0, 1] | `1` |
| `labels` | boolean | `false` |
| `label_fontsize` | number > 0 | `10` |
| `label_color` | color string | contour color |
| `label_format` | `string.format` pattern | tick formatting |
| `label_weight` | `"normal"` or `"bold"` | `"normal"` |
| `label_fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `label_halo_color` | color string | `#ffffff` |
| `labelalpha` | number in [0, 1] | `1` |
| `label_halo_width` | number ≥ 0 | `2.5` |
| `label_halo_alpha` | number in [0, 1] | `1` |
| `label_colors` | one color per level | `label_color` |
| `labelalphas` | one opacity per level | `labelalpha` |
| `label_halo_colors` | one color per level | `label_halo_color` |
| `label_halo_widths` | one width per level | `label_halo_width` |
| `label_halo_alphas` | one opacity per level | `label_halo_alpha` |
| `label_backgroundcolor` | color string | no background |
| `label_backgroundalpha` | number in [0, 1] | `1` |
| `label_backgroundpad` | number ≥ 0 | `2` |
| `label_backgroundedgecolor` | color string | no outline |
| `label_backgroundedgewidth` | number ≥ 0 | `0` |
| `label_backgroundedgealpha` | number in [0, 1] | `1` |
| `label_backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `label_backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `label_backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `label_backgroundcolors` | one background color per level | `label_backgroundcolor` |
| `label_backgroundalphas` | one opacity per level | `label_backgroundalpha` |
| `label_backgroundpads` | one padding per level | `label_backgroundpad` |
| `label_backgroundcorner` | number ≥ 0 | `2` |
| `label_backgroundcorners` | one corner radius per level | `label_backgroundcorner` |
| `label_backgroundedgecolors` | one outline color per level | `label_backgroundedgecolor` |
| `label_backgroundedgewidths` | one outline width per level | `label_backgroundedgewidth` |
| `label_backgroundedgealphas` | one outline opacity per level | `label_backgroundedgealpha` |
| `label_backgroundlinestyles` | one outline style per level | `label_backgroundlinestyle` |
| `label_backgroundlinejoins` | one outline join per level | `label_backgroundlinejoin` |
| `label_backgroundlinecaps` | one outline cap per level | `label_backgroundlinecap` |
| `label` | string | no legend entry |
| `vmin` / `vmax` | finite number | matrix minimum / maximum |
| `rmin` / `rmax` | number ≥ 0 / number > `rmin` | `0` / configured `rmax`, else `rows` |
| `theta_min` / `theta_max` | finite numbers, span ≤ `2*pi` | `0` / `2*pi` |
| `degrees` / `theta_unit` | boolean / `"radians"` or `"degrees"` | radians |

`labels = true` draws haloed level labels along the contour lines;
`label_fontsize`, `label_color`, `label_format`, `label_weight`,
`label_fontstyle`, `label_halo_color`, `labelalpha`, `label_halo_width`, and
`label_halo_alpha`
style and format them; their plural array forms apply one value per level.
`label_backgroundcolor`, `label_backgroundalpha`, `label_backgroundpad`,
`label_backgroundedgecolor`, and `label_backgroundedgewidth` add rotated
backing boxes behind polar contour labels; their plural forms
`label_backgroundcolors`, `label_backgroundalphas`, `label_backgroundpads`,
`label_backgroundedgecolors`, `label_backgroundedgewidths`,
`label_backgroundedgealphas`, `label_backgroundlinestyles`,
`label_backgroundlinejoins`, `label_backgroundlinecaps`, and
`label_backgroundcorners` apply one value per level. `colors`/`alphas` apply one value per contour level. Each
label is rotated to the local tangent (kept upright), pulled inside the circular
clip, and placed on the farthest segment that does not collide with earlier
labels, radial tick labels, or annotations. If every candidate would overlap,
that level is skipped rather than drawn unreadably. The SVG exposes
`data-level` and `data-angle` on each label. Contours extend the automatic
radial limit exactly like heatmaps; an explicit `polar_config.rmax` must cover
them. Labelled contours participate in `fig:legend()` (the legend planner also
avoids their labels) and scene export under `polar.contours`; each scene level
carries a `label` table with the preferred `text`, `theta`, `r`, `u`, `v`, and
upright `angle` when labels are enabled. Levels that exactly equal a matrix
sample are ambiguous in marching squares and can drop that degenerate branch;
use a level between sample values.

### `fig:polar_errorbar(theta, r, rerr, opts)`

Draw polar error bars. `rerr` is a non-negative radial error, either one number
for every point or an array matching `theta`. `thetaerr` optionally adds
angular errors in the same unit as `theta` (radians by default, degrees with
`degrees = true`/`theta_unit = "degrees"`); it also accepts a scalar or an array
and must be at most `2*pi`. Angular errors at or above `pi` render as a full
circle around the data point. `capsize = 0` suppresses the end caps.

| Option | Type | Default |
| --- | --- | --- |
| `rerr` | number ≥ 0 or array (required) | — |
| `thetaerr` | number ≥ 0 or array, ≤ `2*pi` radians | no angular error |
| `color` | color string | next palette color |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 | `1.5` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"round"` |
| `marker` | marker name, `true`, or `false` | `"circle"` |
| `markers` | one marker name per point | `marker` |
| `markersize` | number > 0 or per-point array | `4` |
| `markersizes` | one marker size per point | `markersize` |
| `markerfacecolor` | color string or per-point array | series color |
| `markerfacecolors` | one face color per point | `markerfacecolor` |
| `markeredgecolor` | color string or per-point array | no outline |
| `markeredgecolors` | one outline color per point | `markeredgecolor` |
| `markeredgewidth` | number ≥ 0 or per-point array | `1` |
| `markeredgewidths` | one outline width per point | `markeredgewidth` |
| `markeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `markeredgejoins` | per-point outline joins | `markeredgejoin` |
| `markeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `markeredgecaps` | per-point outline caps | `markeredgecap` |
| `markeredgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `markeredgelinestyles` | per-point outline styles | `markeredgelinestyle` |
| `markeredgealpha` | number in [0, 1] | `alpha` |
| `markeredgealphas` | per-point outline opacity | `markeredgealpha` |
| `markerfillalpha` | number in [0, 1] | `alpha` |
| `markerfillalphas` | per-point fill opacity | `markerfillalpha` |
| `markerangles` | per-point marker rotations, degrees | `0` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `linealpha` | number in [0, 1] | `alpha` |
| `alpha` | number in [0, 1] | `1` |
| `capsize` | number ≥ 0 or per-point array | `4` |
| `capsizes` | per-point cap sizes | `capsize` |
| `elinewidth` | number ≥ 0 or per-point array | `1` |
| `elinewidths` | per-point error stroke widths | `elinewidth` |
| `ecolor` | color string or per-point array | same as `color` |
| `ecolors` | per-point error stroke colors | `ecolor` |
| `elinestyles` | one stroke style per point | `elinestyle` |
| `errorcapstyles` | one cap style per point | `errorcapstyle` |
| `erroralphas` | one opacity per point | `erroralpha` |
| `caplinecolor` | color string or per-point array | error color |
| `caplinewidth` | number ≥ 0 or per-point array | error width |
| `caplinealpha` | number in [0, 1] or per-point array | error alpha |
| `caplinecapstyle` | `"round"`, `"butt"`, or `"square"` | error cap style |
| `caplinecapstyles` | per-point cap styles | `caplinecapstyle` |
| `caplinelestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `caplinelestyles` | per-point cap line styles | `caplinelestyle` |
| `elinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `elinestyles` | per-bar error line styles | `elinestyle` |
| `errorcapstyle` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `errorcapstyles` | per-bar error cap styles | `errorcapstyle` |
| `erroralpha` | number in [0, 1] | `1` |
The connecting line is drawn unless `linestyle = "none"`. `elinestyle`,
`errorcapstyle`, and `erroralpha` style only the error strokes/caps. Marker
outline/fill opacity and rotation are independently configurable per point. Per-point
`elinestyles`, `errorcapstyles`, and `erroralphas` override them;
`caplinecolor`/`caplinewidth` style caps independently from the error strokes;
`caplinealpha`/`caplinealphas`, `caplinecapstyle`/`caplinecapstyles`, and
`caplinelestyle`/`caplinelestyles` independently control cap opacity, linecap,
and dash.
`markerfacecolor`, `markeredgecolor`, and `markeredgewidth` accept one value
per point when given arrays. Automatic radial
limits include `abs(r) + rerr`, so error bars are never clipped by the default
frame. Explicit `rmax` values that do not cover the error extents raise an
error when rendered.

### `fig:polar_quiver(theta, r, u, v, opts)`

Draw one arrow per `(theta, r)` position. `u` is the component in the
direction of increasing data theta and `v` is the radial component pointing
outward; both are data-space components in the local orthonormal polar basis
and may be negative. The renderer rotates that pair into screen space using
the configured `theta_zero`/`theta_direction`, so clockwise axes flip the
tangential direction while radial arrows keep pointing outward. `theta`, `r`,
`u`, and `v` must be non-empty, finite arrays of equal length.

Arrow glyphs are sized in SVG user units rather than data units, so a vector
field remains readable when the radial limit changes. `scale` is the glyph
length in user units per unit of vector magnitude; omit it for an automatic
scale whose longest arrow is 18 user units. `normalize = true` draws every
non-zero vector at the same length (unit direction), which is useful for
direction fields. `pivot` chooses the data point within the glyph (`pivots` accepts one entry
per vector):
`"tail"` (default), `"middle"`, or `"tip"`.

| Option | Type | Default |
| --- | --- | --- |
| `u`, `v` | non-empty finite arrays matching `theta` | — (required) |
| `scale` | number > 0, SVG user units per magnitude | automatic (longest arrow 18 units) |
| `scales` | per-vector scale multipliers > 0 | `1` |
| `normalize` | boolean | `false` |
| `pivot` | `"tail"`, `"middle"`, or `"tip"` | `"tail"` |
| `pivots` | per-vector `"tail"`, `"middle"`, or `"tip"` | `pivot` |
| `max_arrows` | integer in [1, 4096] | `512` |
| `color` | color string or per-vector array | next palette color |
| `colors` | per-vector base colors | `color` |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 or per-vector array | `1.2` |
| `linewidths` | per-vector line widths | `linewidth` |
| `head` | number ≥ 0 or per-vector array, SVG user units | `5` |
| `heads` | per-vector head lengths | `head` |
| `headwidth` | number ≥ 0 or per-vector array, relative to `head` | `0.9` |
| `headwidths` | per-vector head widths | `headwidth` |
| `alpha` | number or per-vector array in [0, 1] | `1` |
| `alphas` | per-vector opacity in [0, 1] | `alpha` |
| `shaftcolor` | scalar shaft color | `color` |
| `headcolor` | scalar head fill | `color` |
| `headedgecolor` | scalar head outline | no outline |
| `shaftalpha` | scalar shaft opacity | `alpha` |
| `headalpha` | scalar head fill/outline opacity | `alpha` |
| `headalphas` | per-vector head opacity | `headalpha` |
| `shaftcolors` | per-vector shaft colors | `color` |
| `headcolors` | per-vector head fills | `color` |
| `headedgecolors` | per-vector head outlines | no outline |
| `headedgewidth` | number ≥ 0 or per-vector array | `1` |
| `headedgewidths` | per-vector head outline widths | `headedgewidth` |
| `headhatch` | shared hatch pattern for arrow heads | none |
| `headhatches` | per-vector head hatch patterns | `headhatch` |
| `shaftalphas` | per-vector shaft opacity | `alpha` |
| `headfillalpha` | number in [0, 1] | `alpha` |
| `headfillalphas` | per-vector head fill opacity | `headfillalpha` |
| `headedgealpha` | number in [0, 1] | `alpha` |
| `headedgealphas` | per-vector head outline opacity | `headedgealpha` |
| `capstyle` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `capstyles` | per-vector shaft cap styles | `capstyle` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `linestyles` | per-vector shaft line styles | `linestyle` |
| `headlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `headlinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `headlinestyles` | per-vector head outline styles | `headlinestyle` |
| `headlinejoins` | per-vector head line joins | `headlinejoin` |
| `degrees` / `theta_unit` | boolean / `"radians"` or `"degrees"` | radians |

Large fields are decimated deterministically: when the input has more vectors
than `max_arrows`, the renderer keeps indices 1, 1+stride, 1+2*stride, ... with
`stride = ceil(count / max_arrows)`, so at most `max_arrows` glyphs are drawn.
Zero-magnitude vectors have no direction and are skipped. The series group
reports `data-count`, `data-drawn`, `data-stride`, `data-max-arrows`,
`data-headwidth`, `data-scale`, `data-scale-mode` (`"auto"` or `"explicit"`),
`data-pivot`, and `data-normalize`; each `polar-quiver-arrow` group reports `data-index`,
`data-magnitude`, `data-theta`, `data-r`, and the screen-space `data-angle`.
Head and shaft opacity can vary independently from `alpha`; scalar
`shaftcolor`, `headcolor`, `headedgecolor`, `shaftalpha`, and `headalpha`
provide fallbacks for the per-vector arrays, and the same controls are
available on `polar_quiver`.
Arrows are clipped to the polar circle and drawn in series order above
heatmaps and contours. Labelled quivers participate in `fig:legend()` with an
arrow swatch and scene export under `polar.series` with `kind = "quiver"`.

### `fig:polar_streamplot(theta, r, u, v, opts)`

Integrate streamlines through a vector field sampled on a regular polar grid.
`theta` and `r` are strictly increasing coordinate arrays with at least two
values; `u` and `v` are `#r`-by-`#theta` matrices of the local
tangential/radial components at every grid node. `u` points toward increasing
data theta and `v` points outward, and the `theta_zero`/`theta_direction`
configuration rotates the field with the axes. `theta` may be supplied in
degrees with `degrees = true` or `theta_unit = "degrees"`.

The field is bilinearly interpolated and integrated in the physical plane with
fixed-step fourth-order Runge-Kutta, so one `step` is isotropic even when the
angular and radial grid spacings differ. A theta grid spanning one full turn
(within `1e-9` of `2*pi`) is periodic and wraps across `theta = 0`; a partial
sector stops a line at its theta edges. A line also stops at the radial grid
bounds, at a zero-magnitude sample, after `max_steps` in either direction, or
when a closed orbit returns to its seed. Seeding is deterministic: a staggered
grid scaled by `density`, with coarse occupancy bins that suppress lines which
would retrace earlier coverage.

| Option | Type | Default |
| --- | --- | --- |
| `density` | number in [0.1, 10] | `1` |
| `step` | number > 0, data-radius units | automatic: radial span / 25 |
| `max_steps` | integer in [10, 5000] | `300` |
| `max_lines` | integer in [1, 512] | `64` |
| `max_points` | integer in [100, 200000] | `8000` |
| `arrows` | boolean | `true` |
| `arrow_fraction` | number in [0.05, 0.95], fraction of arc length | `0.5` |
| `head` | number ≥ 0, SVG user units | `6` |
| `arrowcolor` | color string | series color |
| `arrowalpha` | number in [0, 1] | `alpha` |
| `headwidth` | number ≥ 0, relative to `head` | `0.45` |
| `headedgecolor` | color string | no outline |
| `headedgewidth` | number ≥ 0 | `1` |
| `headedgewidths` | per-vector head outline widths | `headedgewidth` |
| `headhatch` | shared hatch pattern for arrow heads | none |
| `headhatches` | per-vector head hatch patterns | `headhatch` |
| `headlinejoin` | `"miter"`, `"round"`, or `"bevel"` for arrowheads | `"miter"` |
| `headedgealpha` | number in [0, 1] | `arrowalpha` |
| `headlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `color` | color string | next palette color |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 | `1.5` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `linealpha` | number in [0, 1] | `alpha` |
| `alpha` | number in [0, 1] | `1` |
| `degrees` / `theta_unit` | boolean / `"radians"` or `"degrees"` | radians |

Arrow color, opacity, width, and outline are independently styled with
`arrowcolor`, `arrowalpha`, `headwidth`, `headedgecolor`, `headedgewidth`,
`headedgealpha`, and `headlinestyle`; `linealpha` fades streamline paths
independently from arrow fill/outline.
Each line carries one directional arrow, anchored at `arrow_fraction` of the
line's integrated arc length rather than at a point index, so uneven spacing
and trimmed tails cannot pull it away from the requested position. Arrows are
omitted when `arrows = false` or `head = 0`.

The series group reports `data-cols`, `data-rows`, `data-lines`,
`data-points`, `data-arrow-count`, `data-clipped-arrow-count`,
`data-step`, `data-step-mode` (`"auto"` or `"explicit"`), `data-density`,
`data-max-steps`, `data-max-lines`, `data-max-points`, `data-arrows`,
`data-head`, `data-linestyle`, `data-arrow-fraction`, `data-closed-lines`,
`data-arc-length-unit` (`"data_radius_units"`), `data-clip`
(`"polar-circle"`), `data-periodic`, and `data-truncated`. Each
`polar-streamline` group reports `data-index`, `data-points`, `data-arrows`,
`data-clipped-arrows`, `data-closed`, `data-seed-theta`, `data-seed-r`, and
`data-arc-length`; its path uses `polar-streamline-path` (with
`stroke-dasharray` for dashed/dotted styles) and each arrow is a
`polar-stream-arrow` polygon with `data-index` (the 1-based point index used
as its anchor), `data-fraction` (the anchor's arc length divided by the line
length), `data-angle`, `data-theta`, `data-r`, and `data-clipped`. Streamlines
are clipped to the polar circle and draw in series order above heatmaps,
contours, and other series. Arrow triangles are built in screen space, so a
large `head` or a late `arrow_fraction` can push a vertex past the frame
circle; that vertex is projected back onto the circle, which keeps the SVG
polygon itself inside the frame and sets the corresponding clipping metadata.
Labelled streamplots participate in `fig:legend()` with a curved swatch that
follows the configured line style.
Scene export under `polar.series` uses `kind = "streamplot"`, `cols`/`rows`,
copied `u`/`v` matrices, the `theta`/`r` grid coordinates,
`components = "tangential_radial"`, `periodic`, requested and resolved step
metadata, density/caps, `arrow_fraction`, `arrow_count`,
`clipped_arrow_count`, `closed_line_count`, `clip = "polar_circle"`, and
`arc_length_unit`; its `lines` array carries `theta`, `r`, `points`, `closed`,
`seed_theta`, `seed_r`, `arc_length`, `arrow_count`, `clipped_arrows`, and
`arrows`, where every arrow exports `index`, `fraction`, `theta`, `r`,
`angle`, and `clipped`. Clipping flags follow the rendered luaplotlib frame,
so a backend that chooses a different frame layout may recompute them. Exported
line theta values are continuous and may exceed the grid range by whole turns
for periodic fields.

### `fig:polar_annotate(text, theta, r, opts)` / `fig:annotate(text, theta, r, opts)`

Add a text annotation at a polar `(theta, r)` position. In a polar figure the
regular `fig:annotate` method dispatches to `polar_annotate`, so the Cartesian
annotation examples work unchanged. Options match Cartesian annotations:
`xytext = { theta, r }` places the text at another polar coordinate,
`align`/`color`/`fontsize`/`fontweight` style the text, and `arrow = true` or an arrow
options table draws a leader line from the text to the target. `degrees` and
`theta_unit` apply to the target angle and to `xytext[1]`. Annotation target
radii extend the automatic radial limit, so an arrow always points at a target
inside the frame. With an explicit `polar_config.rmax`, a target outside that
limit raises an error instead of drawing outside the axes; `xytext` positions
do not extend the limit. Polar annotation text is not clipped to the circle,
so labels may extend into the canvas margins, but the renderer shifts a text
box that would leave the canvas back inside the viewport (and the leader arrow
follows the shifted text). The annotation layer carries
`data-clip="canvas"`, and each annotation group reports `data-theta`, `data-r`,
and `data-clamped`.

### `fig:polar_config(opts)`

Configure a polar figure before or after adding series. It returns the figure
for chaining.

| Option | Type | Default | Meaning |
| --- | --- | --- | --- |
| `theta_zero` | `"E"`, `"N"`, `"W"`, `"S"`, or number | `"E"` | Display location of theta=0; a number is a display offset in radians |
| `theta_direction` | `"counterclockwise"`, `"ccw"`, `"clockwise"`, or `"cw"` | `"counterclockwise"` | Direction of increasing theta |
| `rmax` | number > 0 | automatic | Explicit radial limit; series, error-bar extents, annotation targets, heatmaps, and `rgrids` above it raise an error when rendered |
| `thetagrids` | non-empty array of numbers | 0, 45, ..., 315 | Angular grid positions in **degrees of the data theta coordinate** |
| `thetagrid_labels` | array of strings | `"0°"`, `"45°"`, ... | Labels matching `thetagrids` |
| `rgrids` | non-empty array of positive numbers | automatic | Explicit radial grid circles |
| `rgrid_labels` | array of strings | formatted values | Labels matching `rgrids` |

`thetagrid_labels` requires `thetagrids` and `rgrid_labels` requires `rgrids`;
the label array must match the corresponding grid length. `theta_zero` rotates
the display without changing the theta data or the degree labels. A figure
cannot switch between Cartesian and polar mode, so `polar_config` rejects a
figure that already has Cartesian series or annotations.

### `fig:barh(labels_or_y, values, opts)`

Horizontal bars for a single numeric series. Category labels are placed on the
y axis; `bar_colors` (or its `colors` alias), `edgecolors` (one outline color
per bar), `show_values`, `valueoffset`/`valueoffsets`,
`valuesizes`/`valueweights`/`valuealpha`/`valuealphas`,
`linewidth` and `height`/`heights` (one value per bar), `left`/`lefts` (one
origin per bar), and
`align = "center" | "edge"` behave like `bar`. `xerr` adds horizontal error
bars using the same symmetric/asymmetric forms as `errorbar`; `ecolor`,
`elinewidth`, and `capsize` accept one value per bar, and `errorevery` decimates
the drawn errors. `erroralpha` accepts one value per bar, `elinestyle` styles
the main error stroke, and `errorcapstyle` styles the caps. With `align = "edge"` the lower edge of each horizontal bar is
anchored at its y coordinate instead of its center. The series exposes `data-align`, `data-left`, and `data-xerr`; scenes export
`lefts`, `align`, `xerr_lower`, `xerr_upper`, `ecolors`, `elinewidths`,
`capsizes`, `erroralphas`, `errorevery`, `elinestyle`, and `errorcapstyle`.
Per-bar `hatches`, `linestyle`/`linestyles`, `linejoin`/`linejoins`,
`linecap`/`linecaps`, `linewidth`/`linewidths`, `corner`/`corners`,
`linealpha`/`linealphas`, `alphas`, `edgealpha`,
`edgealphas`, `elinestyles`,
`errorcapstyles`, and `valuecolors` mirror the `bar` options and are exported
through the series style.

### `fig:errorbar(x, y, yerr[, xerr][, opts])`

Draw a connected line and markers with vertical error bars, plus optional
horizontal error bars. Errors may be symmetric or independent on the lower and
upper sides.

| Option | Type | Default |
| --- | --- | --- |
| `color` | color string or array of color strings | next palette color |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 | `1.5` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, `"none"` | `"solid"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"round"` |
| `marker` | marker name, `true`, or `false` | `"circle"` |
| `markers` | one marker name per point | `marker` |
| `markersize` | number > 0 or per-point array | `4` |
| `markersizes` | one marker size per point | `markersize` |
| `markerfacecolor` | color string | series color |
| `markeredgecolor` | color string | no outline |
| `markeredgecolors` | one outline color per point | `markeredgecolor` |
| `markeredgewidth` | number ≥ 0 or per-point array | `1` when an outline is present |
| `markeredgewidths` | one outline width per point | `markeredgewidth` |
| `markeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `markeredgejoins` | per-point outline joins | `markeredgejoin` |
| `markeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `markeredgecaps` | per-point outline caps | `markeredgecap` |
| `markeredgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `markeredgelinestyles` | per-point outline styles | `markeredgelinestyle` |
| `markeredgealpha` | number in [0, 1] | `alpha` |
| `markeredgealphas` | per-point outline opacity | `markeredgealpha` |
| `markerfillalpha` | number in [0, 1] | `alpha` |
| `markerfillalphas` | per-point fill opacity | `markerfillalpha` |
| `markerangles` | per-point marker rotations, degrees | `0` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `linealpha` | number in [0, 1] | `alpha` |
| `alpha` | number in [0, 1] | `1` |
| `capsize` | number ≥ 0 or per-point array, in SVG user units | `4` |
| `capsizes` | per-point cap sizes | `capsize` |
| `elinewidth` | number ≥ 0 or per-point array | `1` |
| `elinewidths` | per-point error stroke widths | `elinewidth` |
| `ecolor` | color string or per-point array | same as `color` |
| `ecolors` | per-point error stroke colors | `ecolor` |
| `caplinecolor` | color string or per-point array | error color |
| `caplinewidth` | number ≥ 0 or per-point array | error width |
| `caplinealpha` | number in [0, 1] or per-point array | error alpha |
| `caplinecapstyle` | `"round"`, `"butt"`, or `"square"` | error cap style |
| `caplinecapstyles` | per-point cap styles | `caplinecapstyle` |
| `caplinelestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `caplinelestyles` | per-point cap line styles | `caplinelestyle` |

`yerr` is required; `xerr` is optional. Each accepts one of three forms:

- a single non-negative number applied to every point;
- a flat array with one non-negative value per point (symmetric);
- an asymmetric table, either `{ lower = ..., upper = ... }` or
  `{ lower_sequence, upper_sequence }`, where each side is a scalar or an array
  of one non-negative value per point.

```lua
fig:errorbar({ 1, 2, 3 }, { 10, 12, 11 }, {
  lower = { 0.5, 0.8, 0.6 },
  upper = { 1.2, 1.5, 1.0 },
})
```

Asymmetric groups add `data-yerr-mode="asymmetric"` and/or
`data-xerr-mode="asymmetric"`. The scene export exposes `yerr_lower`/
`yerr_upper` and `xerr_lower`/`xerr_upper`; the legacy `yerr`/`xerr` arrays
track the upper side for compatibility, and `yerr_asymmetric`/
`xerr_asymmetric` are set when the input was asymmetric. The four-argument form
`errorbar(x, y, yerr, opts)` is accepted when the fourth argument is an options
table; an asymmetric `xerr` table in that position is treated as error data.
Errorbar markers accept the same `markerfacecolor`/`markerfacecolors`,
`markeredgecolor`/`markeredgecolors`, `markeredgewidth`/`markeredgewidths`,
`markeredgejoin`, `markeredgejoins`, `markeredgecap`,
`markeredgecaps`, `markeredgelinestyle`, and `markeredgelinestyles` options as
line markers. Marker outline/fill opacity and
rotation are independently configurable per point. `errorevery = n` keeps every line
vertex and marker but draws error bars only at
the first point and every nth point after it. The group exposes
`data-errorevery`, `data-error-points`, and limit flags; scenes export
`errorevery` plus the four limit arrays. `ecolor`, `markersize`,
`elinewidth`, `markerfacecolor`, and `markeredgecolor` may contain one value
per point. `elinestyle`/`errorcapstyle` style error strokes and caps, and
`erroralpha` fades them independently from marker `alpha`. Per-point arrays
`elinestyles`, `errorcapstyles`, and `erroralphas` override those scalars;
`caplinecolor`/`caplinewidth` style caps independently from the error strokes;
`caplinealpha`/`caplinealphas`, `caplinecapstyle`/`caplinecapstyles`, and
`caplinelestyle`/`caplinelestyles` independently control cap opacity, linecap,
and dash. `lolims`/`uplims`
replace vertical caps with down/up arrowheads; `xlolims`/`xuplims` replace horizontal caps with
left/right arrowheads. Automatic limits cover the drawn error extents plus
every point position.

### `fig:scatter(x, y, opts)`

Draw one marker per point. `marker` selects circle (default), square,
triangle, diamond, cross, or x, or a table with one marker name per point.

| Option | Type | Default |
| --- | --- | --- |
| `color` | color string | next palette color |
| `colors` | one fill color per point | `color` |
| `markerfacecolor` / `markerfacecolors` | aliases for `color` / `colors` | — |
| `markeredgecolor` / `markeredgecolors` | aliases for `edgecolor` / `edgecolors` | — |
| `markeredgewidth` / `markeredgewidths` | aliases for `linewidth` / `linewidths` | — |
| `edgewidth` / `edgewidths` | aliases for `linewidth` / `linewidths` | — |
| `label` | string | no legend entry |
| `marker` | marker name, or array of marker names | `"circle"` |
| `markers` | one marker name per point | `marker` |
| `markerangle` | number or one angle per point, degrees | `0` |
| `markerangles` | one angle per point, degrees | `markerangle` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `size` | number > 0 or array of numbers | `4` |
| `sizes` | one marker radius per point | `size` |
| `markersize` | number > 0 | alias/precedence after `size` |
| `markersizes` | one marker radius per point | `markersize` |
| `s` | number > 0 | additional size alias |
| `alpha` | number or per-point array in [0, 1] | `1` |
| `alphas` | one opacity per point in [0, 1] | `alpha` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | one hatch pattern per point | `hatch` |
| `fillalpha` | number in [0, 1] | `alpha` |
| `fillalphas` | one fill opacity per point | `fillalpha` |
| `edgealpha` | number in [0, 1] | `alpha` |
| `edgealphas` | one outline opacity per point | `edgealpha` |
| `edgecolor` | color string or per-point color array | no outline |
| `edgecolors` | one outline color per point | `edgecolor` |
| `edgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `edgejoins` | one outline join per point | `edgejoin` |
| `edgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `edgecaps` | one outline cap per point | `edgecap` |
| `edgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `edgelinestyles` | one outline style per point | `edgelinestyle` |
| `linewidth` | number ≥ 0 or per-point array | `1` when an outline is present |
| `linewidths` | one outline width per point | `linewidth` |
| `c` | numeric array matching the points | unset |
| `vmin` / `vmax` | finite numbers with `vmax > vmin` | `c` minimum / maximum |
| `colorbar` | boolean | `true` when `c` is set |
| `colorbar_label` | string | no title |
| `colorbar_ticks` | integer in [2, 10] | `3` |
| `colorbar_tick_values` | non-empty numeric table | uniform ticks |

`size`/`markersize`/`s` are a circle **radius in SVG user units**, not
matplotlib's area-in-points-squared convention. Arrays must match the number
of points. `marker` may be one marker name or a table with one marker per
point; marker tables must match the point count and are exported in scenes.
`color` may also be an array of fill colors. The last listed size aliases are
only used when the earlier ones are absent.

When `c` is supplied, every numeric value is mapped through the shared heat
palette (`colors.heat`) using `vmin`/`vmax`, and a vertical scatter colorbar is
drawn by default. `c` may contain negative values; a degenerate automatic
range is padded by 0.5 on each side. `c` and `color` are mutually exclusive,
and `vmin`, `vmax`, `colorbar`, or colorbar text/tick options require `c`.
The scatter group exposes `data-color-values="true"`, `data-vmin`, and
`data-vmax`; the colorbar uses class `colorbar scatter-colorbar` and carries
the usual `data-value`/`data-fraction` tick metadata. `to_scene()` exports
`c`/`color_values`, the resolved limits, and the colorbar settings in addition
to the mapped `colors` array.

### `fig:quiver(x, y, u, v, opts)`

Draw one vector glyph per point. `u` and `v` are the components in data
coordinates; the renderer projects them through the current x/y transforms so
the arrows stay legible on linear and log axes. `pivots` may provide one
`"tail"`/`"middle"`/`"tip"` anchor per vector.

| Option | Type | Default |
| --- | --- | --- |
| `color` | color string or per-vector array | next palette color |
| `colors` | per-vector base colors | `color` |
| `label` | string | no legend entry |
| `linewidth` | number ≥ 0 or per-vector array | `1.2` |
| `linewidths` | per-vector line widths | `linewidth` |
| `head` | number ≥ 0 or per-vector array (SVG user units) | `6` |
| `heads` | per-vector head lengths | `head` |
| `headwidth` | number ≥ 0 or per-vector array, relative to `head` | `0.9` |
| `headwidths` | per-vector head widths | `headwidth` |
| `scale` | positive number | automatic |
| `scales` | per-vector scale multipliers > 0 | `1` |
| `pivot` | `"tail"`, `"middle"`, or `"tip"` | `"tail"` |
| `pivots` | per-vector `"tail"`, `"middle"`, or `"tip"` | `pivot` |
| `max_arrows` | integer in [1, 4096] | `512` |
| `normalize` | boolean | `false` |
| `angles` | `"xy"` or `"uv"` | `"xy"` |
| `alpha` | number or per-vector array in [0, 1] | `1` |
| `alphas` | per-vector opacity in [0, 1] | `alpha` |
| `headalpha` | scalar head fill/outline opacity | `alpha` |
| `headalphas` | per-vector head opacity | `headalpha` |
| `capstyle` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `capstyles` | per-vector shaft cap styles | `capstyle` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `linestyles` | per-vector shaft line styles | `linestyle` |
| `headlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `headlinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `headlinestyles` | per-vector head outline styles | `headlinestyle` |
| `headlinejoins` | per-vector head line joins | `headlinejoin` |

With `scale` omitted, the largest glyph is automatically drawn 18 SVG units
long. An explicit `scale` multiplies the screen-space displacement produced by
the unit components. `angles = "xy"` projects components through the data
transforms; `angles = "uv"` treats `u`/`v` as screen-space components instead,
so anisotropic axes do not skew the arrow directions. `normalize = true` gives
every nonzero vector a unit direction before scaling. Zero-magnitude vectors
are skipped. When the input
is larger than `max_arrows`, indices are decimated deterministically with
`stride = ceil(count / max_arrows)`.

The series group exposes `data-count`, `data-drawn`, `data-stride`,
`data-max-arrows`, `data-scale`, `data-scale-mode`, `data-pivot`,
`data-normalize`, `data-headwidth`, and `data-angles`. Per-vector line widths
are exported as `style.linewidths`. Per-vector `color` arrays are exported as
`style.colors`. Scenes export `angles`. Each `quiver-arrow` group carries `data-index`,
`data-magnitude`, `data-x`, `data-y`, and `data-angle`, with `quiver-shaft`
and `quiver-head` children. Labelled quivers join the regular legend with an
arrow swatch. `to_scene()` exports the component arrays, scale mode, pivot,
decimation stride, and drawn count.

### `fig:hist(values, opts)`

Draw a histogram as adjacent filled rectangles.

| Option | Type | Default |
| --- | --- | --- |
| `bins` | integer in [1, 1000] or increasing edge table | `10` |
| `range` | `{ min, max }` with `min < max` | data min/max |
| `orientation` | `"vertical"` or `"horizontal"` | `"vertical"` |
| `histtype` | `"bar"`, `"step"`, or `"stepfilled"` | `"bar"` |
| `rwidth` | relative bar width in (0, 1] | `1` |
| `rwidths` | one relative bar width per bin | `rwidth` |
| `linewidth` | number or one value per bin for bar outlines | `1` (`1.5` for step) |
| `linewidths` | one outline width per bin | `linewidth` |
| `hatch` | shared hatch pattern string | no hatch |
| `hatches` | one pattern, `"none"`, or `false` per bin | `hatch` |
| `show_values` | boolean, label non-empty bar bins | `false` |
| `valuecolor` | color string | `#222222` |
| `valuecolors` | one label color per bin | `valuecolor` |
| `valuesize` | number > 0 | `10` |
| `valuesizes` | one label size per bin | `valuesize` |
| `valueweight` | `"normal"` or `"bold"` | `"normal"` |
| `valueweights` | one label weight per bin | `valueweight` |
| `valueoffset` | number ≥ 0, SVG user units | `4` |
| `valueoffsets` | one label offset per bin | `valueoffset` |
| `valueformat` | `string.format` pattern or function | tick formatting |
| `valuerotation` | number, degrees | `0` |
| `valuebackgroundcolor` | color string | no background |
| `valuebackgroundalpha` | number in [0, 1] | `0.85` |
| `valuebackgroundpad` | number ≥ 0 | `3` |
| `valuebackgroundcorner` | number ≥ 0 | `3` |
| `valuerotations` | one rotation per bin | `valuerotation` |
| `valuebackgroundcolors` | one color per bin | `valuebackgroundcolor` |
| `valuebackgroundalphas` | one opacity per bin | `valuebackgroundalpha` |
| `valuebackgroundpads` | one padding per bin | `valuebackgroundpad` |
| `valuebackgroundcorners` | one corner radius per bin | `valuebackgroundcorner` |
| `valuebackgroundedgecolor` | color string | no outline |
| `valuebackgroundedgewidth` | number ≥ 0 | `1` |
| `valuebackgroundedgealpha` | number in [0, 1] | `1` |
| `valuebackgroundedgecolors` | one outline color per bin | `valuebackgroundedgecolor` |
| `valuebackgroundedgewidths` | one outline width per bin | `valuebackgroundedgewidth` |
| `valuebackgroundedgealphas` | one outline opacity per bin | `valuebackgroundedgealpha` |
| `valuebackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `valuebackgroundlinestyles` | one outline style per bin | `valuebackgroundlinestyle` |
| `valuebackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `valuebackgroundlinejoins` | one outline join per bin | `valuebackgroundlinejoin` |
| `valuebackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `valuebackgroundlinecaps` | one outline cap per bin | `valuebackgroundlinecap` |
| `valuehalocolor` | color string | no halo |
| `valuehalowidth` | number ≥ 0 | `2.5` |
| `valuehaloalpha` | number in [0, 1] | `1` |
| `valuehalocolors` | one halo color per bin | `valuehalocolor` |
| `valuehalowidths` | one halo width per bin | `valuehalowidth` |
| `valuehaloalphas` | one halo opacity per bin | `valuehaloalpha` |
| `color` | color string | next palette color |
| `colors` | one fill color per bin | `color` |
| `linestyle` | scalar outline/step style fallback | `"solid"` |
| `linestyles` | one edge style per bin | `linestyle` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linejoins` | one outline join per bin | `linejoin` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linecaps` | one outline cap per bin | `linecap` |
| `corner` | number ≥ 0 | `0` |
| `corners` | one corner radius per bin | `corner` |
| `linealpha` | number in [0, 1] | `edgealpha` |
| `linealphas` | one outline opacity per bin | `linealpha` |
| `label` | string | no legend entry |
| `alpha` | number or one value per bin in [0, 1] | `1` |
| `alphas` | one fill opacity per bin | `alpha` |
| `edgealpha` | number in [0, 1] | fill opacity |
| `edgealphas` | one outline opacity per bin in [0, 1] | `edgealpha` or fill opacity |
| `edgecolor` | color string | `#ffffff` |
| `edgecolors` | one outline color per bin | `edgecolor` |
| `density` | boolean | `false` |
| `cumulative` | boolean | `false` |

`bins` may be an explicit increasing edge list with at least two entries; the
bin count is derived and `range` cannot also be supplied. `density` divides
each bin by its own width for non-uniform edges. `cumulative`
accumulates counts or density left-to-right. `orientation = "horizontal"` keeps
the same bin edges and counts but draws each bin along x from the zero count
baseline, with the data value on y. Horizontal groups carry
`data-orientation="horizontal"`, and the scene exports `orientation` with the
axis ranges swapped accordingly.

`edgecolors`, array `linewidth`, `colors`, `hatches`, `linestyles`, array
`alpha`, and `edgealphas` supply one value per bin and require
`histtype = "bar"`. `show_values` labels non-empty bar bins; it is rejected for
step histograms. Value labels accept rotation and background boxes through the
`valuebackground*` options; the plural forms apply one value per bin. Value
labels also accept `valuehalocolor`/`valuehalowidth`/`valuehaloalpha` and
per-bin `valuehalocolors`/`valuehalowidths` halos; value-label boxes also
accept outlines through `valuebackgroundedgecolor`,
`valuebackgroundedgewidth`, `valuebackgroundedgealpha`, and per-bin
`valuebackgroundedgecolors`/`valuebackgroundedgewidths`. Scenes export `show_values`, `valuecolor`, `valuesize`,
`valueweight`, and `valueformat`. `hatches` entries may be `false` or `"none"` to disable the
pattern for that bin.
`histtype = "bar"` is the existing adjacent-rectangle rendering. `"step"`
draws a single stepped outline (`hist-step`) through every bin edge, including
empty bins, and closes to the zero baseline at both ends. `"stepfilled"` draws
the same staircase as one filled polygon (`hist-step-filled`) using `color` as
its fill and `edgecolor` (or the series color) as its stroke. Both outlines
respect `orientation`, `density`, `cumulative`, `alpha`, and the automatic
count range. `linewidth` sets the outline stroke for all three styles and is
exported through the series style; `to_scene()` also exports `histtype`
alongside the edges/counts. `hatch` fills `bar` and `stepfilled` histograms with
one of the shared patterns; stepped outlines have no fill and reject `hatch`.
The resolved hatch is exported through the series style.

If all values are equal, the default range is padded around that value. Values
outside an explicit `range` are ignored. Counts are integers, and the automatic
count axis includes zero. Empty bins are not emitted as rectangles.

### `fig:hist2d(x, y, opts)`

Count paired samples into a rectangular x/y grid and color non-empty cells with
the shared heat palette.

| Option | Type | Default |
| --- | --- | --- |
| `bins` | count, `{ nx, ny }`, or explicit edge tables | `10` |
| `range` | `{ xmin, xmax, ymin, ymax }` with ordered limits | data min/max |
| `density` | boolean | `false` |
| `vmin` / `vmax` | finite numbers with `vmax > vmin` | value range |
| `color_norm` / `norm` | `"linear"` or `"log"` | `"linear"` |
| `colorbar` | boolean | `true` |
| `colorbar_label` | string | no title |
| `colorbar_ticks` | integer in [2, 10] | `3` |
| `colorbar_tick_values` | non-empty numeric table | uniform ticks |
| `edgecolor` | color string | `#ffffff` |
| `edgealpha` | number in [0, 1] | `1` |
| `linealpha` | number in [0, 1] | `edgealpha` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linewidth` | number ≥ 0 | `0.5` |
| `linewidths` | `bins_y x bins_x` matrix, widths ≥ 0 | `linewidth` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | `bins_y x bins_x` matrix of hatch patterns | `hatch` |
| `corner` | number ≥ 0, cell corner radius | `0` |
| `corners` | `bins_y x bins_x` matrix of corner radii ≥ 0 | `corner` |
| `linestyles` | `bins_y x bins_x` matrix of `"solid"`, `"dashed"`, or `"dotted"` | `linestyle` |
| `edgecolors` | `bins_y x bins_x` matrix of colors | `edgecolor` |
| `edgealphas` | `bins_y x bins_x` matrix in [0, 1] | `edgealpha` |
| `show_empty` | boolean | `false` |
| `color`, `label`, `alpha` | normal series style | palette/`1` |

`bins = { nx, ny }` controls the x and y cell counts independently. Either
entry may instead be an increasing edge table, so `{ x_edges, y_edges }` and
`{ x_edges, ny }` are accepted; explicit edges cannot be combined with
`range`. An explicit
`range` clips samples outside the rectangle and fixes the cell edges; the
default range uses the sample extrema, padded when an axis is degenerate.
`density = true` divides each cell count by the in-range sample count and that
cell's actual area. `color_norm = "log"` colors by `log(1 + value)` while vmin/vmax and
colorbar labels remain counts; log color norm requires `vmin >= 0`. Empty bins are omitted from the SVG and scene cell lists by default;
`show_empty = true` emits every cell in the grid with count/value zero so the
full rectangular field is visible. Grid edges and bin counts are always
preserved. `colorbar_ticks` and
`colorbar_tick_values` are mutually exclusive.

The series group exposes `data-points`, `data-inside`, `data-bins-x`,
`data-bins-y`, `data-explicit-bins`, `data-norm` (`count` or `density`),
`data-color-norm`, `data-show-empty`, `data-vmin`, and `data-vmax`.
Each `hist2d-cell` rectangle carries `data-row`, `data-col`, `data-count`,
`data-value`, and its source cell bounds. The colorbar group
(`colorbar hist2d-colorbar`) reports the same norm and value range. Scene export
includes the input arrays, edges, cells, counts, values, density flag, limits,
and colorbar settings plus `explicit_edges`, `color_norm`, `color_vmin`, and
`color_vmax`.

### `fig:hexbin(x, y, opts)`

Aggregate paired samples into regular pointy-top hexagons and color each cell
by its point count.

| Option | Type | Default |
| --- | --- | --- |
| `gridsize` | integer in [2, 200] | `20` |
| `mincnt` | integer ≥ 1 | `1` |
| `vmin` / `vmax` | finite numbers with `vmax > vmin` | count range |
| `norm` / `color_norm` | `"linear"` or `"log"` | `"linear"` |
| `colorbar` | boolean | `true` |
| `colorbar_label` | string | no title |
| `colorbar_ticks` | integer in [2, 10] | `3` |
| `colorbar_tick_values` | non-empty numeric table | uniform ticks |
| `edgecolor` | color string | `#ffffff` |
| `edgealpha` | number in [0, 1] | `1` |
| `linealpha` | number in [0, 1] | `edgealpha` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linewidth` | number ≥ 0 | `0.5` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `color`, `label`, `alpha` | normal series style | palette/`1` |

`gridsize` is the number of hexagons across the x span; the row count is
derived from the y span so cells stay regular in data coordinates. Cells with
fewer than `mincnt` points are omitted. Counts use the shared heat palette.
`norm = "log"` colors by `log(1 + count)` while vmin/vmax and colorbar labels
remain counts; log norm requires `vmin >= 0`. `colorbar_ticks` and
`colorbar_tick_values` are mutually exclusive.

The series group exposes `data-bins`, `data-points`, `data-gridsize`,
`data-mincnt`, `data-norm`, `data-vmin`, and `data-vmax`. Each `hexbin-cell` polygon carries
`data-row`, `data-col`, `data-count`, `data-x`, and `data-y`. A labeled
colorbar group (`colorbar hexbin-colorbar`) reports its value range, tick
count/source, geometry, and per-tick `data-value`/`data-fraction`. Scene export
includes the point arrays, filtered cells, counts, limits, `norm`,
`color_vmin`/`color_vmax`, and colorbar settings.

### `fig:eventplot(positions[, opts])`

Draw event ticks. `positions` is one list of values or a list of rows; each row
becomes one lane, and rows are offset at `1, 2, 3, ...` by default.

| Option | Type | Default |
| --- | --- | --- |
| `orientation` | `"vertical"` or `"horizontal"` | `"vertical"` |
| `lineoffsets` | number or array, one offset per row | row index |
| `linelengths` | positive number or array, one length per row | `0.8` |
| `colors` | array with one color per row | series `color` |
| `eventcolors` | array with one color per event | row colors |
| `eventlengths` | one positive length per event | row length |
| `eventoffsets` | one offset per event | row offset |
| `eventlinewidths` | one non-negative width per event | row width |
| `eventlinestyles` | one style per event | row style |
| `eventalphas` | one opacity per event in [0, 1] | row opacity |
| `eventcapstyles` | one cap style per event | row/scalar capstyle |
| `capstyle` | `"round"`, `"butt"`, or `"square"` or one per row | `"butt"` |
| `capstyles` | one row cap style per row | `capstyle` |
| `labels` | array with one axis label per row | no labels |
| `linestyle` | style string or one per row | `"solid"` |
| `linestyles` | one row line style per row | `linestyle` |
| `linewidth` | number ≥ 0 or one value per row | `2` |
| `linewidths` | one row line width per row | `linewidth` |
| `alpha` | number or one value per row in [0, 1] | `1` |
| `alphas` | one row opacity per row | `alpha` |
| `color`, `label` | normal series style | palette |

In the default vertical orientation each value is an x coordinate and the mark
is a vertical line centered on its row's offset. With `orientation =
"horizontal"` each value is a y coordinate and the mark is a horizontal line
centered on its row's x offset. `lineoffsets` place the lane centers and
`linelengths` set each lane's span in data units. `colors` gives one stroke
color per row and cannot be combined with `color`; `eventcolors` overrides row
colors with one entry per event across all rows. `linewidth`, `linestyle`, and
`alpha` accept one value per row; `"none"` hides that row. Offsets and
lengths participate in automatic ranging, and a row's length may differ from
its neighbors'. Setting `linestyle = "none"` hides event marks while keeping
the lane group and axis labels. `to_scene()` exports `orientation`, `rows`,
`lineoffsets`, `linelengths`, `colors` when row colors were supplied,
`eventcolors` when per-event colors were supplied, and `labels` when lane
labels were supplied. The `eventlengths`, `eventoffsets`, `eventlinewidths`,
`eventlinestyles`, and `eventalphas` arrays apply one value per event in
row-major order and override the corresponding row values; they are exported
by scenes and participate in automatic ranging.

### `fig:ecdf(values[, opts])`

Draw the empirical CDF as a post-step curve over the sorted values. Accepts the
usual step styling options plus `complementary = true`, which plots
`1 - F_n(x)` (the exceedance curve) instead of `F_n(x)`. ECDF step groups expose
`data-ecdf="true"` and, for complementary curves, `data-complementary="true"`;
scenes export `ecdf` and `complementary` on the step series.

| Option | Type | Default |
| --- | --- | --- |
| `marker` | marker name, `true`, or `false` | no markers |
| `markersize` | number > 0 or per-point array | `4` |
| `markersizes` | one size per point | `markersize` |
| `markerfacecolor` | color string or per-point array | curve color |
| `markerfacecolors` | one face color per point | `markerfacecolor` |
| `markeredgecolor` | color string or per-point array | no outline |
| `markeredgecolors` | one outline color per point | `markeredgecolor` |
| `markeredgewidth` | number ≥ 0 or per-point array | `1` when an outline is present |
| `markeredgewidths` | one outline width per point | `markeredgewidth` |
| `markeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `markeredgejoins` | per-point outline joins | `markeredgejoin` |
| `markeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `markeredgecaps` | per-point outline caps | `markeredgecap` |
| `markeredgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `markeredgelinestyles` | per-point outline styles | `markeredgelinestyle` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `linealpha` | number in [0, 1] | `alpha` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"round"` |

Markers are placed at the step vertices and use the shared marker geometry;
the plural arrays apply one value per point. Marker fill and outline opacity are
independently configurable. Scenes export the resolved marker fields through the
step series style.

### `fig:fill_between(x, y1, y2[, opts])` / `fig:fill_betweenx(y, x1, x2[, opts])`

Filled band between two y sequences (or two x sequences). In addition to
`color`, `label`, `alpha`, and `edgecolor`, both methods accept a boolean mask
and an interpolation switch:

| Option | Type | Default |
| --- | --- | --- |
| `hatch` | shared hatch pattern string | no hatch |
| `where` | table with one boolean per sample | no mask |
| `interpolate` | boolean | `false` |
| `showline` | boolean | `true` |
| `linecolor` | color string | `edgecolor` or fill color |
| `linewidth` | number ≥ 0 | `0` for `fill_between`, `1` for `fill_betweenx` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linealpha` | number in [0, 1] | `1` |
| `edgealpha` | number in [0, 1], polygon border opacity | `alpha` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |

A contiguous run of `true` mask entries becomes one polygon. With
`interpolate = true`, a run that begins or ends next to a hidden sample gains a
midpoint between the visible and hidden samples for the band edges, so the
cut is interpolated rather than abrupt. Hidden samples do not contribute to
automatic ranging. A masked group carries `data-where="masked"`,
`data-interpolate`, and `data-segments`; each polygon carries `data-index`.
`to_scene()` exports `where`, `interpolate`, and resolved `segments` arrays
when a mask is present. Masks must match the sample count and contain only
booleans; callbacks and numeric alpha masks are not supported. `hatch` fills
each polygon with a shared pattern, including masked runs; the resolved hatch
is exported through the series style and participates in `hatch_defs`.
Boundary lines use `showline`, `linecolor`, `linewidth`, `linestyle`, and
`linealpha`; `fill_between` keeps its historical zero-width default while
`fill_betweenx` keeps its one-pixel outline. Setting `showline = false` hides
the boundary even when a width is supplied.

### `fig:step(x, y[, opts])`

Step plot with `opts.where = "pre" | "post" | "mid"` (default `pre`). Add
`fill = true` to draw a `step-fill` area to the zero baseline.

| Option | Type | Default |
| --- | --- | --- |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"round"` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"round"` |
| `fillalpha` | number in [0, 1] | `0.2` |
| `fillcolor` | color string | step line color |
| `fillhatch` | shared hatch pattern string | no hatch |
| `filledgecolor` | color string | no outline |
| `filledgewidth` | number ≥ 0 | `0` |
| `filledgealpha` | number in [0, 1] | `1` |
| `filllinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `filllinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `filllinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |

The fill style is independent from the step line. Hatching reuses the shared
pattern definitions. Scenes export the resolved fill fields.

### `fig:stem(x, y[, opts])`

Stem plot with vertical lines and markers at each point.

| Option | Type | Default |
| --- | --- | --- |
| `base` | finite number, data y coordinate | `0` |
| `orientation` | `"vertical"` or `"horizontal"` | `"vertical"` |
| `marker` | marker name, `true`, or `false` | `"circle"` |
| `markers` | per-point marker names | `marker` |
| `markersize` | number > 0 or per-point array | `4` |
| `markerfacecolor` | color string or per-point array | series color |
| `markerfacecolors` | one face color per point | `markerfacecolor` |
| `markeredgecolor` | color string | no outline |
| `markeredgecolors` | per-point outline colors | `markeredgecolor` |
| `markeredgewidth` | number ≥ 0 or per-point array | `1` when an outline is present |
| `markeredgewidths` | one outline width per point | `markeredgewidth` |
| `markeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `markeredgejoins` | per-point outline joins | `markeredgejoin` |
| `markeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `markeredgecaps` | per-point outline caps | `markeredgecap` |
| `markeredgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `markeredgelinestyles` | per-point outline styles | `markeredgelinestyle` |
| `markeredgealpha` | number in [0, 1] | `alpha` |
| `markeredgealphas` | per-point outline opacity | `markeredgealpha` |
| `markerfillalpha` | number in [0, 1] | `alpha` |
| `markerfillalphas` | per-point fill opacity | `markerfillalpha` |
| `markerangle` | number, degrees | `0` |
| `markerangles` | per-point marker rotations | `markerangle` |
| `markerhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `markerhatches` | one marker hatch pattern per point | `markerhatch` |
| `linestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `linestyles` | per-point line styles | `linestyle` |
| `capstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `capstyles` | one line cap style per point | `capstyle` |
| `linewidth` | number ≥ 0 or one value per point | `1.5` |
| `linewidths` | one line width per point | `linewidth` |
| `color` | color string | next palette color |
| `colors` | per-point colors | `color` |
| `linealpha` | number in [0, 1] | `alpha` |
| `alpha` | number or per-point array in [0, 1] | `1` |
| `showbaseline` | boolean | `false` |
| `baselinecolor` | color string | `#555555` |
| `baselinelinewidth` | number ≥ 0 | `1` |
| `baselinelinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"dashed"` |
| `baselinealpha` | number in [0, 1] | `1` |
| `label` | string | no legend entry |

Vertical stems use `x` as positions and `y` as values; horizontal stems swap
that mapping, placing positions on y and growing from `base` along x. The stem
group exposes `data-base`, `data-marker`, `data-linestyle`, and
`data-orientation`. A non-zero `base` participates in automatic ranging,
`linestyle = "none"` keeps only the markers, and `marker = false` keeps only the
stems. Marker face and
edge styling matches `plot`, including independent outline/fill opacity and
rotation via the marker options; scenes export the resolved marker fields.
`colors`, `linestyles`, `markers`, `alpha`, and `markeredgecolors` accept one
value per point; `to_scene()` exports them through the normal series style.
`showbaseline` draws a `stem-baseline` across the plot at `base`; its color,
width, line style, and opacity are independent of stem styling and are
exported by scenes.

### `fig:stackplot(x, series[, opts])`

Stacked filled areas. `opts.labels` and `opts.colors` match the series list.

| Option | Type | Default |
| --- | --- | --- |
| `labels` | one legend label per series | no legend entries |
| `colors` | one color per series | palette colors |
| `baseline` | `"zero"`, `"sym"`, or `"wiggle"` | `"zero"` |
| `alpha` | number or one per series in [0, 1] | `0.8` |
| `alphas` | one opacity per series (alias array form) | `alpha` |
| `edgecolor` | color string | series color |
| `edgecolors` | one outline color per series | `edgecolor` |
| `edgealpha` | number in [0, 1] | `1` |
| `edgealphas` | one outline opacity per series | `edgealpha` |
| `linewidth` | number ≥ 0 | `1` |
| `linewidths` | number ≥ 0 or one per series | `linewidth` |
| `linestyle` | style | `"solid"` |
| `linestyles` | style or one per series | `linestyle` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linejoins` | one line join per series | `linejoin` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linecaps` | one cap style per series | `linecap` |
| `linealpha` | number in [0, 1] | `1` |
| `linealphas` | one line opacity per series | `linealpha` |
| `hatch` | pattern | no hatch |
| `hatches` | pattern, `"none"`, or `false` per series | `hatch` |

`alphas`/`alpha` arrays, `edgecolors`, `edgealphas`, `linewidths`,
`linestyles`, `linejoins`, `linecaps`, `linealphas`, and `hatches` provide
one value per layer; scalar `edgealpha`, `linejoin`, `linecap`, `linealpha`,
`linewidth`, `linestyle`, and `hatch` act as fallbacks. `zero` starts every stack at y=0. `sym` shifts each complete stack so it is
centered on zero. `wiggle` shifts each stack by the average of its cumulative
layer boundaries, which centers the visual mass while preserving every layer's
thickness. Each fill polygon carries `data-stack="true"`, `data-baseline`, and
its layer `data-index`; scene export adds `stack_baseline`, `stack_index`, and
the per-sample `stack_shift` array while the legacy `y1`/`y2` geometry remains
the canonical band shape.

### `fig:contourf(values[, opts])`

Filled contour-style field with optional overlay contour lines (`opts.contours = false` disables them).

### `fig:broken_barh(xranges, yrange[, opts])`

Draw horizontal broken bars at one y interval. `xranges` is a non-empty list of
`{ start, width }` pairs with positive widths; `yrange` is a single
`{ y, height }` pair with a positive height. Each range becomes one
`broken-barh` rectangle, so a call can describe gaps or multiple phases.

| Option | Type | Default |
| --- | --- | --- |
| `color` | color string | next palette color |
| `label` | string | no legend entry |
| `alpha` | number in [0, 1] | `1` |
| `alphas` | one fill opacity per range in [0, 1] | `alpha` |
| `edgecolor` | color string | `#ffffff` |
| `edgecolors` | one outline color per range | `edgecolor` |
| `edgealpha` | number in [0, 1] | `1` |
| `edgealphas` | one outline opacity per range in [0, 1] | `edgealpha` |
| `linewidth` | number ≥ 0 | `1` |
| `linewidths` | one outline width per range | `linewidth` |
| `colors` | one fill color per range | `color` |
| `hatches` | pattern, `"none"`, or `false` per range | no hatch |
| `linestyle` | style | `"solid"` |
| `linestyles` | style or one per range | `linestyle` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `linejoins` | one line join per range | `linejoin` |
| `linecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `linecaps` | one line cap per range | `linecap` |
| `linealpha` | number in [0, 1] | `edgealpha` |
| `linealphas` | one line opacity per range | `linealpha` |
| `corner` | number ≥ 0 | `0` |
| `corners` | one corner radius per range | `corner` |

`colors`, `edgecolors`, `hatches`, `linestyles`, `linejoins`, `linealphas`,
`corners`, `alphas`, and `edgealphas` require one entry per range; scalar
`edgealpha`, `linealpha`, `linestyle`, `linejoin`, `linecap`, and `corner` act
as fallbacks. All ranges and the y interval participate in automatic ranging. The series
group carries `data-y` and `data-height`, each rectangle carries
`data-index`/`data-start`/`data-width`, and labelled calls join the normal
legend with a rectangle swatch. `to_scene()` exports `ranges`, `y`, `height`,
and the resolved style.

### `fig:imshow(values, opts)`

Renders a rectangular matrix as a heatmap. Accepts a plain 2-D table or a
2-D tensor-like object exposing `dim()` and `totable()`. `opts.vmin`/`vmax` set
the color range; `colorbar` defaults to true. Values must be finite.
`pcolormesh` and `pcolor` are aliases.

| Option | Type | Default |
| --- | --- | --- |
| `vmin` / `vmax` | finite number | matrix minimum / maximum |
| `colorbar` | boolean | `true` |
| `colorbar_label` | string | no colorbar title |
| `colorbar_ticks` | integer in [2, 10] | `3` when a title/explicit mode uses the extended bar |
| `colorbar_tick_values` | increasing numeric table within `vmin`/`vmax` | uniform ticks |
| `alpha` | number in [0, 1] | `1` |
| `alphas` | matrix matching `values` shape, values in [0, 1] | `alpha` |
| `linewidths` | matrix matching `values` shape, widths ≥ 0 | `linewidth` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | matrix matching `values` shape of hatch patterns | `hatch` |
| `edgecolors` | matrix matching `values` shape of colors | `edgecolor` |
| `edgealphas` | matrix matching `values` shape in [0, 1] | `edgealpha` |
| `edgecolor` | color string | no outline |
| `linewidth` | number ≥ 0 | `1` |
| `edgealpha` | number in [0, 1] | `1` |
| `linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `linestyles` | matrix matching `values` shape of line styles | `linestyle` |
| `linejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `corner` | number ≥ 0, cell corner radius | `0` |
| `corners` | matrix matching `values` shape, radii ≥ 0 | `corner` |
| `extent` | `{ left, right, bottom, top }` | `{0, cols, 0, rows}` |
| `origin` | `"upper"` or `"lower"` | `"upper"` |

`opts.extent = { left, right, bottom, top }` maps the matrix onto explicit data
coordinates instead of the default index rectangle `{0, cols, 0, rows}`. The
rectangle must be ordered. `opts.origin` is `"upper"` (default, row 1 at the
top) or `"lower"` (row 1 at the bottom). The extent participates in automatic
ranging. Explicit extent/origin output adds `data-origin` and `data-extent` to
the heatmap group plus `data-row`/`data-col` on each cell; default output keeps
the legacy markup.

When `colorbar_label`, `colorbar_ticks`, or `colorbar_tick_values` is supplied,
the image uses the shared ticked colorbar (`colorbar imshow-colorbar`) instead
of the compact legacy bar. It exposes `data-tick-source`, `data-ticks`, and
per-tick `data-value`/`data-fraction` metadata plus `colorbar-title` and
`colorbar-label` text. `colorbar_ticks` and `colorbar_tick_values` are mutually
exclusive, and explicit values must lie within the resolved `vmin`/`vmax`.
`alpha` sets the cell fill opacity; the heatmap group then carries
`data-alpha`, every cell carries `fill-opacity`, and the colorbar remains fully
opaque. `to_scene()` exports `extent`, `origin`, `style.alpha`, and the colorbar
label/tick settings.

### `fig:boxplot(samples, opts)`

Draws box-and-whisker plots for one or more numeric samples. `opts.labels`
names the samples; whiskers use 1.5×IQR and outliers are drawn separately.

| Option | Type | Default |
| --- | --- | --- |
| `orientation` | `"vertical"` or `"horizontal"` | `"vertical"` |
| `labels` | one label per sample | `sample N` |
| `width` | number in [0.01, 1] or per-sample array | `0.6` |
| `widths` | one box width per sample | `width` |
| `showmeans` | boolean, draw the sample mean | `false` |
| `meanline` | boolean, draw a dashed mean line instead of a marker | `false` |
| `showmedians` | boolean | `true` |
| `notch` | boolean | `false` |
| `whis` | number ≥ 0, IQR fence multiplier | `1.5` |
| `showfliers` | boolean | `true` |
| `flier_marker` | marker name or one per sample | `"circle"` |
| `flier_markers` | one flier marker per sample | `flier_marker` |
| `flier_markersize` | number > 0 or one per sample | `3` |
| `flier_markersizes` | one flier size per sample | `flier_markersize` |
| `flier_color` | color string or one per sample | box edge color |
| `flier_colors` | one flier fill color per sample | `flier_color` |
| `flier_edgecolor` | color string | box edge color |
| `flier_edgecolors` | one outline color per sample | `flier_edgecolor` |
| `flier_edgewidth` | number ≥ 0 or one per sample | `1.5` |
| `flier_edgewidths` | one flier outline width per sample | `flier_edgewidth` |
| `flier_edgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `flier_edgejoins` | one outline join per sample | `flier_edgejoin` |
| `flier_edgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `flier_edgecaps` | one outline cap per sample | `flier_edgecap` |
| `flier_edgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `flier_edgelinestyles` | one outline style per sample | `flier_edgelinestyle` |
| `flier_alpha` | number in [0, 1] | `1` |
| `flier_alphas` | one opacity per sample | `flier_alpha` |
| `flier_markerangle` | number, degrees | `0` |
| `flier_markerangles` | one angle per sample | `flier_markerangle` |
| `showbox`, `showwhiskers`, `showcaps` | boolean | `true` |
| `colors` | one color per sample | `color` |
| `edgecolors` | one outline color per sample | sample color |
| `alpha` | number or one value per sample in [0, 1] | `1` |
| `linewidth` | number ≥ 0 or one per sample | `1.5` bodies/whiskers, `2` caps |
| `linewidths` | one body outline width per sample | `linewidth` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | one hatch pattern per sample | `hatch` |
| `linestyle` | style or one per sample | `"solid"` |
| `linestyles` | one body outline style per sample | `linestyle` |
| `boxlinestyle` | style, overrides `linestyle` on box bodies | `linestyle` |
| `medianlinestyle` | style, overrides `linestyle` on medians | `linestyle` |
| `whiskerlinestyle` | style, overrides `linestyle` on whiskers | `linestyle` |
| `caplinestyle` | style, overrides `linestyle` on caps | `linestyle` |
| `boxalpha` | number in [0, 1], box body fill opacity | `0.25 * alpha` |
| `boxlinestyles` | one style per sample | `boxlinestyle` |
| `medianlinestyles` | one style per sample | `medianlinestyle` |
| `whiskerlinestyles` | one style per sample | `whiskerlinestyle` |
| `caplinestyles` | one style per sample | `caplinestyle` |
| `boxalphas` | one opacity per sample | `boxalpha` |
| `mediancolor` | color string or one per sample | box edge |
| `mediancolors` | one median color per sample | `mediancolor` |
| `meanlinecolor` | color string or one per sample | box edge |
| `meanlinecolors` | one mean-line color per sample | `meanlinecolor` |
| `meanlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"dashed"` |
| `meanlinestyles` | one mean-line style per sample | `meanlinestyle` |
| `meanlinewidth` | number ≥ 0 | `1.5` |
| `meanlinewidths` | one mean-line width per sample | `meanlinewidth` |
| `meanlinealpha` | number in [0, 1] | `1` |
| `meanlinealphas` | one mean-line opacity per sample | `meanlinealpha` |
| `meanlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `meanlinecaps` | one cap per sample | `meanlinecap` |
| `medianlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `medianlinecaps` | one cap per sample | `medianlinecap` |
| `boxlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `boxlinejoins` | one box join per sample | `boxlinejoin` |
| `whiskerlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `whiskerlinecaps` | one whisker cap per sample | `whiskerlinecap` |
| `capstyle` | `"round"`, `"butt"`, or `"square"`, or one per sample | `"butt"` |
| `medianwidth` | number ≥ 0 or one per sample | `2` |
| `medianwidths` | one median width per sample | `medianwidth` |
| `whiskerwidth` | number ≥ 0 or one per sample | body width |
| `whiskerwidths` | one whisker width per sample | `whiskerwidth` |
| `capwidth` | number ≥ 0 or one per sample | body width |
| `capwidths` | one cap width per sample | `capwidth` |
| `meanmarker` | marker name or one per sample | `"circle"` |
| `meanmarkers` | one mean marker per sample | `meanmarker` |
| `meancolor` | color string or per-sample array | box edge |
| `meancolors` | one mean-marker fill per sample | `meancolor` |
| `meanmarkeredgecolor` | color string | no outline |
| `meanmarkeredgecolors` | one outline color per sample | `meanmarkeredgecolor` |
| `meanmarkeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `meanmarkeredgejoins` | one outline join per sample | `meanmarkeredgejoin` |
| `meanmarkeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `meanmarkeredgecaps` | one outline cap per sample | `meanmarkeredgecap` |
| `meanmarkeredgewidth` | number ≥ 0 | `1` |
| `meanmarkeredgewidths` | one outline width per sample | `meanmarkeredgewidth` |
| `meanmarkeredgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `meanmarkeredgejoins` | one outline join per sample | `meanmarkeredgejoin` |
| `meanmarkeralpha` | number in [0, 1] | `1` |
| `meanmarkeralphas` | one opacity per sample | `meanmarkeralpha` |
| `meanmarkeredgealpha` | number in [0, 1] | `meanmarkeralpha` |
| `meanmarkeredgealphas` | one outline opacity per sample | `meanmarkeredgealpha` |
| `meanmarkerangle` | number, degrees | `0` |
| `meanmarkerangles` | one angle per sample, degrees | `meanmarkerangle` |
| `meansize` | number > 0 or one per sample | `3` |
| `meansizes` | one mean-marker size per sample | `meansize` |
| `color`, `label` | series style | palette / no legend entry |

`width`, `colors`, `edgecolors`, `alpha`, `linewidth`, `linestyle`,
`mediancolor`, `meanlinecolor`, `meanlinestyle`, `meanlinewidth`,
`meanlinealpha`, `capstyle`, `medianwidth`, `whiskerwidth`,
`capwidth`, `meanmarker`, `meansize`, `meanmarkeredgecolors`,
`meanmarkeredgewidths`, `meanmarkeredgejoin`, `meanmarkeredgejoins`,
`meanmarkeralphas`, and `meanmarkerangles` may be one
scalar or one value per sample;
`alpha` scales each filled box body against the normal quarter opacity;
`boxalpha` overrides that body opacity directly. Component line styles accept
solid/dashed/dotted and fall back to `linestyle`; their plural arrays accept one
value per sample. Vertical
boxes place
categories on x and values on y. Horizontal boxes swap
that mapping, put the category labels on the y axis, and carry
`data-orientation="horizontal"` on each `series-box` group. Both orientations
use `whis` (default 1.5×IQR): the lower whisker reaches the smallest sample value
at or above the lower fence and the upper whisker reaches the largest value at
or below the upper fence; values outside the fences become `box-outlier`
circles. Flier outlines, opacity, and rotation are independently configurable;
`showfliers = false` hides outlier markers and excludes them from
automatic ranges while keeping the outlier array in scenes. `notch = true`
replaces the box with a `box-notch` polygon narrowed
around the median by `1.57 * IQR / sqrt(n)`, clamped to the quartiles.
`showmedians = false` hides the median lines. `showmeans = true` adds a
`box-mean-marker` circle at the sample mean;
combining it with `meanline = true` draws a dashed `box-mean-line` across the
box instead. The group exposes `data-width`, `data-mean`, `data-showmeans`, and
`data-meanline`, `data-notch`, `data-whis`, `data-showfliers`, `data-showbox`,
`data-showwhiskers`, and `data-showcaps`. `to_scene()` exports `orientation`, `mean`,
`showmeans`, `meanline`, `notch`, `notch_low`, `notch_high`, `whis`,
`showfliers`, `showbox`, `showwhiskers`, `showcaps`, and per-sample style
colors/alpha, and the scene root reports `category_axis = "x"` or `"y"`.

### `fig:violinplot(samples, opts)`

Draw kernel-density violins for one or more numeric samples. `samples` is one
numeric sequence or a list of sequences. A Gaussian KDE is evaluated between
each sample's extrema and normalized to the widest body.

| Option | Type | Default |
| --- | --- | --- |
| `positions` | numeric array matching the samples | `1, 2, ...` |
| `width` | number or per-sample array in [0.01, 1], fraction of the minimum position spacing | `0.5` |
| `widths` | one violin width per sample | `width` |
| `points` | integer in [10, 500], KDE samples per body | `50` |
| `bandwidth` | positive number or per-sample array | Silverman's rule |
| `bandwidths` | one KDE bandwidth per sample | `bandwidth` |
| `showextrema` | boolean | `true` |
| `showmedians` | boolean | `true` |
| `showquartiles` | boolean | `true` |
| `showmeans` | boolean, draw the sample mean | `false` |
| `meanline` | boolean, draw a dashed mean line instead of a marker | `false` |
| `orientation` | `"vertical"` or `"horizontal"` | `"vertical"` |
| `colors` | one color per sample | palette colors |
| `color` | single color for every sample | palette colors |
| `labels` | one tick/legend label per sample | `sample N` |
| `label` | shared legend label | no legend entry |
| `alpha` | number or one value per sample in [0, 1] | `0.65` |
| `edgecolor` | color string | sample color |
| `edgecolors` | one outline color per sample | sample color |
| `linewidth` | number ≥ 0 or one per sample | `1` |
| `linewidths` | one body outline width per sample | `linewidth` |
| `hatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `hatches` | one hatch pattern per sample | `hatch` |
| `linestyle` | style or one per sample | `"solid"` |
| `linestyles` | one body outline style per sample | `linestyle` |
| `medianlinestyle` | style, overrides `linestyle` on medians | `"solid"` |
| `quartilelinestyle` | style, overrides `linestyle` on quartiles | `"dashed"` |
| `centerlinestyle` | style, overrides `linestyle` on center lines | `"solid"` |
| `meanlinestyle` | style, overrides the mean-line dash | `"dashed"` |
| `bodyalpha` | number in [0, 1], body fill opacity | `alpha` |
| `medianlinestyles` | one style per sample | `medianlinestyle` |
| `quartilelinestyles` | one style per sample | `quartilelinestyle` |
| `centerlinestyles` | one style per sample | `centerlinestyle` |
| `meanlinestyles` | one style per sample | `meanlinestyle` |
| `meanlinewidth` | number ≥ 0 | `1.5` |
| `meanlinewidths` | one mean-line width per sample | `meanlinewidth` |
| `meanlinealpha` | number in [0, 1] | `1` |
| `meanlinealphas` | one mean-line opacity per sample | `meanlinealpha` |
| `meanlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `meanmarkeredgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `meanmarkeredgecaps` | one outline cap per sample | `meanmarkeredgecap` |
| `meanmarkeralpha` | number in [0, 1] | `1` |
| `meanmarkeralphas` | one fill opacity per sample | `meanmarkeralpha` |
| `meanmarkeredgecolor` | color string | no outline |
| `meanmarkeredgecolors` | one outline color per sample | `meanmarkeredgecolor` |
| `meanmarkeredgewidth` | number ≥ 0 | `1` |
| `meanmarkeredgewidths` | one outline width per sample | `meanmarkeredgewidth` |
| `meanmarkeredgealpha` | number in [0, 1] | `meanmarkeralpha` |
| `meanmarkeredgealphas` | one outline opacity per sample | `meanmarkeredgealpha` |
| `bodylinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `bodylinejoins` | one body join per sample | `bodylinejoin` |
| `medianlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `medianlinecaps` | one cap per sample | `medianlinecap` |
| `quartilelinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `quartilelinecaps` | one cap per sample | `quartilelinecap` |
| `centerlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `centerlinecaps` | one cap per sample | `centerlinecap` |
| `bodyalphas` | one opacity per sample | `bodyalpha` |
| `mediancolor` | color string or one per sample | outline color |
| `mediancolors` | one per sample | `mediancolor` |
| `meanlinecolor` | color string or one per sample | outline color |
| `meanlinecolors` | one per sample | `meanlinecolor` |
| `quartilecolor` | color string or one per sample | outline color |
| `quartilecolors` | one per sample | `quartilecolor` |
| `centercolor` | color string or one per sample | outline color |
| `centercolors` | one per sample | `centercolor` |
| `centerwidth` | number ≥ 0 or one per sample | `1` |
| `centerwidths` | one center-line width per sample | `centerwidth` |
| `extremacolor` | color string or one per sample | outline color |
| `extremacolors` | one per sample | `extremacolor` |
| `extremasize` | number ≥ 0 or one per sample | `2.5` |
| `extremasizes` | one extrema marker size per sample | `extremasize` |
| `meancolor` | color string or one per sample | outline color |
| `meancolors` | one mean-marker color per sample | `meancolor` |
| `medianwidth` | number ≥ 0 or one per sample | `2` |
| `medianwidths` | one median width per sample | `medianwidth` |
| `quartilewidth` | number ≥ 0 or one per sample | `1` |
| `quartilewidths` | one quartile width per sample | `quartilewidth` |
| `extremaedgewidth` | number ≥ 0 or one per sample | no outline |
| `extremaedgewidths` | one extrema outline width per sample | `extremaedgewidth` |
| `extremaedgejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `extremaedgejoins` | one outline join per sample | `extremaedgejoin` |
| `extremaedgecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `extremaedgecaps` | one outline cap per sample | `extremaedgecap` |
| `extremaedgealpha` | number in [0, 1] | `extremaalpha` |
| `extremaedgealphas` | one outline opacity per sample | `extremaedgealpha` |
| `extremaedgelinestyle` | `"solid"`, `"dashed"`, `"dotted"`, or `"none"` | `"solid"` |
| `extremaedgelinestyles` | one outline style per sample | `extremaedgelinestyle` |
| `extremamarker` | marker name or one per sample | `"circle"` |
| `extremamarkers` | one extrema marker per sample | `extremamarker` |
| `extremaedgecolor` | color string or one per sample | `extremacolor` |
| `extremaedgecolors` | one outline color per sample | `extremaedgecolor` |
| `extremaalpha` | number in [0, 1] | `1` |
| `extremaalphas` | one opacity per sample | `extremaalpha` |
| `meanmarker` | marker name or one per sample | `"circle"` |
| `meanmarkers` | one mean marker per sample | `meanmarker` |
| `meansize` | number > 0 or one per sample | `3` |
| `meansizes` | one mean-marker size per sample | `meansize` |

`width` may be one scalar or one fraction per sample, and
`alpha`/`edgecolors`/`linewidth`/`linestyle`/`mediancolor`/`meanlinecolor`/
`quartilecolor`/`centercolor`/`centerwidth`/`extremacolor`/`extremasize`/
`meancolor`/`medianwidth`/`quartilewidth`/`extremaedgewidth`/`meanmarker`/
`extremaedgejoin`/`extremaedgejoins`/`extremaedgecap`/`extremaedgecaps`/
`extremaedgealpha`/`extremaedgealphas`/`extremaedgelinestyle`/
`extremaedgelinestyles`/`meansize`/`extremamarker`/`extremaedgecolors`/
`extremaalphas`/
`meanmarkeredgecolors`/`meanmarkerangles` may be one value or one per sample. Each violin is a separate
series with class `series-violin` and exposes `data-width`. Bodies are
`violin-body` polygons; medians are `violin-median` lines, quartiles are
`violin-quartile` lines (dashed by default), the center is a `violin-center`
line, and
sample extrema are `violin-extrema` markers (circle by default). With `showmeans = true`, each
violin gains a `violin-mean-marker` circle at its mean; `meanline = true`
draws a dashed `violin-mean-line` across the body instead. Component line
styles accept solid/dashed/dotted, `bodyalpha` overrides only the body fill
opacity, and their plural array forms accept one value per sample. Scenes
export the resolved fields. The group exposes
`data-position`, `data-points`, `data-bandwidth`, `data-min`, `data-max`,
`data-mean`, `data-q1`, `data-median`, `data-q3`, `data-showmeans`, and
`data-meanline`, and `data-orientation`. Vertical violins put categories on x;
horizontal violins put them on y, with values on x and the category ticks moved
accordingly. Sample labels become category ticks and are also used as legend
labels. Scene export includes `orientation`, the sorted sample, normalized
density array, polygon body coordinates, quartiles, mean, and display flags.

### `fig:contour(values, opts)`

Draws marching-squares contour lines. `opts.levels` is a level count or an
explicit level table. `opts.x` and `opts.y` optionally give explicit coordinate
vectors for the matrix columns and rows; they must have `cols` and `rows`
entries respectively. When either is supplied, contour geometry and automatic
ranging use the coordinate values instead of the default index grid, and
`to_scene()` exports the coordinate arrays. `opts.labels = true` places one
level label per contour level; `label_fontsize`, `label_color`, and
`label_format` style and format those labels. `label_rotation`, `label_weight`, and `label_fontstyle` rotate/emphasize them; `label_backgroundcolor`,
`label_backgroundalpha`, and `label_backgroundpad` add an axis-aligned backing
box. `labelalpha`, `label_halo_color`, `label_halo_width`, and
`label_halo_alpha` add label opacity and a paint-order halo. Their plural forms
`label_colors`, `labelalphas`, `label_halo_colors`, `label_halo_widths`, and
`label_halo_alphas` apply one value per level, as do
`label_backgroundcolors`, `label_backgroundalphas`, `label_backgroundpads`,
`label_backgroundedgecolors`, `label_backgroundedgewidths`,
`label_backgroundedgealphas`, `label_backgroundlinestyles`,
`label_backgroundlinejoins`, `label_backgroundlinecaps`, and
`label_backgroundcorners` (with scalar `label_backgroundcorner`, default `2`). `label_backgroundedgecolor`,
`label_backgroundedgewidth`, `label_backgroundedgealpha`,
`label_backgroundlinestyle`, and `label_backgroundlinejoin` provide scalar
border fallbacks. `colors` and `alphas` also accept one value per level;
`linewidth` and `linestyle` also accept one value per level, and
`opts.linestyle` uses the shared line styles. `linecap` and `linejoin` style
contour strokes (Cartesian defaults butt/miter); `linecaps`/`linejoins` accept
one value per level. Scenes export the resolved
per-level style and label halo fields.

### `fig:bar(labels_or_x, values, opts)`

Draw vertical bars. If `labels_or_x` is a table containing any strings, it is
treated as categorical labels positioned at 1, 2, 3, … and those labels become
the x-axis tick labels. If it is numeric, it contains x positions.

`values` can be one numeric sequence, a list of numeric sequences, a list of
series descriptors, or a label -> sequence map. A descriptor has the form
`{ values = {...}, label = "...", color = "...", edgecolor = "...", alpha = ... }`.
All series must have the same length as `labels_or_x`. Additional value series
may also be passed as separate arguments before the options table.

```lua
fig:bar({ "Q1", "Q2" }, {
  { 12, 15 },
  { 8, 11 },
}, {
  labels = { "North", "South" },
  grouped = true,
})
```

| Option | Type | Default |
| --- | --- | --- |
| `width` | number or per-bar array in [0.01, 1] | `0.8` |
| `widths` | per-bar widths in [0.01, 1] | `width` |
| `bottom` | number or per-bar array, data y origin | `0` |
| `bottoms` | per-bar data y origins | `bottom` |
| `align` | `"center"` or `"edge"` | `"center"` |
| `linewidth` | number or per-bar/array-of-arrays outline widths | `1` |
| `linewidths` | per-bar outline widths (flat or one list per series) | `linewidth` |
| `color` | color string | next palette color |
| `colors` | table of color strings, one per series | palette colors |
| `bar_colors` | flat color list (single series) or one list per series | series colors |
| `label` | string | no legend entry |
| `labels` | table of strings, one per series | descriptor labels or none |
| `alpha` | number in [0, 1] | `1` |
| `edgecolor` | color string | `#ffffff` |
| `edgecolors` | flat per-bar list or one list per series | `edgecolor` |
| `grouped` | boolean | `true` for multiple series |
| `stacked` | boolean | `false` |
| `show_values` | boolean | `false` |
| `valuecolor` | color string | `#222222` |
| `valuealpha` | number in [0, 1] | `1` |
| `valuealphas` | one label opacity per bar | `valuealpha` |
| `valuesize` | number > 0 | `10` |
| `valuesizes` | one label size per bar | `valuesize` |
| `valueweight` | `"normal"` or `"bold"` | `"normal"` |
| `valueweights` | one label weight per bar | `valueweight` |
| `valueoffset` | number ≥ 0, SVG user units | `4` |
| `valueoffsets` | one label offset per bar | `valueoffset` |
| `valueformat` | `string.format` pattern or function | tick formatting |
| `valuerotation` | number, degrees | `0` |
| `valuebackgroundcolor` | color string | no background |
| `valuebackgroundalpha` | number in [0, 1] | `0.85` |
| `valuebackgroundpad` | number ≥ 0, SVG user units | `3` |
| `valuebackgroundcorner` | number ≥ 0, corner radius | `3` |
| `valuebackgroundedgecolor` | color string | no outline |
| `valuebackgroundedgewidth` | number ≥ 0 | `1` |
| `valuebackgroundedgealpha` | number in [0, 1] | `1` |
| `valuebackgroundedgecolors` | per-bar outline colors | `valuebackgroundedgecolor` |
| `valuebackgroundedgewidths` | per-bar outline widths | `valuebackgroundedgewidth` |
| `valuebackgroundcolors` | per-bar box fills | `valuebackgroundcolor` |
| `valuebackgroundalphas` | per-bar box fills opacity | `valuebackgroundalpha` |
| `valuebackgroundpads` | per-bar box padding | `valuebackgroundpad` |
| `valuebackgroundcorners` | per-bar box corner radius | `valuebackgroundcorner` |
| `valuebackgroundedgealphas` | per-bar outline opacity | `valuebackgroundedgealpha` |
| `valuebackgroundlinestyle` | scalar outline style | `"solid"` |
| `valuebackgroundlinestyles` | per-bar outline styles | `valuebackgroundlinestyle` |
| `valuebackgroundlinejoin` | scalar outline join | `"miter"` |
| `valuebackgroundlinejoins` | per-bar outline joins | `valuebackgroundlinejoin` |
| `valuebackgroundlinecap` | scalar outline cap | `"butt"` |
| `valuebackgroundlinecaps` | per-bar outline caps | `valuebackgroundlinecap` |
| `valuebackgroundlinecap` | scalar outline cap | `"butt"` |
| `valuebackgroundlinecaps` | per-bar outline caps | `valuebackgroundlinecap` |
| `valuehalocolor` | color string | no halo |
| `valuehalowidth` | number ≥ 0 | `2.5` |
| `valuehaloalpha` | number in [0, 1] | `1` |
| `valuehalocolors` | per-bar halo colors | `valuehalocolor` |
| `valuehalowidths` | per-bar halo widths | `valuehalowidth` |
| `valuehaloalphas` | per-bar halo opacity | `valuehaloalpha` |
| `valuecolors` | fill colors (flat or one list per series) | `valuecolor` |
| `hatches` | per-bar patterns, `"none"`, or `false` | `hatch` |
| `linestyle` | scalar outline style fallback | `"solid"` |
| `linestyles` | per-bar outline styles | `linestyle` |
| `linejoin` | scalar outline join fallback | `"miter"` |
| `linejoins` | per-bar outline joins | `linejoin` |
| `linecap` | scalar outline cap fallback | `"butt"` |
| `linecaps` | per-bar outline caps | `linecap` |
| `corner` | scalar corner radius fallback | `0` |
| `corners` | per-bar corner radii (flat or one list per series) | `corner` |
| `alphas` | per-bar fill opacity in [0, 1] | `alpha` |
| `edgealpha` | number in [0, 1] | fill opacity |
| `edgealphas` | per-bar outline opacity in [0, 1] | `edgealpha` or fill opacity |
| `linealpha` | number in [0, 1] | `edgealpha` |
| `linealphas` | per-bar outline opacity in [0, 1] | `linealpha` |
| `yerr` | error specification (see below) | no error bars |
| `ecolor` | color string or one per bar | series fill color |
| `elinewidth` | number ≥ 0 or one per bar | `1` |
| `capsize` | number ≥ 0 or one per bar, SVG user units | `4` |
| `erroralpha` | number or one per bar in [0, 1] | `1` |
| `errorevery` | positive integer | `1` (every bar) |
| `elinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `errorcapstyle` | `"round"`, `"butt"`, or `"square"` | `"round"` |

`width` is a fraction of the smallest spacing between x positions (or 1 for a
single bar / categorical position). A width array is accepted only for a
single, non-grouped series. `bottom` floats every bar from a per-bar data
origin and cannot be combined with `stacked = true`; `align = "edge"` anchors
the left edge at x instead of centering there. `show_values` draws one label per bar, styled by
`valuecolor`/`valuesize`/`valueweight` and positioned `valueoffset` units from
the bar. `valueformat` may be a `string.format` pattern or a function. Flat per-bar lists apply to a single series; grouped/stacked bars accept one
list per series. `hatches` entries may be `false` or `"none"`. Value-label rotation and
background options are shared with `barh`; value labels also accept
`valuehalocolor`/`valuehalowidth`/`valuehaloalpha` and per-bar
`valuehalocolors`/`valuehalowidths`; `barh` supports the same halo options.
The series exposes `data-align`; scenes export `widths`, `bottom`, `align`, the per-bar
style arrays, and the value-label options. `linewidth` may be one value, a flat list
with one value per bar, or one list per series; each value controls that bar's
outline stroke without changing its fill or the automatic range. In grouped mode that width is shared by all series in a group,
so every group stays centered on its category position. In
stacked mode positive and negative values accumulate separately from zero.
`ecolor`, `elinewidth`, `capsize`, and `erroralpha` accept flat per-bar arrays
that apply to every value series; `errorevery` decimates the drawn error lines
and caps without changing the exported error arrays. `stacked = true` and
`grouped = true` are mutually exclusive. `label` applies to
a single series; use `labels` (or descriptor labels) for multiple series. The
`labels` and `colors` tables must have exactly one entry per value series.
`bar_colors` is a flat list with one color per bar for a single series, or a
nested list with one color list per series for grouped/stacked bars; each nested
list must contain one color per bar. `edgecolors` follows the same shape and
sets one outline color per bar. Bar scene series export their resolved
`bar_colors` and `edgecolors` arrays.

`yerr` mirrors `errorbar` error specifications. For a single series it may be a
non-negative number, a flat per-bar sequence, or an asymmetric
`{ lower = ..., upper = ... }` / `{ lower_sequence, upper_sequence }` table. For
multiple series it must contain exactly one such specification per series.
Errors are anchored at each bar's top (or each stacked segment's top), and the
automatic y range includes both error extents. Groups with errors add
`data-yerr="true"` plus `data-yerr-mode="asymmetric"` when lower and upper
errors differ. Error lines use `bar-error` and caps use `bar-error-cap`.
Scene export includes `yerr_lower`, `yerr_upper`, the asymmetric flag,
`ecolor`, `elinewidth`, and `capsize`.

Negative values draw downward from zero. The automatic x extent includes grouped
offsets, and the automatic y extent includes stacked bottoms, total heights, and
bar error extents. The y-axis includes zero. Category ticks are emitted once per
call, even when the call contains several series.

### `fig:xticks(values[, labels])` / `fig:yticks(values[, labels])`

Replace the automatically generated ticks with explicit data values and
optional labels. Labels must match the number of values.

### `fig:xtick_format(fn)` / `fig:ytick_format(fn)`

Set a formatter callback for generated and custom tick labels. The callback
receives the data value and returns a string.

### `fig:xdate([format])`

Formats x tick labels as calendar dates from Unix timestamps. `format` uses
`os.date` syntax and defaults to `"%Y-%m-%d"`.

### `fig:axhspan(y1, y2[, opts])` / `fig:axvspan(x1, x2[, opts])`

Shade a horizontal or vertical data-coordinate band. Options: `color`,
`alpha`, `label`, `hatch`, `edgecolor`, `edgewidth`/`linewidth`, `edgealpha`,
`linealpha`,
`linestyle` (`solid`, `dashed`, or `dotted`), `linejoin` (`miter`, `round`, or
`bevel`), `linecap` (`round`, `butt`, or `square`), and `corner` (corner
radius). The span extends the reduced axis range and the resolved fill/hatch
and outline style are exported through the series style.

### `fig:loglog(x, y[, opts])` / `semilogx` / `semilogy`

Convenience wrappers that select log scales and then call `plot`. `loglog` sets
both axes, `semilogx` sets x, and `semilogy` sets y.

### `fig:axhline(y[, opts])` / `fig:axvline(x[, opts])`

Draw a horizontal or vertical reference line in data coordinates. Options:
`color`, `linewidth`, `linestyle` (`solid`, `dashed`, `dotted`, `none`),
`capstyle`/`linecap` (`round`, `butt`, or `square`), `linejoin` (`miter`,
`round`, or `bevel`), `alpha`, and `label`. A horizontal line extends the y range; a vertical line
extends the x range. `axhline` also accepts `xmin`/`xmax` and `axvline` accepts
`ymin`/`ymax` as axes-fraction endpoints in `[0, 1]` (defaults `0` and `1`).
The fractions only change the visible screen span; they do not change the data
coordinate used for automatic ranging. Each endpoint pair must be ordered.

The group exposes `data-xmin`/`data-xmax` for `axhline` and
`data-ymin`/`data-ymax` for `axvline`; `to_scene()` exports the same fields
with the data coordinate.

### `fig:axline(x1, y1, x2, y2[, opts])`

Draw the infinite line through two distinct data points, clipped to the plot
rectangle. Options are the same as `axhline`: `color`, `linewidth`,
`linestyle`, `linecap`/`capstyle`, `linejoin`, `alpha`, and `label`. On logarithmic axes the line is straight in
the transformed (screen) space. The two defining points participate in
automatic ranging, but the clipped extensions do not.

The series group exposes `data-x1`, `data-y1`, `data-x2`, `data-y2`, and
`data-clipped` (whether the visible segment extends beyond the defining
points). `to_scene()` exports the same anchors with `kind = "axline"`.

### `fig:to_html([title])` / `fig:save_html(path[, title])`

Embed the SVG in a standalone HTML document.

### `fig:xtick_rotation(angle)` / `fig:ytick_rotation(angle)`

Rotate x or y tick labels by an integer in `[-90, 90]`. Useful for long
categorical labels and for wide y labels. Rotated labels keep the existing
right/left alignment and pivot around their text anchor. Both settings are
exported as `xtick_rotation` / `ytick_rotation` in the scene. On figures with a
twin y axis, `ytick_rotation` applies to both right-hand label columns.

### `fig:ticklabelsize(size)` / `fig:ticklabelcolor(color)` / `fig:ticklabelweight(weight)`

Set the Cartesian tick-label font size, color, and weight for both axes
(including twin axes). Defaults remain `11`, `#222222`, and `"normal"`. Larger
sizes expand the left and bottom layout margins; SVG roots expose
`data-ticklabelsize`, `data-ticklabelcolor`, and `data-ticklabelweight` when
changed, and scenes export all three values.

### Labels and titles

```lua
fig:title("text")
fig:title("left aligned", { loc = "left" })
fig:title("right aligned", { loc = "right" })
fig:title("styled", { fontsize = 20, color = "#0f172a" })
fig:title("bold", { fontweight = "bold" })
fig:title("boxed", {
  backgroundcolor = "#f8fafc", backgroundalpha = 0.9,
  backgroundpad = 4, backgroundcorner = 6,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1.5,
  halocolor = "#ffffff", halowidth = 2.5, haloalpha = 0.9,
})
fig:xlabel("text")
fig:xlabel("x", { labelpad = 10, fontsize = 15, color = "#334155",
  fontweight = "bold", backgroundcolor = "#f8fafc",
  backgroundalpha = 0.9, backgroundpad = 3, backgroundcorner = 4,
  backgroundedgecolor = "#94a3b8", backgroundedgewidth = 1,
  halocolor = "#ffffff", halowidth = 2 })
fig:ylabel("y", { labelpad = 8, fontsize = 15, color = "#334155",
  fontweight = "bold" })
```

Arguments must be strings (empty strings are allowed). `xlabel` and `ylabel`
accept `labelpad` (number ≥ 0, default `0`) to increase the corresponding layout
margin and move the axis label away from the plot box; `fontsize` (number >
0), `color`, and `fontweight = "normal" | "bold"` style the label text. Root SVG metadata and scenes report
`xlabel_pad`/`ylabel_pad`, plus the resolved `*_fontsize`/`*_color` values. `title` accepts
`loc = "left"`, `"center"` (default), or `"right"` and aligns the title to the
axes box (Cartesian), canvas (pie/polar), or outer grid (subplots). Axis labels
accept `backgroundcolor`, `backgroundalpha`, `backgroundpad`,
`backgroundcorner`, `backgroundhatch`, `backgroundedgecolor`, `backgroundedgewidth`, and
`backgroundedgealpha`, `backgroundlinestyle`, `backgroundlinejoin`, and
`backgroundlinecap`. Titles and axis labels accept
`halocolor`, `halowidth`, and `haloalpha` text halos. Titles can also carry a
background box through `backgroundcolor`, `backgroundalpha`,
`backgroundpad`, `backgroundcorner`, `backgroundhatch`, `backgroundedgecolor`,
`backgroundedgewidth`, `backgroundedgealpha`, `backgroundlinestyle`,
`backgroundlinejoin`, `backgroundlinecap`, and `backgroundhatch` (also
accepted by `axis_label_style`). Calling
`title(text)` without options keeps the last alignment. Scenes export the
resolved `title_align`. `fontsize` (number > 0), `color`,
`fontweight = "normal" | "bold"`, `fontstyle = "normal" | "italic"`, and
`alpha` style the title; the resolved values are exported as
`title_fontsize`/`title_color`/`title_fontstyle`/`title_alpha` for Cartesian,
pie, and polar scenes. Subplot titles expose `fontweight` only. Axis labels
accept the same `fontstyle` and `alpha` options, exported as
`xlabel_*`/`ylabel_*`.

`fig:axis_label_style(opts)` applies one shared style to both axis labels.

| Option | Type | Default |
| --- | --- | --- |
| `fontsize` | number > 0 | current label size (`13`) |
| `color` | color string | current label color (`#222222`) |
| `fontweight` | `"normal"` or `"bold"` | current weight (`"normal"`) |
| `fontstyle` | `"normal"` or `"italic"` | current style (`"normal"`) |
| `alpha` | number in [0, 1] | current opacity (`1`) |
| `backgroundcolor` | color string | no background |
| `backgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `backgroundalpha` | number in [0, 1] | `0.9` |
| `backgroundpad` | number ≥ 0 | `2` |
| `backgroundcorner` | number ≥ 0 | `2` |
| `backgroundedgecolor` | color string | no outline |
| `backgroundedgewidth` | number ≥ 0 | `1` |
| `backgroundedgealpha` | number in [0, 1] | `1` |
| `backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |

It updates the same resolved fields consumed by `xlabel`/`ylabel`, including
shared background boxes and outlines, so later individual `xlabel`/`ylabel`
calls can override either side.

`fig:tick_label_style(opts)` applies one shared style to Cartesian tick labels.

| Option | Type | Default |
| --- | --- | --- |
| `fontsize` | number > 0 | current size (`11`) |
| `color` | color string | current color (`#222222`) |
| `fontweight` | `"normal"` or `"bold"` | current weight (`"normal"`) |
| `fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `alpha` | number in [0, 1] | `1` |
| `backgroundcolor` | color string | no background |
| `backgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `backgroundalpha` | number in [0, 1] | `0.9` |
| `backgroundpad` | number ≥ 0 | `2` |
| `backgroundcorner` | number ≥ 0 | `2` |
| `backgroundedgecolor` | color string | no outline |
| `backgroundedgewidth` | number ≥ 0 | `1` |
| `backgroundedgealpha` | number in [0, 1] | `1` |
| `backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `halocolor` | color string | no halo |
| `halowidth` | number ≥ 0 | `2.5` |
| `haloalpha` | number in [0, 1] | `1` |

The earlier `ticklabelsize`, `ticklabelcolor`, and `ticklabelweight` methods
remain available and update the same resolved fields. Scenes export
`ticklabel_fontstyle`, `ticklabel_alpha`, the `ticklabel_background*` fields,
and the halo fields alongside the existing tick-label metadata. Text is XML-escaped and invalid XML control
characters are replaced. The y label is rotated -90°.

### Annotations and arrows

```lua
fig:annotate("peak", 2.5, 4.1)
fig:annotate("peak", 2.5, 4.1, {
  xytext = { 3.5, 5.0 },
  color = "#444444",
  fontsize = 13,
  align = "center",
  arrow = { color = "#d62728", linewidth = 1.5, head = 8 },
})
```

Add a text label anchored at data coordinates `(x, y)`. With no `xytext`, the
text is drawn at the anchor. With `xytext = { tx, ty }`, the text is drawn at
that data position instead and can be connected to `(x, y)` with an arrow.
Annotations are rendered above the series and clipped to the plot rectangle.

| Option | Type | Default |
| --- | --- | --- |
| `xytext` | `{ x, y }` data coordinates | same as `(x, y)`; offset up-right when `arrow` is set |
| `color` | color string | `#222222` |
| `fontsize` | number > 0, in SVG user units | `12` |
| `fontweight` | `"normal"` or `"bold"` | `"normal"` |
| `fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `textalpha` | number in [0, 1] | `1` |
| `halocolor` | color string | no halo |
| `halowidth` | number ≥ 0 | `2.5` |
| `haloalpha` | number in [0, 1] | `1` |
| `align` | `"left"`, `"center"`, or `"right"` | `"left"` |
| `arrow` | boolean or options table | no arrow |
| `backgroundcolor` | color string | no background |
| `backgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `backgroundedgecolor` | color string | no border |
| `backgroundalpha` | number in [0, 1] | `1` |
| `backgroundpad` | number ≥ 0 | `3` |
| `backgroundradius` | number ≥ 0 | `2` |
| `backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `backgroundlinewidth` | number ≥ 0 | `1` |
| `backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `rotation` | number in [-180, 180], degrees | `0` |

`rotation` rotates the text around its anchor; background boxes stay
axis-aligned. `backgroundcolor` draws a rounded `annotation-background` box behind the text
using approximate Helvetica/Arial metrics; the edge, opacity, and padding are
optional, and the other background options require `backgroundcolor`. The
border honors `backgroundradius`, `backgroundlinestyle`, and
`backgroundlinewidth`.
Background boxes work for Cartesian and polar annotations and are exported in
scenes. `arrow = true` draws a leader line from the text to `(x, y)` using the
annotation color. It also accepts a table with `color`, `linewidth` (or
`width`), `head` (or `headsize`), `headwidth`, `linestyle`, `alpha`,
`capstyle`, `headlinejoin`, `headlinestyle`, `shrink`, `headedgecolor`, and
`headedgewidth` values;
`backgroundedgealpha` fades the background outline. `head` is the arrowhead length in SVG user
units and defaults to `8`; `headwidth` multiplies that length for the head
width (default `0.5`). `linestyle` accepts solid/dashed/dotted, `capstyle`
accepts round/butt/square, `headlinejoin` accepts miter/round/bevel,
`headlinestyle` accepts solid/dashed/dotted/none, and `alpha` fades the line
and head, and `shrink` leaves
a non-negative gap before the target point. `headedgecolor`/`headedgewidth`
outline the arrow head; `headcolor`, `headhatch`, `headalpha`, `headfillalpha`,
`headedgealpha`, and `shaftalpha` independently style head fill/outline and
shaft opacity. Text halos use `halocolor`/`halowidth`/`haloalpha`. Set
`arrow = false` or omit it for plain text. If `arrow` is enabled without `xytext`, the label is offset slightly
up-right so the leader line is visible.

Annotation coordinates use the same data space and log transformations as
series. On a logarithmic axis, both the annotated point and any `xytext`
coordinates must be strictly positive. Annotations do not affect automatic axis
ranging; use `xlim`/`ylim` if a label needs to sit outside the data extents.
Unknown options, invalid colors/alignment/font sizes, and malformed `xytext` or
`arrow` tables raise a `luaplotlib:` error.

### `fig:twinx()`

Create a secondary y axis sharing the x axis. The returned object supports
`plot`, `scatter`, `errorbar`, and `bar`, plus `ylim`, `yscale`, and `ylabel`.
It renders on the right with independent ticks and a right-side label.

### `fig:twiny()`

Create a secondary x axis sharing the y axis. The returned object supports
`plot`, `scatter`, and `errorbar`, plus `xlim`, `xscale`, `xlabel`, and
`xtick_format`. It renders on the top with independent ticks and label.

### Limits

```lua
fig:xlim(minimum, maximum)
fig:ylim(minimum, maximum)
```

Both values must be finite and `minimum < maximum`. Explicit limits replace
auto-ranging for that axis. Data outside the limits is clipped to the axes
rectangle. Tick values are chosen with "nice" linear spacing inside the limits,
or with logarithmic decade ticks when that axis uses a log scale. Log limits
must be strictly positive.

### Axis scales

```lua
fig:xscale("log")
fig:yscale("log")
fig:xscale("linear")   -- restore the default
fig:yscale("linear")
```

| Method | Type | Default |
| --- | --- | --- |
| `xscale` | `"linear"` or `"log"` | `"linear"` |
| `yscale` | `"linear"` or `"log"` | `"linear"` |

The same values can be supplied in `plt.figure({ xscale = "log", yscale = "log" })`.
Logarithmic axes are base 10. They require strictly positive data on the scaled
axis; zero, negative, `NaN`, and infinite values raise a `luaplotlib:` error at
render time. For `xscale = "log"`, bar positions and histogram edges must also
be positive; a bar's derived left edge is clipped to the axis if it would cross
zero. On a log y axis, zero-count histogram bins are omitted rather than treated
as data, and bars grow from the bottom of the visible plot area because zero is
not representable.

### Aspect ratio

```lua
fig:aspect("auto")    -- restore the adaptive plot box
fig:aspect("equal")   -- one x unit equals one y unit on screen
fig:aspect(0.5)       -- one y unit is half as tall as one x unit is wide
```

The optional aspect constraint shrinks the plot box inside the normal layout
margins and centers it; labels, ticks, legends, and colorbars keep their usual
outside positions. `"equal"` is shorthand for `1`, and `"auto"` clears the
constraint. Numeric values must be positive. An extreme ratio that leaves less
than a drawable plot box raises an error when the figure is rendered. On log
axes the constraint uses the transformed (decade) spans. Only the primary x/y
axes define the ratio when twin axes are present. SVG roots add `data-aspect`,
`data-plot-width`, and `data-plot-height` when aspect is active; scene export
adds `aspect`, `aspect_mode`, and `aspect_adjustable = "box"`.

### Grid

```lua
fig:grid(true)
fig:grid(false)
fig:grid()       -- same as true
fig:grid(true, { axis = "x" })
fig:grid(true, { axis = "both", minor = true })
```

Grid is off by default. Grid lines align with the rendered x and y ticks and are
drawn behind series. `axis` selects `"x"`, `"y"`, or `"both"`; `minor = true`
adds a fainter minor grid at the minor tick intervals. Minor grid lines use the
`grid-minor` group and `minor-grid-line` class, and the SVG root reports
`data-minor-grid="true"`.

`alpha` sets the major-grid stroke opacity. Minor lines inherit the major
color, width, and dash pattern, defaulting to 65% of the major width and 60% of
its opacity. Override them independently with `minor_color`,
`minor_linewidth`, `minor_linestyle`, and `minor_alpha`; the minor style still
requires `minor = true` to draw. `xcolor`/`ycolor` and `xalpha`/`yalpha`
override the grid strokes per direction, and `capstyle` accepts
`"round"`, `"butt"`, or `"square"`. Minor lines accept independent directional
overrides through `minor_xcolor`/`minor_ycolor`, `minor_xalpha`/`minor_yalpha`,
and `minor_capstyle`, falling back to the major directional settings when
omitted. `to_scene()` exports resolved `grid_style` (including directional
overrides and `capstyle`) and, when the minor grid is enabled,
`minor_grid_style` objects with color, width, style, alpha, directional
overrides, and cap style.

### `fig:minorticks([enabled[, opts]])`

```lua
fig:minorticks(true)
fig:minorticks(false)
fig:minorticks(true, { axis = "y" })
```

Minor tick marks are off by default. On linear axes each major interval is
divided into five parts by default; `opts.subdivisions` accepts an integer in
[2, 10] to choose a different count. On logarithmic axes the 2–9 mantissas of
each decade are always used, regardless of `subdivisions`. Values that coincide
with a major tick are omitted. `opts.axis` can be `"x"`, `"y"`, or `"both"` and is independent from the
minor grid setting. `opts.zorder = "front"` draws grid lines above series but
below annotations and axes; the default is `"back"`. Minor marks and minor grid lines
use the same subdivision count. The SVG root exposes `data-minor-subdivisions`
and the scene reports `minor_subdivisions`; marks use the `minor-tick-mark`
class. Minor marks are skipped for categorical axes.

### Legend

```lua
fig:legend()
fig:legend({ loc = "lower left", frame = false })
```

No options are required.

| Option | Type | Default |
| --- | --- | --- |
| `loc` | corners, edge centers, `"center"`, or `"best"` | `"upper right"` |
| `frame` | boolean | `true` |
| `framealpha` | number in [0, 1] | `0.92` |
| `frameedgealpha` | number in [0, 1] | `1` |
| `facecolor` | color string | `#ffffff` |
| `framehatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `edgecolor` | color string | `#bbbbbb` |
| `borderpad` | number ≥ 0 | `8` |
| `handlelength` | number ≥ 0 | `20` |
| `handleheight` | number > 0, patch swatch height | `9` |
| `handlelinewidth` | number ≥ 0, line/arrow swatch stroke | series default |
| `handlemarkersize` | number > 0, scatter swatch radius | `4` |
| `handlealpha` | number in [0, 1] | `1` |
| `handleedgecolor` | color string | no outline |
| `handleedgewidth` | number ≥ 0, swatch outline width | `1` |
| `handleedgealpha` | number in [0, 1], swatch outline opacity | `handlealpha` |
| `labelspacing` | number ≥ 0, vertical row gap | `9` |
| `columnspacing` | number ≥ 0, horizontal column gap | `borderpad` |
| `handletextpad` | number ≥ 0 | `8` |
| `borderaxespad` | number ≥ 0, axes inset | `borderpad` |
| `titlepad` | number ≥ 0 | `0` |
| `fontsize` | number > 0 | `11` |
| `fontweight` | `"normal"` or `"bold"` | `"normal"` |
| `fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `labelcolor` | color string | `#222222` |
| `labelalpha` | number in [0, 1] | `1` |
| `framelinewidth` | number ≥ 0 | `1` |
| `framelinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `framelinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `framelinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `framelinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `framelinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `framecorner` | number ≥ 0, frame corner radius | `3` |
| `title_fontweight` | `"normal"` or `"bold"` | `"bold"` |
| `title_fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `title_backgroundcolor` | color string | no background |
| `title_backgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `title_backgroundalpha` | number in [0, 1] | `0.9` |
| `title_backgroundpad` | number ≥ 0 | `2` |
| `title_backgroundcorner` | number ≥ 0 | `2` |
| `title_backgroundedgecolor` | color string | no outline |
| `title_backgroundedgewidth` | number ≥ 0 | `1` |
| `title_backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `title_backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `title_backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `title_fontsize` | number > 0 | `fontsize` |
| `titlecolor` | color string | `#222222` |
| `titlealpha` | number in [0, 1] | `1` |
| `title_align` | `"left"`, `"center"`, or `"right"` | `"left"` |
| `markerfirst` | boolean | `true` |
| `ncol` | integer in [1, 6] | `1` |
| `title` | string | none |

The accepted locations are the four corners, `"upper center"`,
`"lower center"`, `"center left"`, `"center right"`, `"center"`, and `"best"`.
`framealpha`, `frameedgealpha`, `facecolor`, and `edgecolor` style the frame
independently;
`framelinestyle`/`framecorner` style its border. `handleedgewidth` and
`handleedgealpha` style swatch outlines independently from `handlealpha`.
`title_background*` draw an optional title box with independent fill, opacity,
padding, corner radius, and outline; `labelbackground*` does the same for each
legend entry label; their plural arrays apply one value per entry.
`labelhalocolor`/`labelhalowidth` and `titlehalocolor`/`titlehalowidth` add
paint-order halos with shared `haloalpha`; `labelhalocolors`,
`labelhalowidths`, and `labelhaloalphas` override label halo styles per entry,
and `labelbackgroundedgewidths` varies label box outlines per entry;
`labelbackgroundedgealpha`/`labelbackgroundedgealphas` fade label box
outlines, `title_backgroundedgealpha` fades the legend title box outline, and
`titlehaloalpha` overrides the title halo opacity.
`labelcolors`/`labelalphas` style label fill and opacity per entry;
`handlealphas`, `handlecolors`, `handleedgecolors`, `handlemarkersizes`,
`handlelinewidths`, `handleheights`, `handleedgealphas`, and
`handleedgewidths` style swatch opacity, colors, geometry, and outlines per
entry; `handlemarkers`, `handlemarkerangles`, `handlelinestyles`,
`handlemarkerfillalphas`, and `handleedgelinestyles` add per-entry marker
shape/angle, line dashes, marker fill opacity, and outline dashes.
`handlelinecap`/`handlelinecaps` style swatch line caps,
`handlelinejoin`/`handlelinejoins` style swatch line joins,
`handleedgejoin` joins swatch outlines (rectangles and markers), and
`handleedgecap`/`handleedgecaps` cap swatch outlines.
`borderpad` expands the frame around its contents, `handlelength` sets the
swatch length, and `fontsize` scales labels and frame geometry on Cartesian and
polar legends. `fontweight` styles entry labels; `title_fontweight` and
`title_fontsize` style only the title, independently of labels.
`markerfirst = false` places the label before its swatch, and `title_align`
aligns the legend title independently of the entries. Only series with a non-empty
`label` appear. Swatches reflect the series type
(line, point, bar, or error bar). Calling `legend()` with no labeled series
produces no legend box. In polar figures `"best"` searches for the placement
that covers the fewest labels and data points; Cartesian figures currently
resolve `"best"` to the upper-right corner. Cartesian scene roots export a
`legend_style` object when a legend was requested, and polar scene legends carry
the same frame and spacing fields.

### `fig:to_svg()`

Returns the complete SVG document as a string. There is no I/O. Repeated calls
on an unchanged figure are deterministic.

### `fig:savefig(path)`

Writes the same SVG returned by `to_svg()` to `path` in binary mode and returns
the path. It does not create parent directories. Use `to_svg()` if you need the
string instead. File-open and write failures raise a `luaplotlib:` error.

## Subplots

`plt.subplots(rows, cols, opts)` returns a subplot figure and a row-major matrix
of independent axes figures:

```lua
local fig, axes = plt.subplots(2, 2, { width = 900, height = 700 })
axes[1][1]:plot(x, y)
axes[2][2]:imshow(matrix)
fig:title("Grid", { fontstyle = "italic", alpha = 0.85 })
fig:xlabel("shared x")
fig:ylabel("shared y")
fig:axis_label_style({ fontsize = 13, color = "#334155",
  fontweight = "bold", fontstyle = "italic", alpha = 0.8 })
fig:savefig("grid.svg")
```

The subplot figure supports `title`, `xlabel`, `ylabel`,
`axis_label_style`, `savefig`, `to_svg`, `axes_at`, and
`share_limits("x" or "y"[, index])`. `gap` and `margin` are configurable, as
are extra `wspace`/`hspace` gaps and independent `left`/`right`/`top`/`bottom`
margins. Scenes export the resolved layout values as `wspace`, `hspace`,
`left`, `right`, `top`, and `bottom`.

## Automatic ranging and ticks

- Automatic limits cover all series extents plus a 5% margin.
- Bars and histograms keep their zero baseline at the axis edge rather than
  padding into negative space when all values are on one side of zero.
- Linear tick spacing is a "nice" multiple: 1, 2, 2.5, or 5 times a power of ten.
- Log axes range in base-10 space and prefer decade ticks (`0.1`, `1`, `10`,
  `100`, …). Narrow ranges fall back to 1/2/2.5/5 mantissas, and very large
  spans are thinned so labels do not collide.
- The number of ticks adapts to the axes size (roughly 3–8 per axis).
- Minor ticks subdivide each linear major interval into five parts, or use the
  2–9 mantissas per decade on log axes, and never duplicate a major value.
- Tick labels use compact decimal/scientific formatting.
- Categorical bar positions replace numeric x tick labels.
- Linear and base-10 logarithmic x/y axes, date-formatted x labels, twin axes,
  and polar axes are supported.

## Color cycle

The default color cycle is Matplotlib tab10-inspired:

`#1f77b4`, `#ff7f0e`, `#2ca02c`, `#d62728`, `#9467bd`, `#8c564b`, `#e377c2`,
`#7f7f7f`, `#bcbd22`, `#17becf`.

Colors can be given as `#RGB`, `#RRGGBB`, or CSS color names. Values that do not
match these forms raise errors.

## SVG contract

`to_svg()` produces a standalone SVG 1.1 document:

- XML declaration and `xmlns="http://www.w3.org/2000/svg"`
- Root `width`, `height`, and `viewBox`, plus `data-dpi`, `data-xscale`,
  `data-yscale`, `data-minorticks`, `data-minor-subdivisions`, and
  `data-minor-grid` metadata. Aspect-
  constrained figures also add `data-aspect`, `data-plot-width`, and
  `data-plot-height`
- White background rectangle
- A clip path limiting series and annotations to the axes rectangle
- Groups with classes such as `figure`, `grid`, `grid-minor`, `series-layer`,
  `series-line`, `series-scatter`, `series-hist`, `series-bar`, `series-axline`,
  `series-fill`, `series-fillx`, `series-stem`, `series-quiver`,
  `series-hexbin`, `series-eventplot`, `series-box`, `series-violin`,
  `hist-step`, `hist-step-filled`, `step-fill`, `event`,
  `errorbar-limit-lower`, `errorbar-limit-upper`, `errorbar-limit-left`,
  `errorbar-limit-right`, `box-mean-marker`,
  `box-mean-line`, `box-notch`, `violin-mean-marker`, `violin-mean-line`,
  `annotation-layer`, `annotation`,
  `annotation-text`, `annotation-arrow`, `axes`, `ticks`, `minor-tick-mark`,
  `xlabel`, `ylabel`, `title`, and `legend`
- Quiver groups add `quiver-arrow`, `quiver-shaft`, and `quiver-head`; hexbin
  groups add `hexbin-cell` and, when enabled, a `hexbin-colorbar` group
- No scripts, embedded images, or external references/hrefs
- User text XML-escaped; invalid control characters replaced with U+FFFD
- No external fonts; text uses a generic Helvetica/Arial/sans-serif stack

The output is intended for browsers, SVG viewers, and conversion tools. It has
no raster dependencies and no JavaScript.

## Errors

Errors are raised as Lua errors with a `luaplotlib:` prefix. Invalid input
includes, but is not limited to:

- non-positive/non-finite figure dimensions or dpi
- unknown option keys
- invalid colors, line styles, markers, alpha, or legend locations
- invalid axis scale names (anything other than `"linear"` or `"log"`)
- non-positive data or limits on a logarithmic axis
- empty/non-numeric/multi-dimensional data
- mismatched x/y or labels/values lengths
- `NaN`/infinite values
- reversed or empty axis limits
- unordered image extents or unknown image origins
- contour coordinate vectors whose lengths do not match the matrix
- non-positive aspect ratios that leave no drawable plot box
- invalid quiver pivots, scales, arrow caps, or vector lengths
- invalid hexbin grids, minimum counts, value ranges, or colorbar ticks
- invalid eventplot orientations, row offset/length arrays, or non-positive
  lengths
- invalid histogram histtype names
- invalid boxplot orientations or non-boolean mean options
- invalid violin mean options
- eventplot color or label arrays whose length does not match the rows
- negative bar, barh, broken_barh, or histogram line widths
- malformed broken_barh ranges or non-positive broken_barh widths/heights
- pie explode values outside [0, 0.5] or non-boolean shadow options
- invalid image colorbar tick counts, labels, out-of-range tick values, or alpha
- unknown title alignment or legend location values
- negative marker edge widths or invalid marker face/edge colors
- non-positive errorbar `errorevery` values
- non-boolean ECDF complementary values
- malformed multi-series bar color lists
- annotation background options without a background color
- negative axis label padding, non-positive axis label font sizes, or invalid label colors
- negative or malformed legend border padding/handle lengths
- pie label/percentage distances outside [0.01, 2]
- invalid pie wedge edge colors or negative line widths
- non-positive pie label/percentage sizes or invalid text colors
- quiver color arrays with wrong lengths or invalid colors
- eventplot event color arrays with wrong lengths or invalid colors
- non-boolean boxplot notch flags, negative `whis`, or non-boolean
  `showfliers`
- non-boolean pie `counterclock` flags
- hist2d edge tables that are too short, non-increasing, or combined with
  `range`
- errorbar `ecolor` arrays with wrong lengths or invalid colors
- non-positive legend font sizes or invalid title/axis-label font weights
- polar errorbar style arrays with wrong lengths or invalid values
- polar quiver color/linewidth arrays with wrong lengths or invalid values
- non-boolean legend markerfirst values or invalid legend title alignment
- polar bar edge/width/alpha arrays with wrong lengths or invalid values
- invalid pie labelweight/pctweight, scalar/per-slice halo/background, or label/percentage text values
- invalid tick/annotation/legend font weights
- barh height arrays with wrong lengths or values outside [0.01, 1]
- eventplot linestyle arrays with wrong lengths or invalid styles
- invalid grid zorder values
- contour label font sizes, colors, or formats
- scatter markerangle arrays with wrong lengths or non-numeric values
- non-boolean boxplot showmedians values
- invalid legend title font weights
- negative subplot wspace/hspace/margins
- quiver head arrays with wrong lengths or negative values
- stem linewidth or markersize arrays with wrong lengths or invalid values
- errorbar capsize arrays with wrong lengths or negative values
- quiver/polar quiver head arrays with wrong lengths or negative values
- quiver headwidth arrays with wrong lengths or negative values
- polar quiver headwidth arrays with wrong lengths or negative values
- errorbar/stem markeredgewidth arrays with wrong lengths or negative values
- stem markerfacecolor arrays with wrong lengths or invalid colors
- bar width arrays on grouped or multi-series calls
- bar bottom/barh left arrays with wrong lengths or stacked bar conflicts
- barh xerr arrays or x-error style arrays with wrong lengths/invalid values
- bar yerr style arrays with wrong lengths or out-of-range opacity
- invalid bar value-label colors, sizes, weights, offsets, or formats
- invalid per-bar bar/barh hatch/style/opacity arrays
- invalid bar value-label rotation or background settings
- invalid title/axis-label/tick-label text/background/halo, shared styles, or legend text styles/opacity
- invalid broken_barh per-range colors/hatches/styles/opacity arrays
- invalid boxplot outline/summary widths, mean-marker arrays, marker names, or colors
- invalid violin outline/summary widths, marker names, or colors
- invalid stem per-point color/style/marker/opacity/rotation arrays
- invalid per-bin histogram colors/hatches/styles/opacity arrays
- invalid histogram value-label colors, sizes, weights, formats, scalar/per-bin rotations, or backgrounds
- invalid stackplot per-series opacity, edge, width, style, or hatch arrays
- invalid errorbar error styles/caps/opacity or per-point marker color/opacity/rotation arrays
- invalid polar errorbar error styles/caps/opacity or marker color/opacity/rotation arrays
- invalid polar bar value-label colors, sizes, weights, formats, opacity, offsets, backgrounds, or halos
- invalid polar bar per-bar outline styles/opacity or label color arrays
- invalid bar/barh error line styles or cap styles
- invalid colorbar width/tick/title sizes or colors
- invalid colorbar frame/title/tick-background/halo widths/colors/spacing, tick formats, weights, rotation, or opacity
- invalid legend label/title colors, opacity, frame widths, spacing values, or handle styles
- invalid bar/barh align values
- violin bandwidth arrays with wrong lengths or non-positive values
- contour linewidth/linestyle arrays with wrong lengths or invalid styles
- quiver/polar quiver alpha arrays with wrong lengths or out-of-range values
- polar contour style arrays with wrong lengths or invalid styles
- boxplot flier style arrays with wrong lengths or invalid marker/color values
- non-positive 3-D distance, box-aspect values, or series sizes
- invalid 3-D line styles, marker names, opacity, tick counts, or box flags
- invalid 3-D title/label/tick backgrounds/halos, sizes, colors, weights, or box widths
- invalid 3-D per-point line/scatter marker arrays, per-row surface style arrays, box styles, text styles, or non-positive sizes
- invalid Cartesian spine styles, tick widths/lengths, minor ticks, or label padding
- invalid polar frame/grid colors, widths, styles, opacity, tick typography, backgrounds, or halos
- pie slice style arrays with wrong lengths or invalid colors/hatches/distances
- pie text style arrays with wrong lengths or invalid colors/weights
- pie leader arrays with wrong lengths or invalid colors/styles/opacity
- invalid pie shadow colors, opacity, offsets, or per-slice visibility arrays
- invalid annotation arrow head widths, line styles, opacity, caps, or shrink
- box/violin width arrays with wrong lengths or out-of-range values
- errorbar markersize/elinewidth arrays with wrong lengths or invalid values
- eventplot linewidth arrays with wrong lengths or negative values
- non-boolean box component visibility flags
- negative quiver head widths, non-positive legend title sizes
- bar/barh/hist edge-color arrays with wrong lengths or invalid colors
- box/violin color/alpha/edge-color arrays with wrong lengths or invalid values
- bar/barh/hist linewidth arrays with wrong lengths or negative values
- pie alpha arrays with wrong lengths or values outside [0, 1]
- quiver linewidth arrays with wrong lengths or negative values
- eventplot alpha arrays with wrong lengths or values outside [0, 1]
- scatter edgecolor arrays whose length does not match the points
- malformed errorbar y or x limit flags
- non-boolean step fill flags or alpha values outside [0, 1]
- non-increasing or too-short explicit histogram bin edges, or bins combined with range
- per-point scatter linewidth arrays with wrong lengths or negative values
- unsupported hexbin/hist2d color norms or log norm with negative vmin
- non-boolean hist2d show_empty values
- scatter alpha arrays whose length does not match the points
- stem orientations outside vertical/horizontal
- quiver angles outside xy/uv
- non-positive tick label sizes or invalid tick label colors
- histogram hatches on stepped outlines or unsupported patterns
- violin orientations other than vertical/horizontal
- non-boolean pie rotatelabels values
- unsupported fill/span hatch patterns
- non-positive title font sizes or invalid title colors
- scatter marker arrays whose length does not match the points
- annotation rotations outside [-180, 180]
- invalid errorbar/stem marker face/edge colors or widths
- eventplot linestyles outside the shared set
- barh hatch patterns outside the shared set
- writing to a nonexistent directory

## Polar axes

Polar figures are created with `plt.polar(theta, r, opts)` or by calling
`fig:polar(theta, r, opts)`. `theta` is in radians unless `degrees = true` or
`theta_unit = "degrees"` is passed; `r` may be negative. `fig:polar_scatter`,
`fig:polar_bar`, and `fig:polar_errorbar` add markers, radial wedges, and
radial/angular uncertainty; `fig:polar_quiver` draws local-basis vector arrows;
`fig:polar_streamplot` integrates grid-sampled vector fields into streamlines;
`fig:polar_heatmap` projects a matrix as annular cells; `fig:polar_contour`
overlays projected isolines of the same matrix.
`fig:polar_annotate` (or `fig:annotate` on a polar figure) adds text and
optional arrows at `(theta, r)` coordinates. `fig:polar_config` changes the
zero location, theta direction, radial limit, and explicit grids.

The radial limit is selected automatically from the largest absolute radius,
including the extents of radial error bars, annotation targets, heatmaps,
contours, and streamplot grids; the default angular grid has spokes every 45
degrees and the radial
grid uses "nice" steps. An explicit `rmax` must cover every series value,
error-bar extent, annotation target, heatmap/contour extent, and `rgrids`
entry. The polar renderer draws the grid and tick labels itself, so `grid`,
`xlim`/`ylim`, `xscale`/`yscale`, and twin axes do not apply. Radial tick
numbers draw above the series with a white halo so filled bars and heatmaps do
not hide them; the outermost baseline is clamped inside the frame. The title,
facecolor, ARIA label, `to_html`, and `savefig` remain available, and
`to_scene()` exports the polar schema described below.

The SVG root sets `data-polar="true"`, `data-theta-unit="radians"`,
`data-theta-zero`, and `data-theta-direction`. The `polar` group exposes
`data-cx`, `data-cy`, `data-radius`, and `data-rmax` for tests and for
coordinate-aware tooling. Series are clipped to the polar circle and rendered
with classes `polar-line`, `polar-scatter`, `polar-bar`,
`polar-errorbar-r`, `polar-errorbar-theta`, `polar-errorbar-cap`,
`polar-quiver-arrow`, `polar-quiver-shaft`, `polar-quiver-head`,
`polar-streamline`, `polar-streamline-path`, `polar-stream-arrow`,
`polar-contour-line`, `polar-contour-label`, and `polar-frame`, plus
`polar-spoke`, `polar-circle`, `theta-tick`, `r-tick`, `annotation-text`,
`polar-legend`, and `polar-colorbar` for the grid, annotations, legend, and
colorbar. Heatmap legend swatches use `legend-swatch-step`.

## Colorbar styling

`fig:colorbar_style(opts)` configures every colorbar in the figure. It returns
the figure for chaining.

| Option | Type | Default |
| --- | --- | --- |
| `width` | number ≥ 4, SVG user units | `16` |
| `ticksize` | number > 0 | `10` |
| `tickcolor` | color string | `#222222` |
| `labelsize` | number > 0 | `11` |
| `labelcolor` | color string | `#222222` |
| `framecolor` | color string | `#333333` |
| `framelinewidth` | number ≥ 0 | `1` |
| `framelinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `framelinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `framelinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `framecorner` | number ≥ 0 | `0` |
| `framealpha` | number in [0, 1] | `1` |
| `ticklength` | number ≥ 0 | `4` |
| `labelpad` | number ≥ 0 | `4` |
| `titlepad` | number ≥ 0 | `14` |
| `tickformat` | `string.format` pattern or function | tick formatting |
| `tickweight` | `"normal"` or `"bold"` | `"normal"` |
| `tickfontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `tickalpha` | number in [0, 1] | `1` |
| `titleweight` | `"normal"` or `"bold"` | `"normal"` |
| `titlefontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `titlealpha` | number in [0, 1] | `1` |
| `titlebackgroundcolor` | color string | no background |
| `titlebackgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `titlebackgroundalpha` | number in [0, 1] | `0.9` |
| `titlebackgroundpad` | number ≥ 0 | `2` |
| `titlebackgroundcorner` | number ≥ 0 | `2` |
| `titlebackgroundedgecolor` | color string | no outline |
| `titlebackgroundedgewidth` | number ≥ 0 | `1` |
| `titlebackgroundedgealpha` | number in [0, 1] | `1` |
| `titlebackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `titlebackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `titlebackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `tickbackgroundcolor` | color string | no background |
| `tickbackgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `tickbackgroundhatches` | one hatch pattern per tick | `tickbackgroundhatch` |
| `tickbackgroundalpha` | number in [0, 1] | `0.9` |
| `tickbackgroundpad` | number ≥ 0 | `2` |
| `tickbackgroundcorner` | number ≥ 0 | `2` |
| `tickbackgroundedgecolor` | color string | no outline |
| `tickbackgroundedgewidth` | number ≥ 0 | `1` |
| `tickbackgroundcolors` | one color per tick | `tickbackgroundcolor` |
| `tickbackgroundalphas` | one opacity per tick | `tickbackgroundalpha` |
| `tickbackgroundpads` | one padding per tick | `tickbackgroundpad` |
| `tickbackgroundcorners` | one corner radius per tick | `tickbackgroundcorner` |
| `tickbackgroundedgecolors` | one outline color per tick | `tickbackgroundedgecolor` |
| `tickbackgroundedgewidths` | one outline width per tick | `tickbackgroundedgewidth` |
| `tickbackgroundedgealphas` | one outline opacity per tick | `tickbackgroundedgealpha` |
| `tickbackgroundedgealpha` | number in [0, 1] | `1` |
| `tickbackgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `tickbackgroundlinestyles` | one outline style per tick | `tickbackgroundlinestyle` |
| `tickbackgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `tickbackgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `tickbackgroundlinejoins` | one outline join per tick | `tickbackgroundlinejoin` |
| `titlehalocolor` | color string | no halo |
| `titlehalowidth` | number ≥ 0 | `2.5` |
| `titlehaloalpha` | number in [0, 1] | `haloalpha` |
| `tickhalocolor` | color string | no halo |
| `tickhalowidth` | number ≥ 0 | `2.5` |
| `tickhalocolors` | one halo color per tick | `tickhalocolor` |
| `tickhalowidths` | one halo width per tick | `tickhalowidth` |
| `tickhaloalphas` | one halo opacity per tick | `tickhaloalpha` |
| `tickhaloalpha` | number in [0, 1] | `haloalpha` |
| `tickfontstyles` | one `"normal"`/`"italic"` per tick | `tickfontstyle` |
| `tickweights` | one `"normal"`/`"bold"` per tick | `tickweight` |
| `ticksizes` | one number > 0 per tick | `ticksize` |
| `tickformats` | one format string/function per tick | `tickformat` |
| `tickcolors` | one color per tick | `tickcolor` |
| `tickalphas` | one opacity per tick | `tickalpha` |
| `ticklinewidth` | number ≥ 0 | `1` |
| `ticklinewidths` | one line width per tick | `ticklinewidth` |
| `tickcapstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `tickcapstyles` | one cap style per tick | `tickcapstyle` |
| `ticklinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `ticklinestyles` | one line style per tick | `ticklinestyle` |
| `ticklinealpha` | number in [0, 1] | `tickalpha` |
| `ticklinealphas` | one line opacity per tick | `ticklinealpha` |
| `ticklabelalpha` | number in [0, 1] | `tickalpha` |
| `ticklabelalphas` | one label opacity per tick | `ticklabelalpha` |
| `ticklengths` | one tick mark length per tick | `ticklength` |
| `tickrotations` | one rotation per tick | `tickrotation` |
| `labelpads` | one label pad per tick | `labelpad` |
| `haloalpha` | number in [0, 1] | `1` |
| `tickrotation` | number, degrees | `0` |

`width` also adjusts the reserved right margin. Tick marks and tick labels use
`ticksize`/`tickcolor`; the rotated colorbar title uses
`labelsize`/`labelcolor`. `framecolor`/`framelinewidth`/`framelinestyle` style the frame,
`ticklength` sets tick mark length, `labelpad` separates ticks from labels, and
`titlepad` separates labels from the title, `tickformat` formats numeric
labels, `tickweight`/`titleweight` control font weight,
`tickfontstyle`/`titlefontstyle` italicize text, `tickalpha`/`titlealpha`
fade text, `tickrotation` rotates labels, and `framealpha` fades the frame.
`titlebackground*` optionally backs the rotated title with a box;
`tickbackground*` does the same for individual tick labels. The plural
`tickbackgroundcolors`, `tickbackgroundalphas`, `tickbackgroundpads`,
`tickbackgroundcorners`, `tickbackgroundedgecolors`,
`tickbackgroundedgewidths`, `tickbackgroundedgealphas`, `tickhalocolors`,
`tickhalowidths`, `tickhaloalphas`, `tickcolors`, `tickalphas`,
`ticklengths`, `tickrotations`, `labelpads`, `tickfontstyles`, `tickweights`,
`ticksizes`, and `tickformats` apply one value per rendered tick and must match
the tick count.
`titlehalocolor`/`titlehalowidth` and `tickhalocolor`/`tickhalowidth` add
paint-order halos with shared `haloalpha`. The same settings apply to Cartesian
value colorbars and the polar heatmap/contour colorbar, and scenes export
`colorbar_style`.

## Axes styling

`fig:axes_style(opts)` styles Cartesian spines and tick marks.

| Option | Type | Default |
| --- | --- | --- |
| `spinecolor` | color string | `#333333` |
| `spinelinewidth` | number ≥ 0 | `1` |
| `spinelinstyles` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `tickcolor` | color string | `#333333` |
| `tickwidth` | number ≥ 0 | `1` |
| `ticklength` | number ≥ 0 | `5` |
| `minortickcolor` | color string | `tickcolor` |
| `minortickwidth` | number ≥ 0 | `tickwidth` |
| `minorticklength` | number ≥ 0 | 60% of `ticklength` |
| `ticklabelpad` | number ≥ 0 | `0` |
| `spinealpha` | number in [0, 1] | `1` |
| `tickalpha` | number in [0, 1] | `1` |
| `minortickalpha` | number in [0, 1] | `1` |
| `tickcapstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `minortickcapstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `spinecapstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `spinejoinstyle` | `"miter"`, `"round"`, or `"bevel"` | SVG default |

Major tick length and the corresponding label offsets use `ticklength`;
`ticklabelpad` adds extra distance between ticks and labels. `spinealpha`,
`tickalpha`, and `minortickalpha` fade spines/ticks, while `tickcapstyle` and
`minortickcapstyle` set their line caps. Twin axes inherit the same style. Scenes export
`axes_style`.

## Polar axes styling

`fig:polar_axes_style(opts)` styles the polar frame, grid, and tick labels.

| Option | Type | Default |
| --- | --- | --- |
| `frame_color` | color string | `#333333` |
| `frame_width` | number ≥ 0 | `1` |
| `frame_linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `frame_alpha` | number in [0, 1] | `1` |
| `frame_capstyle` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `grid_color` | color string | `#d9d9d9` |
| `grid_width` | number ≥ 0 | `1` |
| `grid_linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `grid_alpha` | number in [0, 1] | `1` |
| `theta_grid_color` | color string | `grid_color` |
| `r_grid_color` | color string | `grid_color` |
| `theta_grid_alpha` | number in [0, 1] | `grid_alpha` |
| `r_grid_alpha` | number in [0, 1] | `grid_alpha` |
| `grid_capstyle` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `theta_grid_capstyle` | `"round"`, `"butt"`, or `"square"` | `grid_capstyle` |
| `r_grid_capstyle` | `"round"`, `"butt"`, or `"square"` | `grid_capstyle` |
| `theta_grid_width` | number ≥ 0 | `grid_width` |
| `r_grid_width` | number ≥ 0 | `grid_width` |
| `theta_grid_linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `grid_linestyle` |
| `r_grid_linestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `grid_linestyle` |
| `tick_color` | color string | `#222222` |
| `tick_fontsize` | number > 0 | angular `11`, radial `10` |
| `theta_tick_fontsize` | number > 0 | `tick_fontsize` |
| `r_tick_fontsize` | number > 0 | `tick_fontsize` |
| `tick_weight` | `"normal"` or `"bold"` | `"normal"` |
| `theta_tick_weight` | `"normal"` or `"bold"` | `tick_weight` |
| `r_tick_weight` | `"normal"` or `"bold"` | `tick_weight` |
| `tick_fontstyle` | `"normal"` or `"italic"` | `"normal"` |
| `theta_tick_color` | color string | `tick_color` |
| `r_tick_color` | color string | `tick_color` |
| `tick_alpha` | number in [0, 1] | `1` |
| `theta_tick_alpha` | number in [0, 1] | `tick_alpha` |
| `r_tick_alpha` | number in [0, 1] | `tick_alpha` |
| `tick_backgroundcolor` | color string | no background |
| `tick_backgroundhatch` | hatch pattern, `/`, `\`, `|`, `-`, `+`, `x`, `.` or `o` | none |
| `tick_backgroundalpha` | number in [0, 1] | `0.9` |
| `tick_backgroundpad` | number ≥ 0 | `2` |
| `tick_backgroundcorner` | number ≥ 0 | `2` |
| `tick_backgroundedgecolor` | color string | no outline |
| `tick_backgroundedgewidth` | number ≥ 0 | `1` |
| `tick_backgroundedgealpha` | number in [0, 1] | `1` |
| `tick_backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `tick_backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `"miter"` |
| `tick_backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `"butt"` |
| `theta_tick_backgroundedgealpha` | number in [0, 1] | `tick_backgroundedgealpha` |
| `r_tick_backgroundedgealpha` | number in [0, 1] | `tick_backgroundedgealpha` |
| `theta_tick_backgroundcolor` | color string | `tick_backgroundcolor` |
| `r_tick_backgroundcolor` | color string | `tick_backgroundcolor` |
| `theta_tick_backgroundhatch` | hatch pattern | `tick_backgroundhatch` |
| `r_tick_backgroundhatch` | hatch pattern | `tick_backgroundhatch` |
| `theta_tick_backgroundalpha` | number in [0, 1] | `tick_backgroundalpha` |
| `r_tick_backgroundalpha` | number in [0, 1] | `tick_backgroundalpha` |
| `theta_tick_backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `tick_backgroundlinestyle` |
| `r_tick_backgroundlinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `tick_backgroundlinestyle` |
| `theta_tick_backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `tick_backgroundlinejoin` |
| `r_tick_backgroundlinejoin` | `"miter"`, `"round"`, or `"bevel"` | `tick_backgroundlinejoin` |
| `theta_tick_backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `tick_backgroundlinecap` |
| `r_tick_backgroundlinecap` | `"round"`, `"butt"`, or `"square"` | `tick_backgroundlinecap` |
| `theta_tick_backgroundpad` | number ≥ 0 | `tick_backgroundpad` |
| `r_tick_backgroundpad` | number ≥ 0 | `tick_backgroundpad` |
| `theta_tick_backgroundcorner` | number ≥ 0 | `tick_backgroundcorner` |
| `r_tick_backgroundcorner` | number ≥ 0 | `tick_backgroundcorner` |
| `theta_tick_backgroundedgewidth` | number ≥ 0 | `tick_backgroundedgewidth` |
| `r_tick_backgroundedgewidth` | number ≥ 0 | `tick_backgroundedgewidth` |
| `theta_tick_backgroundedgecolor` | color string | `tick_backgroundedgecolor` |
| `r_tick_backgroundedgecolor` | color string | `tick_backgroundedgecolor` |
| `tick_halocolor` | color string | no halo |
| `tick_halowidth` | number ≥ 0 | `2.5` |
| `tick_haloalpha` | number in [0, 1] | `1` |
| `theta_tick_halocolor` | color string | `tick_halocolor` |
| `r_tick_halocolor` | color string | `tick_halocolor` (or white halo) |
| `theta_tick_halowidth` | number ≥ 0 | `tick_halowidth` |
| `r_tick_halowidth` | number ≥ 0 | `tick_halowidth` |
| `theta_tick_haloalpha` | number in [0, 1] | `tick_haloalpha` |
| `r_tick_haloalpha` | number in [0, 1] | `tick_haloalpha` |

The frame is the outer `polar-frame` circle; the grid covers spokes and radial
circles; angular and radial labels share `tick_color`. `frame_linestyle` and
`grid_linestyle` control dashes, `grid_alpha` fades the grid, and
`theta_grid_color`/`r_grid_color`, `theta_grid_alpha`/`r_grid_alpha`,
`theta_grid_width`/`r_grid_width`, and `theta_grid_linestyle`/
`r_grid_linestyle` override spokes and rings while `grid_capstyle` sets their
line cap and `theta_grid_capstyle`/`r_grid_capstyle` override each axis;
`tick_fontsize`/`tick_weight` style both label sets while
`theta_tick_fontsize`/`r_tick_fontsize` and
`theta_tick_weight`/`r_tick_weight` override each axis; `tick_fontstyle`
italicizes both; `theta_tick_color`/`r_tick_color` and
`theta_tick_alpha`/`r_tick_alpha` override each axis with `tick_color` and
`tick_alpha` fallbacks; `tick_background*` adds optional boxes behind angular
and radial labels, with per-axis color/alpha/line-style overrides through
`theta_tick_background*`/`r_tick_background*`; `tick_halocolor`,
`tick_halowidth`, and `tick_haloalpha` add text halos;
`theta_tick_halocolor`/`r_tick_halocolor` and `theta_tick_halowidth`/
`r_tick_halowidth` override each tick set, and `frame_alpha` fades the frame. Scenes export
`polar_axes_style`.

## 3-D axes

`plt.figure3d(opts)` returns an orthographic 3-D figure with `plot(x,y,z)`,
`scatter(x,y,z)`, `surface(x,y,z)`, `mesh(x,y,z)`, `view(elev,azim)`,
`set_dist(value)`, `box_aspect(x,y,z)`, `xlim/ylim/zlim`, labels, title,
`to_scene()`, and `savefig(path)`. Surface 1-D `x` maps across columns and 1-D
`y` across rows. `.png`/`.pdf` require `rsvg-convert`.

`opts.dist` (default `1`) scales projected geometry without changing data
limits; larger values zoom out. `opts.box_aspect` is a three-element table of
positive x/y/z scale factors. `opts.nticks` (2–10, default `5`) controls the
tick count on all axes, and `opts.showbox = false` hides the box and ticks.
`plot` accepts `linewidth`/`linestyle`/`linecap`/`linejoin` plus per-point `colors`, `linewidths`,
`linestyles`, `linecaps`, `linejoins`, `linealpha`, `linealphas`, `alpha`,
`alphas`, `marker`, `markers`, `markersize`, `markersizes`, `sizes`,
`markerfacecolor`, `markerfacecolors`, `markerfillalpha`, `markerfillalphas`,
`markeralpha`, `markeralphas`, `markeredgecolor`, `markeredgecolors`,
`markeredgewidths`, `markeredgealpha`, `markeredgealphas`,
`markeredgejoin`, `markeredgejoins`, `markeredgecap`, `markeredgecaps`,
`markeredgelinestyle`,
`markeredgelinestyles`, `markerangle`, `markerangles`, `markerhatch`, and
`markerhatches` (`hatch`/`hatches` are aliases for marker hatching);
`scatter` accepts `markersize`, `markersizes`, `marker`, `colors`, `markerfacecolor`, `markerfacecolors`, `sizes`, `markers`, `alpha`, `alphas`, `markerfillalpha`, `markerfillalphas`,
`edgecolor`, `edgecolors`, `edgewidth`, `edgewidths`, `edgealpha`, `edgealphas`, `hatch`, `hatches`,
`edgejoin`, `edgejoins`, `edgecap`, `edgecaps`, `edgelinestyle`,
`edgelinestyles`, `fillalpha`,
`fillalphas`, `markerangle`, and `markerangles`, and
`surface`/`mesh` accept a wireframe `linewidth` and `alpha`. Line-marker and scatter color, size, marker, alpha, edge-color, width, opacity,
and angle arrays must match the point count; singular marker color/width
options also accept per-point tables, and scatter3 `markerfacecolor` accepts a
scalar or per-point table. Scenes export `dist`, `box_aspect`, `nticks`, `showbox`, and the
per-series style fields.

`surface` and its `mesh` alias accept independent row and column wireframe
controls:

| Option | Type | Default |
| --- | --- | --- |
| `showrows` | boolean | `true` |
| `showcols` | boolean | `true` |
| `wirecolor` | color string | series color |
| `wirewidth` | number ≥ 0 | `linewidth` |
| `wirealpha` | number in [0, 1] | `alpha` |
| `wirelinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `wirelinecap` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `wirelinejoin` | `"miter"`, `"round"`, or `"bevel"` | SVG default |
| `colcolor` | color string | series color |
| `colwidth` | number ≥ 0 | `linewidth` |
| `colalpha` | number in [0, 1] | `alpha` |
| `collinestyle` | `"solid"`, `"dashed"`, or `"dotted"` | `"solid"` |
| `collinecap` | `"round"`, `"butt"`, or `"square"` | SVG default |
| `collinejoin` | `"miter"`, `"round"`, or `"bevel"` | SVG default |
| `wirecolors` | one color per row | series color |
| `wirewidths` | one non-negative number per row | `linewidth` |
| `wirealphas` | one number in [0, 1] per row | `alpha` |
| `wirelinestyles` | `"solid"`, `"dashed"`, or `"dotted"` per row | `"solid"` |
| `wirelinecaps` | one cap style per row | `wirelinecap` |
| `wirelinejoins` | one join style per row | `wirelinejoin` |
| `colcolors` | one color per column | series color |
| `colwidths` | one non-negative number per column | `linewidth` |
| `colalphas` | one number in [0, 1] per column | `alpha` |
| `collinestyles` | `"solid"`, `"dashed"`, or `"dotted"` per column | `"solid"` |
| `collinecaps` | one cap style per column | `collinecap` |
| `collinejoins` | one join style per column | `collinejoin` |

Scalar `wirecolor`/`wirewidth`/`wirealpha`/`wirelinestyle` and
`colcolor`/`colwidth`/`colalpha`/`collinestyle` provide fallbacks before the
arrays. Rows follow the first dimension of `z`
and columns the second; per-row and per-column arrays must match those counts. `showrows = false` hides row wires
and `showcols = false` hides column wires. Scenes export the visibility flags
and the resolved arrays.

3-D text and frame styling:

- `title(text, { fontsize, color, fontweight, fontstyle, alpha,
  backgroundcolor, backgroundalpha, backgroundpad, backgroundcorner,
  backgroundhatch, backgroundedgecolor, backgroundedgewidth,
  backgroundedgealpha, backgroundlinestyle, backgroundlinejoin,
  backgroundlinecap,
  halocolor, halowidth, haloalpha })` styles the title, its
  optional background box, and text halo.
- `axes_label_style({ fontsize, color, fontweight, fontstyle, alpha,
  backgroundcolor, backgroundalpha, backgroundpad, backgroundcorner,
  backgroundhatch, backgroundedgecolor, backgroundedgewidth,
  backgroundedgealpha, backgroundlinestyle, backgroundlinejoin,
  backgroundlinecap,
  halocolor, halowidth, haloalpha })` styles all axis
  labels, background boxes, and halos.
- `box_style({ color, linewidth, linestyle, alpha, capstyle, linejoin })`
  styles the 3-D box.
- `tick_style({ fontsize, color, fontweight, fontstyle, alpha,
  backgroundcolor, backgroundalpha, backgroundpad, backgroundcorner,
  backgroundhatch, backgroundedgecolor, backgroundedgewidth,
  backgroundedgealpha, backgroundlinestyle, backgroundlinejoin,
  backgroundlinecap,
  halocolor, halowidth, haloalpha })` styles tick marks,
  labels, backgrounds, and halos.
- `facecolor(color)` sets the SVG canvas background.

Scenes export `title_fontsize`, `title_color`, `title_fontweight`,
`title_fontstyle`, `title_alpha`, and the `title_background*` fields, `label_fontsize`, `label_color`,
`label_fontstyle`, `label_fontweight`, `label_alpha`, the
`label_background*` fields, `box_color`,
`box_linewidth`, `box_linestyle`, `box_alpha`, `tick_fontsize`,
`tick_color`, `tick_fontstyle`, `tick_fontweight`, `tick_alpha`, the `tick_background*` and
halo fields, and
`facecolor`.

## Limitations

- SVG is the primary backend; PNG/PDF require the optional `rsvg-convert`.
- Polar axes support line/scatter/bar/error-bar/quiver/streamplot series,
  heatmaps with one colorbar, contours, and annotations; polar twin axes are
  not implemented. Quiver glyphs are screen-space arrows (decimated to
  `max_arrows`), not magnitude-scaled data extents. Streamlines follow the
  interpolated direction field at a fixed integration step; the step is not a
  physical speed and the sampled component magnitudes do not scale line
  lengths. Streamplot arrow glyphs are screen-space triangles clipped to the
  polar frame circle. Contour levels that exactly equal a matrix sample can
  drop that degenerate branch. Legend placement uses estimated text metrics,
  not a full text-measurement engine.
- 3-D axes support line/scatter/surface/mesh with orthographic view, distance,
  box aspect, tick count, optional box/ticks, line/marker styles, per-point
  line/scatter styling, surface row/column visibility and independent row/column wire styles,
  markers, and opacity, not lighting or perspective.
- Basic fixed/adaptive margins; crowded category labels can overlap.
- Fill masks are boolean tables; callbacks and numeric alpha masks are not
  supported. Interpolation uses the midpoint between adjacent samples.
- Tensor/array interop is heuristic and reader-only; optional integrations are
  not required to use the library.


## Scene export

### `luaplotlib.scene.from_figure(figure)`

Returns a renderer-agnostic scene table:

```lua
{
  version = 1,
  type = "luaplotlib",
  width = 640, height = 480, dpi = 100,
  title = "...", title_align = "center",
  title_fontsize = 18, title_color = "#222222",
  title_fontweight = "normal",
  xlabel = "...", ylabel = "...",
  xlabel_pad = 0, ylabel_pad = 0,
  xlabel_fontsize = 13, ylabel_fontsize = 13,
  xlabel_color = "#222222", ylabel_color = "#222222",
  xlabel_fontweight = "normal", ylabel_fontweight = "normal",
  xscale = "linear", yscale = "linear",
  xtick_rotation = 0, ytick_rotation = 0,
  ticklabelsize = 11, ticklabelcolor = "#222222",
  ticklabelweight = "normal",
  minorticks = false, minor_tick_axis = "both", minor_subdivisions = 5,
  minor_grid = false,
  xlim = { min, max }, ylim = { min, max },
  grid = false, legend = false,
  legend_style = { loc = "upper right", frame = true, framealpha = 0.92,
                   facecolor = "#ffffff", edgecolor = "#bbbbbb",
                   borderpad = 8, handlelength = 20, fontsize = 11,
                   fontweight = "normal", title_fontweight = "bold",
                   title_fontsize = 11, title_align = "left",
                   markerfirst = true,
                   ncol = 1, title = nil },
  grid_style = { color = "#d9d9d9", linewidth = 1, linestyle = "solid",
                 alpha = 1, axis = "both", zorder = "back" },
  minor_grid_style = { color = "#d9d9d9", linewidth = 0.65,
                       linestyle = "solid", alpha = 0.6 },
  category_axis = "x", category_ticks = nil,
  series = {
    { kind = "line", x = {...}, y = {...}, style = {...} },
    { kind = "scatter", x = {...}, y = {...},
      style = { marker = "circle", markers = { "circle", "square" },
                alphas = { 0.4, 0.8 } } },
    { kind = "quiver", x = {...}, y = {...}, u = {...}, v = {...},
      scale = nil, scale_mode = "auto", scale_unit = "screen_multiplier",
      auto_length = 18, pivot = "tail", max_arrows = 512,
      normalize = false, angles = "xy", stride = 1, drawn = 63,
      style = {...} },
    { kind = "hexbin", x = {...}, y = {...}, cells = {
        { row = 1, column = 1, x = 0.5, y = 0.25, count = 4 }, ...
      }, counts = { 4, ... }, gridsize = 20, mincnt = 1,
      width = 0.2, radius = 0.115, point_count = 240, vmin = 1, vmax = 9,
      colorbar = true, colorbar_label = "points", colorbar_ticks = 3,
      style = {...} },
    { kind = "image", rows = 2, cols = 3, values = {...}, vmin = 1,
      vmax = 6, extent = { 10, 40, 100, 300 }, origin = "lower",
      colorbar = true, colorbar_label = "value",
      colorbar_tick_values = { 1, 3, 5 }, style = {...} },
    { kind = "contour", rows = 3, cols = 3, level = 0.5,
      segments = { { x1, y1, x2, y2 }, ... },
      x = { 10, 20, 30 }, y = { 100, 200, 300 }, style = {...} },
    { kind = "errorbar", x = {...}, y = {...}, errorevery = 1,
      lolims = { true, false }, uplims = { false, true },
      xlolims = { false, true }, xuplims = { true, false },
      yerr = {...}, yerr_lower = {...}, yerr_upper = {...},
      xerr = {...}, xerr_lower = {...}, xerr_upper = {...} },
    { kind = "axline", x1 = 0, y1 = 0, x2 = 1, y2 = 1, style = {...} },
    { kind = "axhline", y = 2, xmin = 0.1, xmax = 0.6, style = {...} },
    { kind = "axvline", x = 2, ymin = 0.2, ymax = 0.9, style = {...} },
    { kind = "fill", x = {...}, y1 = {...}, y2 = {...},
      where = { true, true, false, ... }, interpolate = true,
      segments = { { x = {...}, y1 = {...}, y2 = {...} }, ... },
      style = {...} },
    { kind = "fillx", y = {...}, x1 = {...}, x2 = {...}, style = {...} },
    { kind = "stem", x = {...}, y = {...}, base = 0.5,
      orientation = "vertical", style = {...} },
    { kind = "eventplot", orientation = "horizontal",
      rows = { { 0.4, 1.1 }, { 0.8, 1.4 } },
      lineoffsets = { 1, 4 }, linelengths = { 0.7, 1.0 },
      colors = { "#2ca02c", "#d62728" },
      eventcolors = { "#166534", "#4ade80", "#991b1b", "#f87171" },
      labels = { "fast", "slow" },
      style = { linestyles = { "dashed", "dotted" }, ... } },
    { kind = "broken_barh",
      ranges = { { 0, 3 }, { 5, 2 } }, y = 2, height = 0.6,
      style = {...} },
    { kind = "box", position = 1, width = 0.6, orientation = "horizontal",
      mean = 3, showmeans = true, meanline = false,
      q1 = 2, median = 3, q3 = 4, low = 1, high = 5, outliers = { 9 },
      style = {...} },
    { kind = "violin", position = 1, width = 0.5, mean = 3,
      orientation = "vertical", showmeans = true, meanline = false,
      q1 = 2, median = 3, q3 = 4, notch = false,
      notch_low = nil, notch_high = nil, showmedians = true,
      whis = 1.5, showfliers = true,
      showbox = true, showwhiskers = true, showcaps = true,
      style = {...} },
    { kind = "bar", x = {...}, y = {...}, width = 0.8,
      bar_colors = { "#9ecae1", ... } },
    -- Grouped bars keep category centers in x and add a per-series offset:
    { kind = "bar", x = {...}, y = {...}, width = 0.4, mode = "grouped",
      grouped = true, offset = -0.2, offsets = {...} },
    -- Stacked bars add the bottom/top interval for every bar:
    { kind = "bar", x = {...}, y = {...}, width = 0.8, mode = "stacked",
      stacked = true, bottom = {...}, top = {...}, stack = {...} },
    { kind = "hist", edges = {...}, counts = {...},
      orientation = "horizontal", histtype = "stepfilled" },
    { kind = "hist2d", x = {...}, y = {...}, bins_x = 10, bins_y = 10,
      show_empty = true, edges_x = {...}, edges_y = {...}, cells = {...} },
    { kind = "step", x = {...}, y = {...}, where = "post",
      fill = true, fillalpha = 0.2, style = {...} },
  },
  annotations = {
    {
      kind = "annotation", text = "peak", x = 2.5, y = 4.1,
      xytext = { 3.5, 5.0, x = 3.5, y = 5.0 },
      color = "#444444", fontsize = 13, align = "center", rotation = -12,
      style = { color = "#444444", fontsize = 13, align = "center",
                rotation = -12 },
      arrow = { enabled = true, color = "#444444", linewidth = 1.5, head = 8 },
      background = { color = "#ffffff", edgecolor = "#d62728",
                     alpha = 0.9, pad = 4 },
    },
  },
}
```

`Figure:to_scene()` is a convenience wrapper.  Limits default to the data range
with 5% padding, or the explicit `xlim`/`ylim` values. Log-axis limits are
padded in log space and remain positive. Annotations retain data coordinates
and style so another backend can apply its own coordinate transform; they do not
affect the exported limits. Cartesian root scenes also export `grid_style` and,
when enabled, `minor_grid_style`. `axhline`/`axvline` scenes carry their data
coordinate plus `xmin`/`xmax` or `ymin`/`ymax`; masked fill scenes carry
`where`, `interpolate`, and resolved `segments`; histogram scenes carry
`orientation` and `histtype`; eventplot scenes carry `orientation`, `rows`,
`lineoffsets`, `linelengths`, and optional `colors`/`eventcolors`/`labels`;
eventplot styles may include per-row `alphas`; broken-bar scenes
carry their `ranges`, `y`, and `height`; box scenes carry `mean`, `showmeans`,
and `meanline`; violin scenes also carry `orientation`; stem scenes carry
`base` and `orientation`; and
ECDF step scenes
carry `ecdf` plus `complementary`. Cartesian scene roots export `title_align`
and, when requested, `legend_style`. Error-bar scenes always carry
`errorevery`, optional `lolims`/`uplims`/`xlolims`/`xuplims`, and quiver scenes
carry `angles`;
marker-capable line, errorbar, and stem styles may include `markerfacecolor`,
`markeredgecolor`, and `markeredgewidth`. Scatter styles may include per-point
`markers`, `alphas`, `edgecolors`, `linewidths`, and `markerangles` arrays. Errorbar styles may
include per-point `ecolors`, `markersizes`, `markerfacecolors`,
`markeredgewidths`, `capsizes`, `headwidths`, and `elinewidths`, polar errorbar
styles use the same arrays, and eventplot styles may include per-row
`linewidths`; bar/barh/hist/fill/span styles may
include per-bar/bin `edgecolors` and `linewidths`; include `hatch` when a pattern is active. Step scenes export `fill` and
`fillalpha`; scene roots export `title_fontsize`/`title_color`, and pie scenes
export `rotatelabels`, `edgecolor`, `linewidth`, and the slice text sizes/colors.
Hist2d scenes export `explicit_edges`, `color_norm`, `color_vmin`, and
`color_vmax`. Bar series always keep category centers in `x`. The scene
root exposes `category_axis` (`"x"` or `"y"`) so a backend knows which axis owns
the `category_ticks` positions.
Grouped series also expose a scalar `offset` plus an `offsets` array; stacked
series expose the per-bar `bottom`, `top`, and `stack` arrays so a backend does
not have to infer the layout from the rendered SVG. Error-bar scenes always
carry `yerr_lower`/`yerr_upper` and, when horizontal errors are present,
`xerr_lower`/`xerr_upper`; `yerr`/`xerr` mirror the upper side for older
backends. `axline` scenes carry the four defining anchors and do not include
the clipped extensions. Line styles carry the normalized `markevery` index
list when marker decimation is active. Minor tick, subdivision, and minor grid
settings are reported at the scene root.

Quiver scenes export the component arrays plus the resolved scale mode,
`scale_unit = "screen_multiplier"`, `auto_length = 18`, pivot, arrow cap,
normalization flag, decimation stride, and drawn count. Hexbin scenes export the
input points, filtered cell records, counts, regular-cell width/radius, value
limits, and colorbar settings. Image scenes add `extent` and `origin` when the
image uses explicit field coordinates, plus `colorbar_label`, `colorbar_ticks`,
and `colorbar_tick_values` when the extended colorbar is active. Pie scenes use
a separate `pie` block with `radius`, `inner_radius`, `shadow`, `rotatelabels`,
`counterclock`, `alphas`, `edgecolor`, `linewidth`, the slice text
sizes/colors/weights, and
per-slice `value`, `percent`, `start_angle`, `end_angle`, `color`, `label`, and
`explode` fields. Contour scenes export `x`/`y` coordinate
arrays when the figure supplied them and keep the per-level `segments`,
`level_label`, `label_fontsize`, `label_color`, and `label_format`. Aspect
constraints appear at the root as `aspect`, `aspect_mode`, and
`aspect_adjustable = "box"`.

### Polar scenes

Polar figures export a different scene shape. `orientation = "polar"` marks the
schema, the Cartesian `series` array is empty, and geometry lives under
`polar`:

```lua
{
  version = 1,
  type = "luaplotlib",
  orientation = "polar",
  width = 620, height = 620, dpi = 100,
  title = "Polar rose", title_align = "center",
  grid = true,
  legend = true,
  series = {},
  annotations = {
    {
      kind = "annotation", text = "peak", theta = 1.5708, r = 5,
      xytext = { 1.2, 6, theta = 1.2, r = 6 },
      color = "#d62728", fontsize = 13, align = "center",
      style = { color = "#d62728", fontsize = 13, align = "center" },
      arrow = { enabled = true, color = "#d62728", linewidth = 1.5, head = 9 },
    },
  },
  polar = {
    theta_unit = "radians",
    theta_zero = 0,                     -- display offset in radians
    theta_direction = "counterclockwise",
    rmin = 0,
    rmax = 6,
    theta_ticks = {
      { value = 0, degrees = 0, label = "0°" },
      { value = 0.7853981633974483, degrees = 45, label = "45°" },
      -- ...
    },
    r_ticks = {
      { value = 1.2, fraction = 0.2, label = "1.2" },
      { value = 2.4, fraction = 0.4, label = "2.4" },
      -- ...
    },
    legend = {
      loc = "best", frame = true, framealpha = 0.92,
      facecolor = "#ffffff", edgecolor = "#bbbbbb",
      title = nil, ncol = 1,
      entries = {
        { kind = "line", label = "line", color = "#1f77b4" },
        { kind = "errorbar", label = "errors", color = "#ff7f0e" },
      },
    },
    colorbar = {
      orientation = "vertical",
      vmin = 11, vmax = 48,
      ticks = { 11, 23.5, 36, 48 },
      tick_labels = { "11", "23.5", "36", "48" },
      tick_fractions = { 0, 0.338, 0.676, 1 },
      tick_source = "uniform",          -- or "explicit"
      label = "value",
    },
    heatmaps = {
      { kind = "heatmap", rows = 4, cols = 8, values = {...},
        vmin = 11, vmax = 48, rmin = 0, rmax = 4,
        theta_min = 0, theta_max = 6.283, alpha = 1,
        label = "field", colorbar = true,
        colorbar_ticks = 3, colorbar_tick_values = nil },
    },
    contours = {
      { kind = "contour", rows = 4, cols = 8,
        vmin = 11, vmax = 48, rmin = 0, rmax = 4,
        theta_min = 0, theta_max = 6.283, labels = false,
        style = { color = "#111111", linewidth = 1.5,
          linestyle = "solid", alpha = 1 },
        levels = {
          { level = 18.2, segments = { { theta0, r0, theta1, r1 }, ... },
            label = nil },
          -- ...
        } },
    },
    series = {
      { kind = "line", theta = {...}, r = {...}, style = {...} },
      { kind = "scatter", theta = {...}, r = {...},
        radii = {...}, colors = {...}, style = {...} },
      { kind = "bar", theta = {...}, r = {...},
        widths = {...}, colors = {...}, style = {...} },
      { kind = "errorbar", theta = {...}, r = {...}, rerr = {...},
        thetaerr = {...}, style = {...} },
      { kind = "quiver", theta = {...}, r = {...},
        u = {...}, v = {...}, components = "tangential_radial",
        scale = nil, auto_scale = true, resolved_scale = 19.608,
        scale_unit = "svg_user_units_per_magnitude",
        pivot = "tail", max_arrows = 512, normalize = false,
        stride = 1, drawn = 320, style = {...} },
      { kind = "streamplot", theta = {...}, r = {...},
        cols = 37, rows = 21,
        u = { {...}, ... }, v = { {...}, ... },
        components = "tangential_radial", periodic = true,
        density = 1, step = nil, step_mode = "auto",
        resolved_step = 0.2, step_unit = "data_radius_units",
        max_steps = 300, max_lines = 64, max_points = 8000,
        arrows = true, arrow_fraction = 0.5, head = 6, truncated = false,
        linestyle = "solid", closed_line_count = 9,
        arc_length_unit = "data_radius_units",
        clip = "polar_circle", arrow_count = 12,
        clipped_arrow_count = 0,
        line_count = 12, point_count = 960,
        lines = {
          { theta = {...}, r = {...}, points = 84, closed = false,
            seed_theta = 0.5, seed_r = 1.4, arc_length = 6.28,
            arrow_count = 1, clipped_arrows = 0,
            arrows = {
              { index = 33, fraction = 0.5, theta = 1.2, r = 2.4,
                angle = -71.3, clipped = false },
            } },
          -- ...
        }, style = {...} },
    },
  },
}
```

`theta_ticks` values are data theta radians; `degrees` is included for display.
`theta_zero` is the display offset in radians (`"N"` becomes `pi/2`) and
`theta_direction` is always the string `"counterclockwise"` or `"clockwise"`.
Scatter series include `radii`/`colors` only when per-point arrays were
supplied, and bar series always include `widths` plus `colors` when per-bar
colors were supplied. Error-bar series always include `rerr`; `thetaerr` is
present only when angular errors were requested. Quiver series include `u` and
`v` (copied arrays), `components = "tangential_radial"`, `scale` (nil when
automatic), `auto_scale`, the resolved `resolved_scale`, `scale_unit =
"svg_user_units_per_magnitude"`, `pivot`, `max_arrows`, `normalize`, the
decimation `stride`, and the number of `drawn` arrows. Streamplot series use
`theta`/`r` as the grid coordinates, `cols`/`rows` for their counts, copied
`u`/`v` matrices, `components = "tangential_radial"`, `periodic`, `density`,
the requested `step`, `step_mode`, `resolved_step`, `step_unit =
"data_radius_units"`, caps and `truncated`, `arrow_fraction`, `arrow_count`,
`clipped_arrow_count`, `closed_line_count`, `clip = "polar_circle"`, and
`arc_length_unit = "data_radius_units"`, plus a `lines` array whose entries
carry `theta`, `r`, `points`, `closed`, `seed_theta`, `seed_r`, `arc_length`,
`arrow_count`, `clipped_arrows`, and `arrows` (each with the 1-based anchor
point `index`, its arc-length
`fraction`, `theta`, `r`, the screen-space `angle`, and a `clipped` flag).
Streamplot line theta values are continuous, so a periodic line may run past
the grid range by whole turns. `r_ticks` include `fraction`
(the radius as a fraction of `rmax`) so a backend can draw rings without
dividing. `polar.legend` is present only when a non-empty legend was requested;
top-level `legend` remains a boolean for compatibility with earlier scenes.
`polar.heatmaps` is present when the figure contains projected heatmaps. Each
entry carries `kind = "heatmap"`, `rows`, `cols`, `values` (a row-major copy),
`vmin`, `vmax`, `rmin`, the effective `rmax`, `theta_min`, `theta_max`,
`alpha`, the optional `label`, `colorbar = true` when that heatmap owns the
figure colorbar, and the resolved `colorbar_ticks`/`colorbar_tick_values`
inputs. Values are copied, so later mutation of the caller's matrix does not
change an exported scene.
`polar.colorbar` is present when a heatmap requested one; it carries
`orientation = "vertical"`, `vmin`, `vmax`, the exact `ticks` values (ascending),
matching `tick_labels` and `tick_fractions` arrays, the `tick_source`
(`"uniform"` or `"explicit"`), and the optional `label`. `polar.contours` is
present when the figure contains contours. Each entry carries `kind =
"contour"`, `rows`, `cols`, `vmin`, `vmax`, `rmin`, the effective `rmax`,
`theta_min`, `theta_max`, `labels`, `style`, and `levels`. Each level has a
`level` value and `segments`; every segment is a flat `{ theta0, r0, theta1,
r1 }` array in data units, ready for a backend to project. When `labels` is
true, a level also exposes the preferred `label` anchor (`text`, `theta`, `r`,
`u`, `v`, and upright `angle`); the SVG renderer may skip a colliding label, so
the scene anchor is a placement hint rather than a one-to-one mirror. Heatmap
legend entries also carry `vmin`/`vmax` so a gradient swatch can be
reconstructed, and series legend entries include `linestyle` when the series
defines one (for example a dashed streamplot swatch).
Polar `annotations` use theta/r coordinates instead of Cartesian x/y, mirroring
the Cartesian annotation schema. The `rmax`, tick arrays, and labels reflect the
same resolution rules as the SVG renderer, so another backend does not need to
reimplement automatic limits or "nice" tick selection. Exporting a figure that
mixes Cartesian and polar series or annotations raises an error, matching
`to_svg()`.
