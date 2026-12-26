# luaplotlib 4.34.0

This is an additive marker-and-outline polish release: plural marker option
arrays and outline caps spread across the error-bar, stem, scatter, box and
violin families, rounded bar corners, cell outlines for heatmap/image/hexbin
artists, and background-box line caps across the text and legend styles.
Existing calls keep their behaviour and there are no new runtime dependencies.

- **Marker arrays.** `fig:errorbar`/`fig:stem`/`fig:polar_errorbar` accept
  plural `markersizes`, `markerfacecolors`, `markeredgecolors` and
  `markeredgewidths`; `fig:plot` and `fig:polar` accept per-point marker
  face/edge colour and width tables; `figure3d:plot` accepts per-point marker
  colours, widths and `markerfacecolor` aliases.
- **Marker outline caps.** `fig:plot`, `fig:polar`, `fig:errorbar`,
  `fig:polar_errorbar`, `fig:stem` and `fig:ecdf` accept
  `markeredgecap`/`markeredgecaps`; `fig:scatter`, `fig:polar_scatter` and
  `figure3d:scatter` accept `edgecap`/`edgecaps`; boxplot/violin mean markers
  accept `meanmarkeredgecap`/`meanmarkeredgecaps`; boxplot fliers accept
  `flier_edgecap`/`flier_edgecaps`; `figure3d:plot` accepts
  `markeredgecap`/`markeredgecaps`.
- **Marker alpha.** `fig:scatter` and `fig:polar_scatter` accept `edgealpha`/
  `edgealphas` and `fillalpha`/`fillalphas`; `fig:polar` accepts
  `markerfillalpha`/`markerfillalphas` and `markeredgealpha`/
  `markeredgealphas`; boxplot/violin mean markers and violin extrema accept
  `meanmarkeralpha`/`meanmarkeredgealpha`/`extremaalpha` and their arrays.
- **Mean and extrema styling.** `fig:boxplot` accepts
  `meanmarkeredgecolor`/`meanmarkeredgewidth`, `meancolor`/`meancolors` and
  `meanmarkeralpha`; `fig:violinplot` accepts scalar
  `meanmarkeredgecolor`/`meanmarkeredgewidth` and `extremaedgecap`/
  `extremaedgealpha` arrays.
- **Bars and pie.** `fig:bar`, `fig:barh` and `fig:hist` accept
  `corner`/`corners` rounded corner radii; `fig:pie` accepts plural
  `leader_colors`, `leader_widths`, `leader_linestyles`, `leader_capstyles`
  and `leader_alphas` arrays, plus `linecap`/`linecaps`,
  `shadow_linecap`/`shadow_linecaps` and `leader_linejoin`/
  `leader_linejoins`.
- **Cell outlines.** `fig:imshow` and `fig:polar_heatmap` accept `edgecolor`,
  `linewidth`, `edgealpha`, `linestyle` and `linejoin`; `fig:hist2d` and
  `fig:hexbin` accept `linecap`, `linealpha` and `linestyle`.
- **Line caps and joins.** `fig:broken_barh` accepts `linecaps`;
  `fig:legend`/`fig:colorbar_style` accept `framelinecap`;
  `fig:polar_axes_style` accepts `frame_capstyle` and
  `theta_grid_capstyle`/`r_grid_capstyle`; `figure3d:plot` accepts
  per-point `linecaps`/`linejoins`; `figure3d:box_style` accepts `linejoin`;
  `fig:polar_streamplot` accepts `linealpha`, `headedgealpha` and
  `headlinestyle`.
- **Background-box caps.** Value labels on `fig:bar`/`fig:barh`/`fig:hist`
  and `fig:polar_bar` accept `valuebackgroundlinecap`/`caps`; tick, axis
  label, title, legend, pie label, contour label, colorbar tick/title and 3-D
  background boxes accept `backgroundlinecap`/`backgroundlinecaps` variants.
- **Contour label text.** `fig:contour`/`fig:polar_contour` accept
  `label_fontstyle` and `label_backgroundlinecap`/
  `label_backgroundlinecaps`, and `fig:contour` accepts
  `label_backgroundcorner`/`label_backgroundcorners`.
- **Error-bar caplines.** `fig:errorbar`/`fig:polar_errorbar` accept
  `caplinealpha`/`caplinealphas`, `caplinecapstyle`/`caplinecapstyles` and
  `caplinelestyle`/`caplinelestyles`.
- 1232 tests passing.

# luaplotlib 4.33.0

This is an additive stroke-and-outline release: text halos and background boxes
now carry the same edge colour, width, opacity and line-style controls as lines,
and line join/cap/alpha options spread across the Cartesian, polar and 3-D
artists. Existing calls keep their behaviour and there are no new runtime
dependencies.

- **Text halos.** `fig:title`, `fig:xlabel`/`fig:ylabel`, `fig:annotate`,
  `fig:tick_label_style`, `fig:legend`, `fig:colorbar_style`, `fig:pie`,
  `fig:contour`/`fig:polar_contour`, `fig:bar`/`fig:barh`/`fig:hist`/
  `fig:polar_bar` value labels and the `figure3d` title/label/tick styles
  accept halo colour, width and alpha, including per-entry, per-slice and
  per-level arrays.
- **Background boxes.** Tick, legend, colorbar, title, axis-label, pie label,
  annotation and contour-label boxes accept colour, alpha, padding, corner,
  edge colour/width/alpha and line style/join, with the same per-element arrays;
  `fig:axis_label_style` gains the shared box styling.
- **Line join, cap and style.** `fig:bar`/`fig:barh`/`fig:hist`/
  `fig:polar_bar`, `fig:quiver`/`fig:polar_quiver`, `fig:plot`/
  `fig:errorbar`, `fig:scatter`, `fig:boxplot`, `fig:violinplot`, `fig:stem`,
  `fig:step`, `fig:stackplot`, `fig:broken_barh`, `fig:ecdf`, `fig:contour`/
  `fig:polar_contour`, `fig:axhspan`/`fig:axvspan`, `fig:fill_between`/
  `fig:fill_betweenx`, `fig:legend` handles, `fig:colorbar_style` ticks and
  `figure3d` plot/scatter/surface/mesh accept join, cap, line style and line
  alpha options.
- **Independent line opacity.** `fig:plot`, `fig:polar`, `fig:errorbar`,
  `fig:polar_errorbar` and `fig:stem` accept `linealpha` separate from marker
  opacity; arrows gain independent shaft, head fill and head edge alphas.
- **Arrow and quiver styling.** `fig:quiver`, `fig:polar_quiver`,
  `fig:polar_streamplot` and annotation arrows accept head edge colours/widths,
  head colour, alpha and line style/join.
- **Scalar fallbacks.** `figure3d` plot/scatter/surface/mesh, quiver, stack,
  bar, pie and eventplot options accept scalar fallbacks for the per-element
  tables.
- **Axes, frame and grid styling.** `fig:axes_style` accepts spine/tick alpha and
  cap styles; `fig:grid` accepts per-direction colours, alphas and cap styles;
  `fig:polar_axes_style` accepts per-axis tick colours, alphas, fonts, grid
  colours/widths/styles, frame alpha and tick background overrides.
- 1181 tests passing.

# luaplotlib 4.32.0

This is an additive styling-parity release: per-element marker, opacity and
rotation controls across Cartesian, polar and 3-D artists, plus background
boxes for titles, axis labels, legends, colorbars, pie text and contour
labels. Existing calls keep their behaviour and there are no new runtime
dependencies.

- **Marker arrays.** `fig:plot`, `fig:polar`, `fig:stem`, `fig:errorbar`,
  `fig:polar_errorbar`, `fig:ecdf` and the 3-D line/scatter artists accept
  per-point marker shapes, sizes, edge colors/widths, fill/edge alpha and
  rotation, with a scalar fallback.
- **Per-element opacity.** `fig:pie` accepts per-slice label/percentage font
  styles and alpha plus wedge alpha; `fig:eventplot`, `fig:boxplot`,
  `fig:violinplot` and `fig:step` gain per-element geometry, line and alpha
  options.
- **Contour styling.** `fig:contour` and `fig:polar_contour` accept per-level
  colors/alpha and per-level label colors, halo colors/widths/alphas,
  including per-level label backgrounds.
- **Value-label backgrounds.** `fig:hist` and `fig:polar_bar` value labels
  accept rotation and background color/alpha/padding/corner boxes, including
  per-bin and per-bar arrays.
- **Background boxes.** `fig:title`, `fig:xlabel`/`fig:ylabel`, legend titles,
  `fig:colorbar_style`, `figure3d` titles and `figure3d:axes_label_style`
  accept background color, alpha, padding, corner and edge options.
- 957 tests passing.

# luaplotlib 4.31.0

This is an additive typography/style pass across Cartesian, polar and 3-D
artists. Existing calls keep their behaviour and there are no new runtime
dependencies.

- **Shared label styles.** `fig:axis_label_style` and
  `fig:tick_label_style` apply `fontsize`, `color`, `fontweight`, `fontstyle`
  and `alpha` to both axes; subplot figures support the same helpers, shared
  `xlabel`/`ylabel`, and title `fontstyle`/`alpha`.
- **3-D and colorbar typography.** 3-D titles/ticks/axis labels accept the
  corresponding `fontstyle`/`fontweight`/`alpha` options; colorbar styles add
  tick/title font style and alpha plus `framelinestyle`.
- **Artist outlines.** `stem` adds baseline controls, `fill_between` adds
  boundary-line controls, `boxplot`/`violinplot` expose component line styles
  and body alpha, `ecdf` adds marker styling, and `pie` adds label/percent
  font style and alpha plus wedge edge alpha.
- 911 tests passing.

# luaplotlib 4.30.0

This release is an additive styling-parity pass: 27 entries that extend
per-element text, outline, hatch, opacity, and 3-D wire controls to more
artists. Existing calls keep their behaviour, no plot type was removed or
renamed, and there are no new runtime dependencies.

- **Legend handles.** `fig:legend` accepts `handleheight`, `handlelinewidth`,
  `handlemarkersize`, `handlealpha`, and `handleedgecolor` so swatches can be
  styled independently from the series on Cartesian and polar legends.
- **Per-element boxes and violins.** `boxplot` accepts per-sample `linewidth`,
  `linestyle`, `mediancolor`, `meanlinecolor`, and `capstyle`, plus shared
  `medianwidth`, `whiskerwidth`, `capwidth`, `meanmarker`, and `meansize`.
  `violinplot` adds per-sample body/summary line styles, `centercolor`,
  `centerwidth`, `extremacolor`, `extremasize`, and `meancolor`, plus shared
  `medianwidth`, `quartilewidth`, `extremaedgewidth`, `meanmarker`, and
  `meansize`.
- **Bars, histograms, stacks, and spans.** `bar`/`barh` accept per-bar
  `hatches`, `linestyles`, `alphas`, `edgealphas`, and `valuecolors`, plus
  value-label `valuerotation` and background controls (`valuebackgroundcolor`,
  `valuebackgroundalpha`, `valuebackgroundpad`, `valuebackgroundcorner`).
  `hist` takes per-bin colours, hatches, line styles, alphas, and edge alphas,
  plus bar-bin value labels. `stackplot` accepts per-series alpha/edge/width/
  style/hatch arrays; `broken_barh` accepts per-range colours, hatches, line
  styles, alphas, and edge alphas.
- **Polar bars and labels.** `polar_bar` accepts `show_values`, `valuecolor`,
  `valuesize`, `valueweight`, `valueformat`, `valuealpha`, radial
  `valueoffset`, and per-bar `linestyles`, `edgealphas`, and `valuecolors`.
- **Vectors and stems.** `quiver` and `polar_quiver` accept per-vector
  `shaftcolors`, `headcolors`, `headedgecolors`, `headedgewidth`, and shaft
  `capstyle`; `stem` accepts per-point `colors`, `linestyles`, `markers`,
  `alpha`, and `markeredgecolors`.
- **Axes and colorbars.** `axes_style` accepts `spinelinstyles`,
  `minortickcolor`, `minortickwidth`, `minorticklength`, and `ticklabelpad`;
  `colorbar_style` accepts `tickformat`, `tickweight`, `titleweight`,
  `tickrotation`, and `framealpha`.
- **Text and annotations.** `annotate`/`polar_annotate` accept
  `backgroundradius`, `backgroundlinestyle`, `backgroundlinewidth`,
  `fontstyle`, and `textalpha`. Figure titles and axis labels accept
  `fontstyle` and `alpha`, figure legends accept `fontstyle`, and
  contour/polar-contour labels gain rotation, weight, background, formatting,
  and halo controls. The documented scope is explicit: subplot titles expose
  `fontweight` only.
- **3-D surfaces.** `surface`/`mesh` accept `showrows`/`showcols` and
  independent per-row (`wirecolors`, `wirewidths`, `wirealphas`,
  `wirelinestyles`) and per-column (`colcolors`, `colwidths`, `colalphas`,
  `collinestyles`) wire styles.
- **Hatch IDs.** SVG hatch pattern IDs now encode the pattern bytes, so
  distinct patterns such as `/` and `.` no longer share one `<pattern>`
  definition.

Tests: `./scripts/test.sh` runs 875 dependency-free tests, all passing.
`make examples` and `scripts/visual-qa.sh` pass, with rasterization skipped
when `rsvg-convert` is unavailable. The new options are exercised through both
SVG output and scene export, and existing visual baselines and SVG conventions
are preserved.
