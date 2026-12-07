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
