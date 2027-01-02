## Unreleased

- `fig:scatter` and `fig:polar_scatter` accept `edgewidth(s)`,
  `markeredgecolor(s)`, and `markeredgewidth(s)` aliases.
- `fig:hist` accepts `rwidth`/`rwidths`; `fig:hist2d` accepts `norm` and
  `fig:hexbin` accepts `color_norm` as aliases; `fig:scatter`/`fig:polar_scatter`
  accept `markerfacecolor`/`markerfacecolors` aliases.
- 3-D title/label/tick styles accept `backgroundhatch`; polar axis tick
  backgrounds accept `tick_backgroundhatch`/`theta_tick_backgroundhatch`/
  `r_tick_backgroundhatch`.
- `fig:pie` label/percent backgrounds accept
  `labelbackgroundhatch`/`labelbackgroundhatches` and
  `pctbackgroundhatch`/`pctbackgroundhatches`; `fig:legend` accepts
  `framehatch`.
- Annotation arrows accept `headhatch`; `fig:colorbar_style` accepts
  `titlebackgroundhatch` and `tickbackgroundhatch`/`tickbackgroundhatches`.
- `fig:axis_label_style`, `fig:annotate`, and `fig:polar_annotate` accept
  `backgroundhatch`; `fig:legend` accepts `title_backgroundhatch` and
  `labelbackgroundhatch`.
- `fig:title`, `fig:xlabel`, and `fig:ylabel` accept `backgroundhatch`;
  `fig:hist` accepts `valuealpha`/`valuealphas`.
- `fig:bar` and `fig:barh` accept `valuealpha`/`valuealphas`;
  `fig:polar_bar` accepts `valuealphas`.
- `fig:bar`, `fig:barh`, and `fig:polar_bar` accept
  `valuesizes`/`valueweights`.
- `figure3d:plot` accepts `markerhatch`/`markerhatches` (with
  `hatch`/`hatches` aliases); `fig:pie` accepts
  `shadow_hatch`/`shadow_hatches`.
- `fig:stem` and `fig:ecdf` accept `markerhatch`/`markerhatches`;
  `fig:stem` accepts `capstyles`.
- `fig:plot` and `fig:errorbar` (and polar siblings) accept
  `markerhatch`/`markerhatches`; `figure3d:scatter` accepts `hatches`.
- `fig:scatter` and `fig:polar_scatter` accept `hatch`/`hatches`;
  `figure3d:scatter` accepts `hatch`.
- `fig:polar_bar` accepts `hatches`; `fig:quiver` and `fig:polar_quiver`
  accept `headhatch`/`headhatches`.
- `fig:violinplot` and `fig:boxplot` accept `hatch`/`hatches`;
  `fig:polar_bar` accepts `hatch`.
- `fig:quiver` and `fig:polar_quiver` accept per-vector `scales`;
  `fig:polar_heatmap` accepts `hatch`/`hatches`; `fig:hexbin` accepts `hatch`.
- `fig:imshow` and `fig:hist2d` accept `hatch`/`hatches`;
  `fig:quiver` and `fig:polar_quiver` accept per-vector `pivots`.
- `figure3d:plot` and `figure3d:scatter` accept `alphas`;
  `figure3d:scatter` accepts `edgewidths`; `fig:imshow` and
  `fig:polar_heatmap` accept `linestyles` matrices.
- `fig:imshow` accepts `corner`/`corners`; `fig:hist2d` accepts
  `corner`/`corners`/`linestyles` matrices.
- `fig:imshow`, `fig:hist2d`, and `fig:polar_heatmap` accept per-cell
  `edgecolors` and `edgealphas` matrices.
- `fig:plot` accepts `linecap`/`linejoin`; reference lines accept
  `linecap`/`linejoin` (with `linecap` as a `capstyle` alias); spans accept
  `linewidth` as an `edgewidth` alias.
- `fig:hist` value labels accept `valuecolors`, `valuesizes`,
  `valueweights`, `valueoffset`, and `valueoffsets`.
- `fig:imshow`, `fig:hist2d`, and `fig:polar_heatmap` accept `linewidths`
  matrices; `fig:bar`, `fig:barh`, and `fig:polar_bar` accept `valueoffsets`.
- `fig:bar` accepts `bottoms`; `fig:barh` accepts `lefts`;
  `fig:violinplot` accepts `bandwidths`; `fig:pie` accepts
  `labeldistances`/`pctdistances`.
- `fig:bar`, `fig:polar_bar`, `fig:boxplot`, and `fig:violinplot` accept
  `widths`; `fig:barh` accepts `heights`.
- `fig:violinplot` and `fig:boxplot` accept plural
  `linewidths`/`linestyles`; `fig:stem` accepts `linewidths`.
- `fig:hist`, `fig:polar_bar`, `fig:scatter`, and `fig:polar_scatter` accept
  plural `alphas`; `fig:hist2d` and `fig:polar_heatmap` accept per-cell
  `alphas` matrices.
- `fig:violinplot` accepts `meansizes`; `fig:barh` accepts `colors`;
  `figure3d:plot` accepts `linealpha`/`linealphas`; `fig:imshow` accepts a
  per-cell `alphas` matrix.
- `fig:eventplot` accepts plural `alphas`/`linestyles`/`capstyles`;
  `fig:boxplot` accepts `meanmarkers`/`meansizes`.
- `fig:quiver` and `fig:polar_quiver` accept plural `colors`/`alphas`;
  `fig:eventplot` accepts `linewidths`.
- `fig:errorbar` and `fig:polar_errorbar` accept plural
  `ecolors`/`capsizes`/`elinewidths`.
- `fig:errorbar` accepts `linecap`/`linejoin`; `fig:polar_errorbar` accepts
  `markersizes`; `fig:quiver` and `fig:polar_quiver` accept
  `headedgewidths`.
- `fig:errorbar` and `fig:polar_errorbar` accept per-point `markers`;
  `fig:quiver` and `fig:polar_quiver` accept plural `heads`/`headalphas`.
- `fig:quiver` and `fig:polar_quiver` accept plural `headwidths`/`linewidths`;
  `fig:violinplot` accepts `extremaedgecolor` scalar/table.
- `fig:pie` accepts plural `leader_visibles` arrays.
- `fig:scatter` and `fig:polar_scatter` accept `sizes`; `fig:boxplot` accepts
  plural `flier_markers`/`flier_colors`.
- `fig:boxplot` accepts plural `mediancolors`/`meanlinecolors`;
  `fig:violinplot` accepts `meancolors`, `meanmarkers`, and
  `extremamarkers`.
- `fig:violinplot` accepts plural `mediancolors`, `meanlinecolors`,
  `quartilecolors`, `centercolors`, and `extremacolors` arrays.
- `fig:boxplot` accepts `flier_markersizes`/`flier_edgewidths`;
  `fig:violinplot` accepts `centerwidths`, `extremasizes`, and
  `extremaedgewidths`.
- `fig:bar`, `fig:barh`, `fig:hist`, `fig:broken_barh`, and `fig:polar_bar`
  accept plural `linewidths` arrays.
- `fig:boxplot` accepts `medianlinecap`/`medianlinecaps`,
  `meanlinecaps`, and `medianwidths`/`whiskerwidths`/`capwidths` arrays.
- `fig:polar` accepts `linecap`/`linejoin`, `markersizes`, and `size`/`s`
  marker-size aliases.
- `fig:scatter` and `fig:polar_scatter` accept plural `colors`,
  `edgecolors`, and `linewidths` arrays.
- `fig:scatter` and `fig:polar_scatter` accept plural `markers`,
  `markerangles`, and `markersizes` arrays.
- `fig:ecdf` accepts `markerfacecolors` and per-point tables in
  `markerfacecolor`, `markeredgecolor`, `markeredgewidth`, and `markersize`.
- `fig:violinplot` accepts per-sample `medianlinecaps`,
  `quartilelinecaps`, `centerlinecaps`, `meanlinecaps`, `medianwidths`, and
  `quartilewidths`.
- `fig:polar_errorbar` accepts `linecap`/`linejoin`, `colorbar_style`
  accepts `framecorner`, and `figure3d:scatter` accepts
  `markerfillalpha`/`markerfillalphas` aliases.

## [4.34.0] — 2026-12-26

- Legend swatch outlines accept `handleedgecap`/`handleedgecaps`;
  `figure3d:plot` and `figure3d:scatter` accept `markersizes`, and
  `figure3d:scatter` accepts `markerfacecolor` scalar/table aliases.
- `fig:errorbar` honors plural `markersizes`, `markeredgecolors`, and
  `markeredgewidths`; `fig:stem` accepts plural `markersizes` and
  `markeredgewidths`.
- `fig:errorbar`, `fig:stem`, and `fig:polar_errorbar` accept plural
  `markerfacecolors`; `fig:polar_errorbar` also accepts plural
  `markeredgecolors` and `markeredgewidths`.
- `fig:bar`, `fig:barh`, and `fig:hist` accept `corner`/`corners` rounded
  corner radii for bars and bins.
- `fig:pie` accepts plural `leader_colors`, `leader_widths`,
  `leader_linestyles`, `leader_capstyles`, and `leader_alphas` arrays.
- `fig:polar_heatmap` accepts `edgecolor`, `linewidth`, `edgealpha`,
  `linestyle`, and `linejoin` for cell outlines.
- `fig:imshow` accepts `edgecolor`, `linewidth`, `edgealpha`, `linestyle`, and
  `linejoin` for cell outlines.
- `fig:hist2d` and `fig:hexbin` accept `linecap`, `linealpha`, and
  `linestyle` for cell outlines.
- `fig:scatter` and `fig:polar_scatter` accept
  `edgealpha`/`edgealphas` and `fillalpha`/`fillalphas`.
- `fig:boxplot` accepts `meanmarkeredgecolor` and `meanmarkeredgewidth`;
  `fig:violinplot` accepts scalar `meanmarkeredgecolor` and
  `meanmarkeredgewidth`/`meanmarkeredgewidths`.
- `fig:boxplot` accepts `meanmarkeredgealpha`/`meanmarkeredgealphas`;
  `fig:violinplot` accepts `meanmarkeralpha`/`meanmarkeralphas` and
  `meanmarkeredgealpha`/`meanmarkeredgealphas`.
- `figure3d:plot` singular marker color/width options accept per-point tables;
  `fig:boxplot` accepts `meanmarkeralpha`; `fig:violinplot` accepts
  `extremaalpha`.
- `fig:boxplot` accepts `meancolor`/`meancolors` for mean marker fills;
  `fig:polar` accepts per-point tables in singular marker color/width options.
- `fig:plot` accepts per-point `markerfacecolor`/`markerfacecolors`,
  `markeredgecolor`/`markeredgecolors`, and
  `markeredgewidth`/`markeredgewidths` arrays for line markers.
- `fig:polar` accepts marker `markerfacecolor`/`markerfacecolors`,
  `markerfillalpha`/`markerfillalphas`, and
  `markeredgealpha`/`markeredgealphas`.
- `figure3d:plot` accepts `markeredgecap`/`markeredgecaps`;
  `fig:violinplot` accepts `extremaedgecap`/`extremaedgecaps` and
  `extremaedgealpha`/`extremaedgealphas`.
- `fig:ecdf` accepts `markeredgecap`/`markeredgecaps`;
  boxplot/violin mean markers accept `meanmarkeredgecap`/`meanmarkeredgecaps`;
  boxplot fliers accept `flier_edgecap`/`flier_edgecaps`.
- `fig:plot`, `fig:polar`, `fig:errorbar`, `fig:polar_errorbar`, and
  `fig:stem` accept `markeredgecap`/`markeredgecaps`.
- `fig:scatter`, `fig:polar_scatter`, and `figure3d:scatter` accept
  `edgecap`/`edgecaps` for marker outlines.
- `fig:pie` accepts `linecap`/`linecaps`,
  `shadow_linecap`/`shadow_linecaps`, and
  `leader_linejoin`/`leader_linejoins`.
- `fig:contour`/`fig:polar_contour` accept
  `label_backgroundlinecap`/`label_backgroundlinecaps`; `figure3d:box_style`
  accepts `linejoin`.
- `figure3d:plot` accepts per-point `linecaps`/`linejoins`;
  `fig:polar_streamplot` accepts `linealpha`, `headedgealpha`, and
  `headlinestyle`.
- `fig:broken_barh` accepts `linecaps`; `fig:legend`/`fig:colorbar_style`
  accept `framelinecap`; `fig:polar_axes_style` accepts `frame_capstyle` and
  `theta_grid_capstyle`/`r_grid_capstyle`.
- `fig:bar`/`fig:barh`/`fig:hist` accept
  `valuebackgroundlinecap`/`valuebackgroundlinecaps`;
  `figure3d` title, axis label, and tick styles accept `backgroundlinecap`.
- `fig:legend` accepts `labelbackgroundlinecap`/`labelbackgroundlinecaps` and
  `title_backgroundlinecap`; `fig:pie` accepts
  `labelbackgroundlinecap`/`labelbackgroundlinecaps` and
  `pctbackgroundlinecap`/`pctbackgroundlinecaps`; `fig:polar_bar` accepts
  `valuebackgroundlinecap`/`valuebackgroundlinecaps`.
- `fig:tick_label_style` accepts `backgroundlinecap`;
  `fig:axis_label_style`/`xlabel`/`ylabel` accept `backgroundlinecap`;
  `fig:polar_axes_style` accepts tick box line caps;
  `fig:colorbar_style` accepts `tickbackgroundlinecap` and
  `titlebackgroundlinecap`.
- `fig:contour`/`fig:polar_contour` accept `label_fontstyle`;
  `fig:contour` accepts `label_backgroundcorner`/`label_backgroundcorners`;
  `fig:title` accepts `backgroundlinecap`.
- `fig:errorbar`/`fig:polar_errorbar` accept `caplinealpha`/`caplinealphas`,
  `caplinecapstyle`/`caplinecapstyles`, and `caplinelestyle`/`caplinelestyles`.

## [4.33.0] — 2026-12-23

- `fig:colorbar_style` accepts `tickbackgroundcolor`, `tickbackgroundalpha`,
  `tickbackgroundpad`, `tickbackgroundcorner`, `tickbackgroundedgecolor`, and
  `tickbackgroundedgewidth`.
- `fig:tick_label_style` accepts `backgroundcolor`, `backgroundalpha`,
  `backgroundpad`, `backgroundcorner`, `backgroundedgecolor`, and
  `backgroundedgewidth` for Cartesian tick labels.
- `fig:polar_axes_style` accepts `tick_backgroundcolor`,
  `tick_backgroundalpha`, `tick_backgroundpad`, `tick_backgroundcorner`,
  `tick_backgroundedgecolor`, and `tick_backgroundedgewidth`.
- `figure3d:tick_style` accepts `backgroundcolor`, `backgroundalpha`,
  `backgroundpad`, `backgroundcorner`, `backgroundedgecolor`, and
  `backgroundedgewidth` for 3-D tick labels.
- `fig:legend` labels accept `labelbackgroundcolor`, `labelbackgroundalpha`,
  `labelbackgroundpad`, `labelbackgroundcorner`, `labelbackgroundedgecolor`,
  and `labelbackgroundedgewidth`.
- `fig:pie` labels and percentages accept `labelhalocolor`/`labelhalowidth`,
  `pcthalocolor`/`pcthalowidth`, and shared `haloalpha`.
- `fig:legend` labels and titles accept `labelhalocolor`/`labelhalowidth`,
  `titlehalocolor`/`titlehalowidth`, and shared `haloalpha`.
- `fig:colorbar_style` accepts `tickhalocolor`/`tickhalowidth`,
  `titlehalocolor`/`titlehalowidth`, and shared `haloalpha`.
- `fig:title` and `fig:xlabel`/`fig:ylabel` accept `halocolor`, `halowidth`,
  and `haloalpha` text halos.
- `fig:pie` accepts per-slice `labelhalocolors`, `labelhalowidths`,
  `pcthalocolors`, `pcthalowidths`, and `haloalphas`.
- `figure3d` titles, axis labels, and ticks accept `halocolor`, `halowidth`,
  and `haloalpha` text halos in their respective style APIs.
- `fig:pie` accepts per-slice `labelbackgroundcolors`,
  `labelbackgroundalphas`, `labelbackgroundpads`, `labelbackgroundcorners`, and
  `labelbackgroundedgecolors`.
- `fig:pie` percentages accept per-slice `pctbackgroundcolors`,
  `pctbackgroundalphas`, `pctbackgroundpads`, `pctbackgroundcorners`, and
  `pctbackgroundedgecolors`.
- `fig:legend` accepts per-entry `labelbackgroundcolors`,
  `labelbackgroundalphas`, `labelbackgroundpads`, `labelbackgroundcorners`,
  and `labelbackgroundedgecolors`.
- `fig:annotate` text accepts `halocolor`, `halowidth`, and `haloalpha`;
  arrows accept `headedgecolor` and `headedgewidth`.
- `fig:quiver` accepts independent `shaftalphas`, `headfillalpha(s)`, and
  `headedgealpha(s)` opacity controls.
- `fig:polar_quiver` supports the same head/shaft opacity controls.
- `fig:polar_streamplot` arrows accept `arrowcolor`, `arrowalpha`,
  `headwidth`, `headedgecolor`, and `headedgewidth`.
- `fig:polar_bar` value labels accept `valuehalocolor`/`valuehalowidth`/
  `valuehaloalpha` and per-bar `valuehalocolors`/`valuehalowidths`.
- `fig:bar` value labels accept the same text halo controls and per-bar arrays.
- `fig:barh` value labels support the same halo controls and per-bar arrays.
- `fig:hist` bar-bin value labels accept `valuehalocolor`/`valuehalowidth`/
  `valuehaloalpha` and per-bin `valuehalocolors`/`valuehalowidths`.
- `fig:bar`, `fig:barh`, `fig:hist`, and `fig:polar_bar` accept per-element
  `valuehaloalphas`; `fig:legend` accepts per-entry `labelhaloalphas`.
- `fig:legend` accepts per-entry `labelhalocolors`, `labelhalowidths`, and
  `labelbackgroundedgewidths`; `fig:pie` accepts per-slice
  `labelbackgroundedgewidths` and `pctbackgroundedgewidths`.
- `fig:legend` accepts per-entry `labelcolors`, `labelalphas`, `handlealphas`,
  `handleedgealphas`, and `handleedgewidths`.
- `fig:legend` accepts per-entry `handlecolors`, `handleedgecolors`,
  `handlemarkersizes`, `handlelinewidths`, and `handleheights`.
- `fig:pie` accepts separate per-slice `labelhaloalphas`/`pcthaloalphas` and
  label/percentage background outline opacity (`*backgroundedgealpha(s)`);
  annotations accept `backgroundedgealpha`.
- `fig:colorbar_style` accepts per-tick `tickbackgroundcolors`,
  `tickbackgroundalphas`, `tickbackgroundpads`, `tickbackgroundcorners`, and
  `tickbackgroundedgecolors`.
- `fig:colorbar_style` accepts per-tick `tickbackgroundedgewidths`,
  `tickbackgroundedgealphas`, `tickhalocolors`, `tickhalowidths`, and
  `tickhaloalphas`.
- `fig:colorbar_style` accepts per-tick `tickcolors`, `tickalphas`,
  `ticklengths`, `tickrotations`, and `labelpads`.
- `fig:legend` accepts `title_backgroundedgealpha`;
  `fig:colorbar_style` accepts `titlebackgroundedgealpha`; `figure3d` title,
  axis-label, and tick styles accept `backgroundedgealpha`.
- Cartesian titles and axis labels, `tick_label_style`, and
  `polar_axes_style` ticks accept outline opacity options using the existing
  `backgroundedgealpha`/`tick_backgroundedgealpha` names.
- `fig:hist` value-label boxes accept `valuebackgroundedgecolor`,
  `valuebackgroundedgewidth`, `valuebackgroundedgealpha`, and per-bin
  `valuebackgroundedgecolors`/`valuebackgroundedgewidths`.
- `fig:polar_bar` value-label boxes support the same outline controls with
  per-bar arrays.
- `fig:bar` and `fig:barh` value-label boxes accept the same outline controls
  and per-bar arrays.
- `fig:legend` accepts `labelbackgroundedgealpha(s)` and `titlehaloalpha`;
  `fig:colorbar_style` accepts `titlehaloalpha` and `tickhaloalpha`.
- `fig:bar` and `fig:barh` value-label boxes accept per-bar
  `valuebackgroundcolors`, `valuebackgroundalphas`, `valuebackgroundpads`,
  `valuebackgroundcorners`, and `valuebackgroundedgealphas`.
- `figure3d` `plot` accepts scalar `marker`, `markeredgecolor`, and
  `markeredgealpha`; `scatter` accepts scalar `edgealpha` and `fillalpha`.
- `figure3d` `surface`/`mesh` accept scalar `wirecolor`, `wirealpha`,
  `wirelinestyle`, `colcolor`, and `colalpha` fallbacks.
- `figure3d` `surface`/`mesh` accept scalar `wirewidth`, `colwidth`, and
  `collinestyle`; `plot` accepts `markerfacecolor` and `markerfillalpha`.
- `fig:quiver` and `fig:polar_quiver` accept scalar `shaftcolor`, `headcolor`,
  `headedgecolor`, `shaftalpha`, and `headalpha` fallbacks.
- Annotation arrows accept `headcolor`, `headalpha`, `headfillalpha`,
  `headedgealpha`, and `shaftalpha`.
- `fig:colorbar_style` accepts `tickbackgroundedgealpha` and per-tick
  `tickfontstyles`, `tickweights`, `ticksizes`, and `tickformats`.
- `fig:polar_axes_style` accepts per-axis `theta_tick_fontsize`,
  `r_tick_fontsize`, `theta_tick_weight`, `r_tick_weight`, and shared
  `tick_fontstyle`.
- `fig:polar_axes_style` accepts `theta_tick_color`, `r_tick_color`,
  `tick_alpha`, `theta_tick_alpha`, and `r_tick_alpha`.
- `figure3d` `plot` accepts `markerfacecolors`, `markerfillalphas`,
  `markeralpha`, and `markeralphas`; `scatter` accepts `markerfacecolors`.
- `fig:axes_style` accepts `spinealpha`, `tickalpha`, `minortickalpha`,
  `tickcapstyle`, and `minortickcapstyle`.
- `fig:polar_axes_style` accepts `frame_alpha`, `theta_tick_halocolor`,
  `r_tick_halocolor`, `theta_tick_halowidth`, and `r_tick_halowidth`.
- `fig:axis_label_style` accepts shared background box styling:
  `backgroundcolor`, `backgroundalpha`, `backgroundpad`, `backgroundcorner`,
  `backgroundedgecolor`, `backgroundedgewidth`, and `backgroundedgealpha`.
- `fig:axhspan` and `fig:axvspan` accept `edgecolor`, `edgewidth`, `edgealpha`,
  `linestyle`, and `linejoin`.
- `fig:legend` accepts per-entry `handlemarkers`, `handlemarkerangles`,
  `handlelinestyles`, `handlemarkerfillalphas`, and `handleedgelinestyles`.
- `fig:pie` shadows accept `shadow_edgecolor`, `shadow_edgewidth`,
  `shadow_edgealpha`, and `shadow_edgealphas`; `fig:legend` accepts
  `frameedgealpha`.
- `fig:stackplot` accepts scalar `hatch`, `linewidth`, `linestyle`, and
  `edgealpha` fallbacks plus per-layer `edgealphas`.
- `fig:broken_barh` accepts `edgecolors`, `edgealpha`, `linestyle`, `linejoin`,
  and `corner`.
- `fig:bar`, `fig:barh`, `fig:hist`, and `fig:polar_bar` accept scalar
  `edgealpha`; `fig:hist` and `fig:polar_bar` accept
  `valuebackgroundedgealphas`.
- `fig:polar_axes_style` accepts `theta_grid_color`, `r_grid_color`,
  `theta_grid_alpha`, `r_grid_alpha`, and `grid_capstyle`.
- `fig:bar` and `fig:barh` accept `elinestyles`, `errorcapstyles`, and a scalar
  `linestyle` fallback.
- `fig:polar_axes_style` accepts `theta_grid_width`, `r_grid_width`,
  `theta_grid_linestyle`, `r_grid_linestyle`, `theta_tick_haloalpha`, and
  `r_tick_haloalpha`.
- `fig:grid` accepts directional `xcolor`, `ycolor`, `xalpha`, `yalpha`, and
  `capstyle`.
- `fig:grid` minor lines accept `minor_xcolor`, `minor_ycolor`, `minor_xalpha`,
  `minor_yalpha`, and `minor_capstyle`.
- `fig:polar_bar` accepts scalar `linestyle` and `linejoin`; `fig:hist` accepts
  scalar `linestyle`, `linejoin`, and `linecap`.
- `fig:bar`, `fig:barh`, `fig:hist`, and `fig:polar_bar` accept
  `valuebackgroundlinestyle` and `valuebackgroundlinestyles`.
- `fig:legend` accepts `title_backgroundlinestyle`,
  `labelbackgroundlinestyle`, and `labelbackgroundlinestyles`; `fig:colorbar_style`
  accepts `titlebackgroundlinestyle`, `tickbackgroundlinestyle`, and
  `tickbackgroundlinestyles`.
- `fig:title`, `fig:xlabel`, `fig:ylabel`, `fig:tick_label_style`, and
  `fig:axis_label_style` accept `backgroundlinestyle`;
  `fig:polar_axes_style` accepts `tick_backgroundlinestyle`.
- `fig:pie`/`fig:donut` accept `labelbackgroundlinestyle`/
  `labelbackgroundlinestyles`, `pctbackgroundlinestyle`/
  `pctbackgroundlinestyles`, and `leader_capstyle`.
- `figure3d` title/label/tick styles accept `backgroundlinestyle`;
  `box_style` accepts `capstyle`; `fig:polar_axes_style` accepts per-axis
  `theta_tick_backgroundedgealpha` and `r_tick_backgroundedgealpha`.
- `fig:polar_axes_style` accepts `theta_tick_backgroundcolor`,
  `r_tick_backgroundcolor`, `theta_tick_backgroundalpha`,
  `r_tick_backgroundalpha`, `theta_tick_backgroundlinestyle`, and
  `r_tick_backgroundlinestyle`.
- `fig:polar_axes_style` accepts per-axis `tick_backgroundpad`,
  `tick_backgroundcorner`, and `tick_backgroundedgewidth` overrides.
- `fig:polar_axes_style` accepts per-axis tick background edge colors;
  `fig:quiver`/`fig:polar_quiver` accept `capstyles`; `fig:eventplot` accepts
  scalar `capstyle`.
- Annotations accept `backgroundlinejoin`/`backgroundlinecap`; `fig:eventplot`
  accepts per-row `capstyle` tables and `eventcapstyles`; `fill_between`/
  `fill_betweenx` accept `edgealpha`.
- `fig:bar`, `fig:barh`, `fig:hist`, and `fig:polar_bar` accept
  `valuebackgroundlinejoin` and `valuebackgroundlinejoins`.
- `fig:legend` accepts `title_backgroundlinejoin`,
  `labelbackgroundlinejoin`, and `labelbackgroundlinejoins`;
  `fig:colorbar_style` accepts `titlebackgroundlinejoin`,
  `tickbackgroundlinejoin`, and `tickbackgroundlinejoins`.
- `fig:title`, `fig:xlabel`, `fig:ylabel`, `fig:axis_label_style`, and
  `fig:tick_label_style` accept `backgroundlinejoin`;
  `fig:polar_axes_style` accepts `tick_backgroundlinejoin`.
- `fig:pie`/`fig:donut` accept `labelbackgroundlinejoin`/
  `labelbackgroundlinejoins` and `pctbackgroundlinejoin`/
  `pctbackgroundlinejoins`; `fig:polar_axes_style` accepts per-axis
  `theta_tick_backgroundlinejoin`/`r_tick_backgroundlinejoin`.
- `fig:fill_between`/`fig:fill_betweenx` accept `linejoin` and `linecap`;
  `fig:axes_style` accepts `spinecapstyle`/`spinejoinstyle`; `fig:legend`
  accepts `framelinejoin`.
- `fig:hist2d`/`fig:hexbin` accept `edgealpha`; `figure3d` text box styles
  accept `backgroundlinejoin`; `fig:colorbar_style` accepts `framelinejoin`.
- `fig:hist2d`/`fig:hexbin` accept `linejoin`; `fig:pie`/`fig:donut` accept
  `linejoin`/`linejoins` and `shadow_linejoin`; reference lines accept
  `capstyle`.
- `fig:quiver`/`fig:polar_quiver` accept `headlinejoin` and `headlinejoins`;
  annotation arrows accept `headlinejoin`.
- `fig:contour`/`fig:polar_contour` accept `linecap` and `linejoin`;
  `fig:pie`/`fig:donut` accept per-slice `shadow_linejoins`.
- `fig:contour`/`fig:polar_contour` accept per-level `linecaps`/`linejoins`;
  `fig:polar_streamplot` accepts `linecap`, `linejoin`, and `headlinejoin`.
- `fig:colorbar_style` accepts `ticklinewidth`/`ticklinewidths` and
  `tickcapstyle`/`tickcapstyles`; tick lines honor `tickalpha`/`tickalphas`.
- `figure3d` `plot` accepts `linecap`; `surface`/`mesh` accept
  `wirelinecap`/`wirelinecaps` and `collinecap`/`collinecaps`.
- `figure3d` `plot` accepts `linejoin`; `surface`/`mesh` accept
  `wirelinejoin`/`wirelinejoins` and `collinejoin`/`collinejoins`.
- `fig:legend` accepts `handlelinecap`/`handlelinecaps`,
  `handlelinejoin`/`handlelinejoins`, and `handleedgejoin`.
- `figure3d` `plot` accepts `markeredgejoin`/`markeredgejoins`; `scatter`
  accepts `edgejoin`/`edgejoins`; `fig:legend` accepts `handleedgejoins`.
- `fig:quiver`/`fig:polar_quiver` accept `linestyle`/`linestyles`;
  `fig:colorbar_style` accepts `ticklinestyle`/`ticklinestyles`.
- `fig:quiver`/`fig:polar_quiver` accept `headlinestyle`/`headlinestyles`;
  `fig:colorbar_style` accepts `ticklinealpha`/`ticklinealphas`.
- `fig:pie`/`fig:donut` accept `linestyle`/`linestyles` and
  `shadow_linestyle`/`shadow_linestyles`; `fig:colorbar_style` accepts
  `ticklabelalpha`/`ticklabelalphas`.
- `figure3d` `scatter` accepts `edgelinestyle`/`edgelinestyles`, `plot`
  accepts `markeredgelinestyle`/`markeredgelinestyles`, and annotation
  arrows accept `headlinestyle`.
- 2-D `plot`/`errorbar` accept `markeredgejoin`/`markeredgejoins`, and
  `scatter` accepts `edgejoin`/`edgejoins` (Cartesian and polar).
- 2-D `plot`/`errorbar` accept `markeredgelinestyle`/`markeredgelinestyles`,
  and `scatter` accepts `edgelinestyle`/`edgelinestyles` (Cartesian and polar).
- `fig:boxplot` accepts `flier_edgejoin`/`flier_edgejoins`,
  `flier_edgelinestyle`/`flier_edgelinestyles`, and
  `meanmarkeredgejoin`/`meanmarkeredgejoins`.
- `fig:violinplot` accepts `extremaedgejoin`/`extremaedgejoins`,
  `extremaedgelinestyle`/`extremaedgelinestyles`, and
  `meanmarkeredgejoin`/`meanmarkeredgejoins`.
- `fig:stem` accepts `markeredgejoin`/`markeredgejoins`,
  `markeredgelinestyle`/`markeredgelinestyles`, and `capstyle`.
- `fig:step` accepts `linejoin`/`linecap` and fill `filledgealpha`/
  `filllinejoin`/`filllinecap`.
- `fig:stackplot` accepts `linejoin`/`linejoins`, `linecap`/`linecaps`, and
  `linealpha`/`linealphas`.
- `fig:broken_barh` accepts `linejoins`, `linecap`, `linealpha`/`linealphas`,
  and `corners`.
- `fig:bar`/`fig:barh` accept `linejoin`/`linejoins` and `linecap`/`linecaps`;
  `fig:polar_bar` accepts `linejoins` and `linecap`/`linecaps`.
- `fig:hist` accepts `linejoins`/`linecaps` and `linealpha`/`linealphas`;
  `fig:ecdf` accepts `linecap` and `linejoin`.
- `fig:boxplot` accepts `meanlinestyle`/`meanlinestyles`,
  `meanlinewidth`/`meanlinewidths`, and `meanlinealpha`/`meanlinealphas`.
- `fig:violinplot` accepts `meanlinewidth`/`meanlinewidths`,
  `meanlinealpha`/`meanlinealphas`, and `meanlinecap`.
- `fig:boxplot` accepts `meanlinecap`, `boxlinejoin`/`boxlinejoins`, and
  `whiskerlinecap`/`whiskerlinecaps`.
- `fig:bar`/`fig:barh` accept `linealpha`/`linealphas`; `fig:polar_bar`
  accepts `linealpha`/`linealphas`.
- `fig:violinplot` accepts `bodylinejoin`/`bodylinejoins`,
  `medianlinecap`, `quartilelinecap`, and `centerlinecap`.
- `fig:contour` accepts `label_backgroundlinestyle`/`label_backgroundlinestyles`,
  `label_backgroundlinejoin`/`label_backgroundlinejoins`, and
  `label_backgroundedgealpha`/`label_backgroundedgealphas`.
- `fig:polar_contour` accepts `label_backgroundcolor`,
  `label_backgroundalpha`, `label_backgroundpad`,
  `label_backgroundedgecolor`, and `label_backgroundedgewidth`.
- `fig:polar_contour` accepts per-level `label_backgroundcolors`,
  `label_backgroundalphas`, `label_backgroundpads`,
  `label_backgroundedgecolors`, and `label_backgroundedgewidths`.
- `fig:polar_contour` accepts `label_backgroundlinestyle`/`linestyles`,
  `label_backgroundlinejoin`/`linejoins`, and
  `label_backgroundedgealpha`/`edgealphas`.
- `fig:axhspan`/`fig:axvspan` accept `linealpha`, `linecap`, and `corner`;
  `fig:polar_contour` accepts `label_backgroundcorner`/`corners`.
- `fig:ecdf` accepts `linealpha`, `markeredgejoin`/`markeredgejoins`, and
  `markeredgelinestyle`/`markeredgelinestyles`.
- `fig:plot`/`fig:polar`/`fig:errorbar`/`fig:polar_errorbar`/`fig:stem`
  accept `linealpha` independent from marker opacity.
- `fig:tick_label_style` accepts `halocolor`, `halowidth`, and `haloalpha`;
  `fig:polar_axes_style` accepts the `tick_halo*` equivalents.

## [4.32.0] — 2026-12-11

- `fig:pie` accepts per-slice `labelfontstyles`, `labelalphas`,
  `pctfontstyles`, `pctalphas`, and `edgealphas`.
- `fig:eventplot` accepts per-event `eventlengths`, `eventoffsets`,
  `eventlinewidths`, `eventlinestyles`, and `eventalphas`.
- `fig:contour` accepts per-level `colors`/`alphas` and label
  `labelalpha`, `label_halo_color`, and `label_halo_width`.
- `fig:polar_contour` accepts per-level `colors`/`alphas` and label
  `labelalpha`, `label_halo_width`, and `label_halo_alpha`.
- `fig:polar_contour` labels accept per-level `label_colors`, `labelalphas`,
  `label_halo_colors`, `label_halo_widths`, and `label_halo_alphas`.
- `fig:contour` labels accept per-level `label_colors`, `labelalphas`,
  `label_halo_colors`, `label_halo_widths`, and `label_halo_alphas`, plus
  `label_halo_alpha`.
- `fig:contour` label backgrounds accept per-level colors, opacity, padding,
  edge colors, and edge widths.
- `fig:boxplot` accepts per-sample `boxlinestyles`, `medianlinestyles`,
  `whiskerlinestyles`, `caplinestyles`, and `boxalphas`.
- `fig:violinplot` accepts per-sample `medianlinestyles`,
  `quartilelinestyles`, `centerlinestyles`, `meanlinestyles`, and
  `bodyalphas`.
- `fig:step` accepts `fillcolor`, `fillhatch`, `filledgecolor`,
  `filledgewidth`, and `filllinestyle` for its filled area.
- `fig:errorbar` and `fig:polar_errorbar` accept per-point `elinestyles`,
  `errorcapstyles`, and `erroralphas`, plus independent
  `caplinecolor`/`caplinewidth`.
- `fig:polar_bar` value labels accept `valuerotation`,
  `valuebackgroundcolor`, `valuebackgroundalpha`, `valuebackgroundpad`, and
  `valuebackgroundcorner`.
- `fig:hist` bar-bin value labels accept the same rotation and background
  options, plus per-bin `valuerotations`, `valuebackgroundcolors`,
  `valuebackgroundalphas`, `valuebackgroundpads`, and
  `valuebackgroundcorners`.
- `fig:polar_bar` value labels accept the same per-bar arrays for rotation
  and background styling.
- `fig:legend` accepts `title_fontstyle`, `framelinestyle`, `framecorner`,
  `handleedgewidth`, and `handleedgealpha`.
- `fig:pie` shadows accept per-slice `shadow_colors`, `shadow_alphas`,
  `shadow_offsets`, `shadow_edgecolors`, and `shadow_edgewidths`.
- `fig:boxplot` fliers accept `flier_edgecolor(s)`, `flier_edgewidth`,
  `flier_alpha(s)`, and `flier_markerangle(s)`.
- `fig:violinplot` extrema markers accept `extremamarker`,
  `extremaedgecolors`, and `extremaalphas`; mean markers accept
  `meanmarkeredgecolors` and `meanmarkerangles`.
- 3-D scatter accepts per-point `edgewidth`, `edgealphas`, `fillalphas`,
  `markerangle`, and `markerangles`.
- 3-D line markers accept per-point `sizes`, `markeredgecolors`,
  `markeredgewidths`, `markeredgealphas`, and `markerangle(s)`.
- `fig:ecdf` markers accept per-point `markers`, `markersizes`,
  `markeredgecolors`, `markeredgewidths`, and `markerangles`.
- `fig:stem` markers accept `markeredgealpha(s)`, `markerfillalpha(s)`, and
  `markerangle(s)`.
- `fig:errorbar` markers accept `markeredgealpha(s)`, `markerfillalpha(s)`, and
  `markerangles`.
- `fig:polar_errorbar` markers accept the same opacity and rotation options.
- `fig:polar` lines accept per-point `markers`, `markersize`,
  `markeredgecolors`, `markeredgewidths`, and `markerangle(s)`.
- `fig:boxplot` mean markers accept `meanmarkeredgecolors`,
  `meanmarkeredgewidths`, `meanmarkeralphas`, and `meanmarkerangle(s)`.
- `fig:legend` titles accept `title_backgroundcolor`,
  `title_backgroundalpha`, `title_backgroundpad`, `title_backgroundcorner`,
  `title_backgroundedgecolor`, and `title_backgroundedgewidth`.
- `fig:title` accepts `backgroundcolor`, `backgroundalpha`, `backgroundpad`,
  `backgroundcorner`, `backgroundedgecolor`, and `backgroundedgewidth`.
- `fig:colorbar_style` accepts `titlebackgroundcolor`,
  `titlebackgroundalpha`, `titlebackgroundpad`, `titlebackgroundcorner`,
  `titlebackgroundedgecolor`, and `titlebackgroundedgewidth`.
- `fig:xlabel` and `fig:ylabel` accept `backgroundcolor`, `backgroundalpha`,
  `backgroundpad`, `backgroundcorner`, `backgroundedgecolor`, and
  `backgroundedgewidth`.
- `fig:pie` labels accept `labelbackgroundcolor`, `labelbackgroundalpha`,
  `labelbackgroundpad`, `labelbackgroundcorner`, `labelbackgroundedgecolor`,
  and `labelbackgroundedgewidth`.
- `fig:pie` percentages accept the parallel `pctbackgroundcolor`,
  `pctbackgroundalpha`, `pctbackgroundpad`, `pctbackgroundcorner`,
  `pctbackgroundedgecolor`, and `pctbackgroundedgewidth`.
- `figure3d` titles accept `backgroundcolor`, `backgroundalpha`,
  `backgroundpad`, `backgroundcorner`, `backgroundedgecolor`, and
  `backgroundedgewidth`.
- `figure3d:axes_label_style` accepts the same shared background options for
  all three axis labels.
- `fig:ecdf` markers accept `markerfillalpha(s)`, `markeredgealpha(s)`, and a
  scalar `markerangle` fallback.
- `fig:plot` markers accept per-point `markers`, `markersizes`,
  `markerangles`, `markerfillalphas`, and `markeredgealphas`.

## [4.31.0] — 2026-12-07

- `fig:axis_label_style` applies shared `fontsize`, `color`, `fontweight`,
  `fontstyle`, and `alpha` to both axis labels.
- `fig:tick_label_style` applies shared `fontsize`, `color`, `fontweight`,
  `fontstyle`, and `alpha` to Cartesian tick labels.
- Subplot figures support `title` `fontstyle`/`alpha`, shared
  `xlabel`/`ylabel`, and `axis_label_style`.
- 3-D titles accept `fontstyle`/`alpha`, 3-D ticks accept
  `fontstyle`/`alpha`, and 3-D axis labels accept `fontstyle`.
- Colorbar styles accept `tickfontstyle`, `tickalpha`, `titlefontstyle`,
  `titlealpha`, and `framelinestyle`.
- 3-D axis labels accept `fontweight`/`alpha`, 3-D ticks accept
  `fontweight`, and 3-D `box_style` accepts `linestyle`/`alpha`.
- `fig:stem` accepts `showbaseline`, `baselinecolor`, `baselinelinewidth`,
  `baselinelinestyle`, and `baselinealpha`.
- `fig:fill_between`/`fill_betweenx` accept `showline`, `linecolor`,
  `linewidth`, `linestyle`, and `linealpha` for boundary lines.
- `fig:boxplot` accepts component line styles (`boxlinestyle`,
  `medianlinestyle`, `whiskerlinestyle`, `caplinestyle`) and `boxalpha`.
- `fig:violinplot` accepts `medianlinestyle`, `quartilelinestyle`,
  `centerlinestyle`, `meanlinestyle`, and `bodyalpha`.
- `fig:ecdf` accepts `marker`, `markersize`, `markerfacecolor`,
  `markeredgecolor`, and `markeredgewidth`.
- `fig:pie` accepts `labelfontstyle`, `labelalpha`, `pctfontstyle`,
  `pctalpha`, and `edgealpha`.

## [4.30.0] — 2026-12-05

### Added

- `fig:legend` accepts `handleheight`, `handlelinewidth`,
  `handlemarkersize`, `handlealpha`, and `handleedgecolor` to style legend
  swatches independently from the series on Cartesian and polar legends.
- `fig:stem` accepts per-point `colors`, `linestyles`, `markers`, `alpha`,
  and `markeredgecolors` arrays, matching the existing per-point sizes and
  widths.
- `fig:boxplot` accepts per-sample `linewidth`, `linestyle`, `mediancolor`,
  `meanlinecolor`, and `capstyle` for box, whisker, median, mean-line, and cap
  styling.
- `fig:violinplot` accepts per-sample `linewidth`, `linestyle`,
  `mediancolor`, `meanlinecolor`, and `quartilecolor` for body outlines and
  summary lines.
- `fig:violinplot` accepts per-sample `centercolor`, `centerwidth`,
  `extremacolor`, `extremasize`, and `meancolor` for center lines, extrema
  marks, and mean markers.
- `fig:hist` accepts per-bin `colors`, `hatches`, `linestyles`, `alpha` arrays
  (including `hatches` entries of `false`/`"none"`), and `edgealphas`.
- `fig:stackplot` accepts per-series `alphas`, `edgecolors`, `linewidths`,
  `linestyles`, and `hatches` (including `false`/`"none"`).
- `fig:bar` accepts per-bar `hatches`, `linestyles`, `alphas`, `edgealphas`,
  and `valuecolors` (flat for one series, one list per series for grouped or
  stacked bars).
- `fig:barh` accepts per-bar `hatches`, `linestyles`, `alphas`, `edgealphas`,
  and `valuecolors`.
- `fig:broken_barh` accepts per-range `colors`, `hatches`, `linestyles`,
  `alphas`, and `edgealphas`.
- `fig:polar_bar` accepts `show_values`, `valuecolor`, `valuesize`,
  `valueweight`, and `valueformat` for radial value labels.
- `fig:polar_bar` accepts per-bar `linestyles`, `edgealphas`, and
  `valuecolors`, plus `valuealpha` and radial `valueoffset` for value labels.
- `fig:quiver` accepts per-vector `shaftcolors`, `headcolors`,
  `headedgecolors`, and `headedgewidth`, plus shaft `capstyle`.
- `fig:polar_quiver` accepts per-vector `shaftcolors`, `headcolors`,
  `headedgecolors`, and `headedgewidth`, plus shaft `capstyle`.
- `fig:axes_style` accepts `spinelinstyles`, `minortickcolor`,
  `minortickwidth`, `minorticklength`, and `ticklabelpad`.
- `fig:colorbar_style` accepts `tickformat`, `tickweight`, `titleweight`,
  `tickrotation`, and `framealpha`.
- `fig:boxplot` accepts `medianwidth`, `whiskerwidth`, `capwidth`,
  `meanmarker`, and `meansize`.
- `fig:violinplot` accepts `medianwidth`, `quartilewidth`,
  `extremaedgewidth`, `meanmarker`, and `meansize`.
- `fig:bar`/`barh` value labels accept `valuerotation`,
  `valuebackgroundcolor`, `valuebackgroundalpha`, `valuebackgroundpad`, and
  `valuebackgroundcorner`.
- `fig:hist` accepts `show_values`, `valuecolor`, `valuesize`,
  `valueweight`, and `valueformat` for bar-bin labels.
- `fig:contour` labels accept `label_rotation`, `label_weight`,
  `label_backgroundcolor`, `label_backgroundalpha`, and `label_backgroundpad`.
- `fig:polar_contour` labels accept `label_fontsize`, `label_color`,
  `label_format`, `label_weight`, and `label_halo_color`.
- 3-D `surface`/`mesh` accept `showrows`, `showcols`, and per-row
  `wirecolors`, `wirewidths`, and `wirealphas`.
- 3-D `surface`/`mesh` accept per-row `wirelinestyles` and per-column
  `colcolors`, `colwidths`, `colalphas`, and `collinestyles`.
- `fig:annotate`/`polar_annotate` accept `backgroundradius`,
  `backgroundlinestyle`, `backgroundlinewidth`, `fontstyle`, and `textalpha`.
- Figure `title` and axis labels accept `fontstyle` and `alpha`; figure
  legends accept `fontstyle` for entry labels.

### Changed

- The documented text-styling scope now matches the implementation:
  `fontstyle` and `alpha` apply to Cartesian, pie, and polar figure titles and
  axis labels, while subplot titles expose `fontweight` only.

### Fixed

- Hatch pattern IDs now encode pattern bytes, preventing different patterns
  such as `/` and `.` from sharing one SVG pattern definition.

## 4.29.0

- `fig:bar` accepts nested `bar_colors` for grouped/stacked multi-series bars:
  each series can now have its own per-bar color list while a single series
  keeps the existing flat list. Bar scenes export the resolved colors;
- `fig:annotate` and `fig:polar_annotate` accept `backgroundcolor`,
  `backgroundedgecolor`, `backgroundalpha`, and `backgroundpad`. A rounded
  `annotation-background` box is sized with the shared approximate text metrics
  and exported through scenes;
- `fig:xlabel` and `fig:ylabel` accept `labelpad` to enlarge the corresponding
  layout margin. SVG roots expose `data-xlabel-pad`/`data-ylabel-pad`, and
  scenes export `xlabel_pad`/`ylabel_pad`;
- `fig:pie`/`fig:donut` accept `labeldistance` and `pctdistance` radius
  multipliers for slice labels and percentage text. SVG roots and scenes expose
  both values;
- `fig:hist2d` accepts `show_empty = true`, which emits every grid cell with a
  zero count/value instead of omitting empty bins. The series group reports
  `data-show-empty`, and scenes export `show_empty`;
- `fig:scatter` and `fig:polar_scatter` accept a marker array with one marker
  per point. Scenes export the `markers` array, and the existing single-marker
  behavior is unchanged;
- `fig:annotate` and `fig:polar_annotate` accept `rotation` in [-180, 180] to
  rotate text around its anchor. Scenes export `rotation`; annotation
  background boxes remain axis-aligned;
- `fig:errorbar` (Cartesian and polar) and `fig:stem` accept the same
  `markerfacecolor`, `markeredgecolor`, and `markeredgewidth` options as
  `fig:plot`;
- `fig:eventplot` accepts `linestyle = "solid" | "dashed" | "dotted" | "none"`
  and reports it through the SVG group and scene style;
- `fig:barh` accepts one shared hatch pattern per call. Bar/barh scenes now
  export `hatch`, and existing bar hatches are also preserved in scene styles;
- `fig:scatter` and `fig:polar_scatter` accept one alpha value or one alpha per
  point. Per-point opacity applies to both marker fill and outline and is
  exported as `style.alphas`;
- `fig:stem` accepts `orientation = "vertical" | "horizontal"`. Horizontal
  stems place `x` positions on y and grow values along x from `base`; SVG and
  scene metadata report the orientation;
- `fig:quiver` accepts `angles = "xy" | "uv"`. `"uv"` uses screen-space vector
  components instead of data-axis transforms, and the mode is exported in SVG
  and scenes;
- `fig:ticklabelsize(size)` and `fig:ticklabelcolor(color)` style Cartesian
  tick labels on both axes. Larger sizes expand the plot margins, and SVG/scene
  metadata report the resolved values;
- `fig:hist` accepts a shared hatch pattern for `bar` and `stepfilled` styles.
  Stepped outlines reject hatching because they have no fill, and the resolved
  hatch is exported through the series style;
- `fig:violinplot` accepts `orientation = "vertical" | "horizontal"`.
  Horizontal violins place cohort positions on y and values on x, keep all
  median/quartile/extrema/mean marks correctly oriented, and export the
  orientation through SVG and scenes;
- `fig:pie`/`fig:donut` accept `rotatelabels = true`. Labels follow their slice
  angle, stay upright on the left half, and the flag is exported by pie scenes;
- `fig:fill_between`/`fill_betweenx` and `fig:axhspan`/`axvspan` accept the
  shared hatch patterns. Masked fill runs keep their hatch, and spans export
  the resolved hatch through their series style;
- `fig:title` accepts `fontsize` and `color` for Cartesian, pie, polar, and
  subplot titles. Scenes export `title_fontsize` and `title_color`;
- `fig:pie`/`fig:donut` accept `edgecolor` and `linewidth` for wedge outlines.
  Defaults remain the existing white 1.5-pixel stroke, and pie scenes export
  both fields;
- `fig:scatter` and `fig:polar_scatter` accept per-point `edgecolor` arrays.
  The resolved outline colors are exported as `style.edgecolors`;
- `fig:errorbar` accepts `lolims`/`uplims` as booleans or per-point arrays,
  replacing the corresponding caps with down/up arrowheads. SVG and scenes
  report the limit arrays;
- `fig:step` accepts `fill = true` and `fillalpha` to draw a `step-fill` area
  to the zero baseline. Scenes export both fields;
- `fig:hist` accepts an explicit increasing edge list as `bins`; density uses
  each bin's own width, and explicit edges cannot be combined with `range`;
- `fig:xlabel`/`fig:ylabel` accept `fontsize` and `color`. Larger label sizes
  expand the layout margins, and scenes export the resolved sizes/colors;
- `fig:legend` accepts `borderpad` and `handlelength` on Cartesian and polar
  figures. The frame and swatch geometry follow both values, and scenes export
  them in `legend_style`/polar legend metadata;
- `fig:errorbar` accepts `xlolims`/`xuplims` as booleans or per-point arrays,
  replacing horizontal caps with left/right arrowheads. SVG and scenes report
  the x limit arrays alongside the existing y limits;
- `fig:scatter` and `fig:polar_scatter` accept per-point `linewidth` arrays,
  exported as `style.linewidths`;
- `fig:hexbin` accepts `norm = "linear" | "log"`. Log norm colors by
  `log(1 + count)` while vmin/vmax and colorbar labels stay in count units;
  scenes export `norm`, `color_vmin`, and `color_vmax`;
- `fig:hist2d` accepts `color_norm = "linear" | "log"`. Log color norm maps
  cell values through `log(1 + value)` while colorbar labels remain values;
  scenes export `color_norm`, `color_vmin`, and `color_vmax`;
- `fig:pie`/`fig:donut` accept `labelsize`/`labelcolor` and
  `pctsize`/`pctcolor` for independent slice-label and percentage styling.
  Pie scenes export all four values;
- `fig:quiver` accepts one `color` per vector. The resolved array is exported
  through the series style and used for both shaft and head;
- `fig:eventplot` accepts `eventcolors` with one color per event across all
  rows, overriding row colors. Scenes export the array;
- `fig:boxplot` accepts `notch = true`, drawing a notched polygon around the
  median and exporting `notch`, `notch_low`, and `notch_high`;
- `fig:boxplot` accepts `whis` to scale the IQR whisker fences and
  `showfliers = false` to hide outliers and exclude them from automatic ranges;
- `fig:pie`/`fig:donut` accept `counterclock = true`, laying slices out in
  increasing-angle order. Pie scenes and SVG roots export the direction;
- `fig:hist2d` accepts explicit x/y edge tables in `bins` (or one edge table
  plus one count). Density uses each cell's actual area, and scenes export
  `explicit_edges`;
- `fig:errorbar` accepts per-point `ecolor` arrays, exported as `style.ecolors`;
- `fig:legend` accepts `fontsize`, scaling labels, title, and frame geometry on
  Cartesian and polar figures; scenes export it;
- `fig:boxplot` accepts one `width` per sample. SVG groups expose `data-width`;
- `fig:violinplot` accepts one `width` fraction per sample. SVG groups expose
  `data-width`;
- `fig:errorbar` accepts per-point `markersize` and `elinewidth` arrays,
  exported as `style.markersizes` and `style.elinewidths`;
- `fig:eventplot` accepts one `linewidth` per row, exported as
  `style.linewidths`;
- `fig:boxplot` accepts `showbox`, `showwhiskers`, and `showcaps` visibility
  toggles, exported in SVG and scenes;
- `fig:quiver` accepts `headwidth` to scale the full arrowhead width relative
  to `head`. SVG and scenes expose the resolved value;
- `fig:legend` accepts `title_fontsize`, styling the legend title independently
  from label `fontsize`;
- `fig:bar` and `fig:barh` accept `edgecolors` with one outline color per bar
  (or one list per series for `bar`);
- `fig:hist` accepts `edgecolors` with one outline color per bin for
  `histtype = "bar"`;
- `fig:boxplot` accepts `colors` with one color per sample, exported through
  each box style;
- `fig:boxplot` accepts `alpha` as a number or per-sample array. Alpha scales
  each filled box body against the usual quarter-opacity fill;
- `fig:violinplot` accepts `alpha` as a number or per-sample array for body
  opacity;
- `fig:quiver` accepts per-vector `linewidth` arrays, exported as
  `style.linewidths`;
- `fig:eventplot` accepts per-row `alpha`, exported as `style.alphas`;
- `fig:bar` and `fig:barh` accept per-bar `linewidth` arrays, including one list
  per series for `bar`. Scenes export `style.linewidths`;
- `fig:hist` accepts per-bin `linewidth` arrays for `histtype = "bar"`;
- `fig:boxplot` accepts `edgecolors` with one outline color per sample;
- `fig:violinplot` accepts `edgecolors` with one outline color per sample;
- `fig:pie`/`fig:donut` accept `alpha` as a number or per-slice array. SVG and
  pie scenes export the resolved opacity values;
- `fig:polar_errorbar` accepts per-point `ecolor`, `markersize`, and
  `elinewidth` arrays, matching the Cartesian options;
- `fig:polar_quiver` accepts per-vector `color` and `linewidth` arrays;
- `fig:title` and subplot titles accept `fontweight = "normal" | "bold"`.
  Scenes export `title_fontweight`;
- `fig:xlabel`/`fig:ylabel` accept `fontweight = "normal" | "bold"`. Scenes
  export the resolved weights;
- `fig:legend` accepts `markerfirst = false` to place labels before swatches on
  Cartesian and polar figures;
- `fig:polar_bar` accepts per-bar `edgecolors`, `linewidth`, and `alpha` arrays.
  SVG groups and polar scenes expose the resolved arrays;
- `fig:pie`/`fig:donut` accept `labelweight`/`pctweight` for normal or bold slice
  and percentage text;
- `fig:legend` accepts `title_align = "left" | "center" | "right"` on Cartesian
  and polar figures. Scenes export the alignment;
- `fig:ticklabelweight` sets Cartesian tick labels to normal or bold and exposes
  the value in SVG roots and scenes;
- `fig:annotate` and `fig:polar_annotate` accept `fontweight`, exported in
  annotation scenes;
- `fig:legend` accepts `fontweight` for entry labels, independent of the bold
  title;
- `fig:barh` accepts `height` as one value per bar, exported as `heights`;
- `fig:eventplot` accepts `linestyle` as one value per row, including `"none"`;
- `fig:grid` accepts `zorder = "back" | "front"`. Front places grid lines above
  series but below annotations/axes, with root and scene metadata;
- `fig:contour` accepts `label_fontsize`, `label_color`, and `label_format` for
  the per-level labels;
- `fig:scatter` and `fig:polar_scatter` accept `markerangle` as one angle or
  one per point, rotating non-circular markers;
- `fig:boxplot` accepts `showmedians = false` to hide median lines;
- `fig:legend` accepts `title_fontweight` for normal/bold legend titles;
- `plt.subplots` accepts `wspace`/`hspace` for extra horizontal/vertical gaps;
- `plt.subplots` accepts independent `left`/`right`/`top`/`bottom` margins;
- `fig:quiver` accepts `head` as one length or one per vector;
- `fig:stem` accepts `linewidth` as one value per point;
- `fig:polar_quiver` accepts `head` as one length per vector;
- `fig:polar_quiver` accepts `headwidth` for arrow head width;
- `fig:errorbar` accepts `capsize` as one value per point;
- `fig:stem` accepts `markersize` as one value per point;
- `fig:quiver` accepts `headwidth` as one ratio per vector;
- `fig:polar_errorbar` accepts `capsize` as one value per point;
- `fig:polar_quiver` accepts `headwidth` as one ratio per vector;
- `fig:errorbar` accepts `markeredgewidth` as one value per point;
- `fig:stem` accepts `markeredgewidth` as one value per point;
- `fig:stem` accepts `markerfacecolor` as one color per point;
- `fig:bar` accepts `width` as one fraction per bar for a single series;
- `fig:bar` accepts `bottom` as a scalar or one origin per bar;
- `fig:bar` accepts `align = "center" | "edge"`;
- `fig:barh` accepts `left` as a scalar or one origin per bar;
- `fig:barh` accepts `align = "center" | "edge"`;
- `fig:violinplot` accepts `bandwidth` as one value per sample;
- `fig:contour` accepts `linewidth` as one value per level;
- `fig:contour` accepts `linestyle` as one value per level;
- `fig:quiver` accepts `alpha` as one value per vector;
- `fig:polar_quiver` accepts `alpha` as one value per vector;
- `fig:polar_contour` accepts `linewidth` as one value per level;
- `fig:polar_contour` accepts `linestyle` as one value per level;
- `fig:boxplot` accepts `flier_marker` as one marker per sample;
- `fig:boxplot` accepts `flier_markersize` as one size per sample;
- `fig:boxplot` accepts `flier_color` as one color per sample;
- `plt.figure3d` accepts `dist` and `set_dist()` for camera zoom;
- `plt.figure3d` accepts `box_aspect` and `box_aspect()` for axis scaling;
- 3-D `plot` accepts `linewidth`;
- 3-D `scatter` accepts `markersize`;
- 3-D `surface`/`mesh` accept a wireframe `linewidth`;
- `fig:pie` accepts `linewidth` as one value per slice;
- `fig:pie` accepts `edgecolors` as one color per slice;
- `fig:pie` accepts `hatch` as one pattern per slice;
- `fig:pie` accepts `labeldistance` as one value per slice;
- `fig:pie` accepts `pctdistance` as one value per slice;
- `fig:pie` accepts `labelsize` as one value per slice;
- `fig:pie` accepts `labelcolor` as one color per slice;
- `fig:pie` accepts `labelweight` as one weight per slice;
- `fig:pie` accepts `pctsize` as one value per slice;
- `fig:pie` accepts `pctcolor` as one color per slice;
- annotation arrows accept `headwidth`;
- annotation arrows accept `linestyle`;
- annotation arrows accept `alpha`;
- annotation arrows accept `capstyle`;
- annotation arrows accept `shrink`;
- 3-D `plot` accepts `linestyle`;
- 3-D `scatter` accepts the shared `marker` shapes;
- 3-D `surface`/`mesh` accept `alpha`;
- `plt.figure3d` accepts `showbox = false`;
- `plt.figure3d` accepts `nticks` in [2, 10];
- `fig:barh` accepts horizontal `xerr` uncertainty;
- `fig:barh` accepts `ecolor` as one error color per bar;
- `fig:barh` accepts `elinewidth` as one error width per bar;
- `fig:barh` accepts `capsize` as one cap size per bar;
- `fig:barh` accepts `errorevery` error decimation;
- `fig:bar` accepts `ecolor` as one error color per bar;
- `fig:bar` accepts `elinewidth` as one error width per bar;
- `fig:bar` accepts `capsize` as one cap size per bar;
- `fig:bar` accepts `erroralpha` as one opacity per bar;
- `fig:bar` accepts `errorevery` error decimation;
- `fig:bar` accepts `elinestyle` for error strokes;
- `fig:bar` accepts `errorcapstyle` for error caps;
- `fig:barh` accepts `elinestyle` for error strokes;
- `fig:barh` accepts `errorcapstyle` for error caps;
- `fig:barh` accepts `erroralpha` as one opacity per bar;
- `fig:colorbar_style` accepts `width`;
- `fig:colorbar_style` accepts `ticksize`;
- `fig:colorbar_style` accepts `tickcolor`;
- `fig:colorbar_style` accepts `labelsize`;
- `fig:colorbar_style` accepts `labelcolor`;
- `fig:legend` accepts `labelcolor`;
- `fig:legend` accepts `labelalpha`;
- `fig:legend` accepts `titlecolor`;
- `fig:legend` accepts `titlealpha`;
- `fig:legend` accepts `framelinewidth`;
- `fig:legend` accepts `labelspacing`;
- `fig:legend` accepts `columnspacing`;
- `fig:legend` accepts `handletextpad`;
- `fig:legend` accepts `borderaxespad`;
- `fig:legend` accepts `titlepad`;
- `fig:bar`/`barh` accept value-label `valuecolor`;
- `fig:bar`/`barh` accept `valuesize`;
- `fig:bar`/`barh` accept `valueweight`;
- `fig:bar`/`barh` accept `valueoffset`;
- `fig:bar`/`barh` accept `valueformat` strings/functions;
- `fig:colorbar_style` accepts `framecolor`;
- `fig:colorbar_style` accepts `framelinewidth`;
- `fig:colorbar_style` accepts `ticklength`;
- `fig:colorbar_style` accepts `labelpad`;
- `fig:colorbar_style` accepts `titlepad`;
- 3-D `title` accepts `fontsize`/`color`/`fontweight`;
- 3-D `axes_label_style` styles all axis labels;
- 3-D `box_style` styles frame color/width;
- 3-D `tick_style` styles tick text/marks;
- 3-D `facecolor` sets the canvas background;
- `fig:axes_style` accepts `spinecolor`;
- `fig:axes_style` accepts `spinelinewidth`;
- `fig:axes_style` accepts `tickcolor`;
- `fig:axes_style` accepts `tickwidth`;
- `fig:axes_style` accepts `ticklength`;
- `fig:polar_axes_style` accepts `frame_color`;
- `fig:polar_axes_style` accepts `frame_width`;
- `fig:polar_axes_style` accepts `grid_color`;
- `fig:polar_axes_style` accepts `grid_width`;
- `fig:polar_axes_style` accepts `tick_color`;
- `fig:polar_axes_style` accepts `frame_linestyle`;
- `fig:polar_axes_style` accepts `grid_linestyle`;
- `fig:polar_axes_style` accepts `grid_alpha`;
- `fig:polar_axes_style` accepts `tick_fontsize`;
- `fig:polar_axes_style` accepts `tick_weight`;
- `fig:pie` accepts `leader_color` as one color per slice;
- `fig:pie` accepts `leader_width` as one width per slice;
- `fig:pie` accepts `leader_linestyle` as one style per slice;
- `fig:pie` accepts `leader_alpha` as one opacity per slice;
- `fig:pie` accepts `leader_visible` as one boolean per slice;
- `fig:pie` accepts `shadow` as one boolean per slice;
- `fig:pie` accepts `shadow_color`;
- `fig:pie` accepts `shadow_alpha`;
- `fig:pie` accepts `shadow_dx`;
- `fig:pie` accepts `shadow_dy`;
- `fig:errorbar` accepts `elinestyle`;
- `fig:errorbar` accepts `errorcapstyle`;
- `fig:errorbar` accepts `erroralpha`;
- `fig:errorbar` accepts per-point `markerfacecolor` arrays;
- `fig:errorbar` accepts per-point `markeredgecolor` arrays;
- `fig:polar_errorbar` accepts `elinestyle`;
- `fig:polar_errorbar` accepts `errorcapstyle`;
- `fig:polar_errorbar` accepts `erroralpha`;
- `fig:polar_errorbar` accepts per-point `markerfacecolor` arrays;
- `fig:polar_errorbar` accepts per-point `markeredgecolor` arrays;
- 3-D `scatter` accepts per-point `colors`;
- 3-D `scatter` accepts `sizes`;
- 3-D `scatter` accepts `markers`;
- 3-D `scatter` accepts per-point `alpha`;
- 3-D `scatter` accepts per-point `edgecolors` plus `edgewidth`;
- 3-D `plot` accepts per-point `colors`;
- 3-D `plot` accepts `linewidths`;
- 3-D `plot` accepts `linestyles`;
- 3-D `plot` accepts per-point `alpha`;
- 3-D `plot` accepts `markers` and `markersize`.
  Existing examples and visual QA cover per-bar colors/outlines/widths/heights,
  annotation backgrounds/rotation/weight, label padding, pie distances/
  rotation/edges/text/opacity/weight and direction, complete hist2d grids,
  explicit 2-D edges, log hist2d colors, per-point markers/alpha/edges/
  widths/rotations/error colors/caps/sizes/styles/opacity/marker colors on
  Cartesian and polar axes,
  per-sample box/violin widths, box
  colors/opacity/edges/medians, violin opacity/edges, per-row event
  widths/opacity/styles, box visibility, quiver heads/head widths/line widths,
  stem widths/marker sizes/marker edges/fills, bar widths/bottoms/alignment,
  barh left origins/alignment, violin bandwidths, contour level widths/styles,
  quiver opacity, boxplot flier markers/sizes/colors, pie slice
  outlines/widths/hatches/distances/typography, annotation arrow
  styles, vertical/horizontal bar error strokes, colorbar width/typography,
  legend text/frame/spacing styling, bar value labels, colorbar frame/tick/title
  spacing, Cartesian axes spine/tick styling, polar frame/grid/tick styling
  and typography, pie leader/shadow styling, 3-D camera distance, box aspect, per-point 3-D
  line/scatter, series and typography/frame styles,
  tick count and box visibility, polar error/vector/bar arrays, polar contour
  styles, polar error caps and polar quiver head/headwidth arrays, errorbar
  marker outlines, subplot spacing/margins, grid layering, contour label
  styling,
  axis-label/tick/annotation/legend typography and weight, independent legend
  title sizes/weights/alignment, marker-first ordering, legend spacing,
  errorbar/stem marker styling and x/y limits, horizontal stems/violins,
  notched/whisker boxplots, quiver angle modes and per-vector colors,
  tick/title styling, event line styles and per-event colors, filled steps,
  explicit histogram edges, per-bin outlines/widths, log hexbin colors, and
  fill/span/histogram hatches. The dependency-free suite grows from 410 to 804
  tests. Existing Cartesian APIs remain compatible, polar rendering is
  unchanged, and there are no new runtime dependencies. Surface depth sorting
  now averages all rows/columns, which also makes mixed surface/line scenes
  render correctly.

## 4.28.0

- `fig:legend` adds `upper center`, `lower center`, `center left`,
  `center right`, and `center` locations for Cartesian and polar figures. The
  Cartesian legend emits a `legend-meta` child with `data-loc`, polar planning
  keeps the existing label-avoidance scoring, and scenes report the resolved
  location;
- `fig:legend` accepts `framealpha`, `facecolor`, and `edgecolor` to style the
  frame independently. Defaults remain white at 0.92 opacity with a `#bbbbbb`
  edge; Cartesian scenes export `legend_style`, and polar scenes carry the same
  fields in `polar.legend`;
- `fig:errorbar` adds `errorevery`: every line vertex and marker stays visible,
  while error bars are drawn at the first point and every Nth point after it.
  Groups expose `data-errorevery`/`data-error-points`, automatic limits cover
  the drawn extents plus all point positions, and scenes export the stride;
- `fig:plot` adds `markerfacecolor`, `markeredgecolor`, and `markeredgewidth`
  for filled marker shapes. The marker fill defaults to the series color, the
  optional outline follows alpha, and the scene style exports all three fields;
- `fig:ecdf` adds `complementary = true`, which plots `1 - F_n(x)` while
  retaining the existing post-step geometry. ECDF groups expose
  `data-ecdf`/`data-complementary`, and scenes export both flags. A new
  `ecdf_complementary.lua` example and updated line/errorbar examples cover all
  five features. README, API docs, Makefile, and `scripts/visual-qa.sh`
  validate the new metadata. The dependency-free suite grows from 391 to 410
  tests. Existing Cartesian APIs remain compatible, polar rendering is
  unchanged, and there are no new runtime dependencies.

## 4.27.0

- new `fig:broken_barh(xranges, yrange, opts)` draws horizontal Gantt-style
  intervals. `xranges` holds one `{start, width}` pair per rectangle and
  `yrange` is `{y, height}`; ranges and the y interval participate in automatic
  ranging. The series exposes range/y/height metadata, joins the legend, and
  exports `ranges`/`y`/`height` through `to_scene()`;
- `fig:eventplot` accepts `labels`, one tick label per lane. Horizontal lanes
  label the x axis and vertical lanes label the y axis using `lineoffsets` as
  category positions; scenes export the labels and resolved
  `category_axis`/`category_ticks`;
- `fig:pie`/`fig:donut` add `explode` and `shadow`. `explode` shifts one or more
  wedges outward by up to half the radius, `shadow` draws a soft offset wedge
  behind each slice, and labels/leader lines/percentages follow the shifted
  geometry. Scenes export the shadow flag and per-slice explode values;
- `fig:hist` adds `linewidth` for the outline stroke across `bar`, `step`, and
  `stepfilled` styles. The default remains one pixel, and the resolved width is
  exported through the series style;
- `fig:title` accepts `loc = "left" | "center" | "right"`, aligned to the axes
  box for Cartesian figures, the canvas for pie/polar figures, and the outer
  grid for subplot figures. Scenes export `title_align`. New examples
  `broken_barh.lua` and `pie_explode.lua` plus updated eventplot, histogram, and
  title coverage demonstrate the features. README, API docs, Makefile, and
  `scripts/visual-qa.sh` validate the new metadata. The dependency-free suite
  grows from 373 to 391 tests. Existing Cartesian APIs remain compatible, polar
  rendering is unchanged, and there are no new runtime dependencies.

## 4.26.0

- `fig:eventplot` accepts `colors`, one stroke color per row. Row colors are
  used by SVG marks, the first color seeds the legend swatch, and
  `to_scene()` exports the optional `colors` array;
- `fig:boxplot` adds `showmeans` and `meanline`. `showmeans` draws a
  `box-mean-marker` at the sample mean; `meanline` replaces it with a dashed
  `box-mean-line` across the box. Groups export `data-mean`,
  `data-showmeans`, and `data-meanline`, and scenes carry the same values;
- `fig:violinplot` adds the same `showmeans`/`meanline` controls with
  `violin-mean-marker` / `violin-mean-line` marks and mean metadata in SVG and
  scene output;
- `fig:bar` and `fig:barh` accept `linewidth` for the bar outline stroke. The
  default remains one pixel, all series in a call share the requested width,
  and the resolved width is exported through the scene style;
- `fig:imshow` accepts `alpha` in [0, 1]. Cell fills become translucent, the
  heatmap group exposes `data-alpha`, and `to_scene()` carries `style.alpha`;
  the colorbar remains fully opaque. New example `bar_linewidth.lua` and
  updated eventplot, boxplot, violinplot, and imshow examples cover all five
  features. README, API docs, Makefile, and `scripts/visual-qa.sh` validate the
  new metadata. The dependency-free suite grows from 356 to 373 tests. Existing
  Cartesian APIs remain compatible, polar rendering is unchanged, and there
  are no new runtime dependencies.

## 4.25.0

- `fig:minorticks` accepts `subdivisions` (2–10, default 5) to control how many
  equal parts each linear major interval is split into. Minor grid lines use the
  same count, logarithmic axes keep their 2–9 mantissas, and SVG roots/scenes
  expose `data-minor-subdivisions` / `minor_subdivisions`;
- `fig:eventplot` adds `orientation = "vertical" | "horizontal"`, scalar or
  per-row `lineoffsets`, and scalar or per-row `linelengths`. Horizontal lanes
  use event values on y and offsets on x, both orientations participate in
  automatic ranging, and eventplot now exports `rows`, `orientation`,
  `lineoffsets`, and `linelengths` through `to_scene()`;
- `fig:hist` adds `histtype = "bar" | "step" | "stepfilled"`. `"step"` draws one
  stepped outline through every edge and `"stepfilled"` draws the same staircase
  as a filled polygon; both honor vertical/horizontal orientation, density,
  cumulative counts, alpha, and scene export while `"bar"` keeps the existing
  rectangles;
- `fig:boxplot` adds `orientation = "vertical" | "horizontal"`. Horizontal boxes
  put category labels on y, expose `data-orientation` on `series-box` groups,
  export orientation through the scene, and use a corrected 1.5×IQR lower
  whisker that reaches the lowest inlier instead of stopping at Q1;
- `fig:imshow` accepts `colorbar_label`, uniform `colorbar_ticks`, and explicit
  `colorbar_tick_values` within `vmin`/`vmax`. When any is supplied, the image
  switches to the shared ticked colorbar with `data-value`/`data-fraction`
  metadata, a title, and scene fields; the legacy compact bar remains the
  default. New examples `minor_subdivisions.lua`, `eventplot_layout.lua`,
  `hist_styles.lua`, `boxplot_horizontal.lua`, and `imshow_colorbar.lua` cover
  all five features. README, API docs, Makefile, and `scripts/visual-qa.sh`
  validate the new metadata. The dependency-free suite grows from 335 to 356
  tests. Existing Cartesian APIs remain compatible, polar rendering is
  unchanged, and there are no new runtime dependencies; the boxplot lower
  whisker correction is the only intentional visual change to an existing
  chart.

# Changelog

## 4.24.0

- new `fig:hist2d(x, y, opts)` counts paired samples into a rectangular grid.
  `bins` accepts a count or `{ nx, ny }`, `range` fixes
  `{ xmin, xmax, ymin, ymax }`, `density` normalizes by in-range count and cell
  area, and non-empty cells use the shared heat palette. A vertical count or
  density colorbar supports a title, uniform `colorbar_ticks`, or explicit
  `colorbar_tick_values`. Groups expose point/inside counts, grid dimensions,
  norm, and value limits; each cell carries its row, column, count, value, and
  source bounds. Scene export includes the input arrays, edges, cells, counts,
  values, density flag, and colorbar settings;
- `fig:scatter` accepts a numeric `c` array plus `vmin`/`vmax` and colorbar
  options. Values map through the shared heat palette, a colorbar is enabled by
  default, and per-point `colors` are generated for rendering and scene export.
  `c` and `color` are mutually exclusive; colorbar and limit options require
  `c`. The scatter group advertises mapped values and limits, the colorbar uses
  `colorbar scatter-colorbar`, and scene export adds `c`/`color_values`,
  resolved limits, and colorbar metadata;
- new `fig:violinplot(samples, opts)` draws normalized Gaussian-kernel
  violins for one or more samples. Sample-specific or explicit positions,
  width fractions, KDE resolution, Silverman or explicit bandwidth, per-sample
  colors, and extrema/median/quartile toggles are supported. Each body,
  center, median, quartile, and extrema element has a stable class and the
  group reports position, points, bandwidth, extrema, and quartiles. Scene
  export includes sorted samples, densities, polygon coordinates, and display
  flags;
- `fig:stackplot` adds `baseline = "zero" | "sym" | "wiggle"`. `sym` centers
  the complete stack; `wiggle` centers the average cumulative layer boundary.
  Every layer keeps its thickness and the existing `y1`/`y2` geometry remains
  canonical. Stack polygons expose baseline/index metadata and scene export
  adds `stack_baseline`, `stack_index`, and the per-sample `stack_shift`;
- `fig:bar` adds `yerr`, `ecolor`, `elinewidth`, and `capsize`. Errors may be
  symmetric or asymmetric, and multiple series accept one error specification
  per series. Bar errors are anchored at the bar top or stacked segment top and
  participate in automatic ranging. Groups report `data-yerr`/asymmetric mode,
  `bar-error` lines and `bar-error-cap` caps are emitted per bar, and scene
  export preserves both extents and styling;
- new examples `hist2d.lua`, `scatter_colors.lua`, `violinplot.lua`,
  `stack_baseline.lua`, and `bar_errors.lua`. README, API docs, the Makefile,
  and `scripts/visual-qa.sh` validate all five features, including cell/count
  consistency, color-mapped scatter points, violin marks, baseline metadata,
  and bar error/cap counts. The dependency-free suite grows from 312 to 335
  tests. Existing Cartesian defaults are preserved, polar rendering is
  unchanged, and there are no new runtime dependencies.

## 4.23.0

- new `fig:quiver(x, y, u, v, opts)` draws Cartesian vector fields. `u`/`v`
  are data-coordinate components projected through the current axis transforms;
  the largest glyph auto-scales to 18 SVG units unless `scale` is explicit.
  `pivot`, `normalize`, `head`, `linewidth`, `alpha`, `label`, and a
  deterministic `max_arrows` cap (512 by default) match the polar quiver
  vocabulary. The series exposes `data-count`, `data-drawn`, `data-stride`,
  `data-scale`, `data-scale-mode`, `data-pivot`, and `data-normalize`; each
  arrow carries index, magnitude, data position, and angle metadata, and
  `to_scene()` exports the components and resolved scaling;
- new `fig:hexbin(x, y, opts)` aggregates paired samples into regular
  pointy-top hexagons. `gridsize` (2–200) controls the x-cell count, `mincnt`
  filters sparse cells, `vmin`/`vmax` override the count range, and the shared
  heat palette colors each `hexbin-cell`. A vertical count colorbar supports a
  title, uniform `colorbar_ticks`, or explicit `colorbar_tick_values`, with
  `data-value`/`data-fraction` metadata. Scene export includes the filtered
  cells, counts, cell geometry, limits, and colorbar settings;
- `fig:imshow` (and `pcolormesh`/`pcolor`) accepts
  `extent = { left, right, bottom, top }` and `origin = "upper" | "lower"`.
  Cells map onto the explicit rectangle, the extent participates in automatic
  ranging, and `origin = "lower"` places row 1 at the bottom. Explicit
  extent/origin output adds `data-origin`, `data-extent`, and per-cell
  row/column metadata; `to_scene()` exports both fields while the default
  index geometry and markup are unchanged;
- `fig:contour` accepts explicit `x` and `y` coordinate vectors for matrix
  columns and rows. Marching-squares intersections, automatic ranging, labels,
  and scene export use the supplied coordinates; the default index geometry is
  byte-compatible with previous releases;
- new `fig:aspect(value)` constrains the plot box to `"equal"`, a positive
  numeric y-unit/x-unit ratio, or `"auto"` to reset. The box shrinks and centers
  inside the normal label margins, works on linear and log axes, and reports
  `data-aspect`, `data-plot-width`, and `data-plot-height` on the SVG root.
  Scene export adds `aspect`, `aspect_mode`, and `aspect_adjustable = "box"`;
  an unconstrained figure renders exactly as before;
- new examples `quiver.lua`, `hexbin.lua`, `field_coordinates.lua` (raster
  extent/origin and contour coordinates), and `aspect.lua`. README, API docs,
  the Makefile, and `scripts/visual-qa.sh` validate all five features,
  including arrow/count/colorbar consistency, extent metadata, contour
  coordinates, and a square equal-aspect box. The dependency-free suite grows
  from 293 to 312 tests. Polar rendering and existing Cartesian defaults are
  unchanged, and there are no new runtime dependencies.

## 4.22.0

- `fig:axhline` and `fig:axvline` now accept axes-fraction endpoints:
  `xmin`/`xmax` for horizontal references and `ymin`/`ymax` for vertical
  references. The endpoints default to the full axes, must lie in `[0, 1]`
  and be ordered, and only change the visible screen span. SVG groups expose
  `data-xmin`/`data-xmax` or `data-ymin`/`data-ymax`, and `to_scene()` exports
  the same fields with the data coordinate;
- `fig:grid` adds `alpha` plus independent minor-grid styling through
  `minor_color`, `minor_linewidth`, `minor_linestyle`, and `minor_alpha`.
  Minor lines inherit the major color/width/dash by default (65% width and 60%
  opacity), so existing default grids are unchanged. `to_scene()` exports
  resolved `grid_style` and `minor_grid_style` objects;
- `fig:fill_between` and `fig:fill_betweenx` accept a boolean `where` mask and
  `interpolate`. Each contiguous true run becomes its own polygon; interpolation
  adds midpoint edges where a visible run meets a hidden sample. Hidden samples
  do not contribute to automatic ranging. Masked groups report
  `data-where="masked"`, `data-interpolate`, and `data-segments`, each polygon
  reports `data-index`, and scene export includes the mask, interpolation flag,
  and resolved `segments`;
- `fig:hist` accepts `orientation = "horizontal"` to draw bins along x from the
  zero count baseline with data values on y. Bin edges, counts, density, and
  cumulative calculations are shared with vertical histograms; the SVG group
  reports `data-orientation="horizontal"` and scene export swaps the automatic
  axis ranges while carrying the orientation;
- `fig:stem` adds `base`, `marker`, and `linestyle`. Stems can grow from any
  finite data baseline, use every supported marker (or no marker), and hide
  their lines independently. The group exposes `data-base`, `data-marker`, and
  `data-linestyle`; base values participate in automatic ranging and scene
  export;
- new examples `cartesian_controls.lua`, `histogram_horizontal.lua`, and
  `stem.lua` cover the five features. README, API docs, the Makefile, and
  `scripts/visual-qa.sh` validate fractional spans, multiple masked fill runs,
  horizontal bins, styled stems, and resolved major/minor grid styles. The
  dependency-free suite grows to 293 tests. Polar rendering is unchanged, and
  there are no new runtime dependencies.

## 4.21.0

- `fig:errorbar` now accepts independent lower and upper errors. `yerr` and
  `xerr` may be a number, a flat per-point array, or an asymmetric table in
  either `{ lower = ..., upper = ... }` or `{ lower_sequence,
  upper_sequence }` form. Error-bar geometry, automatic ranging, and scene
  export all use the independent extents; asymmetric groups expose
  `data-yerr-mode` / `data-xerr-mode`, and scene series add `yerr_lower`,
  `yerr_upper`, `xerr_lower`, `xerr_upper`, and matching asymmetric flags while
  keeping the legacy upper-side `yerr`/`xerr` arrays;
- new `fig:axline(x1, y1, x2, y2, opts)` draws an infinite line through two
  distinct points, clipped to the plot rectangle with Liang-Barsky clipping.
  The series exposes its defining anchors plus `data-clipped`, participates in
  automatic ranging only through those anchors, supports the same color,
  width, style, alpha, and label options as `axhline`/`axvline`, and exports
  the same fields through `to_scene()`;
- `fig:plot` adds `markevery`: a positive integer stride or a table of
  one-based point indices. Markers are decimated while every line vertex is
  retained; index tables are sorted and de-duplicated. Line groups report
  `data-marker-count` and `data-markevery`, and scene styles carry the
  normalized index list;
- new `fig:ytick_rotation(angle)` mirrors `xtick_rotation` for y tick labels,
  including the right-hand labels of a twin y axis. Angles are integers in
  `[-90, 90]`; both rotations are exported in the scene;
- new `fig:minorticks([enabled[, opts]])` draws minor tick marks on `"x"`,
  `"y"`, or `"both"`, subdividing linear major intervals into five parts and
  using the 2–9 mantissas on log axes. `fig:grid(true, { minor = true })` adds
  a fainter minor grid independently. Major values are never duplicated;
  categorical x axes are skipped. SVG roots expose `data-minorticks` and
  `data-minor-grid`, minor elements use `minor-tick-mark`,
  `grid-minor`/`minor-grid-line`, and the scene reports the same settings;
- `examples/line.lua` now demonstrates `markevery`, minor ticks, and the minor
  grid; `examples/errorbar.lua` uses asymmetric y and x errors; the new
  `examples/axline.lua` covers clipped diagonal, horizontal, and vertical
  reference lines plus y tick rotation. README, API docs, the Makefile, and
  `scripts/visual-qa.sh` cover all five features. The dependency-free suite
  grows to 267 tests; polar rendering is unchanged and there are no new
  runtime dependencies.

## 4.20.0

- polar streamplot arrow glyphs are now clipped to the polar circle in the
  exported SVG geometry, not only by the shared series-layer clip path. Arrow
  triangles are built in screen space, so a large `head` or a late
  `arrow_fraction` can push a vertex past the frame; that vertex is projected
  back onto the circle (with a small inward margin for three-decimal
  coordinate formatting), and every streamline path and arrow vertex now lies
  inside the frame;
- the streamplot series group exposes `data-clip="polar-circle"` and
  `data-clipped-arrow-count`; each `polar-streamline` group reports
  `data-clipped-arrows`, and each `polar-stream-arrow` polygon reports
  `data-clipped`;
- `to_scene()` mirrors the new SVG metadata: streamplot series add `cols`,
  `rows`, `arrow_count`, `clipped_arrow_count`, and
  `clip = "polar_circle"`; every exported line adds `arrow_count` and
  `clipped_arrows`, and every arrow adds `clipped`. Polar legend entries now
  include `linestyle` when a series defines one, so dashed streamplot swatches
  survive export. Clipping flags describe the rendered luaplotlib frame; if
  the canvas is too small to lay out, they fall back to unclipped;
- `examples/polar_streamplot.lua` writes a third output,
  `examples/output/polar-streamplot-clip.svg`: a radial field with
  `arrow_fraction = 0.95` and `head = 24` whose boundary glyphs demonstrate the
  circle clipping. README and API docs describe the clip contract,
  `scripts/visual-qa.sh` checks that every streamline and arrow vertex stays
  inside the frame, validates the series/line/arrow clipping counts, and
  rasterizes the new example, and Cartesian isolation tests cover the added
  metadata. 241 dependency-free tests, with no Cartesian rendering changes and
  no new runtime dependencies.

## 4.19.0

- polar streamplot arrows are now anchored by arc length instead of by point
  index: the new `arrow_fraction` option (default `0.5`, constrained to
  [0.05, 0.95]) places the single directional glyph at that fraction of the
  integrated polyline, so uneven RK spacing, boundary fallbacks, and trimmed
  tails cannot pull it away from the requested position;
- `polar_streamplot` accepts `linestyle = "solid" | "dashed" | "dotted" |
  "none"`; dashed and dotted paths carry matching `stroke-dasharray` values,
  `"none"` hides the path while keeping arrows, and the polar legend swatch
  follows the same dash pattern;
- closed-orbit seeding no longer redraws the same loop from every angular
  seed column: a candidate line that falls more than 50% into already-covered
  occupancy bins is dropped before it consumes the point budget. The bundled
  streamplot examples shrink from 15 to 12 and 13 to 9 lines while keeping
  every distinct orbit, and line/point/arrow caps still apply;
- SVG metadata is now consistent with the scene export. The series adds
  `data-linestyle`, `data-arrow-fraction`, `data-closed-lines`, and
  `data-arc-length-unit="data_radius_units"`; every `polar-streamline` group
  reports `data-closed`, `data-seed-theta`, `data-seed-r`, and
  `data-arc-length`; every arrow reports `data-fraction` next to its existing
  anchor `data-index`, `data-angle`, `data-theta`, and `data-r`;
- `to_scene()` exports the same values: `arrow_fraction`,
  `closed_line_count`, `arc_length_unit`, per-line `closed`/`seed_theta`/
  `seed_r`/`arc_length`, and per-arrow `index`/`fraction` in addition to the
  existing point arrays and angle anchors;
- `examples/polar_streamplot.lua` now also writes
  `examples/output/polar-streamplot-styles.svg`, a dashed field with
  `arrow_fraction = 0.65`; README and API docs describe the new options and
  metadata, `scripts/visual-qa.sh` checks both streamplot examples for arc
  length, seed, closed-orbit, line-style, and arrow-anchor integrity, and
  Cartesian isolation guards cover the new options. 239 tests, with no
  Cartesian rendering changes and no new runtime dependencies.

## 4.18.0

- new `fig:polar_streamplot(theta, r, u, v, opts)` integrates grid-sampled
  polar vector fields into streamlines: `theta` and `r` are strictly increasing
  grid coordinates and `u`/`v` are rows-by-columns matrices of the local
  tangential/radial components at every node; bilinear interpolation and
  fixed-step fourth-order Runge-Kutta run in the physical plane so one step is
  isotropic even when the angular and radial spacings differ;
- a theta grid spanning one full turn is periodic and lines wrap continuously
  across theta=0, while partial sectors stop at their theta edges; lines also
  stop at the radial grid bounds, at zero-magnitude samples, after `max_steps`,
  or when a closed orbit returns to its seed; `theta_zero` and
  `theta_direction` rotate the field with the axes;
- seeding is deterministic and `density`-scaled with coarse occupancy bins that
  suppress retraced coverage; `step` defaults to radial span / 25,
  `max_steps` defaults to 300, `max_lines` to 64, and `max_points` to 8000, so
  SVG output stays bounded; arrows sit near each line midpoint and can be
  disabled with `arrows = false` or sized with `head`;
- the series group exposes `data-cols`, `data-rows`, `data-lines`,
  `data-points`, `data-arrow-count`, `data-step`, `data-step-mode`,
  `data-density`, `data-max-steps`, `data-max-lines`, `data-max-points`,
  `data-arrows`, `data-head`, `data-periodic`, and `data-truncated`; each
  `polar-streamline` group reports its own point/arrow counts and arrow
  polygons carry `data-angle`/`data-theta`/`data-r`;
- labelled streamplots join the measured-text polar legend with a curved
  swatch, and `to_scene()` exports `kind = "streamplot"` series with copied
  `u`/`v` matrices, grid coordinates, periodic/step/cap metadata, and resolved
  `lines` containing `theta`/`r` point arrays plus arrow anchors;
- new `examples/polar_streamplot.lua`, expanded README/API documentation,
  `scripts/visual-qa.sh` checks for line/path/arrow/point-count agreement and
  cap compliance, and Cartesian isolation regressions that pin SVG output,
  scene shape, quiver metadata, and per-figure palette behavior; 236 tests
  with no Cartesian rendering, scene-shape, or dependency changes.

## 4.17.0

- new `fig:polar_quiver(theta, r, u, v, opts)` renders a vector field: `u` is
  the local tangential component toward increasing data theta and `v` is the
  radial component, so `theta_zero`/`theta_direction` rotate arrows with the
  axes while radial arrows keep pointing outward; arrow glyphs are clipped to
  the polar circle and drawn in series order above heatmaps and contours;
- glyph lengths use SVG user units: `scale` sets units per unit magnitude and
  an automatic scale makes the longest arrow 18 units; `normalize = true`
  draws unit-length direction arrows, and `pivot = "tail" | "middle" | "tip"`
  places the data point within the glyph;
- large polar fields are capped deterministically (`max_arrows`, default 512,
  maximum 4096): indices 1, 1+stride, ... are drawn with
  `stride = ceil(count / max_arrows)`, zero-magnitude vectors are skipped, and
  the series group exposes `data-count`, `data-drawn`, `data-stride`,
  `data-max-arrows`, `data-scale`, `data-scale-mode`, `data-pivot`, and
  `data-normalize`, with `data-index`/`data-magnitude`/`data-angle` per arrow;
- labelled quivers participate in the measured-text polar legend with an arrow
  swatch, and `to_scene()` exports `kind = "quiver"` series with copied
  `u`/`v` arrays, `components = "tangential_radial"`, resolved scaling,
  decimation, and style metadata;
- new `examples/polar_quiver.lua`, expanded README/API docs, and
  `scripts/visual-qa.sh` checks that quiver arrow groups match `data-drawn`,
  stay within `max_arrows`, and carry angle metadata; 219 tests, with no
  Cartesian rendering, scene-shape, or dependency changes.

## 4.16.0

- polar contour labels now rotate to the local tangent (kept upright) and are
  placed by collision-aware search over every marching-squares segment; labels
  avoid earlier labels, radial tick text, annotations, and the legend, stay
  inside the circular clip, and are skipped when no clear anchor exists;
- each contour label exposes `data-level` and `data-angle`, and scene export
  adds a preferred `label` anchor (`text`, `theta`, `r`, `u`, `v`, `angle`) per
  level when labels are enabled;
- polar heatmap colorbars accept explicit `colorbar_tick_values` (2-12 strictly
  increasing values within `vmin`/`vmax`, mutually exclusive with
  `colorbar_ticks`) for readable "nice" ticks; SVG ticks and labels expose
  `data-value`/`data-fraction` plus `data-tick-source`, and
  `to_scene()` exports matching `tick_labels`, `tick_fractions`, and
  `tick_source` arrays;
- `examples/polar_heatmap.lua` now includes a colorbar with nice ticks and
  `examples/polar_contour.lua` uses explicit colorbar ticks; `visual-qa.sh`
  checks rotated labels, colorbar metadata, and that Cartesian examples stay
  Cartesian; expanded API/README docs and 208 tests.

## 4.15.0

- `fig:polar_contour` draws projected marching-squares isolines of a matrix,
  with count or explicit `levels`, palette/linewidth/linestyle/alpha styling,
  optional white-haloed level labels, the same `rmin`/`rmax` and
  `theta_min`/`theta_max` projections as `polar_heatmap`, automatic radial-limit
  coverage, legend entries, and `polar.contours` scene export;
- polar heatmaps accept `colorbar = true` with `colorbar_label` and
  `colorbar_ticks` (2-9), reserving a canvas column for a vertical stepped bar
  with compact tick labels; at most one colorbar is allowed per polar figure,
  the legend planner avoids it, and `to_scene()` exports `polar.colorbar`;
- polar polish: the outermost radial tick label is clamped inside the frame and
  exposes `data-fraction`/`data-clamped`, heatmap legend swatches render as
  five-step gradients with `vmin`/`vmax` scene metadata, colorbar ticks use
  three significant digits, and contour labels pick the farthest segment and
  clamp inside the circular clip;
- new `examples/polar_contour.lua`, `make examples`/`scripts/visual-qa.sh`
  coverage for the contour example, expanded API/README/docs, and 203 tests.

## 4.14.0

- `fig:polar_heatmap` (alias `fig:polar_pcolormesh`) projects a rows-by-columns
  matrix into annular/sector cells with `vmin`/`vmax`, `rmin`/`rmax`,
  `theta_min`/`theta_max`, alpha, labels, degree input, legend entries, and
  `polar.heatmaps` scene export;
- polar annotation targets now extend the automatic radial limit, while an
  explicit `rmax` rejects out-of-range targets; annotation text is clamped to
  the canvas (`data-clip`/`data-clamped` metadata) and its leader arrow
  follows;
- measured UTF-8-aware Helvetica/Arial text metrics size polar legend columns,
  titles, and frames; wide and narrow glyphs now receive different widths and
  `data-text-width` exposes the measured label width;
- polar radial tick labels render above series with a white contrast halo, so
  filled bars and heatmaps no longer hide them;
- new `examples/polar_heatmap.lua` and optional `scripts/visual-qa.sh`
  rasterization check; expanded API/README documentation and 188 tests.

## 4.13.0

- label-aware polar legend placement that avoids theta and radial tick labels,
  with `loc = "best"` and `data-*` geometry on the legend group;
- `fig:polar_errorbar` for radial and angular uncertainty, including caps,
  line/marker styling, automatic rmax coverage, and scene export;
- `fig:polar_annotate` at `(theta, r)` coordinates, with polar dispatch from
  `fig:annotate`, leader arrows, and degrees input;
- polar scene export for error-bar series, annotations, legend entries, and
  radius fractions, with mixed-content export guards;
- new `polar_annotations` example, API docs, README updates, and 165 tests.

## 4.12.0

- polar axes (`plt.polar` / `fig:polar`) with circular grid and theta/r ticks;
- polar scatter with per-point markers, sizes, colors, and legend support;
- polar bar wedges with scalar or per-bar widths and per-bar colors;
- `fig:polar_config` for zero location, direction, radial limits, and custom
  angular/radial grids;
- degrees input (`degrees = true` / `theta_unit = "degrees"`) for polar series;
- polar scene export and subplot composition;
- 149 tests.

## 4.11.0

- bar `hatch` patterns (`/`, `\`, `|`, `-`, `+`, `x`, `.`, `o`);
- generated SVG pattern definitions and validation;
- 131 tests.

## 4.10.0

- contour level labels and linestyles;
- tests for labels, dashes, and invalid styles;
- 130 tests.

## 4.9.0

- `eventplot` raster series;
- `ecdf` empirical CDF step curve;
- tests for both;
- 129 tests.

## 4.8.0

- subplot `savefig` format dispatch and unknown-extension errors;
- `Axes3D:to_scene()` for renderer-agnostic 3-D scene export;
- tests for subplot dispatch and 3-D scene contents;
- 128 tests.

## 4.7.0

- `axhspan` / `axvspan` shaded data bands;
- `loglog`, `semilogx`, and `semilogy` convenience wrappers;
- 126 tests.

## 4.6.0

- per-point scatter radii and fill colors;
- histogram `density` and `cumulative` options;
- legend `ncol` and `title`;
- square/triangle/diamond/cross/x markers for line and scatter series;
- 3-D `savefig` SVG/PNG/PDF dispatch;
- 125 tests.

## 4.5.0

- fixed 3-D automatic bounds producing NaN coordinates;
- corrected 1-D surface x/y mapping and validation;
- format-aware `savefig` for `.svg`, `.png`, and `.pdf`;
- axis-specific grid lines;
- `axhline` / `axvline` reference lines;
- refreshed API/README docs; 120 tests.

## 4.4.0

- optional PNG/PDF export through the system `rsvg-convert`;
- 117 tests.

## 4.3.0

- 3-D surface/mesh wireframes;
- 116 tests.

## 4.2.0

- 3-D axis ticks, x/y/z labels, view control, explicit limits, and depth-sorted series;
- 115 tests.

## 4.1.0

- true 3-D axes (`plt.figure3d`) with orthographic box projection, line/scatter, title, and axis labels;
- 114 tests.

## 4.0.0

- gridspec-style width/height ratios for subplots;
- 113 tests.

## 3.0.0

- basic projected 3-D line/scatter (`plot3`, `scatter3`);
- 112 tests.

## 2.2.0

- automatic shared x/y limits in subplots (`sharex`, `sharey`);
- 111 tests.

## 2.1.0

- subplot-level grid/facecolor propagation and first-axes plot/scatter delegates;
- 110 tests.

## 2.0.0

- configurable grid color/width/linestyle;
- figure facecolor and ARIA labels;
- 109 tests.

## 1.5.0

- `contourf` filled contours with optional overlay lines;
- 108 tests.

## 1.4.0

- `fill_betweenx` horizontal bands and `pcolormesh` heatmap alias;
- 107 tests.

## 1.3.0

- `fill_between`, `step`, `stem`, and `stackplot`;
- scene export for the new series;
- 106 tests.

## 1.2.0

- secondary x axis via `fig:twiny()` with top ticks, label, and independent
  limits/scale;
- twiny line/scatter/error-bar series and scene metadata;
- 104 tests.

## 1.1.0

- pie and donut charts with labels, colors, percentages, start angle, radius,
  inner radius, and optional legend;
- pie scene export;
- 103 tests.

## 1.0.0

- scene export parity for image, box, contour, barh, and twin-axis series;
- documented API stability and semantic-versioning policy;
- 99 tests.

## 0.9.0

- secondary y axis via `fig:twinx()`;
- twin line/scatter/error-bar/bar series with independent y limits, scale, and
  label;
- right-side ticks and title integrated into layout;
- 97 tests.

## 0.8.0

- calendar-date x-axis labels via `xdate`;
- standalone HTML export with `to_html`/`save_html`;
- `imshow` accepts 2-D tensor-like matrices;
- 95 tests.

## 0.7.0

- horizontal bar charts (`barh`) with category labels, per-bar colors, options,
  and value labels;
- 91 tests.

## 0.6.0

- per-bar colors for single-series bar charts;
- optional value labels on bars;
- 89 tests.

## 0.5.0

- custom `xticks`/`yticks` with optional labels;
- `xtick_format`/`ytick_format` callbacks for generated and custom ticks;
- 87 tests.

## 0.4.0

- `plt.subplots(rows, cols)` grid figures with configurable gap/margin, parent
  title, per-axes figures, and `share_limits`;
- `imshow` heatmaps with a viridis-like colorbar;
- boxplots with quartiles, whiskers, caps, and outliers;
- marching-squares contour lines;
- `xtick_rotation` for crowded categorical axes;
- 85 tests.

## 0.3.0

- logarithmic x/y axes with decade ticks and positive-value validation;
- annotations with optional leader arrows;
- stacked and grouped bar charts;
- renderer-agnostic scene export (`figure:to_scene()`);
- 76 tests.

## 0.2.0

- error-bar plots, CI, and initial release.

## 0.1.0

- initial line/scatter/histogram SVG plotting.
