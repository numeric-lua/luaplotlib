# luaplotlib 4.29.0

This release is a styling-parity sweep: 220 additive entries, almost all of
them per-element option arrays for artists that previously took one scalar or
colour per call. Existing calls keep their behaviour, no plot type was removed
or renamed, and there are no new runtime dependencies.

- **Per-element arrays across the artist set.** `bar`/`barh` take one `width`,
  `bottom`/`left`, `edgecolors`, `linewidth`, colour, and error value per bar;
  `errorbar` takes per-point `ecolor`, `markersize`, `elinewidth`,
  `markerfacecolor`, `markeredgecolor`, and `capsize`; `scatter` (Cartesian and
  polar) takes marker, alpha, edge-colour, linewidth, and marker-angle arrays;
  `pie`/`donut` take per-slice `alpha`, `edgecolors`, `hatch`, `labelsize`,
  `labelcolor`, `labelweight`, `pctsize`, `pctcolor`, and leader-line arrays.
- **Bar error styling.** `bar`/`barh` accept `ecolor`, `elinewidth`,
  `capsize`, `erroralpha`, `elinestyle`, `errorcapstyle`, and `errorevery`,
  plus per-bar value labels through `valuecolor`, `valuesize`, `valueweight`,
  `valueoffset`, and `valueformat` (string or function). `barh` gains
  horizontal `xerr`.
- **Box and violin coverage.** `boxplot` accepts `notch`, `whis`, per-sample
  `width`, `colors`, `alpha`, `edgecolors`, `showbox`, `showwhiskers`,
  `showcaps`, `showmedians`, and per-sample flier marker/size/colour;
  `violinplot` accepts `orientation`, per-sample `width`, `alpha`,
  `edgecolors`, and `bandwidth`.
- **Histogram and step options.** `hist` takes explicit edge lists, shared and
  per-bin hatches, `edgecolors`, and per-bin `linewidth`; `step` accepts
  `fill = true` with `fillalpha`; `hist2d` takes explicit x/y edge tables,
  `color_norm = "linear" | "log"`, and `show_empty = true`; `hexbin` gains
  `norm = "linear" | "log"`.
- **Quiver and stem.** `quiver` accepts `angles = "xy" | "uv"`, per-vector
  `color`, `linewidth`, `alpha`, `head`, `headwidth`, and `headwidth` ratios;
  `stem` takes `orientation`, per-point `linewidth`, `markersize`,
  `markeredgewidth`, and `markerfacecolor`. Polar quiver mirrors the same
  surface.
- **Legend typography and spacing.** `legend` accepts `fontsize`,
  `fontweight`, `title_fontsize`, `title_fontweight`, `title_align`,
  `titlecolor`, `titlealpha`, `titlepad`, `labelcolor`, `labelalpha`,
  `framelinewidth`, `labelspacing`, `columnspacing`, `handletextpad`,
  `borderaxespad`, `borderpad`, `handlelength`, and `markerfirst = false`.
- **Colorbar and axes styling.** `colorbar_style` accepts `width`, `ticksize`,
  `tickcolor`, `ticklength`, `labelsize`, `labelcolor`, `labelpad`,
  `titlepad`, `framecolor`, and `framelinewidth`; `axes_style` accepts
  `spinecolor`, `spinelinewidth`, `tickcolor`, `tickwidth`, and `ticklength`;
  `polar_axes_style` accepts frame/grid/tick colours, widths, linestyles,
  grid alpha, tick font size, and tick weight.
- **Text and annotations.** Titles, axis labels, tick labels, and annotations
  accept `fontsize`, `color`, and `fontweight`; annotations take a background
  box (`backgroundcolor`, `backgroundedgecolor`, `backgroundalpha`,
  `backgroundpad`), `rotation`, and arrow options (`headwidth`, `linestyle`,
  `alpha`, `capstyle`, `shrink`). Contour labels take `label_fontsize`,
  `label_color`, and `label_format`, and contour lines take per-level
  `linewidth`/`linestyle`.
- **Subplots and 3-D.** `plt.subplots` accepts `wspace`/`hspace` and
  independent `left`/`right`/`top`/`bottom` margins. `plt.figure3d` accepts
  `dist`/`set_dist()`, `box_aspect`/`box_aspect()`, `showbox = false`, and
  `nticks`; 3-D axes expose `title`, `axes_label_style`, `box_style`,
  `tick_style`, and `facecolor`; 3-D `plot`, `scatter`, `surface`, and `mesh`
  accept line/marker/alpha/colour arrays.
- **Grid order.** `fig:grid` accepts `zorder = "back" | "front"`.

Tests: `./scripts/test.sh` runs 804 dependency-free tests, all passing. The
new options are exercised through both SVG output and scene export.
