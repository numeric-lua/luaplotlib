#!/usr/bin/env bash
# Render the examples, inspect polar and Cartesian output structurally, then
# rasterize the SVGs for manual visual inspection when rsvg-convert is
# available. This is a developer QA helper, not part of the dependency-free
# test suite.
set -euo pipefail

cd "$(dirname "$0")/.."

LUA_BIN="${LUA:-luajit}"
if ! command -v "$LUA_BIN" >/dev/null 2>&1; then
  echo "error: Lua interpreter not found: $LUA_BIN" >&2
  echo "set LUA=/path/to/luajit if it is installed under another name" >&2
  exit 127
fi

fail() {
  echo "error: $*" >&2
  exit 1
}

make examples

POLAR_SVGS=(
  examples/output/polar.svg
  examples/output/polar-bars.svg
  examples/output/polar-annotations.svg
  examples/output/polar-heatmap.svg
  examples/output/polar-contour.svg
  examples/output/polar-quiver.svg
  examples/output/polar-streamplot.svg
  examples/output/polar-streamplot-styles.svg
  examples/output/polar-streamplot-clip.svg
)

POLAR_HEATMAP=examples/output/polar-heatmap.svg
grep -q 'class="polar-heatmap-cell"[^>]*stroke="#0f172a" stroke-width="0.8" stroke-opacity="0.6" stroke-dasharray="6 4" stroke-linejoin="round"' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should style its heatmap cell outlines"
grep -q 'class="polar-heatmap-cell"[^>]*fill-opacity="0.72"' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should vary per-cell alpha"
grep -q 'class="polar-heatmap-cell"[^>]*stroke-width="0.4"' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should vary per-cell outline width"
grep -q 'class="polar-heatmap-cell"[^>]*stroke="#1e293b" stroke-width="0.4" stroke-opacity="0.3"' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should vary per-cell outline color and alpha"
grep -q 'class="polar-heatmap-cell"[^>]*stroke-dasharray="2 3"' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should vary per-cell line styles"
grep -q 'class="polar-heatmap-cell"[^>]*fill="url(#polar-hatch' "$POLAR_HEATMAP" ||
  fail "$POLAR_HEATMAP should hatch heatmap cells"

for svg in "${POLAR_SVGS[@]}"; do
  [ -s "$svg" ] || fail "missing example output: $svg"
  grep -q 'data-polar="true"' "$svg" || fail "$svg is not a polar SVG"
done
POLAR_BASIC=examples/output/polar.svg
grep -q 'class="marker"[^>]*stroke="#7c2d12" stroke-width="1"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should style marker outlines"
grep -q 'class="marker"[^>]*stroke-linecap="round"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should cap marker outlines"
grep -q 'class="marker"[^>]*fill="#fef3c7" fill-opacity="0.7"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should style per-point marker faces and fill alpha"
grep -q 'class="point"[^>]*fill-opacity="0.7"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should fade scatter fills independently"
grep -q 'class="point"[^>]*stroke-opacity="0.5"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should fade scatter outlines independently"
grep -q 'class="marker"[^>]*stroke-opacity="0.6"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should style per-point marker edge alpha"
grep -q 'class="point"[^>]*stroke-linecap="round"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should cap polar scatter outlines"
grep -q 'rotate(45 ' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should rotate polar scatter markers"
grep -q 'class="point"[^>]*r="3"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should vary polar scatter marker sizes"
grep -q 'class="point"[^>]*fill="url(#polar-hatch-2e-1d4ed8)"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should vary polar scatter marker colors"
grep -q 'class="point"[^>]*stroke-width="2"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should vary polar scatter outline widths"
grep -q 'class="polar-line"[^>]*stroke-opacity="0.55"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should fade its line independently"
grep -q 'class="polar-line"[^>]*stroke-linecap="square" stroke-linejoin="bevel"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should style polar line caps and joins"
grep -q '<polygon class="marker"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should vary marker shapes"
grep -q 'rotate(30 ' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should rotate markers"
grep -q '<line[^>]*stroke-dasharray="6 4"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should dash its legend line swatch"
grep -q 'class="legend-swatch-marker"[^>]*fill-opacity="0.5"[^>]*stroke="#0f172a"[^>]*stroke-dasharray="6 4"' "$POLAR_BASIC" ||
  fail "$POLAR_BASIC should style its legend scatter swatch"

# The contour example must keep its projected lines, colorbar, rotated labels,
# and explicit "nice" colorbar ticks.
CONTOUR=examples/output/polar-contour.svg
grep -q 'class="series series-polar-contour"' "$CONTOUR" ||
  fail "$CONTOUR has no contour series"
grep -q 'class="polar-colorbar"' "$CONTOUR" ||
  fail "$CONTOUR has no colorbar"
grep -q 'data-tick-source="explicit"' "$CONTOUR" ||
  fail "$CONTOUR should use explicit colorbar ticks"
grep -q 'data-width="20"' "$CONTOUR" ||
  fail "$CONTOUR should expose its custom colorbar width"
grep -q 'class="colorbar-label"[^>]*font-size="12" fill="#0f766e"' "$CONTOUR" ||
  fail "$CONTOUR should style polar colorbar tick labels"
grep -q 'class="colorbar-title"[^>]*font-size="13" fill="#7c2d12"' "$CONTOUR" ||
  fail "$CONTOUR should style its polar colorbar title"
grep -q 'class="colorbar-frame"[^>]*stroke="#0f766e" stroke-width="2"' "$CONTOUR" ||
  fail "$CONTOUR should style its polar colorbar frame"

label_count=$(grep -o 'class="polar-contour-label"' "$CONTOUR" | wc -l | tr -d ' ')
rotated_count=$(grep -o \
  'class="polar-contour-label"[^>]*transform="rotate([^"]*)"' "$CONTOUR" |
  wc -l | tr -d ' ')
[ "$label_count" -gt 0 ] || fail "$CONTOUR has no contour labels"
grep -q 'class="polar-contour-label"[^>]*font-size="11" fill="#7c2d12"' "$CONTOUR" ||
  fail "$CONTOUR should style its polar contour labels"
grep -q 'class="polar-contour-label"[^>]*stroke="#fef3c7"' "$CONTOUR" ||
  fail "$CONTOUR should color its polar label halo"
grep -q 'class="polar-contour-label"[^>]*stroke-width="3"[^>]*stroke-opacity="0.6"' "$CONTOUR" ||
  fail "$CONTOUR should size and fade its polar label halo"
grep -q 'class="polar-contour-label"[^>]*fill-opacity="0.8"' "$CONTOUR" ||
  fail "$CONTOUR should fade its polar contour labels"
polar_contour_colors=$(grep -o 'class="polar-contour-line"[^>]*stroke="[^"]*"' "$CONTOUR" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_contour_colors" -ge 3 ] ||
  fail "$CONTOUR should use per-level colors"
polar_label_colors=$(grep -o 'class="polar-contour-label"[^>]*fill="[^"]*"' "$CONTOUR" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_label_colors" -ge 3 ] ||
  fail "$CONTOUR should use per-level label colors"
polar_halo_colors=$(grep -o 'class="polar-contour-label"[^>]*stroke="[^"]*"' "$CONTOUR" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_halo_colors" -ge 3 ] ||
  fail "$CONTOUR should use per-level label halo colors"
grep -q 'class="polar-contour-label"[^>]*font-weight="bold"' "$CONTOUR" ||
  fail "$CONTOUR should bold its polar contour labels"
grep -q 'class="polar-contour-label"[^>]*>0.60</text>' "$CONTOUR" ||
  fail "$CONTOUR should format its polar contour labels"
polar_contour_widths=$(grep -o 'class="polar-contour-line"[^>]*stroke-width="[^"]*"' "$CONTOUR" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_contour_widths" -ge 3 ] ||
  fail "$CONTOUR should vary contour line widths"
grep -q 'class="polar-contour-line"[^>]*stroke-dasharray="6 4"' "$CONTOUR" ||
  fail "$CONTOUR should draw dashed contour levels"
grep -q 'class="polar-contour-line"[^>]*stroke-dasharray="1.5 3"' "$CONTOUR" ||
  fail "$CONTOUR should draw dotted contour levels"
grep -q 'class="polar-contour-line"[^>]*stroke-linecap="butt" stroke-linejoin="bevel"' "$CONTOUR" ||
  fail "$CONTOUR should style contour caps and joins"
grep -q 'class="polar-contour-label-background"[^>]*fill="#ffffff" fill-opacity="0.75" stroke="#111111" stroke-width="1.5"' "$CONTOUR" ||
  fail "$CONTOUR should back polar contour labels"
grep -q 'class="polar-contour-label"[^>]*font-style="italic"' "$CONTOUR" ||
  fail "$CONTOUR should italicize polar contour labels"
grep -q 'class="polar-contour-label-background"[^>]*stroke-linecap="square"' "$CONTOUR" ||
  fail "$CONTOUR should cap polar contour label boxes"
grep -q 'class="polar-contour-label-background"[^>]*fill="#fef3c7" fill-opacity="0.6" stroke="#b45309" stroke-width="1"' "$CONTOUR" ||
  fail "$CONTOUR should vary polar contour label backgrounds per level"
grep -q 'class="polar-contour-label-background"[^>]*stroke-opacity="0.6" stroke-dasharray="2 3" stroke-linejoin="bevel"' "$CONTOUR" ||
  fail "$CONTOUR should vary polar contour label outline styles"
grep -q 'class="polar-contour-label-background"[^>]*rx="6"' "$CONTOUR" ||
  fail "$CONTOUR should vary polar contour label corners"
grep -q 'class="polar-contour-line"[^>]*stroke-linecap="square" stroke-linejoin="bevel"' "$CONTOUR" ||
  fail "$CONTOUR should vary contour caps and joins per level"[ "$rotated_count" -eq "$label_count" ] ||
  fail "$CONTOUR has $label_count contour labels but only $rotated_count are rotated"

level_count=$(grep -o 'data-levels="[0-9]*"' "$CONTOUR" | head -1 |
  tr -dc '0-9')
[ -n "$level_count" ] || fail "$CONTOUR has no contour level count"
[ "$label_count" -le "$level_count" ] ||
  fail "$CONTOUR has more labels than levels"

# Every colorbar label should carry the exact tick value it annotates.
for svg in examples/output/polar-heatmap.svg "$CONTOUR"; do
  tick_count=$(grep -o 'data-ticks="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  [ -n "$tick_count" ] || fail "$svg has no colorbar tick count"
  bar_labels=$(grep -o 'class="colorbar-label"' "$svg" | wc -l | tr -d ' ')
  [ "$bar_labels" -eq "$tick_count" ] ||
    fail "$svg has $tick_count colorbar ticks but $bar_labels labels"
  value_labels=$(grep -o 'class="colorbar-label"[^>]*data-value="[^"]*"' \
    "$svg" | wc -l | tr -d ' ')
  [ "$value_labels" -eq "$bar_labels" ] ||
    fail "$svg colorbar labels are missing data-value metadata"
done

# The quiver example must keep one arrow group per drawn vector, each with a
# Polar bars expose per-bar outlines, widths, and opacity.
POLAR_BARS=examples/output/polar-bars.svg
grep -q 'class="series series-polar-bar" data-edgecolors="true" data-linewidths="true" data-alphas="true"' \
  "$POLAR_BARS" || fail "$POLAR_BARS should expose per-bar style arrays"
grep -q 'class="polar-bar"[^>]*stroke-linejoin="round"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should round polar bar line joins"
grep -q 'class="polar-bar"[^>]*stroke-linecap="round"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should round polar bar line caps"
grep -q 'class="polar-bar"[^>]*stroke-opacity="0.55"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should apply polar bar line alpha"
grep -q 'class="polar-bar"[^>]*fill="url(#polar-hatch' "$POLAR_BARS" ||
  fail "$POLAR_BARS should hatch polar bars"
grep -q 'class="polar-bar"[^>]*fill="url(#polar-hatch-6f-' "$POLAR_BARS" ||
  fail "$POLAR_BARS should vary polar bar hatches"
polar_bar_edges=$(grep -o 'class="polar-bar"[^>]*stroke="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_edges" -ge 3 ] ||
  fail "$POLAR_BARS should vary bar edge colors"
polar_bar_widths=$(grep -o 'class="polar-bar"[^>]*stroke-width="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_widths" -ge 2 ] ||
  fail "$POLAR_BARS should vary bar outline widths"
polar_bar_alphas=$(grep -o 'class="polar-bar"[^>]*fill-opacity="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_alphas" -ge 3 ] ||
  fail "$POLAR_BARS should vary bar opacity"
grep -q 'data-show-values="true"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should advertise value labels"
polar_bar_values=$(grep -o 'class="polar-bar-value"' "$POLAR_BARS" | wc -l |
  tr -d ' ')
[ "$polar_bar_values" -ge 3 ] ||
  fail "$POLAR_BARS should label its bars"
grep -q 'class="polar-bar-value"[^>]*font-size="9"[^>]*fill="#1f2937"[^>]*font-weight="bold"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should style its value labels"
grep -q 'class="polar-bar-value"[^>]*transform="rotate(-10 ' "$POLAR_BARS" ||
  fail "$POLAR_BARS should rotate its value labels"
grep -q 'class="polar-bar-value-background"[^>]*rx="1" fill="#fef3c7" fill-opacity="0.75"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should back its value labels"
polar_bar_value_bg_colors=$(grep -o 'class="polar-bar-value-background"[^>]*fill="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_value_bg_colors" -ge 3 ] ||
  fail "$POLAR_BARS should vary value-label backgrounds"
grep -q 'class="polar-bar-value"[^>]*font-size="10"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should vary value label sizes"
grep -q 'class="polar-bar-value"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1" stroke-opacity="0.8"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should halo its value labels"
grep -q 'class="polar-bar-value-background"[^>]*stroke="#0c4a6e" stroke-width="1" stroke-opacity="0.75"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should outline its value boxes"
polar_bar_value_bg_edge_alphas=$(grep -o 'class="polar-bar-value-background"[^>]*stroke-opacity="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_value_bg_edge_alphas" -ge 2 ] ||
  fail "$POLAR_BARS should vary value background edge alpha"
grep -q 'class="polar-bar-value-background"[^>]*stroke-dasharray="2 3"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should dot its value backgrounds"
grep -q 'class="polar-bar-value-background"[^>]*stroke-linejoin="round"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should join its value box outlines"
grep -q 'class="polar-bar-value-background"[^>]*stroke-linecap="round"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should cap value box outlines"
grep -q 'class="polar-bar-value"[^>]*stroke-opacity="0.5"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should vary value-label halo opacity"
grep -q 'class="polar-bar"[^>]*stroke-dasharray="6 4"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should dash one bar outline"
grep -q 'class="polar-bar"[^>]*stroke-dasharray="2 3"' "$POLAR_BARS" ||
  fail "$POLAR_BARS should dot one bar outline"
polar_bar_edges_alpha=$(grep -o 'class="polar-bar"[^>]*stroke-opacity="[^"]*"' "$POLAR_BARS" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_bar_edges_alpha" -ge 2 ] ||
  fail "$POLAR_BARS should vary edge opacity"
polar_bar_value_alphas=$(grep -o 'class="polar-bar-value"[^>]*fill-opacity="[^"]*"' "$POLAR_BARS" |
  wc -l | tr -d ' ')
[ "$polar_bar_value_alphas" -eq 12 ] ||
  fail "$POLAR_BARS should fade all value labels"

# direction and magnitude, while staying under the configured field cap.
QUIVER=examples/output/polar-quiver.svg
grep -q 'class="series series-polar-quiver"' "$QUIVER" ||
  fail "$QUIVER has no quiver series"
quiver_total=$(grep -o 'data-count="[0-9]*"' "$QUIVER" | head -1 | tr -dc '0-9')
quiver_drawn=$(grep -o 'data-drawn="[0-9]*"' "$QUIVER" | head -1 | tr -dc '0-9')
quiver_max=$(grep -o 'data-max-arrows="[0-9]*"' "$QUIVER" | head -1 |
  tr -dc '0-9')
[ -n "$quiver_total" ] && [ -n "$quiver_drawn" ] && [ -n "$quiver_max" ] ||
  fail "$QUIVER is missing quiver count metadata"
quiver_arrows=$(grep -o 'class="polar-quiver-arrow"' "$QUIVER" |
  wc -l | tr -d ' ')
[ "$quiver_arrows" -eq "$quiver_drawn" ] ||
  fail "$QUIVER has $quiver_drawn drawn vectors but $quiver_arrows arrow groups"
[ "$quiver_drawn" -le "$quiver_total" ] ||
  fail "$QUIVER drew more arrows than its input"
[ "$quiver_drawn" -le "$quiver_max" ] ||
  fail "$QUIVER exceeded the configured max_arrows cap"
for part in shaft head; do
  part_count=$(grep -o "class=\"polar-quiver-$part\"" "$QUIVER" |
    wc -l | tr -d ' ')
  if [ "$part" = "head" ]; then
    [ "$part_count" -eq "$quiver_drawn" ] ||
      fail "$QUIVER has $quiver_drawn arrows but $part_count head parts"
  else
    [ "$part_count" -le "$quiver_drawn" ] &&
      [ "$part_count" -gt 0 ] ||
      fail "$QUIVER has invalid shaft count $part_count for $quiver_drawn arrows"
  fi
done
angled=$(grep -o 'class="polar-quiver-arrow"[^>]*data-angle="[^"]*"' \
  "$QUIVER" | wc -l | tr -d ' ')
[ "$angled" -eq "$quiver_drawn" ] ||
  fail "$QUIVER arrow groups are missing data-angle metadata"
grep -q 'class="polar-legend"' "$QUIVER" ||
  fail "$QUIVER has no polar legend"
quiver_field_colors=$(grep -o 'class="polar-quiver-shaft"[^>]*stroke="[^"]*"' "$QUIVER" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_field_colors" -ge 2 ] ||
  fail "$QUIVER should vary colors per arrow"
quiver_field_widths=$(grep -o 'class="polar-quiver-shaft"[^>]*stroke-width="[^"]*"' "$QUIVER" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_field_widths" -ge 2 ] ||
  fail "$QUIVER should vary widths per arrow"
grep -q 'data-headwidth="1.1"' "$QUIVER" ||
  fail "$QUIVER should expose its first head width"
quiver_field_heads=$(grep -o 'class="polar-quiver-head" points="[^"]*"' "$QUIVER" |
  sort -u | wc -l | tr -d ' ')
[ "$quiver_field_heads" -ge 3 ] ||
  fail "$QUIVER should vary head sizes per arrow"
quiver_field_alphas=$(grep -o 'class="polar-quiver-shaft"[^>]*stroke-opacity="[^"]*"' "$QUIVER" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_field_alphas" -ge 3 ] ||
  fail "$QUIVER should vary opacity per arrow"
quiver_field_head_colors=$(grep -o 'class="polar-quiver-head"[^>]*fill="[^"]*"' "$QUIVER" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_field_head_colors" -eq 2 ] ||
  fail "$QUIVER should vary head colors"
quiver_field_head_edges=$(grep -o 'class="polar-quiver-head"[^>]*stroke="#[0-9a-f]*"' "$QUIVER" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_field_head_edges" -eq 2 ] ||
  fail "$QUIVER should vary head outlines"
grep -q 'class="polar-quiver-shaft"[^>]*stroke-linecap="square"' "$QUIVER" ||
  fail "$QUIVER should use square shaft caps"
grep -q 'class="polar-quiver-shaft"[^>]*stroke-linecap="round"' "$QUIVER" ||
  fail "$QUIVER should vary quiver caps"
grep -q 'class="polar-quiver-head"[^>]*stroke-linejoin="round"' "$QUIVER" ||
  fail "$QUIVER should round arrowhead joins"
grep -q 'class="polar-quiver-shaft"[^>]*stroke-dasharray="6 4"' "$QUIVER" ||
  fail "$QUIVER should dash quiver shafts"
grep -q 'class="polar-quiver-head"[^>]*stroke-dasharray="6 4"' "$QUIVER" ||
  fail "$QUIVER should dash arrowhead outlines"
grep -q 'class="polar-quiver-shaft"[^>]*stroke-opacity="0.5"' "$QUIVER" ||
  fail "$QUIVER should fade shafts independently"
grep -q 'class="polar-quiver-head"[^>]*fill-opacity="0.6"' "$QUIVER" ||
  fail "$QUIVER should fade head fills"
grep -q 'class="polar-quiver-head"[^>]*stroke-opacity="0.7"' "$QUIVER" ||
  fail "$QUIVER should fade head outlines"

# Polar errorbars use Cartesian-parity per-point styling arrays.
POLAR_ANNOT=examples/output/polar-annotations.svg
grep -q 'class="polar-frame"[^>]*stroke="#0f766e" stroke-width="2"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style its polar frame"
grep -q 'class="polar-grid" stroke="#94a3b8" stroke-width="1.2"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style its polar grid"
grep -q 'class="theta-tick"[^>]*fill="#0f766e"[^>]*fill-opacity="0.95"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style its polar theta ticks"
grep -q 'class="polar-frame"[^>]*stroke-dasharray="6 4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dash its polar frame"
grep -q 'class="polar-grid"[^>]*stroke-dasharray="2 3"[^>]*stroke-opacity="0.7"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dot and fade its polar grid"
grep -q 'class="polar-grid"[^>]*stroke-linecap="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap its polar grid lines"
grep -q 'class="polar-spoke"[^>]*stroke="#cbd5e1" stroke-opacity="0.5"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar spokes"
grep -q 'class="polar-spoke"[^>]*stroke="#cbd5e1" stroke-opacity="0.5" stroke-width="2" stroke-dasharray="6 4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar spoke width and dashes"
grep -q 'class="polar-circle"[^>]*stroke="#94a3b8" stroke-opacity="0.7"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar circles"
grep -q 'class="polar-circle"[^>]*stroke="#94a3b8" stroke-opacity="0.7" stroke-width="1" stroke-dasharray="2 3"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar ring width and dashes"
grep -q 'class="theta-tick"[^>]*font-size="13"[^>]*font-weight="bold"[^>]*font-style="italic"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar tick typography"
grep -q 'class="r-tick"[^>]*font-size="11"[^>]*font-style="italic"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style radial tick typography"
grep -q 'class="r-tick"[^>]*fill="#b45309"[^>]*fill-opacity="0.75"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style radial tick colors"
polar_tick_bg=$(grep -o 'class="theta-tick-background"' "$POLAR_ANNOT" | wc -l | tr -d ' ')
[ "$polar_tick_bg" -ge 4 ] ||
  fail "$POLAR_ANNOT should back its theta ticks"
grep -q 'class="theta-tick-background"[^>]*rx="3" fill="url(#polar-hatch-2f-f8fafc)" fill-opacity="0.85" stroke="#94a3b8" stroke-width="1" stroke-opacity="0.5"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar tick backgrounds"
grep -q 'class="theta-tick"[^>]*paint-order="stroke" stroke="#f8fafc" stroke-width="2" stroke-opacity="0.65"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should halo its polar theta ticks"
grep -q 'class="r-tick"[^>]*paint-order="stroke" stroke="#fef3c7" stroke-width="2.5" stroke-linejoin="round" stroke-opacity="0.75"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should halo its polar radial ticks"
grep -q 'class="polar-frame"[^>]*stroke-opacity="0.8"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade its polar frame"
grep -q 'class="polar-frame"[^>]*stroke-linecap="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap its polar frame"
grep -q 'class="polar-errorbar-line"[^>]*stroke-linecap="butt" stroke-linejoin="bevel"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar errorbar line caps and joins"
grep -q 'class="theta-tick-background"[^>]*stroke-dasharray="6 4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dash its theta tick boxes"
grep -q 'class="r-tick-background"[^>]*stroke-dasharray="2 3"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dot its r tick boxes"
grep -q 'class="theta-tick-background"[^>]*stroke-linejoin="bevel"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should join its tick boxes"
grep -q 'class="theta-tick-background"[^>]*stroke-linejoin="bevel"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should join theta tick boxes"
grep -q 'class="r-tick-background"[^>]*stroke-linejoin="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should join r tick boxes"
grep -q 'class="theta-tick-background"[^>]*stroke-linecap="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap theta tick boxes"
grep -q 'class="polar-spoke"[^>]*stroke-linecap="square"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap theta grid lines"
grep -q 'class="polar-circle"[^>]*stroke-linecap="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap radial grid lines"
grep -q 'class="r-tick-background"[^>]*stroke-linecap="square"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap r tick boxes"
grep -q 'class="theta-tick-background"[^>]*stroke-opacity="0.5"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade theta tick box outlines"
grep -q 'class="r-tick-background"[^>]*stroke-opacity="0.9"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade r tick box outlines"
grep -q 'class="theta-tick-background"[^>]*fill="url(#polar-hatch-2f-f8fafc)" fill-opacity="0.85"[^>]*stroke-dasharray="6 4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style theta tick boxes per axis"
grep -q 'class="r-tick-background"[^>]*fill="url(#polar-hatch-7c-fef3c7)" fill-opacity="0.75"[^>]*stroke-dasharray="2 3"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style r tick boxes per axis"
grep -q 'class="r-tick-background"[^>]*rx="5" fill="url(#polar-hatch-7c-fef3c7)" fill-opacity="0.75"[^>]*stroke-width="2"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should size r tick boxes per axis"
grep -q 'class="r-tick-background"[^>]*stroke="#b45309"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should color r tick box outlines"
grep -q 'class="polar-errorbar polar-errorbar-r"[^>]*stroke-dasharray="6 4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dash polar error strokes"
grep -q 'class="polar-errorbar-cap"[^>]*stroke-linecap="square"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should use square polar error caps"
grep -q 'class="polar-errorbar polar-errorbar-r"[^>]*stroke-opacity="0.8"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade polar error strokes"
grep -q 'class="polar-errorbar-cap"[^>]*stroke="#b45309" stroke-width="1" stroke-opacity="0.45" stroke-linecap="round"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should style polar caps independently"
grep -q 'class="polar-errorbar-cap"[^>]*stroke-dasharray="2 3"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should dash polar error caps"
polar_marker_faces=$(grep -o 'class="marker"[^>]*fill="[^"]*"' "$POLAR_ANNOT" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_marker_faces" -ge 3 ] ||
  fail "$POLAR_ANNOT should vary polar marker faces"
polar_err_colors=$(grep -o 'class="polar-errorbar[^"]*"[^>]*stroke="[^"]*"' "$POLAR_ANNOT" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_err_colors" -ge 2 ] ||
  fail "$POLAR_ANNOT should vary polar error colors"
polar_err_widths=$(grep -o 'class="polar-errorbar[^"]*"[^>]*stroke-width="[^"]*"' "$POLAR_ANNOT" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$polar_err_widths" -ge 2 ] ||
  fail "$POLAR_ANNOT should vary polar error widths"
polar_cap_lengths=$(grep -o 'class="polar-errorbar-cap" x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*"' "$POLAR_ANNOT" |
  sed -E 's/.*x1="([^"]*)" y1="([^"]*)" x2="([^"]*)" y2="([^"]*)"/\1 \2 \3 \4/' |
  awk '{ dx=$3-$1; dy=$4-$2; printf "%.2f\n", sqrt(dx*dx+dy*dy) }' |
  sort -u | wc -l | tr -d ' ')
[ "$polar_cap_lengths" -ge 2 ] ||
  fail "$POLAR_ANNOT should vary polar cap sizes"
polar_err_sizes=$(grep -o '<polygon class="marker"[^>]*points="[^"]*"' "$POLAR_ANNOT" |
  sort -u | wc -l | tr -d ' ')
[ "$polar_err_sizes" -ge 2 ] ||
  fail "$POLAR_ANNOT should vary polar marker sizes"
grep -q 'class="marker"[^>]*stroke-opacity="0.4"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade polar marker outlines"
grep -q 'class="marker"[^>]*stroke-linecap="square"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should cap polar errorbar markers"
grep -q 'class="marker"[^>]*fill-opacity="0.3"' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should fade polar marker fills"
grep -q 'class="annotation-background"[^>]*fill="url(#polar-hatch-2e-' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should hatch annotation backgrounds"
grep -q 'class="annotation-arrow-head"[^>]*fill="url(#polar-hatch-2f-' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should hatch annotation arrow heads"
grep -q 'rotate(30 ' "$POLAR_ANNOT" ||
  fail "$POLAR_ANNOT should rotate polar markers"

# Streamplot examples must keep their integrated line groups, stay inside the
# configured caps, and expose arc-length, seed, closed-orbit, arrow-anchor, and
# polar-circle clipping metadata.  Every example covers a full turn, so the
# series must be periodic and none should hit an integration cap.
STREAM=examples/output/polar-streamplot.svg
STREAM_STYLES=examples/output/polar-streamplot-styles.svg
STREAM_CLIP=examples/output/polar-streamplot-clip.svg
grep -q 'class="polar-stream-arrow"[^>]*fill="#7c2d12" fill-opacity="0.8" stroke="#0f172a" stroke-width="1.5" stroke-opacity="0.6"' "$STREAM_STYLES" ||
  fail "$STREAM_STYLES should style arrows independently"
grep -q 'class="polar-streamline-path"[^>]*stroke-linecap="butt" stroke-linejoin="bevel"' "$STREAM_STYLES" ||
  fail "$STREAM_STYLES should style streamline caps and joins"
grep -q 'class="polar-stream-arrow"[^>]*stroke-linejoin="round"' "$STREAM_STYLES" ||
  fail "$STREAM_STYLES should join arrowheads"
grep -q 'class="polar-streamline-path"[^>]*stroke-opacity="0.55"' "$STREAM_STYLES" ||
  fail "$STREAM_STYLES should fade streamline lines"
grep -q 'class="polar-stream-arrow"[^>]*stroke-dasharray="2 3"' "$STREAM_STYLES" ||
  fail "$STREAM_STYLES should dot arrowhead outlines"
# Every streamline and arrow vertex must lie inside the frame circle.  The
# renderer projects clipped arrow triangles back onto the circle, so exported
# coordinates stay inside even when the glyph would have crossed the frame.
check_streamplot_geometry() {
  local svg="$1" cx cy radius
  local polar_line
  polar_line=$(grep -m1 'class="polar" ' "$svg" || true)
  cx=$(printf '%s\n' "$polar_line" |
    sed -n 's/.*data-cx="\([^"]*\)".*/\1/p')
  cy=$(printf '%s\n' "$polar_line" |
    sed -n 's/.*data-cy="\([^"]*\)".*/\1/p')
  radius=$(printf '%s\n' "$polar_line" |
    sed -n 's/.*data-radius="\([^"]*\)".*/\1/p')
  [ -n "$cx" ] && [ -n "$cy" ] && [ -n "$radius" ] ||
    fail "$svg is missing polar clip geometry"

  grep -E 'class="polar-streamline-path"|class="polar-stream-arrow"' "$svg" |
    awk -v cx="$cx" -v cy="$cy" -v radius="$radius" '
      function checkpair(x, y,   dx, dy) {
        dx = x - cx
        dy = y - cy
        if (dx * dx + dy * dy > (radius + 0.002) * (radius + 0.002)) {
          bad = 1
        }
      }
      /class="polar-streamline-path"/ {
        if (match($0, / d="[^"]*"/)) {
          d = substr($0, RSTART + 4, RLENGTH - 5)
          count = split(d, token, " ")
          for (i = 2; i + 1 <= count; i += 3) {
            checkpair(token[i] + 0, token[i + 1] + 0)
          }
        }
      }
      /class="polar-stream-arrow"/ {
        if (match($0, / points="[^"]*"/)) {
          points = substr($0, RSTART + 9, RLENGTH - 10)
          count = split(points, vertex, " ")
          for (i = 1; i <= count; i++) {
            split(vertex[i], xy, ",")
            checkpair(xy[1] + 0, xy[2] + 0)
          }
        }
      }
      END { exit bad }
    ' || fail "$svg has streamplot geometry outside the polar circle"
}

check_streamplot() {
  local svg="$1" expected_style="$2" expected_fraction="$3"
  local expected_clipped="$4"
  local expected_step_mode="${5:-auto}"
  local stream_lines stream_points stream_max_lines stream_max_points
  local stream_arrows stream_closed stream_closed_attr
  local stream_clipped_attr stream_clipped_drawn
  local line_groups path_count arrow_polygons seed_meta arc_meta

  grep -q 'class="series series-polar-streamplot"' "$svg" ||
    fail "$svg has no streamplot series"
  grep -q 'data-periodic="true"' "$svg" ||
    fail "$svg should use a periodic theta grid"
  grep -q "data-step-mode=\"$expected_step_mode\"" "$svg" ||
    fail "$svg should advertise the $expected_step_mode integration step"
  grep -q "data-linestyle=\"$expected_style\"" "$svg" ||
    fail "$svg should use the $expected_style line style"
  grep -q "data-arrow-fraction=\"$expected_fraction\"" "$svg" ||
    fail "$svg should advertise arrow_fraction = $expected_fraction"
  grep -q 'data-arc-length-unit="data_radius_units"' "$svg" ||
    fail "$svg should advertise arc-length units"
  grep -q 'data-clip="polar-circle"' "$svg" ||
    fail "$svg should advertise its polar-circle clip"

  stream_lines=$(grep -o 'data-lines="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  stream_points=$(grep -o 'data-points="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  stream_max_lines=$(grep -o 'data-max-lines="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  stream_max_points=$(grep -o 'data-max-points="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  stream_arrows=$(grep -o 'data-arrow-count="[0-9]*"' "$svg" | head -1 |
    tr -dc '0-9')
  stream_closed_attr=$(grep -o 'data-closed-lines="[0-9]*"' "$svg" |
    head -1 | tr -dc '0-9')
  stream_clipped_attr=$(grep -o 'data-clipped-arrow-count="[0-9]*"' "$svg" |
    head -1 | tr -dc '0-9')
  [ -n "$stream_lines" ] && [ -n "$stream_points" ] &&
    [ -n "$stream_max_lines" ] && [ -n "$stream_max_points" ] &&
    [ -n "$stream_arrows" ] && [ -n "$stream_closed_attr" ] &&
    [ -n "$stream_clipped_attr" ] ||
    fail "$svg is missing streamplot metadata"
  [ "$stream_lines" -ge 2 ] || fail "$svg has too few streamlines"
  [ "$stream_lines" -le "$stream_max_lines" ] ||
    fail "$svg exceeded the configured max_lines cap"
  [ "$stream_points" -le "$stream_max_points" ] ||
    fail "$svg exceeded the configured max_points cap"
  grep -q 'data-truncated="false"' "$svg" ||
    fail "$svg example should not hit an integration cap"

  line_groups=$(grep -o 'class="polar-streamline"' "$svg" |
    wc -l | tr -d ' ')
  [ "$line_groups" -eq "$stream_lines" ] ||
    fail "$svg has $stream_lines streamlines but $line_groups line groups"
  path_count=$(grep -o 'class="polar-streamline-path"' "$svg" |
    wc -l | tr -d ' ')
  [ "$path_count" -eq "$stream_lines" ] ||
    fail "$svg has $stream_lines streamlines but $path_count paths"
  arrow_polygons=$(grep -o 'class="polar-stream-arrow"' "$svg" |
    wc -l | tr -d ' ')
  [ "$arrow_polygons" -eq "$stream_arrows" ] ||
    fail "$svg has $stream_arrows arrows but $arrow_polygons polygons"

  sum_points=$(grep -o \
    'class="polar-streamline" data-index="[0-9]*" data-points="[0-9]*"' \
    "$svg" | sed -E 's/.*data-points="([0-9]+)"/\1/' |
    awk '{ total += $1 } END { print total + 0 }')
  [ "$sum_points" -eq "$stream_points" ] ||
    fail "$svg line points sum to $sum_points, expected $stream_points"

  seed_meta=$(grep -o \
    'class="polar-streamline"[^>]*data-seed-theta="[^"]*"[^>]*data-seed-r="[^"]*"' \
    "$svg" | wc -l | tr -d ' ')
  [ "$seed_meta" -eq "$stream_lines" ] ||
    fail "$svg is missing per-line seed metadata"
  arc_meta=$(grep -o \
    'class="polar-streamline"[^>]*data-arc-length="[^"]*"' "$svg" |
    wc -l | tr -d ' ')
  [ "$arc_meta" -eq "$stream_lines" ] ||
    fail "$svg is missing per-line arc-length metadata"
  grep -o 'data-arc-length="[0-9.]*"' "$svg" |
    sed -E 's/.*="([0-9.]+)"/\1/' |
    awk '$1 <= 0 { exit 1 }' ||
    fail "$svg has a non-positive streamline arc length"

  stream_closed=$(grep -o 'data-closed="true"' "$svg" | wc -l |
    tr -d ' ' || true)
  [ "$stream_closed" -eq "$stream_closed_attr" ] ||
    fail "$svg reports $stream_closed_attr closed lines but draws $stream_closed"

  if [ "$expected_clipped" = "positive" ]; then
    [ "$stream_clipped_attr" -gt 0 ] ||
      fail "$svg should report clipped boundary arrow glyphs"
  else
    [ "$stream_clipped_attr" -eq "$expected_clipped" ] ||
      fail "$svg reports $stream_clipped_attr clipped arrows, expected $expected_clipped"
  fi
  stream_clipped_drawn=$(grep -o 'data-clipped="true"' "$svg" | wc -l |
    tr -d ' ' || true)
  [ "$stream_clipped_drawn" -eq "$stream_clipped_attr" ] ||
    fail "$svg reports $stream_clipped_attr clipped arrows but marks $stream_clipped_drawn"
  stream_clipped_lines=$(grep -o \
    'class="polar-streamline"[^>]*data-clipped-arrows="[0-9]*"' "$svg" |
    sed -E 's/.*data-clipped-arrows="([0-9]+)"/\1/' |
    awk '{ total += $1 } END { print total + 0 }')
  [ "$stream_clipped_lines" -eq "$stream_clipped_attr" ] ||
    fail "$svg line clipping counts sum to $stream_clipped_lines, expected $stream_clipped_attr"

  stream_angled=$(grep -o \
    'class="polar-stream-arrow"[^>]*data-angle="[^"]*"' "$svg" |
    wc -l | tr -d ' ')
  [ "$stream_angled" -eq "$stream_arrows" ] ||
    fail "$svg arrows are missing data-angle metadata"
  stream_fractioned=$(grep -o \
    'class="polar-stream-arrow"[^>]*data-fraction="[^"]*"' "$svg" |
    wc -l | tr -d ' ')
  [ "$stream_fractioned" -eq "$stream_arrows" ] ||
    fail "$svg arrows are missing data-fraction metadata"
  stream_clipped_meta=$(grep -o \
    'class="polar-stream-arrow"[^>]*data-clipped="' "$svg" |
    wc -l | tr -d ' ')
  [ "$stream_clipped_meta" -eq "$stream_arrows" ] ||
    fail "$svg arrows are missing data-clipped metadata"

  grep -E 'class="polar-streamline"|class="polar-stream-arrow"' "$svg" |
    awk '
      /class="polar-streamline"/ {
        points = 0
        if (match($0, /data-points="[0-9]+"/)) {
          value = substr($0, RSTART, RLENGTH)
          gsub(/[^0-9]/, "", value)
          points = value + 0
        }
      }
      /class="polar-stream-arrow"/ {
        anchor = -1
        fraction = -1
        if (match($0, /data-index="[0-9]+"/)) {
          value = substr($0, RSTART, RLENGTH)
          gsub(/[^0-9]/, "", value)
          anchor = value + 0
        }
        if (match($0, /data-fraction="[0-9.]+"/)) {
          value = substr($0, RSTART, RLENGTH)
          gsub(/[^0-9.]/, "", value)
          fraction = value + 0
        }
        if (points < 3 || anchor < 1 || anchor >= points ||
            fraction < 0 || fraction > 1) bad = 1
      }
      END { exit bad }
    ' || fail "$svg has an arrow anchor outside its streamline"

  if grep -Eqi 'nan|inf' "$svg"; then
    fail "$svg contains non-finite geometry"
  fi
  check_streamplot_geometry "$svg"
  grep -q 'class="polar-legend"' "$svg" ||
    fail "$svg has no polar legend"
}

check_streamplot "$STREAM" solid 0.5 0
check_streamplot "$STREAM_STYLES" dashed 0.65 0
check_streamplot "$STREAM_CLIP" solid 0.95 positive explicit

# Cartesian examples must stay Cartesian: no polar marker, no polar layer.
for svg in \
  examples/output/line.svg \
  examples/output/subplots.svg \
  examples/output/axes3d.svg \
  examples/output/axes3d-clean.svg \
  examples/output/histogram.svg \
  examples/output/errorbar.svg \
  examples/output/ecdf-complementary.svg \
  examples/output/annotations.svg \
  examples/output/axline.svg \
  examples/output/cartesian-controls.svg \
  examples/output/histogram-horizontal.svg \
  examples/output/hist-edges.svg \
  examples/output/step-fill.svg \
  examples/output/stem.svg \
  examples/output/stem-horizontal.svg \
  examples/output/quiver.svg \
  examples/output/quiver-uv.svg \
  examples/output/hexbin.svg \
  examples/output/hist2d.svg \
  examples/output/scatter-colors.svg \
  examples/output/violinplot.svg \
  examples/output/violin-horizontal.svg \
  examples/output/stack-baseline.svg \
  examples/output/bar-errors.svg \
  examples/output/bar-linewidth.svg \
  examples/output/bar-layout.svg \
  examples/output/bar-values.svg \
  examples/output/barh-hatch.svg \
  examples/output/broken-barh.svg \
  examples/output/pie-explode.svg \
  examples/output/pie-rotated.svg \
  examples/output/pie-counterclock.svg \
  examples/output/heatmap-extent.svg \
  examples/output/contour-coords.svg \
  examples/output/aspect.svg \
  examples/output/minor-subdivisions.svg \
  examples/output/eventplot-layout.svg \
  examples/output/hist-styles.svg \
  examples/output/hist-bin-styles.svg \
  examples/output/boxplot-horizontal.svg \
  examples/output/imshow-colorbar.svg \
  examples/output/bars-grouped.svg \
  examples/output/bars-stacked.svg
do
  [ -s "$svg" ] || fail "missing cartesian example output: $svg"
grep -q 'class="bar"[^>]*stroke-linejoin="bevel"' examples/output/bar-linewidth.svg ||
  fail "bar-linewidth should vary bar line joins"
grep -q 'class="bar"[^>]*stroke-linecap="square"' examples/output/bar-linewidth.svg ||
  fail "bar-linewidth should vary bar line caps"
grep -q 'class="bar"[^>]*stroke-opacity="0.2"' examples/output/bar-linewidth.svg ||
  fail "bar-linewidth should vary bar line alpha"
  grep -q 'class="background"' "$svg" || fail "$svg has no figure background"
  if grep -q 'data-polar="true"' "$svg"; then
    fail "$svg unexpectedly contains polar output"
  fi
done
grep -q '<rect[^>]*height="6"[^>]*fill="#0c4a6e" stroke="#0c4a6e" stroke-width="1"' examples/output/bars-stacked.svg ||
  fail "bars-stacked should style its legend swatches"
grep -q '<rect[^>]*height="14"[^>]*fill="#14532d" stroke="#14532d" stroke-width="3"' examples/output/bars-stacked.svg ||
  fail "bars-stacked should vary legend swatch heights"
grep -q '<rect[^>]*height="6"[^>]*stroke-linejoin="round"' examples/output/bars-stacked.svg ||
  fail "bars-stacked should vary legend swatch outline joins"

# 3-D camera and per-series sizes are exposed structurally.
AXES3D=examples/output/axes3d.svg
grep -q 'data-dist="1.5"' "$AXES3D" ||
  fail "$AXES3D should expose its camera distance"
grep -q 'class="title-background"[^>]*rx="6" fill="url(#hatch3d-2e-f8fafc)" fill-opacity="0.9" stroke="#94a3b8" stroke-width="1.5"' "$AXES3D" ||
  fail "$AXES3D should back its title"
grep -q '<text x="[^"]*" y="28"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2.5" stroke-opacity="0.9"' "$AXES3D" ||
  fail "$AXES3D should halo its title"
grep -q 'class="xlabel"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2"' "$AXES3D" ||
  fail "$AXES3D should halo its axis labels"
grep -q 'class="line3d-marker"[^>]*stroke="#7f1d1d" stroke-width="1.5" stroke-opacity="0.6"' "$AXES3D" ||
  fail "$AXES3D should style 3-D line markers"
grep -q 'class="line3d-marker"[^>]*fill="url(#hatch3d-2e-fca5a5)" fill-opacity="0.4"' "$AXES3D" ||
  fail "$AXES3D should style 3-D marker faces"
grep -q 'paint-order="stroke" stroke="#ffffff" stroke-width="1.5" stroke-opacity="0.7"' "$AXES3D" ||
  fail "$AXES3D should halo its ticks"
axes3d_tick_bg=$(grep -o 'class="tick-label-background"' "$AXES3D" | wc -l | tr -d ' ')
[ "$axes3d_tick_bg" -ge 9 ] ||
  fail "$AXES3D should back its tick labels"
grep -q 'class="tick-label-background"[^>]*rx="2" fill="url(#hatch3d-7c-f8fafc)" fill-opacity="0.85"' "$AXES3D" ||
  fail "$AXES3D should style tick backgrounds"
axes3d_label_bg=$(grep -o 'class="axis-label-background"' "$AXES3D" | wc -l | tr -d ' ')
[ "$axes3d_label_bg" -eq 3 ] ||
  fail "$AXES3D should back its three axis labels"
grep -q 'class="axis-label-background"[^>]*rx="4" fill="url(#hatch3d-2f-f8fafc)" fill-opacity="0.9" stroke="#94a3b8" stroke-width="1" stroke-opacity="0.8"' "$AXES3D" ||
  fail "$AXES3D should style axis label backgrounds"
grep -q 'class="title-background"[^>]*stroke-linecap="round"' "$AXES3D" ||
  fail "$AXES3D should cap its title background"
grep -q 'class="axis-label-background"[^>]*stroke-linecap="square"' "$AXES3D" ||
  fail "$AXES3D should cap its axis label backgrounds"
grep -q 'class="tick-label-background"[^>]*stroke-linecap="round"' "$AXES3D" ||
  fail "$AXES3D should cap its tick backgrounds"
grep -q 'class="title-background"[^>]*stroke-width="1.5" stroke-opacity="0.75"' "$AXES3D" ||
  fail "$AXES3D should fade its title background outline"
grep -q 'class="tick-label-background"[^>]*stroke="#94a3b8" stroke-width="1" stroke-opacity="0.7"' "$AXES3D" ||
  fail "$AXES3D should fade tick background outlines"
grep -q 'data-box-aspect="1.25,1,0.8"' "$AXES3D" ||
  fail "$AXES3D should expose its box aspect"
grep -q 'class="series series-line"' "$AXES3D" ||
  fail "$AXES3D should draw a 3-D curve"
grep -q 'stroke-width="4"' "$AXES3D" ||
  fail "$AXES3D should vary curve widths"
grep -q '<rect class="scatter3d-marker"[^>]*width="10" height="10"' "$AXES3D" ||
  fail "$AXES3D should use per-point scatter sizes"
grep -q 'class="line3d-marker"[^>]*fill="url(#hatch3d-2e-fecaca)" fill-opacity="0.5"' "$AXES3D" ||
  fail "$AXES3D should use per-point marker face colors and alphas"
grep -q 'class="scatter3d-marker"[^>]*fill="#7c2d12" fill-opacity="0.6"' "$AXES3D" ||
  fail "$AXES3D should use scatter marker face colors"
grep -q 'class="scatter3d-marker"[^>]*stroke-linecap="square"' "$AXES3D" ||
  fail "$AXES3D should vary scatter marker edge caps"
grep -q 'class="series series-surface"' "$AXES3D" ||
  fail "$AXES3D should draw a surface"
grep -q '<line[^>]*stroke-linecap="round"' "$AXES3D" ||
  fail "$AXES3D should round 3-D line caps"
grep -q '<line[^>]*stroke-linecap="square"' "$AXES3D" ||
  fail "$AXES3D should square surface column caps"
grep -q '<line[^>]*stroke-linejoin="bevel"' "$AXES3D" ||
  fail "$AXES3D should bevel 3-D line joins"
grep -q '<line[^>]*stroke-linecap="square"[^>]*stroke-linejoin="bevel"' "$AXES3D" ||
  fail "$AXES3D should vary 3-D line cap and join arrays"
grep -q '<line[^>]*stroke-linejoin="round"' "$AXES3D" ||
  fail "$AXES3D should round surface column joins"
grep -q 'class="scatter3d-marker"[^>]*stroke-linejoin="bevel"' "$AXES3D" ||
  fail "$AXES3D should bevel scatter3d marker outlines"
grep -q 'class="line3d-marker"[^>]*stroke-linejoin="round"' "$AXES3D" ||
  fail "$AXES3D should round plot3 marker outlines"
grep -q 'class="line3d-marker"[^>]*stroke-linecap="square"' "$AXES3D" ||
  fail "$AXES3D should cap plot3 marker outlines"
grep -q 'class="scatter3d-marker"[^>]*stroke-dasharray="6 4"' "$AXES3D" ||
  fail "$AXES3D should dash scatter3d marker outlines"
grep -q 'class="line3d-marker"[^>]*stroke-dasharray="2 3"' "$AXES3D" ||
  fail "$AXES3D should dot plot3 marker outlines"
grep -q 'stroke-width="1.1"' "$AXES3D" ||
  fail "$AXES3D should use the configured scalar surface wire width"
grep -q 'class="series series-surface"[^>]*data-showcols="true"' "$AXES3D" ||
  fail "$AXES3D should show surface column wires"
axes3d_wire_colors=$(grep -o 'stroke="#[0-9a-f]*" stroke-width="[0-9.]*" stroke-opacity' "$AXES3D" |
  sed -E 's/.*stroke="([^"]*)".*/\1/' | sort -u | wc -l | tr -d ' ')
[ "$axes3d_wire_colors" -ge 2 ] ||
  fail "$AXES3D should vary surface wire colors"
grep -q '<line[^>]*stroke="#b91c1c" stroke-width="1.1" stroke-dasharray="6 4" stroke-opacity="0.55"' "$AXES3D" ||
  fail "$AXES3D should style row wires with scalar fallbacks"
grep -q '<line[^>]*stroke="#0f766e" stroke-width="1.4" stroke-dasharray="2 3" stroke-opacity="0.75"' "$AXES3D" ||
  fail "$AXES3D should style column wires with scalar fallbacks"
grep -q 'stroke-dasharray="6 4"' "$AXES3D" ||
  fail "$AXES3D should dash some surface wires"
grep -q 'stroke-dasharray="2 3"' "$AXES3D" ||
  fail "$AXES3D should dot some surface wires"
grep -q 'data-nticks="3"' "$AXES3D" ||
  fail "$AXES3D should expose its tick count"
grep -q '<text x="[^"]*" y="28"[^>]*font-style="italic" fill-opacity="0.9"' "$AXES3D" ||
  fail "$AXES3D should style its title"
grep -q 'class="axes3d-ticks"[^>]*font-style="italic"' "$AXES3D" ||
  fail "$AXES3D should italicize its ticks"
grep -q 'class="axes3d-ticks"[^>]*fill-opacity="0.75"' "$AXES3D" ||
  fail "$AXES3D should fade its ticks"
grep -q 'class="xlabel"[^>]*font-style="italic"' "$AXES3D" ||
  fail "$AXES3D should italicize its axis labels"
grep -q 'class="xlabel"[^>]*font-weight="bold" fill-opacity="0.85"' "$AXES3D" ||
  fail "$AXES3D should weight and fade its axis labels"
grep -q 'class="axes3d-ticks"[^>]*font-weight="bold"' "$AXES3D" ||
  fail "$AXES3D should bold its ticks"
grep -q 'class="axes3d-box-line"[^>]*stroke-dasharray="6 4" stroke-opacity="0.7"' "$AXES3D" ||
  fail "$AXES3D should dash and fade its box"
grep -q 'class="axes3d-box-line"[^>]*stroke-linecap="round"' "$AXES3D" ||
  fail "$AXES3D should round box line caps"
grep -q 'class="axes3d-box-line"[^>]*stroke-linejoin="bevel"' "$AXES3D" ||
  fail "$AXES3D should join 3-D box lines"
grep -q 'class="title-background"[^>]*stroke-dasharray="6 4"' "$AXES3D" ||
  fail "$AXES3D should dash its title background"
grep -q 'class="axis-label-background"[^>]*stroke-dasharray="2 3"' "$AXES3D" ||
  fail "$AXES3D should dot its label backgrounds"
grep -q 'class="tick-label-background"[^>]*stroke-dasharray="6 4"' "$AXES3D" ||
  fail "$AXES3D should dash its tick backgrounds"
grep -q 'class="title-background"[^>]*stroke-linejoin="round"' "$AXES3D" ||
  fail "$AXES3D should join its title background"
grep -q 'class="axis-label-background"[^>]*stroke-linejoin="bevel"' "$AXES3D" ||
  fail "$AXES3D should join its label backgrounds"
grep -q 'class="tick-label-background"[^>]*stroke-linejoin="round"' "$AXES3D" ||
  fail "$AXES3D should join its tick backgrounds"
grep -q 'class="series series-line"[^>]*>.*' "$AXES3D" ||
  fail "$AXES3D should draw its curve"
grep -q 'stroke-dasharray="6 4"' "$AXES3D" ||
  fail "$AXES3D should dash its curve"
[ "$(grep -o 'class="line3d-marker"' "$AXES3D" | wc -l | tr -d ' ')" -ge 4 ] ||
  fail "$AXES3D should draw styled line markers"
grep -q '<polygon class="line3d-marker"' "$AXES3D" ||
  fail "$AXES3D should vary line marker shapes"
grep -q 'class="line3d-marker"[^>]*fill-opacity="0.5"' "$AXES3D" ||
  fail "$AXES3D should fade line markers"
grep -q 'class="line3d-marker"[^>]*stroke="#7f1d1d" stroke-width="1" stroke-opacity="0.4"' "$AXES3D" ||
  fail "$AXES3D should outline line markers"
grep -q 'class="line3d-marker"[^>]*width="14" height="14"' "$AXES3D" ||
  fail "$AXES3D should size line markers per point"
grep -q 'rotate(45 ' "$AXES3D" ||
  fail "$AXES3D should rotate line markers"
axes3d_line_colors=$(grep -o 'stroke="#[0-9a-f]*" stroke-width="[0-9.]*"' "$AXES3D" |
  sed -E 's/.*stroke="([^"]*)".*/\1/' | sort -u | wc -l | tr -d ' ')
[ "$axes3d_line_colors" -ge 8 ] ||
  fail "$AXES3D should vary line colors"
grep -q '<rect class="scatter3d-marker"' "$AXES3D" ||
  fail "$AXES3D should use square scatter markers"
grep -q '<circle class="scatter3d-marker"[^>]*r="10"' "$AXES3D" ||
  fail "$AXES3D should vary scatter marker shapes"
grep -q 'class="scatter3d-marker"[^>]*stroke-width="3"' "$AXES3D" ||
  fail "$AXES3D should vary scatter outline widths"
grep -q 'class="scatter3d-marker"[^>]*stroke-opacity="0.5"' "$AXES3D" ||
  fail "$AXES3D should fade scatter outlines"
grep -q 'class="scatter3d-marker"[^>]*fill-opacity="0.4"' "$AXES3D" ||
  fail "$AXES3D should fade marker fills"
grep -q 'rotate(30 ' "$AXES3D" ||
  fail "$AXES3D should rotate scatter markers"
axes3d_faces=$(grep -o 'class="scatter3d-marker"[^>]*fill="#[0-9a-f]*"' "$AXES3D" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$axes3d_faces" -eq 3 ] ||
  fail "$AXES3D should vary scatter marker colors"
grep -q 'class="scatter3d-marker"[^>]*fill-opacity="0.4"' "$AXES3D" ||
  fail "$AXES3D should fade scatter markers"
grep -q 'class="scatter3d-marker"[^>]*stroke="#7f1d1d" stroke-width="1"' "$AXES3D" ||
  fail "$AXES3D should outline scatter markers"
grep -q 'stroke-opacity="0.5"' "$AXES3D" ||
  fail "$AXES3D should fade its surface"
grep -q 'class="series series-surface"' "$AXES3D" ||
  fail "$AXES3D should draw its surface"

AXES3D_CLEAN=examples/output/axes3d-clean.svg
grep -q 'data-showbox="false"' "$AXES3D_CLEAN" ||
  fail "$AXES3D_CLEAN should hide its box"
grep -q 'class="scatter3d-marker"[^>]*fill="url(#hatch3d-2e-' "$AXES3D_CLEAN" ||
  fail "$AXES3D_CLEAN should hatch scatter markers"
if grep -q 'class="axes3d-ticks"' "$AXES3D_CLEAN"; then
  fail "$AXES3D_CLEAN should hide its ticks with the box"
fi
grep -q '<polygon class="scatter3d-marker"' "$AXES3D_CLEAN" ||
  fail "$AXES3D_CLEAN should use diamond scatter markers"
grep -q 'class="background"[^>]*fill="#f8fafc"' "$AXES3D" ||
  fail "$AXES3D should style its canvas"
grep -q 'font-size="20" fill="#1f2937" text-anchor="middle" font-weight="bold"' "$AXES3D" ||
  fail "$AXES3D should style its title"
grep -q 'class="xlabel"[^>]*font-size="13" fill="#334155"' "$AXES3D" ||
  fail "$AXES3D should style its axis labels"
grep -q 'class="axes3d"[^>]*stroke="#64748b" stroke-width="1.2"' "$AXES3D" ||
  fail "$AXES3D should style its box"
grep -q 'class="axes3d-ticks" font-size="11" fill="#475569" stroke="#475569"' "$AXES3D" ||
  fail "$AXES3D should style its ticks"

# Subplot grids expose spacing and independent margins.
SUBPLOTS=examples/output/subplots.svg
subplot_cells=$(grep -o 'class="subplot"' "$SUBPLOTS" | wc -l | tr -d ' ')
[ "$subplot_cells" -eq 4 ] ||
  fail "$SUBPLOTS should draw four subplot cells"
grep -q 'data-subplots="2x2"' "$SUBPLOTS" ||
  fail "$SUBPLOTS should advertise its 2x2 grid"
grep -q 'data-row="1" data-col="1" transform="translate(34 56)"' "$SUBPLOTS" ||
  fail "$SUBPLOTS should apply its left/top margins"
grep -q 'class="suptitle"[^>]*font-style="italic" fill-opacity="0.85"' "$SUBPLOTS" ||
  fail "$SUBPLOTS should style its title"
grep -q 'class="subplots-xlabel"[^>]*font-style="italic" fill-opacity="0.8"' "$SUBPLOTS" ||
  fail "$SUBPLOTS should draw a styled shared x label"
grep -q 'class="subplots-ylabel"[^>]*font-style="italic" fill-opacity="0.8"' "$SUBPLOTS" ||
  fail "$SUBPLOTS should draw a styled shared y label"

# Marker decimation, minor ticks, and minor grid share the line example.
LINE=examples/output/line.svg
grep -q 'data-markevery="true"' "$LINE" ||
  fail "$LINE should demonstrate markevery"
grep -q 'class="line"[^>]*stroke-linecap="round" stroke-linejoin="bevel"' "$LINE" ||
  fail "$LINE should style plot line caps and joins"
grep -q 'data-marker-count="[0-9]*"' "$LINE" ||
  fail "$LINE is missing marker-count metadata"
grep -q '<polygon class="marker"' "$LINE" ||
  fail "$LINE should mix marker shapes"
grep -q 'class="marker"[^>]*fill-opacity="0.55"' "$LINE" ||
  fail "$LINE should fade marker fills"
grep -q 'class="marker"[^>]*stroke-opacity="0.65"' "$LINE" ||
  fail "$LINE should fade marker outlines"
grep -q 'class="marker"[^>]*stroke-linecap="square"' "$LINE" ||
  fail "$LINE should cap marker outlines"
grep -q 'class="line"[^>]*stroke-opacity="0.55"' "$LINE" ||
  fail "$LINE should fade its line independently"
grep -q 'class="marker"[^>]*stroke-linejoin="round"' "$LINE" ||
  fail "$LINE should join plot markers"
grep -q 'class="marker"[^>]*fill="url(#hatch-2f-fef3c7)"' "$LINE" ||
  fail "$LINE should vary plot marker face colors"
grep -q 'class="marker"[^>]*stroke="#b45309" stroke-width="2.2"' "$LINE" ||
  fail "$LINE should vary plot marker edge colors and widths"
grep -q 'class="marker"[^>]*stroke-dasharray="6 4"' "$LINE" ||
  fail "$LINE should dash plot marker outlines"
grep -q 'rotate(30 ' "$LINE" ||
  fail "$LINE should rotate markers"
grep -q 'data-minorticks="both"' "$LINE" ||
  fail "$LINE should enable minor ticks"
grep -q 'data-minor-grid="true"' "$LINE" ||
  fail "$LINE should enable the minor grid"
line_tick_bg=$(grep -o 'class="tick-label-background"' "$LINE" | wc -l | tr -d ' ')
[ "$line_tick_bg" -ge 4 ] ||
  fail "$LINE should back its tick labels"
grep -q 'class="tick-label-background"[^>]*rx="2" fill="#f8fafc" fill-opacity="0.85" stroke="#94a3b8" stroke-width="1" stroke-opacity="0.7"' "$LINE" ||
  fail "$LINE should style tick label backgrounds"
grep -q 'class="tick-label"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1.5" stroke-opacity="0.8"' "$LINE" ||
  fail "$LINE should halo its tick labels"
grep -q 'class="grid-minor"' "$LINE" ||
  fail "$LINE has no minor grid group"
grep -q 'class="minor-tick-mark"' "$LINE" ||
  fail "$LINE has no minor tick marks"
grep -q 'class="legend-meta" data-loc="upper center" data-framealpha="0.85"' \
  "$LINE" || fail "$LINE should use a centered, translucent legend"
grep -q 'data-labelspacing="14" data-columnspacing="24" data-handletextpad="12" data-borderaxespad="16" data-titlepad="6"' \
  "$LINE" || fail "$LINE should expose legend spacing controls"
grep -q 'fill="#f8fafc" fill-opacity="0.85" stroke="#94a3b8"' "$LINE" ||
  fail "$LINE should style its legend frame"
grep -q 'class="legend-frame"[^>]*fill="url(#hatch-2e-f8fafc)"' "$LINE" ||
  fail "$LINE should hatch its legend frame"
grep -q 'class="legend-frame"[^>]*stroke="#94a3b8" stroke-width="2" stroke-opacity="0.7" stroke-linejoin="round"' "$LINE" ||
  fail "$LINE should use a two-pixel legend frame"
grep -q '<line[^>]*stroke-linecap="square"' "$LINE" ||
  fail "$LINE should square legend handle caps"
grep -q '<line[^>]*stroke-linejoin="bevel"' "$LINE" ||
  fail "$LINE should bevel legend handle joins"
grep -q 'font-size="13" fill="#7f1d1d" fill-opacity="0.85" font-weight="bold"' "$LINE" ||
  fail "$LINE should style its legend labels"
grep -q 'class="legend-title"[^>]*fill="#1f2937" fill-opacity="0.9"' "$LINE" ||
  fail "$LINE should style its legend title"
grep -q 'class="legend-title"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2" stroke-opacity="0.85"' "$LINE" ||
  fail "$LINE should halo its legend title"
grep -q 'class="title-background"[^>]*stroke-dasharray="6 4"' "$LINE" ||
  fail "$LINE should dash its title box"
grep -q 'class="tick-label-background"[^>]*stroke-dasharray="2 3"' "$LINE" ||
  fail "$LINE should dot its tick label boxes"
grep -q 'class="tick-label-background"[^>]*stroke-linecap="square"' "$LINE" ||
  fail "$LINE should cap its tick label boxes"
grep -q 'class="xlabel-background"[^>]*stroke-linecap="round"' "$LINE" ||
  fail "$LINE should cap its axis label boxes"
grep -q 'class="legend-label-background"[^>]*stroke-linecap="square"' "$LINE" ||
  fail "$LINE should cap legend label boxes"
grep -q 'class="legend-title-background"[^>]*stroke-linecap="round"' "$LINE" ||
  fail "$LINE should cap legend title box"
grep -q 'class="legend-frame"[^>]*stroke-linecap="round"' "$LINE" ||
  fail "$LINE should cap its legend frame"
grep -q 'class="title-background"[^>]*stroke-linejoin="round"' "$LINE" ||
  fail "$LINE should join its title box"
grep -q 'class="title-background"[^>]*stroke-linecap="square"' "$LINE" ||
  fail "$LINE should cap its title box"
grep -q 'class="tick-label-background"[^>]*stroke-linejoin="bevel"' "$LINE" ||
  fail "$LINE should join its tick label boxes"
grep -q 'class="legend-label-background"[^>]*rx="2" fill="#fff7ed" fill-opacity="0.7" stroke="#b45309"' "$LINE" ||
  fail "$LINE should back its legend labels"
grep -q 'class="legend-label-background"[^>]*rx="3" fill="#eff6ff" fill-opacity="0.8" stroke="#1d4ed8"' "$LINE" ||
  fail "$LINE should vary legend label backgrounds"
grep -q 'class="legend-label-background"[^>]*stroke="#b45309" stroke-width="1" stroke-opacity="0.6"' "$LINE" ||
  fail "$LINE should fade legend label box outlines"
grep -q 'class="legend-title-background"[^>]*stroke-dasharray="6 4"' "$LINE" ||
  fail "$LINE should dash its legend title box"
grep -q 'class="legend-label-background"[^>]*stroke-dasharray="6 4"' "$LINE" ||
  fail "$LINE should dash its legend label box"
grep -q 'class="legend-label-background"[^>]*stroke-dasharray="2 3"' "$LINE" ||
  fail "$LINE should dot a legend label box"
grep -q 'class="legend-title-background"[^>]*stroke-linejoin="round"' "$LINE" ||
  fail "$LINE should join its legend title box"
grep -q 'class="legend-label-background"[^>]*stroke-linejoin="bevel"' "$LINE" ||
  fail "$LINE should join its legend label boxes"
grep -q 'class="legend-title"[^>]*stroke="#ffffff" stroke-width="2" stroke-opacity="0.85"' "$LINE" ||
  fail "$LINE should override its legend title halo opacity"
grep -q '<text[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2" stroke-opacity="0.6"[^>]*>sin(x)</text>' "$LINE" ||
  fail "$LINE should halo its first legend label"
grep -q '<text[^>]*paint-order="stroke" stroke="#cbd5e1" stroke-width="3" stroke-opacity="0.9"[^>]*>cos(x)</text>' "$LINE" ||
  fail "$LINE should vary legend label halo styles"
grep -q '<text[^>]*fill="#7f1d1d" fill-opacity="0.85"[^>]*>sin(x)</text>' "$LINE" ||
  fail "$LINE should vary legend label colors"
grep -q '<text[^>]*fill="#1e3a8a" fill-opacity="0.95"[^>]*>cos(x)</text>' "$LINE" ||
  fail "$LINE should vary legend label opacity"
grep -q '<line[^>]*stroke="#7c2d12" stroke-width="3" stroke-linecap="round" stroke-opacity="0.7"' "$LINE" ||
  fail "$LINE should style first legend swatch"
grep -q '<line[^>]*stroke="#1d4ed8" stroke-width="5" stroke-linecap="square" stroke-opacity="0.9"' "$LINE" ||
  fail "$LINE should vary legend swatch color and line width"
grep -q 'class="title"[^>]*font-style="italic" fill-opacity="0.9"' "$LINE" ||
  fail "$LINE should italicize and fade its title"
grep -q 'class="title"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2.5" stroke-opacity="0.9"' "$LINE" ||
  fail "$LINE should halo its title"
grep -q 'class="xlabel"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2"' "$LINE" ||
  fail "$LINE should halo its x label"
grep -q 'class="ylabel"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2"' "$LINE" ||
  fail "$LINE should halo its y label"
grep -q 'class="xlabel"[^>]*font-style="italic" fill-opacity="0.8"' "$LINE" ||
  fail "$LINE should italicize its x label"
grep -q 'class="ylabel"[^>]*font-style="italic" fill-opacity="0.8"' "$LINE" ||
  fail "$LINE should italicize its y label"
grep -q 'font-style="italic"[^>]*>sin(x)</text>' "$LINE" ||
  fail "$LINE should italicize its legend labels"
marker_line=$(grep -o '<circle class="marker"[^>]*/>' "$LINE" | head -1)
[ -n "$marker_line" ] || fail "$LINE has no circle markers"
printf '%s\n' "$marker_line" | grep -q 'fill="url(#hatch-2f-ffffff)"' ||
  fail "$LINE markers should have a white face"
printf '%s\n' "$marker_line" | grep -q 'stroke="#1f77b4"' ||
  fail "$LINE markers should have a blue edge"
printf '%s\n' "$marker_line" | grep -q 'stroke-width="1.2"' ||
  fail "$LINE markers should have a 1.2-pixel edge"
grep -q 'data-xlabel-pad="10" data-ylabel-pad="8"' "$LINE" ||
  fail "$LINE should expose axis label padding"
grep -q 'data-ticklabelsize="12" data-ticklabelcolor="#334155"' "$LINE" ||
  fail "$LINE should expose tick label styling"
grep -q 'data-ticklabelweight="bold"' "$LINE" ||
  fail "$LINE should expose bold tick labels"
grep -q 'class="tick-label"[^>]*font-style="italic"' "$LINE" ||
  fail "$LINE should italicize tick labels"
grep -q 'class="tick-label"[^>]*fill-opacity="0.8"' "$LINE" ||
  fail "$LINE should fade tick labels"
grep -q 'class="spine"[^>]*stroke="#475569" stroke-width="1.5" stroke-dasharray="6 4" stroke-opacity="0.75" stroke-linecap="round" stroke-linejoin="bevel"' "$LINE" ||
  fail "$LINE should style its axes spines"
grep -q 'class="tick-mark"[^>]*stroke="#64748b" stroke-width="1.4" stroke-linecap="round" stroke-opacity="0.8"' "$LINE" ||
  fail "$LINE should style its tick marks"
grep -q 'class="spine"[^>]*stroke-dasharray="6 4"' "$LINE" ||
  fail "$LINE should dash its spines"
grep -q 'class="minor-tick-mark"[^>]*stroke="#94a3b8" stroke-width="1.2" stroke-linecap="square" stroke-opacity="0.6"' "$LINE" ||
  fail "$LINE should style its minor tick marks"
grep -q 'class="tick-label"[^>]*font-weight="bold"' "$LINE" ||
  fail "$LINE should render bold tick labels"
grep -q 'class="tick-label"[^>]*font-size="12" fill="#334155"' "$LINE" ||
  fail "$LINE should render styled tick labels"
grep -q 'class="title" x="[^"]*" y="[^"]*" font-size="20" fill="#0f172a"' \
  "$LINE" || fail "$LINE should render a styled title"
grep -q 'class="xlabel"[^>]*font-size="15" fill="#334155"' "$LINE" ||
  fail "$LINE should render a styled x label"
grep -q 'class="ylabel"[^>]*font-size="15" fill="#334155"' "$LINE" ||
  fail "$LINE should render a styled y label"
grep -q 'data-borderpad="11" data-handlelength="26"' "$LINE" ||
  fail "$LINE should render legend spacing controls"
grep -q 'data-fontsize="13"' "$LINE" ||
  fail "$LINE should render the legend font size"
grep -q 'data-title-fontsize="15"' "$LINE" ||
  fail "$LINE should render the legend title font size"
grep -q 'class="legend-title"[^>]*font-size="15"' "$LINE" ||
  fail "$LINE should style its legend title"
grep -q 'data-title-align="center"' "$LINE" ||
  fail "$LINE should center its legend title"
grep -q 'class="legend-title"[^>]*text-anchor="middle"' "$LINE" ||
  fail "$LINE should anchor its legend title in the center"
grep -q 'data-fontweight="bold"' "$LINE" ||
  fail "$LINE should expose bold legend labels"
grep -q 'data-title-fontweight="normal"' "$LINE" ||
  fail "$LINE should expose a normal-weight legend title"
grep -q 'class="legend-title"[^>]*font-weight="normal"' "$LINE" ||
  fail "$LINE should render a normal-weight legend title"
grep -q 'class="legend"[^>]*' "$LINE" ||
  fail "$LINE has no legend"
grep -q 'class="title"[^>]*font-weight="bold"' "$LINE" ||
  fail "$LINE should render a bold title"
grep -q 'class="xlabel"[^>]*font-weight="bold"' "$LINE" ||
  fail "$LINE should render a bold x label"
grep -q 'class="ylabel"[^>]*font-weight="bold"' "$LINE" ||
  fail "$LINE should render a bold y label"
grep -q 'data-markerfirst="false"' "$LINE" ||
  fail "$LINE should place labels before legend swatches"

# Configurable minor ticks must subdivide each major interval into four parts.
MINOR_SUB=examples/output/minor-subdivisions.svg
grep -q 'data-minor-subdivisions="4"' "$MINOR_SUB" ||
  fail "$MINOR_SUB does not use four minor subdivisions"
grep -q 'data-minorticks="both"' "$MINOR_SUB" ||
  fail "$MINOR_SUB should enable minor ticks"
grep -q 'data-grid-zorder="front"' "$MINOR_SUB" ||
  fail "$MINOR_SUB should place its grid in front"
grep -q 'class="xlabel-background"[^>]*fill="url(#hatch-2e-' "$MINOR_SUB" ||
  fail "$MINOR_SUB should hatch its xlabel background"
grep -q 'class="ylabel-background"[^>]*fill="url(#hatch-2e-' "$MINOR_SUB" ||
  fail "$MINOR_SUB should hatch its ylabel background"
minor_marks=$(grep -o 'class="minor-tick-mark"' "$MINOR_SUB" | wc -l |
  tr -d ' ')
[ "$minor_marks" -gt 0 ] || fail "$MINOR_SUB has no minor tick marks"

# Horizontal event lanes must expose offsets/lengths and draw horizontal lines.
EVENT=examples/output/eventplot-layout.svg
grep -q 'class="series series-eventplot" data-orientation="horizontal"' \
  "$EVENT" || fail "$EVENT has no horizontal event series"
event_lines=$(grep -o 'class="event"' "$EVENT" | wc -l | tr -d ' ')
[ "$event_lines" -eq 12 ] ||
  fail "$EVENT should draw twelve event marks"
for offset in 1 4 7; do
  grep -q "data-offset=\"$offset\"" "$EVENT" ||
    fail "$EVENT is missing lane offset $offset"
done
grep -o '<line class="event"[^>]*/>' "$EVENT" | awk '
  {
    if (!match($0, /y1="[^"]*"/)) exit 1
    y1 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (!match($0, /y2="[^"]*"/)) exit 1
    y2 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (y1 != y2) exit 1
  }
' || fail "$EVENT contains a non-horizontal event mark"
grep -q 'data-eventcolors="true"' "$EVENT" ||
  fail "$EVENT should advertise per-event colors"
event_colors=$(grep -o '<line class="event"[^>]*stroke="[^"]*"' "$EVENT" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$event_colors" -ge 2 ] ||
  fail "$EVENT should vary colors per event"
grep -q 'data-colors="true"' "$EVENT" ||
  fail "$EVENT should use per-row event colors"
grep -q 'data-labels="true"' "$EVENT" ||
  fail "$EVENT should expose lane labels"
for label in fast nominal slow; do
  grep -q ">$label<" "$EVENT" || fail "$EVENT is missing the $label lane label"
done
grep -q 'data-linestyle="dashed"' "$EVENT" ||
  fail "$EVENT should use dashed event lines"
grep -q 'stroke-dasharray="6 4"' "$EVENT" ||
  fail "$EVENT is missing its dashed event pattern"
grep -q 'data-linestyles="true"' "$EVENT" ||
  fail "$EVENT should expose per-row line styles"
grep -q 'stroke-dasharray="1.5 3"' "$EVENT" ||
  fail "$EVENT is missing its dotted event pattern"
grep -q 'class="event" data-row="1" data-offset="1" data-length="0.5"' "$EVENT" ||
  fail "$EVENT should expose per-event offsets and lengths"
grep -q 'class="event"[^>]*stroke-linecap="round"' "$EVENT" ||
  fail "$EVENT should cap its event lines"
grep -q 'class="event"[^>]*stroke-linecap="square"' "$EVENT" ||
  fail "$EVENT should vary event line caps"
grep -q 'class="event"[^>]*stroke-width="4" stroke-dasharray="6 4" stroke-opacity="0.8"' "$EVENT" ||
  fail "$EVENT should style event width/style/opacity independently"
event_colors=$(grep -o '<line class="event"[^>]*stroke="[^"]*"' "$EVENT" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$event_colors" -ge 3 ] ||
  fail "$EVENT should use at least three distinct event colors"
event_widths=$(grep -o '<line class="event"[^>]*stroke-width="[^"]*"' "$EVENT" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$event_widths" -eq 4 ] ||
  fail "$EVENT should use four distinct event line widths"
event_alphas=$(grep -o '<line class="event"[^>]*stroke-opacity="[^"]*"' "$EVENT" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$event_alphas" -ge 2 ] ||
  fail "$EVENT should vary row opacity"

# Histogram step styles must render the outline and filled staircase variants.
HIST_STYLES=examples/output/hist-styles.svg
grep -q 'data-histtype="stepfilled"' "$HIST_STYLES" ||
  fail "$HIST_STYLES has no stepfilled histogram"
grep -q 'data-histtype="step"' "$HIST_STYLES" ||
  fail "$HIST_STYLES has no step histogram"
hist_steps=$(grep -o 'class="hist-step"' "$HIST_STYLES" | wc -l | tr -d ' ')
hist_filled=$(grep -o 'class="hist-step-filled"' "$HIST_STYLES" |
  wc -l | tr -d ' ')
[ "$hist_steps" -eq 1 ] && [ "$hist_filled" -eq 1 ] ||
  fail "$HIST_STYLES should draw one outline and one filled staircase"
hist_thick=$(grep -o 'class="hist-step"[^>]*stroke-width="2.5"' "$HIST_STYLES" |
  wc -l | tr -d ' ')
hist_filled_thick=$(grep -o   'class="hist-step-filled"[^>]*stroke-width="2.5"' "$HIST_STYLES" |
  wc -l | tr -d ' ')
[ "$hist_thick" -eq 1 ] && [ "$hist_filled_thick" -eq 1 ] ||
  fail "$HIST_STYLES should use a 2.5-pixel outline"
grep -q 'class="hist-step"[^>]*stroke-dasharray="6 4" stroke-linecap="round"' "$HIST_STYLES" ||
  fail "$HIST_STYLES should dash and cap its step outline"

STEP_FILL=examples/output/step-fill.svg
grep -q 'class="series series-step"[^>]*data-fill="true"' "$STEP_FILL" ||
  fail "$STEP_FILL is not a filled step series"
grep -q 'class="step-fill"' "$STEP_FILL" ||
  fail "$STEP_FILL has no step area polygon"
grep -q 'class="step-fill"[^>]*fill-opacity="0.28"' "$STEP_FILL" ||
  fail "$STEP_FILL should use its configured fill opacity"
grep -q 'class="step-fill"[^>]*fill="url(#hatch-' "$STEP_FILL" ||
  fail "$STEP_FILL should hatch its filled area"
grep -q 'class="step-fill"[^>]*stroke="#0f766e" stroke-width="2" stroke-dasharray="6 4"' "$STEP_FILL" ||
  fail "$STEP_FILL should outline its filled area"
grep -q 'class="step-fill"[^>]*stroke-opacity="0.6" stroke-linejoin="round" stroke-linecap="square"' "$STEP_FILL" ||
  fail "$STEP_FILL should style fill outline alpha/caps/joins"
grep -q 'class="line"[^>]*stroke-linecap="square" stroke-linejoin="bevel"' "$STEP_FILL" ||
  fail "$STEP_FILL should style step line caps and joins"

HIST_EDGES=examples/output/hist-edges.svg
hist_edge_bins=$(grep -o 'class="hist-bin"' "$HIST_EDGES" | wc -l |
  tr -d ' ')
[ "$hist_edge_bins" -eq 5 ] ||
  fail "$HIST_EDGES should draw five explicit-edge bins"
grep -q '<pattern id="hatch-' "$HIST_EDGES" ||
  fail "$HIST_EDGES has no histogram hatch"
hist_edge_colors=$(grep -o 'class="hist-bin"[^>]*stroke="[^"]*"' "$HIST_EDGES" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$hist_edge_colors" -ge 3 ] ||
  fail "$HIST_EDGES should vary per-bin edge colors"
hist_edge_widths=$(grep -o 'class="hist-bin"[^>]*stroke-width="[^"]*"' "$HIST_EDGES" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$hist_edge_widths" -ge 3 ] ||
  fail "$HIST_EDGES should vary per-bin outline widths"
grep -q '<pattern id="hatch-' "$HIST_STYLES" ||
  fail "$HIST_STYLES has no histogram hatch definition"
grep -q 'class="hist-step-filled"[^>]*fill="url(#hatch-' "$HIST_STYLES" ||
  fail "$HIST_STYLES stepfilled body should use its hatch pattern"

HIST_BIN=examples/output/hist-bin-styles.svg
grep -q 'class="hist-bin"[^>]*stroke-linejoin="round"' "$HIST_BIN" ||
  fail "$HIST_BIN should round histogram bin joins"
grep -q 'class="hist-bin"[^>]*stroke-linejoin="bevel"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary histogram bin joins"
grep -q 'class="hist-bin"[^>]*stroke-linecap="square"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary histogram bin caps"
grep -q 'class="hist-bin"[^>]*rx="5"' "$HIST_BIN" ||
  fail "$HIST_BIN should round histogram bin corners"
grep -q 'class="hist-bin"[^>]*stroke-opacity="0.25"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary histogram line alpha"
hist_bin_count=$(grep -o 'class="hist-bin"' "$HIST_BIN" | wc -l | tr -d ' ')
[ "$hist_bin_count" -eq 5 ] ||
  fail "$HIST_BIN should draw five styled bins"
hist_bin_fills=$(grep -o 'class="hist-bin"[^>]*fill="url(#hatch-' "$HIST_BIN" |
  wc -l | tr -d ' ')
[ "$hist_bin_fills" -eq 3 ] ||
  fail "$HIST_BIN should hatch three bins"
hist_bin_hatches=$(grep -o '<pattern id="hatch-' "$HIST_BIN" | wc -l | tr -d ' ')
[ "$hist_bin_hatches" -ge 3 ] ||
  fail "$HIST_BIN should define three hatch patterns"
hist_bin_alphas=$(grep -o 'class="hist-bin"[^>]*fill-opacity="[^"]*"' "$HIST_BIN" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$hist_bin_alphas" -eq 5 ] ||
  fail "$HIST_BIN should vary fill opacity"
grep -q 'class="hist-bin"[^>]*stroke-opacity="0.65"' "$HIST_BIN" ||
  fail "$HIST_BIN should apply scalar hist edge alpha"
grep -q 'class="hist-bin"[^>]*stroke-dasharray="6 4"' "$HIST_BIN" ||
  fail "$HIST_BIN should dash one histogram bin"
grep -q 'class="hist-bin"[^>]*stroke-dasharray="2 3"' "$HIST_BIN" ||
  fail "$HIST_BIN should dot one histogram bin"
hist_bin_values=$(grep -o 'class="hist-value"' "$HIST_BIN" | wc -l | tr -d ' ')
[ "$hist_bin_values" -eq 5 ] ||
  fail "$HIST_BIN should label five bins"
grep -q 'class="hist-value"[^>]*font-size="11"[^>]*fill="#1f2937"[^>]*font-weight="bold"' "$HIST_BIN" ||
  fail "$HIST_BIN should style and format bin values"
grep -q 'class="hist-value"[^>]*font-size="12"[^>]*fill="#047857"[^>]*font-weight="bold"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary value label styles per bin"
grep -q 'class="hist-value"[^>]*fill-opacity="0.9"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary value label opacity"
grep -q 'class="hist-value"[^>]*transform="rotate(-20 ' "$HIST_BIN" ||
  fail "$HIST_BIN should rotate bin values"
grep -q 'class="hist-value"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1" stroke-opacity="0.8"' "$HIST_BIN" ||
  fail "$HIST_BIN should halo bin values"
grep -q 'class="hist-value"[^>]*stroke-width="5" stroke-opacity="0.4"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary bin halo opacity"
grep -q 'class="hist-value-background"[^>]*stroke="#047857" stroke-width="5" stroke-opacity="0.75"' "$HIST_BIN" ||
  fail "$HIST_BIN should vary value-box outlines"
hist_value_bg_edge_alphas=$(grep -o 'class="hist-value-background"[^>]*stroke-opacity="[^"]*"' "$HIST_BIN" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$hist_value_bg_edge_alphas" -ge 2 ] ||
  fail "$HIST_BIN should vary value background edge alpha"
grep -q 'class="hist-value-background"[^>]*stroke-dasharray="6 4"' "$HIST_BIN" ||
  fail "$HIST_BIN should dash its value backgrounds"
grep -q 'class="hist-value-background"[^>]*stroke-linejoin="bevel"' "$HIST_BIN" ||
  fail "$HIST_BIN should join its value box outlines"
grep -q 'class="hist-value-background"[^>]*stroke-linecap="square"' "$HIST_BIN" ||
  fail "$HIST_BIN should cap its value box outlines"
grep -q 'class="hist-value-background"[^>]*rx="2" fill="#fef3c7" fill-opacity="0.8"' "$HIST_BIN" ||
  fail "$HIST_BIN should back bin values"
hist_value_bg_colors=$(grep -o 'class="hist-value-background"[^>]*fill="[^"]*"' "$HIST_BIN" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$hist_value_bg_colors" -ge 3 ] ||
  fail "$HIST_BIN should vary bin label backgrounds"

# Horizontal boxplots keep their category labels on the y axis.
BOX_H=examples/output/boxplot-horizontal.svg
box_groups=$(grep -o 'class="series series-box"[^>]*data-orientation="horizontal"' \
  "$BOX_H" | wc -l | tr -d ' ')
[ "$box_groups" -eq 3 ] ||
  fail "$BOX_H should draw three horizontal box groups"
for label in control treatment follow-up; do
  grep -q ">$label<" "$BOX_H" ||
    fail "$BOX_H is missing the $label category label"
done
box_means=$(grep -o 'class="box-mean-line"' "$BOX_H" | wc -l | tr -d ' ')
[ "$box_means" -eq 3 ] ||
  fail "$BOX_H should draw one mean line per box"
grep -q 'data-showmeans="true"' "$BOX_H" ||
  fail "$BOX_H should advertise its mean markers"
grep -q 'data-notch="true"' "$BOX_H" ||
  fail "$BOX_H should advertise notched boxes"
grep -q 'class="box[^"]*"[^>]*fill="url(#hatch' "$BOX_H" ||
  fail "$BOX_H should hatch box bodies"
box_notches=$(grep -o 'class="box box-notch"' "$BOX_H" | wc -l | tr -d ' ')
[ "$box_notches" -eq 3 ] ||
  fail "$BOX_H should draw three notched box polygons"
box_outliers=$(grep -o 'class="box-outlier"' "$BOX_H" | wc -l | tr -d ' ')
[ "$box_outliers" -ge 3 ] ||
  fail "$BOX_H should draw styled fliers"
box_flier_colors=$(grep -o 'class="box-outlier"[^>]*fill="[^"]*"' "$BOX_H" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_flier_colors" -ge 2 ] ||
  fail "$BOX_H should vary flier colors"
grep -q '<rect class="box-outlier"' "$BOX_H" ||
  fail "$BOX_H should draw square fliers"
grep -q 'class="box-outlier"[^>]*stroke-linejoin="bevel"' "$BOX_H" ||
  fail "$BOX_H should vary box flier edge joins"
grep -q 'class="box-outlier"[^>]*stroke-linecap="square"' "$BOX_H" ||
  fail "$BOX_H should cap box fliers"
grep -q 'class="box-outlier"[^>]*stroke-dasharray="2 3"' "$BOX_H" ||
  fail "$BOX_H should vary box flier outline dashes"
grep -q 'class="box-outlier"[^>]*stroke="#0f172a" stroke-width="1" stroke-opacity="0.5"' "$BOX_H" ||
  fail "$BOX_H should style flier outlines"
grep -q 'class="box-outlier"[^>]*fill-opacity="0.75"' "$BOX_H" ||
  fail "$BOX_H should fade fliers"
grep -q 'rotate(30 ' "$BOX_H" ||
  fail "$BOX_H should rotate flier markers"
grep -q '<polygon class="box-outlier"' "$BOX_H" ||
  fail "$BOX_H should draw diamond fliers"
box_widths=$(grep -o 'class="series series-box"[^>]*data-width="[^"]*"' "$BOX_H" |
  sed -E 's/.*data-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_widths" -eq 3 ] ||
  fail "$BOX_H should use three distinct box widths"
grep -q 'data-whis="1" data-showfliers="true"' "$BOX_H" ||
  fail "$BOX_H should expose whisker and flier controls"
box_outline_widths=$(grep -o 'class="box box-notch"[^>]*stroke-width="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_outline_widths" -eq 3 ] ||
  fail "$BOX_H should vary box outline widths"
grep -q 'class="box-median"[^>]*stroke-dasharray="2 3"' "$BOX_H" ||
  fail "$BOX_H should dot its medians"
grep -q 'class="box-whisker"[^>]*stroke-dasharray="6 4"' "$BOX_H" ||
  fail "$BOX_H should dash its whiskers"
grep -q 'class="box box-notch"[^>]*stroke-dasharray="6 4"' "$BOX_H" ||
  fail "$BOX_H should dash one box outline"
box_median_colors=$(grep -o 'class="box-median"[^>]*stroke="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_median_colors" -eq 3 ] ||
  fail "$BOX_H should vary median colors"
box_meanline_colors=$(grep -o 'class="box-mean-line"[^>]*stroke="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_meanline_colors" -eq 3 ] ||
  fail "$BOX_H should vary mean-line colors"
grep -q 'class="box-mean-line"[^>]*stroke-width="2.5" stroke-dasharray="4 2" stroke-opacity="0.6"' "$BOX_H" ||
  fail "$BOX_H should style box mean-line width, dash, and alpha"
grep -q 'class="box-whisker"[^>]*stroke-linecap="square"' "$BOX_H" ||
  fail "$BOX_H should vary box whisker caps"
grep -q 'class="box box-notch"[^>]*stroke-linejoin="bevel"' "$BOX_H" ||
  fail "$BOX_H should vary box outline joins"
grep -q 'class="box-mean-line"[^>]*stroke-linecap="round"' "$BOX_H" ||
  fail "$BOX_H should round box mean-line caps"
grep -q 'class="box-median"[^>]*stroke-linecap="square"' "$BOX_H" ||
  fail "$BOX_H should cap box median lines"
BOX_MEAN_CAPS=examples/output/boxplot-mean-caps.svg
grep -q 'class="box-mean-marker"[^>]*stroke-linecap="round"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should cap first mean marker"
grep -q 'class="box-mean-marker"[^>]*stroke-linecap="square"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should cap second mean marker"
grep -q 'class="box-mean-marker"[^>]*fill="#fee2e2"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should fill first mean marker"
grep -q 'class="box-mean-marker"[^>]*fill="#dbeafe"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should fill second mean marker"
grep -q 'class="box-mean-marker"[^>]*fill-opacity="0.6"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should fade mean markers"
grep -q 'class="box-mean-marker"[^>]*stroke-opacity="0.5"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should fade mean marker outlines independently"
grep -q 'class="box-mean-marker"[^>]*stroke="#1d4ed8" stroke-width="2"' "$BOX_MEAN_CAPS" ||
  fail "$BOX_MEAN_CAPS should set scalar mean marker edge color and width"
grep -q 'class="box-cap"[^>]*stroke-linecap="square"' "$BOX_H" ||
  fail "$BOX_H should style box caps"
box_median_widths=$(grep -o 'class="box-median"[^>]*stroke-width="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_median_widths" -eq 3 ] ||
  fail "$BOX_H should vary median widths"
box_whisker_widths=$(grep -o 'class="box-whisker"[^>]*stroke-width="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_whisker_widths" -eq 3 ] ||
  fail "$BOX_H should vary whisker widths"
box_cap_widths=$(grep -o 'class="box-cap"[^>]*stroke-width="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_cap_widths" -eq 3 ] ||
  fail "$BOX_H should vary cap widths"
box_fliers=$(grep -o 'class="box-outlier"' "$BOX_H" | wc -l | tr -d ' ' || true)
[ "$box_fliers" -ge 3 ] ||
  fail "$BOX_H should draw styled outliers"
grep -q 'data-showcaps="true"' "$BOX_H" ||
  fail "$BOX_H should show its caps"
box_caps=$(grep -o 'class="box-cap"' "$BOX_H" | wc -l | tr -d ' ' || true)
[ "$box_caps" -eq 6 ] ||
  fail "$BOX_H should draw two caps per box"
box_colors=$(grep -o 'class="box box-notch"[^>]*stroke="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_colors" -eq 3 ] ||
  fail "$BOX_H should use three box colors"
box_edges=$(grep -o 'class="box box-notch"[^>]*stroke="[^"]*"' "$BOX_H" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_edges" -eq 3 ] ||
  fail "$BOX_H should use three box edge colors"
box_alphas=$(grep -o 'class="box box-notch"[^>]*fill-opacity="[^"]*"' "$BOX_H" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$box_alphas" -eq 3 ] ||
  fail "$BOX_H should use three box fill opacities"
grep -q 'data-showmedians="true"' "$BOX_H" ||
  fail "$BOX_H should show its median lines"
box_medians=$(grep -o 'class="box-median"' "$BOX_H" | wc -l | tr -d ' ' || true)
[ "$box_medians" -eq 3 ] ||
  fail "$BOX_H should draw one median per box"

# Image colorbars accept a title and explicit tick values.
IMSHOW=examples/output/imshow-colorbar.svg
grep -q 'class="colorbar imshow-colorbar"' "$IMSHOW" ||
  fail "$IMSHOW has no extended image colorbar"
grep -q 'data-tick-source="explicit"' "$IMSHOW" ||
  fail "$IMSHOW should use explicit colorbar ticks"
grep -q 'data-ticks="5"' "$IMSHOW" ||
  fail "$IMSHOW should draw five colorbar ticks"
imshow_labels=$(grep -o 'class="colorbar-label"' "$IMSHOW" | wc -l |
  tr -d ' ')
[ "$imshow_labels" -eq 5 ] ||
  fail "$IMSHOW has five ticks but $imshow_labels labels"
grep -q 'class="colorbar-title"' "$IMSHOW" ||
  fail "$IMSHOW has no colorbar title"
grep -q 'class="colorbar-title-background"[^>]*rx="5" fill="url(#hatch-2e-f8fafc)" fill-opacity="0.9" transform="rotate(-90 ' "$IMSHOW" ||
  fail "$IMSHOW should back its colorbar title"
grep -q 'class="colorbar-title-background"[^>]*stroke="#94a3b8" stroke-width="1.5" stroke-opacity="0.8"' "$IMSHOW" ||
  fail "$IMSHOW should outline its colorbar title background"
grep -q 'class="colorbar-title-background"[^>]*stroke-dasharray="2 3"' "$IMSHOW" ||
  fail "$IMSHOW should dot its colorbar title background"
grep -q 'class="heatmap-cell"[^>]*stroke="#334155" stroke-width="1.2" stroke-opacity="0.5" stroke-dasharray="2 3" stroke-linejoin="round"' "$IMSHOW" ||
  fail "$IMSHOW should style its heatmap cell outlines"
grep -q 'class="colorbar-frame"[^>]*rx="6"' "$IMSHOW" ||
  fail "$IMSHOW should round its colorbar frame"
grep -q 'class="heatmap-cell"[^>]*fill-opacity="0.5"' "$IMSHOW" ||
  fail "$IMSHOW should vary per-cell alpha"
grep -q 'class="heatmap-cell"[^>]*stroke-width="0.6"' "$IMSHOW" ||
  fail "$IMSHOW should vary per-cell outline width"
grep -q 'class="heatmap-cell"[^>]*stroke="#0f172a"' "$IMSHOW" ||
  fail "$IMSHOW should vary per-cell outline color"
grep -q 'class="heatmap-cell"[^>]*rx="2"' "$IMSHOW" ||
  fail "$IMSHOW should round heatmap cells"
grep -q 'class="heatmap-cell"[^>]*stroke-dasharray="2 3"' "$IMSHOW" ||
  fail "$IMSHOW should vary per-cell line styles"
grep -q 'class="heatmap-cell"[^>]*fill="url(#hatch' "$IMSHOW" ||
  fail "$IMSHOW should hatch heatmap cells"
grep -q 'class="colorbar-title-background"[^>]*stroke-linecap="square"' "$IMSHOW" ||
  fail "$IMSHOW should cap its colorbar title background"
grep -q 'class="colorbar-label-background"[^>]*stroke-linecap="round"' "$IMSHOW" ||
  fail "$IMSHOW should cap its colorbar tick backgrounds"
grep -q 'class="colorbar-label-background"[^>]*stroke-dasharray="6 4"' "$IMSHOW" ||
  fail "$IMSHOW should dash its colorbar tick backgrounds"
grep -q 'class="colorbar-title-background"[^>]*stroke-linejoin="round"' "$IMSHOW" ||
  fail "$IMSHOW should join its colorbar title box"
grep -q 'class="colorbar-label-background"[^>]*stroke-linejoin="bevel"' "$IMSHOW" ||
  fail "$IMSHOW should join its colorbar tick boxes"
imshow_tick_bg=$(grep -o 'class="colorbar-label-background"' "$IMSHOW" | wc -l | tr -d ' ')
[ "$imshow_tick_bg" -eq 5 ] ||
  fail "$IMSHOW should back every colorbar tick label"
grep -q 'class="colorbar-label-background"[^>]*rx="2" fill="url(#hatch-2e-f8fafc)" fill-opacity="0.85"' "$IMSHOW" ||
  fail "$IMSHOW should style colorbar tick backgrounds"
grep -q 'class="colorbar-label-background"[^>]*rx="6" fill="url(#hatch-2e-dcfce7)" fill-opacity="0.45" stroke="#047857"' "$IMSHOW" ||
  fail "$IMSHOW should vary colorbar tick background arrays"
grep -q 'class="colorbar-title"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2" stroke-opacity="0.85"' "$IMSHOW" ||
  fail "$IMSHOW should halo its colorbar title"
grep -q 'class="colorbar-label"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1.5" stroke-opacity="0.75"' "$IMSHOW" ||
  fail "$IMSHOW should halo its colorbar ticks"
grep -q 'class="colorbar-label"[^>]*paint-order="stroke" stroke="#dcfce7" stroke-width="3.5" stroke-opacity="0.5"' "$IMSHOW" ||
  fail "$IMSHOW should vary colorbar label halos per tick"
grep -q 'class="colorbar-label-background"[^>]*stroke="#047857" stroke-width="3" stroke-opacity="0.62"' "$IMSHOW" ||
  fail "$IMSHOW should vary colorbar tick outlines per tick"
grep -q 'class="heatmap" data-alpha="0.8"' "$IMSHOW" ||
  fail "$IMSHOW should apply an 0.8 heatmap alpha"
grep -q 'class="xlabel-background"[^>]*rx="4" fill="#f8fafc" fill-opacity="0.9" stroke="#94a3b8" stroke-width="1" stroke-opacity="0.75"' "$IMSHOW" ||
  fail "$IMSHOW should back its x label"
grep -q 'class="ylabel-background"[^>]*stroke="#94a3b8" stroke-width="1" stroke-opacity="0.7"' "$IMSHOW" ||
  fail "$IMSHOW should fade its y label outline"
grep -q 'class="xlabel-background"[^>]*rx="4" fill="#f8fafc" fill-opacity="0.9" stroke="#94a3b8" stroke-width="1" stroke-opacity="0.75"' "$IMSHOW" ||
  fail "$IMSHOW should share axis label background styling"
grep -q 'class="xlabel-background"[^>]*stroke-dasharray="6 4"' "$IMSHOW" ||
  fail "$IMSHOW should dash its x label box"
grep -q 'class="ylabel-background"[^>]*stroke-dasharray="2 3"' "$IMSHOW" ||
  fail "$IMSHOW should dot its y label box"
grep -q 'class="xlabel-background"[^>]*stroke-linejoin="round"' "$IMSHOW" ||
  fail "$IMSHOW should join its x label box"
grep -q 'class="ylabel-background"[^>]*stroke-linejoin="bevel"' "$IMSHOW" ||
  fail "$IMSHOW should join its y label box"
grep -q 'class="ylabel-background"[^>]*rx="4" fill="#f8fafc" fill-opacity="0.9"' "$IMSHOW" ||
  fail "$IMSHOW should back its y label"
imshow_faded=$(grep -o 'class="heatmap-cell"[^>]*fill-opacity="0.8"' "$IMSHOW" |
  wc -l | tr -d ' ')
[ "$imshow_faded" -gt 0 ] ||
  fail "$IMSHOW heatmap cells should carry the alpha opacity"
grep -q 'data-width="22"' "$IMSHOW" ||
  fail "$IMSHOW should expose its custom colorbar width"
grep -q 'class="colorbar-label"[^>]*font-size="10" fill="#7c2d12"' "$IMSHOW" ||
  fail "$IMSHOW should style colorbar tick labels"
grep -q 'class="colorbar-label"[^>]*font-size="12" fill="#1d4ed8"' "$IMSHOW" ||
  fail "$IMSHOW should style colorbar tick labels"
grep -q 'class="colorbar-label"[^>]*fill="#047857"[^>]*fill-opacity="0.45"' "$IMSHOW" ||
  fail "$IMSHOW should vary colorbar tick label arrays"
grep -q 'class="colorbar-title"[^>]*font-size="14" fill="#1f2937"' "$IMSHOW" ||
  fail "$IMSHOW should style its colorbar title"
grep -q 'class="colorbar-frame"[^>]*stroke="#7c2d12" stroke-width="2"' "$IMSHOW" ||
  fail "$IMSHOW should style its colorbar frame"
grep -q 'class="colorbar-tick" x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*"' "$IMSHOW" ||
  fail "$IMSHOW should draw colorbar ticks"
grep -q 'class="colorbar-tick"[^>]*stroke-width="3"[^>]*stroke-linecap="butt"' "$IMSHOW" ||
  fail "$IMSHOW should style colorbar tick widths and caps"
grep -q 'class="colorbar-tick"[^>]*stroke-opacity="0.65"' "$IMSHOW" ||
  fail "$IMSHOW should fade colorbar tick lines"
grep -q 'class="colorbar-tick"[^>]*stroke-dasharray="6 4"' "$IMSHOW" ||
  fail "$IMSHOW should dash colorbar tick lines"
grep -q 'class="colorbar-tick"[^>]*stroke-dasharray="2 3"' "$IMSHOW" ||
  fail "$IMSHOW should vary colorbar tick dashes"
grep -q 'class="colorbar-tick"[^>]*stroke-opacity="0.25"' "$IMSHOW" ||
  fail "$IMSHOW should fade colorbar tick lines independently"
grep -q 'class="colorbar-label"[^>]*fill-opacity="0.5"' "$IMSHOW" ||
  fail "$IMSHOW should fade colorbar labels independently"
grep -q 'class="colorbar-label"[^>]*font-weight="bold"' "$IMSHOW" ||
  fail "$IMSHOW should bold its colorbar labels"
grep -q 'class="colorbar-title"[^>]*font-weight="bold"' "$IMSHOW" ||
  fail "$IMSHOW should bold its colorbar title"
grep -q 'class="colorbar-label"[^>]*transform="rotate([^)]*)"' "$IMSHOW" ||
  fail "$IMSHOW should rotate its colorbar labels"
grep -q 'class="colorbar-label"[^>]*>0.25</text>' "$IMSHOW" ||
  fail "$IMSHOW should format colorbar labels"
grep -q 'class="colorbar-frame"[^>]*stroke-opacity="0.65"' "$IMSHOW" ||
  fail "$IMSHOW should fade its colorbar frame"
grep -q 'class="colorbar-label"[^>]*font-style="italic" fill-opacity="0.85"' "$IMSHOW" ||
  fail "$IMSHOW should italicize and fade colorbar labels"
grep -q 'class="colorbar-title"[^>]*font-style="italic" fill-opacity="0.9"' "$IMSHOW" ||
  fail "$IMSHOW should italicize and fade its colorbar title"
grep -q 'class="colorbar-frame"[^>]*stroke-dasharray="6 4"' "$IMSHOW" ||
  fail "$IMSHOW should dash its colorbar frame"
grep -q 'class="colorbar-frame"[^>]*stroke-linejoin="round"' "$IMSHOW" ||
  fail "$IMSHOW should join its colorbar frame"
grep -q 'class="colorbar-frame"[^>]*stroke-linecap="square"' "$IMSHOW" ||
  fail "$IMSHOW should cap its colorbar frame"

# Asymmetric error bars must expose both modes.
ERRORBAR=examples/output/errorbar.svg
grep -q 'data-yerr-mode="asymmetric"' "$ERRORBAR" ||
  fail "$ERRORBAR should use asymmetric y errors"
grep -q 'class="line"[^>]*stroke-linecap="butt" stroke-linejoin="bevel"' "$ERRORBAR" ||
  fail "$ERRORBAR should style line caps and joins"
grep -q 'data-xerr-mode="asymmetric"' "$ERRORBAR" ||
  fail "$ERRORBAR should use asymmetric x errors"
grep -q 'data-errorevery="2" data-error-points="3"' "$ERRORBAR" ||
  fail "$ERRORBAR should draw every second error bar"
errorbar_lines=$(grep -o 'class="errorbar"' "$ERRORBAR" | wc -l | tr -d ' ')
[ "$errorbar_lines" -eq 6 ] ||
  fail "$ERRORBAR should draw six error-bar segments for three points"
errorbar_marker=$(grep -o '<circle class="marker"[^>]*/>' "$ERRORBAR" | head -1)
[ -n "$errorbar_marker" ] || fail "$ERRORBAR has no markers"
printf '%s\n' "$errorbar_marker" | grep -q 'fill="url(#hatch-2e-ffffff)"' ||
  fail "$ERRORBAR markers should have a white face"
grep -q '<pattern id="hatch-2e-ffffff"' "$ERRORBAR" ||
  fail "$ERRORBAR should hatch marker faces"
printf '%s\n' "$errorbar_marker" | grep -q 'stroke="#1f77b4"' ||
  fail "$ERRORBAR markers should have a blue edge"
grep -q 'class="marker"[^>]*stroke-opacity="0.4"' "$ERRORBAR" ||
  fail "$ERRORBAR should fade marker outlines"
grep -q 'class="marker"[^>]*stroke-linecap="square"' "$ERRORBAR" ||
  fail "$ERRORBAR should cap marker outlines"
grep -q 'class="line"[^>]*stroke-opacity="0.45"' "$ERRORBAR" ||
  fail "$ERRORBAR should fade its line independently"
grep -q 'class="marker"[^>]*fill-opacity="0.3"' "$ERRORBAR" ||
  fail "$ERRORBAR should fade marker fills"
errorbar_sizes=$(grep -o 'class="marker"[^>]*r="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*r="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_sizes" -ge 2 ] ||
  fail "$ERRORBAR should vary marker sizes per point"
grep -q 'class="errorbar"[^>]*stroke-dasharray="2 3"' "$ERRORBAR" ||
  fail "$ERRORBAR should dot some error strokes"
grep -q 'class="errorbar-cap"[^>]*stroke-linecap="square"' "$ERRORBAR" ||
  fail "$ERRORBAR should use square error caps"
grep -q 'class="errorbar-cap"[^>]*stroke="#991b1b" stroke-width="1" stroke-opacity="0.4" stroke-linecap="round"' "$ERRORBAR" ||
  fail "$ERRORBAR should style caps independently per point"
grep -q 'class="errorbar-cap"[^>]*stroke="#5b21b6" stroke-width="2" stroke-opacity="0.6" stroke-linecap="butt"' "$ERRORBAR" ||
  fail "$ERRORBAR should vary cap colors and widths"
grep -q 'class="errorbar-cap"[^>]*stroke-dasharray="6 4"' "$ERRORBAR" ||
  fail "$ERRORBAR should dash error caps and vary per-point styles"
grep -q 'class="errorbar"[^>]*stroke-opacity="0.8"' "$ERRORBAR" ||
  fail "$ERRORBAR should fade its error strokes"
errorbar_faces=$(grep -o 'class="marker"[^>]*fill="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_faces" -ge 2 ] ||
  fail "$ERRORBAR should vary marker faces per point"
errorbar_edges=$(grep -o 'class="marker"[^>]*stroke="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_edges" -ge 2 ] ||
  fail "$ERRORBAR should vary marker edges per point"
errorbar_widths=$(grep -o 'class="errorbar"[^>]*stroke-width="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_widths" -ge 2 ] ||
  fail "$ERRORBAR should vary error line widths per point"
grep -q 'data-lolims="true" data-uplims="true"' "$ERRORBAR" ||
  fail "$ERRORBAR should expose limit flags"
errorbar_limits=$(grep -o 'class="errorbar-limit-[a-z]*"' "$ERRORBAR" |
  wc -l | tr -d ' ')
[ "$errorbar_limits" -eq 5 ] ||
  fail "$ERRORBAR should draw five limit arrowheads"
errorbar_caps=$(grep -o 'class="errorbar-cap"' "$ERRORBAR" | wc -l |
  tr -d ' ')
[ "$errorbar_caps" -eq 7 ] ||
  fail "$ERRORBAR should draw seven ordinary caps after limits"
errorbar_cap_widths=$(grep -o 'class="errorbar-cap" x1="[^"]*"[^>]*x2="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*x1="([^"]*)"[^>]*x2="([^"]*)"/\1 \2/' |
  awk '{ d=$2-$1; if (d<0) d=-d; print d }' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_cap_widths" -ge 3 ] ||
  fail "$ERRORBAR should vary cap widths per point"
errorbar_marker_widths=$(grep -o 'class="marker"[^>]*stroke-width="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_marker_widths" -ge 3 ] ||
  fail "$ERRORBAR should vary marker outline widths"
grep -q 'class="marker"[^>]*stroke-linejoin="bevel"' "$ERRORBAR" ||
  fail "$ERRORBAR should vary errorbar marker joins"
grep -q 'class="marker"[^>]*stroke-dasharray="6 4"' "$ERRORBAR" ||
  fail "$ERRORBAR should vary errorbar marker outline dashes"
grep -q 'data-xlolims="true" data-xuplims="true"' "$ERRORBAR" ||
  fail "$ERRORBAR should expose x limit flags"
errorbar_colors=$(grep -o 'class="errorbar"[^>]*stroke="[^"]*"' "$ERRORBAR" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$errorbar_colors" -ge 2 ] ||
  fail "$ERRORBAR should vary error colors per point"
errorbar_xlimits=$(grep -o 'class="errorbar-limit-\(left\|right\)"' "$ERRORBAR" |
  wc -l | tr -d ' ')
[ "$errorbar_xlimits" -eq 2 ] ||
  fail "$ERRORBAR should draw two horizontal limit arrowheads"

# Complementary ECDF steps count down and expose their mode.
ECDF=examples/output/ecdf-complementary.svg
grep -q 'class="series series-step" data-ecdf="true" data-complementary="true"' \
  "$ECDF" || fail "$ECDF is not a complementary ECDF"
grep -q 'class="series series-step"' "$ECDF" ||
  fail "$ECDF has no step series"
grep -q 'class="legend"' "$ECDF" ||
  fail "$ECDF has no legend"
ecdf_markers=$(grep -o 'class="marker"' "$ECDF" | wc -l | tr -d ' ')
[ "$ecdf_markers" -ge 4 ] ||
  fail "$ECDF should mark its samples"
grep -q 'class="line"[^>]*stroke-linecap="square" stroke-linejoin="bevel"' "$ECDF" ||
  fail "$ECDF should style line caps and joins"
grep -q 'class="line"[^>]*stroke-opacity="0.5"' "$ECDF" ||
  fail "$ECDF should fade its line independently"
grep -q 'class="marker"[^>]*stroke-linejoin="round"' "$ECDF" ||
  fail "$ECDF should round marker outlines"
grep -q 'class="marker"[^>]*stroke-linecap="round"' "$ECDF" ||
  fail "$ECDF should cap marker outlines"
grep -q 'class="marker"[^>]*stroke-dasharray="6 4"' "$ECDF" ||
  fail "$ECDF should dash marker outlines"
grep -q 'class="marker"[^>]*fill="url(#hatch-2e-ffffff)"' "$ECDF" ||
  fail "$ECDF markers should use a white face"
grep -q 'class="marker"[^>]*fill="url(#hatch-2e-fef3c7)"' "$ECDF" ||
  fail "$ECDF markers should vary face colors"
grep -q '<pattern id="hatch-2e-fef3c7"' "$ECDF" ||
  fail "$ECDF should hatch marker faces"
grep -q 'class="marker"[^>]*stroke="#991b1b" stroke-width="2"' "$ECDF" ||
  fail "$ECDF markers should use a styled outline"
grep -q 'class="marker"[^>]*stroke-opacity="0.5"' "$ECDF" ||
  fail "$ECDF should fade marker outlines"
grep -q 'class="marker"[^>]*fill-opacity="0.6"' "$ECDF" ||
  fail "$ECDF should fade marker fills"
grep -q '<rect class="marker"' "$ECDF" ||
  fail "$ECDF should mix square markers"
grep -q 'class="marker"[^>]*stroke="#7c2d12" stroke-width="1"' "$ECDF" ||
  fail "$ECDF should vary marker outlines"
grep -q 'rotate(15 ' "$ECDF" ||
  fail "$ECDF should rotate some markers"

# Annotations with a background expose a box behind the text.
ANNOTATIONS=examples/output/annotations.svg
grep -q 'class="annotation-background"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS has no annotation background"
grep -q 'class="annotation-text"[^>]*font-weight="bold"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should render a bold annotation"
grep -q 'class="annotation-background" x="[^"]*" y="[^"]*" width="[^"]*" height="[^"]*" rx="8" fill="url(#hatch-2f-ffffff)" fill-opacity="0.9" stroke="#d62728" stroke-width="2" stroke-dasharray="6 4"' \
  "$ANNOTATIONS" || fail "$ANNOTATIONS background styling is incomplete"
grep -q 'class="annotation-background"[^>]*stroke="#d62728" stroke-width="2" stroke-dasharray="6 4" stroke-opacity="0.8"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should fade its annotation outline"
grep -q 'class="annotation-background"[^>]*stroke-linejoin="round" stroke-linecap="square"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should join/cap its annotation background"
grep -q 'class="annotation-arrow-head"[^>]*stroke-linejoin="round"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should round arrowhead joins"
grep -q 'class="annotation-arrow-head"[^>]*stroke-dasharray="6 4"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should dash arrowhead outlines"
grep -q 'class="annotation-text"[^>]*font-style="italic"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should italicize one label"
grep -q 'class="annotation-text"[^>]*fill-opacity="0.85"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should fade one label"
grep -q 'class="annotation-text"[^>]*transform="rotate(-12 ' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS has no rotated annotation"
grep -q 'class="annotation-arrow"[^>]*stroke-dasharray="6 4"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should dash its arrow"
grep -q 'class="annotation-arrow"[^>]*stroke-linecap="square"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should use square arrow caps"
grep -q 'class="annotation-arrow"[^>]*stroke-opacity="0.7"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should fade its arrow"
grep -q 'class="annotation-arrow-head"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should draw a styled arrow head"
grep -q 'class="annotation-text"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="2.5" stroke-opacity="0.8"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should halo its annotated text"
grep -q 'class="annotation-arrow-head"[^>]*stroke="#7f1d1d" stroke-width="1.5"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should outline its arrow head"
grep -q 'class="annotation-arrow-head"[^>]*fill="url(#hatch-2f-fca5a5)" fill-opacity="0.55" stroke="#7f1d1d" stroke-width="1.5" stroke-opacity="0.6"' "$ANNOTATIONS" ||
  fail "$ANNOTATIONS should fade its arrow head independently"

# axline must be clipped, omit polar output, and rotate y tick labels.
AXLINE=examples/output/axline.svg
grep -q 'class="series series-axline"' "$AXLINE" ||
  fail "$AXLINE has no axline series"
grep -q 'class="reference axline"' "$AXLINE" ||
  fail "$AXLINE has no clipped reference line"
grep -q 'data-clipped="true"' "$AXLINE" ||
  fail "$AXLINE axline should be clipped to the plot"
grep -q 'transform="rotate(30 ' "$AXLINE" ||
  fail "$AXLINE should rotate y tick labels"
grep -q 'class="series series-axhline" data-xmin="0" data-xmax="1"' "$AXLINE" ||
  fail "$AXLINE default axhline should still span the full axes"
grep -q 'class="series series-axvline" data-ymin="0" data-ymax="1"' "$AXLINE" ||
  fail "$AXLINE default axvline should still span the full axes"
if grep -Eqi 'nan|inf' "$AXLINE"; then
  fail "$AXLINE contains non-finite geometry"
fi

# Fractional reference spans, masked fill bands, and independent grid styles.
CONTROLS=examples/output/cartesian-controls.svg
grep -q 'class="series series-fill" data-where="masked" data-interpolate="true"' \
  "$CONTROLS" || fail "$CONTROLS has no masked fill series"
fill_segments=$(grep -o 'data-segments="[0-9]*"' "$CONTROLS" | head -1 |
  tr -dc '0-9')
[ -n "$fill_segments" ] || fail "$CONTROLS has no fill segment count"
[ "$fill_segments" -ge 2 ] ||
  fail "$CONTROLS masked fill should split into multiple bands"
fill_polygons=$(grep -o 'class="fill-between"' "$CONTROLS" | wc -l |
  tr -d ' ')
[ "$fill_polygons" -eq "$fill_segments" ] ||
  fail "$CONTROLS has $fill_segments fill segments but $fill_polygons polygons"
grep -q '<pattern id="hatch-' "$CONTROLS" ||
  fail "$CONTROLS has no hatch pattern definitions"
fill_hatched=$(grep -o 'class="fill-between"[^>]*fill="url(#hatch-' "$CONTROLS" |
  wc -l | tr -d ' ')
[ "$fill_hatched" -eq "$fill_segments" ] ||
  fail "$CONTROLS fill segments should use their hatch pattern"
grep -q 'class="fill-between"[^>]*stroke="#1d4ed8" stroke-width="2" stroke-dasharray="6 4" stroke-opacity="0.8" stroke-linejoin="round" stroke-linecap="square"' "$CONTROLS" ||
  fail "$CONTROLS should style its fill boundaries"
grep -q 'class="reference"[^>]*stroke-linecap="round" stroke-linejoin="bevel"' "$CONTROLS" ||
  fail "$CONTROLS should style reference line joins"
span_hatched=$(grep -o 'class="span ax[hv]span"[^>]*fill="url(#hatch-' \
  "$CONTROLS" | wc -l | tr -d ' ')
[ "$span_hatched" -eq 2 ] ||
  fail "$CONTROLS should hatch both shaded spans"
grep -q 'class="span axhspan"[^>]*stroke="#b45309" stroke-width="2" stroke-opacity="0.4" stroke-linejoin="round" stroke-dasharray="6 4" stroke-linecap="square"' "$CONTROLS" ||
  fail "$CONTROLS should outline its horizontal span"
grep -q 'class="span axvspan"[^>]*stroke="#047857" stroke-width="2.5" stroke-opacity="0.5" stroke-linejoin="bevel" stroke-dasharray="2 3" stroke-linecap="round"' "$CONTROLS" ||
  fail "$CONTROLS should outline its vertical span"
grep -q 'class="span axhspan"[^>]*rx="6"' "$CONTROLS" ||
  fail "$CONTROLS should round horizontal span corners"
grep -q 'class="reference"[^>]*stroke-linecap="round"' "$CONTROLS" ||
  fail "$CONTROLS should cap reference lines"
grep -q 'class="reference"[^>]*stroke-linecap="square"' "$CONTROLS" ||
  fail "$CONTROLS should vary reference caps"
grep -q 'class="series series-axhline" data-xmin="0.06" data-xmax="0.4"' \
  "$CONTROLS" || fail "$CONTROLS has no fractional axhline span"
grep -q 'class="series series-axvline" data-ymin="0.18" data-ymax="0.82"' \
  "$CONTROLS" || fail "$CONTROLS has no fractional axvline span"
grep -q '<g class="grid" stroke="#cbd5e1" stroke-width="1" stroke-opacity="0.75" stroke-linecap="round">' \
  "$CONTROLS" || fail "$CONTROLS has no custom-opacity major grid"
grep -q '<line[^>]*stroke="#94a3b8" stroke-opacity="0.55"' "$CONTROLS" ||
  fail "$CONTROLS should style x grid lines"
grep -q '<g class="grid-minor" stroke="#e2e8f0" stroke-width="0.6" stroke-dasharray="2 3" stroke-opacity="0.4" stroke-linecap="square">' \
  "$CONTROLS" || fail "$CONTROLS has no independently styled minor grid"
grep -q 'class="minor-grid-line"[^>]*stroke="#f1f5f9" stroke-opacity="0.2"' "$CONTROLS" ||
  fail "$CONTROLS should style minor x grid lines"
grep -E 'class="reference"' "$CONTROLS" | head -1 | awk '
  {
    if (!match($0, /x1="[^"]*"/)) exit 1
    x1 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (!match($0, /x2="[^"]*"/)) exit 1
    x2 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (x2 <= x1 || x2 - x1 >= 696) exit 1
  }
' || fail "$CONTROLS fractional axhline should be shorter than the plot width"

# Horizontal histograms place counts on x and bin edges on y.
HIST_H=examples/output/histogram-horizontal.svg
grep -q 'class="series series-hist" data-label="1800 samples" data-orientation="horizontal"' \
  "$HIST_H" || fail "$HIST_H is not a horizontal histogram"
hist_bins=$(grep -o 'class="hist-bin"' "$HIST_H" | wc -l | tr -d ' ')
[ "$hist_bins" -gt 0 ] || fail "$HIST_H has no histogram bins"
grep -o '<rect class="hist-bin"[^>]*/>' "$HIST_H" | awk '
  {
    if (!match($0, /width="[^"]*"/)) exit 1
    width = substr($0, RSTART + 7, RLENGTH - 8) + 0
    if (!match($0, /height="[^"]*"/)) exit 1
    height = substr($0, RSTART + 8, RLENGTH - 9) + 0
    if (width <= 0 || height <= 0) exit 1
  }
' || fail "$HIST_H has a degenerate horizontal histogram bin"

# Styled stems expose their base and marker/line style and draw both parts.
STEM=examples/output/stem.svg
grep -q 'class="series series-stem" data-base="0.5" data-marker="diamond" data-linestyle="solid"' \
  "$STEM" || fail "$STEM is missing styled stem metadata"
stem_lines=$(grep -o 'class="stem-line"' "$STEM" | wc -l | tr -d ' ')
stem_markers=$(grep -o 'class="stem-marker"' "$STEM" | wc -l | tr -d ' ')
[ "$stem_lines" -gt 0 ] && [ "$stem_lines" -eq "$stem_markers" ] ||
  fail "$STEM should draw one marker per stem line"
stem_widths=$(grep -o 'class="stem-line"[^>]*stroke-width="[^"]*"' "$STEM" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stem_widths" -ge 3 ] ||
  fail "$STEM should vary stem line widths"
grep -q 'class="stem-line"[^>]*stroke-linecap="round"' "$STEM" ||
  fail "$STEM should round stem line caps"
grep -q 'class="stem-marker"[^>]*stroke-linejoin="bevel"' "$STEM" ||
  fail "$STEM should vary stem marker edge joins"
grep -q 'class="stem-marker"[^>]*stroke-linecap="round"' "$STEM" ||
  fail "$STEM should cap stem marker outlines"
grep -q 'class="stem-marker"[^>]*stroke-dasharray="2 3"' "$STEM" ||
  fail "$STEM should vary stem marker outline dashes"
stem_sizes=$(grep -o 'class="stem-marker" points="[^"]*"' "$STEM" | sort -u | wc -l | tr -d ' ')
[ "$stem_sizes" -ge 3 ] ||
  fail "$STEM should vary stem marker sizes"
stem_edge_widths=$(grep -o 'class="stem-marker"[^>]*stroke-width="[^"]*"' "$STEM" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stem_edge_widths" -ge 3 ] ||
  fail "$STEM should vary marker edge widths"
stem_fills=$(grep -o 'class="stem-marker"[^>]*fill="[^"]*"' "$STEM" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stem_fills" -ge 2 ] ||
  fail "$STEM should vary marker face colors"
grep -q 'class="stem-marker"[^>]*fill="url(#hatch' "$STEM" ||
  fail "$STEM should hatch marker faces"
grep -q 'stroke-dasharray="6 4"' "$STEM" ||
  fail "$STEM should use the dashed stem style"
grep -q 'class="stem-marker"[^>]*stroke-opacity="0.4"' "$STEM" ||
  fail "$STEM should fade marker outlines"
grep -q 'class="stem-marker"[^>]*fill-opacity="0.3"' "$STEM" ||
  fail "$STEM should fade marker fills"
grep -q 'rotate(90 ' "$STEM" ||
  fail "$STEM should rotate marker shapes"
grep -q '<polygon class="stem-marker"' "$STEM" ||
  fail "$STEM should use diamond stem markers"
grep -q 'class="stem-baseline"[^>]*stroke="#0f766e" stroke-width="2" stroke-dasharray="1.5 3" stroke-opacity="0.7"' "$STEM" ||
  fail "$STEM should draw a styled baseline"
stem_colors=$(grep -o 'class="stem-line"[^>]*stroke="#[0-9a-f]*"' "$STEM" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stem_colors" -ge 8 ] ||
  fail "$STEM should vary stem line colors"
grep -q 'class="stem-line"[^>]*stroke-opacity="0.35"' "$STEM" ||
  fail "$STEM should fade its first stem"
stem_marker_shapes=$(grep -o '<\(circle\|rect\|polygon\) class="stem-marker"' "$STEM" |
  sort -u | wc -l | tr -d ' ')
[ "$stem_marker_shapes" -ge 3 ] ||
  fail "$STEM should vary stem marker shapes"
stem_edges=$(grep -o 'class="stem-marker"[^>]*stroke="#[0-9a-f]*"' "$STEM" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stem_edges" -ge 2 ] ||
  fail "$STEM should vary stem marker edge colors"
grep -q '<polygon class="stem-marker"[^>]*fill="url(#hatch-2f-ffffff)"[^>]*stroke="#8c564b"' \
  "$STEM" || fail "$STEM should style its diamond markers"

# Horizontal stems grow along x and expose their orientation.
STEM_H=examples/output/stem-horizontal.svg
grep -q 'class="series series-stem"[^>]*data-orientation="horizontal"' \
  "$STEM_H" || fail "$STEM_H is not a horizontal stem plot"
stem_h_lines=$(grep -o '<line class="stem-line"[^>]*/>' "$STEM_H" | wc -l |
  tr -d ' ')
[ "$stem_h_lines" -eq 6 ] || fail "$STEM_H should draw six stems"
grep -o '<line class="stem-line"[^>]*/>' "$STEM_H" | awk '
  {
    if (!match($0, /y1="[^"]*"/)) exit 1
    y1 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (!match($0, /y2="[^"]*"/)) exit 1
    y2 = substr($0, RSTART + 4, RLENGTH - 5) + 0
    if (y1 != y2) exit 1
  }
' || fail "$STEM_H contains a non-horizontal stem"
grep -q '<polygon class="stem-marker"[^>]*fill="#ffffff" stroke="#0f766e"' \
  "$STEM_H" || fail "$STEM_H markers are not styled"

# Cartesian quiver glyph groups must agree with their decimation metadata.
QUIVER_CART=examples/output/quiver.svg
grep -q 'class="series series-quiver"' "$QUIVER_CART" ||
  fail "$QUIVER_CART has no quiver series"
quiver_count=$(grep -o 'data-count="[0-9]*"' "$QUIVER_CART" | head -1 |
  tr -dc '0-9')
quiver_drawn=$(grep -o 'data-drawn="[0-9]*"' "$QUIVER_CART" | head -1 |
  tr -dc '0-9')
quiver_heads=$(grep -o 'class="quiver-head"' "$QUIVER_CART" | wc -l |
  tr -d ' ')
[ -n "$quiver_count" ] && [ -n "$quiver_drawn" ] ||
  fail "$QUIVER_CART is missing quiver count metadata"
[ "$quiver_heads" -eq "$quiver_drawn" ] ||
  fail "$QUIVER_CART has $quiver_drawn drawn vectors but $quiver_heads heads"
[ "$quiver_drawn" -le "$quiver_count" ] ||
  fail "$QUIVER_CART drew more arrows than its input"
grep -q 'data-scale-mode="auto"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should advertise its automatic scale"
grep -q 'data-pivot="middle"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should advertise its middle pivot"
grep -q 'class="quiver-head"[^>]*fill="url(#hatch' "$QUIVER_CART" ||
  fail "$QUIVER_CART should hatch quiver heads"
grep -q 'data-headwidth="0.7"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should expose its first head width"
quiver_colors=$(grep -o 'class="quiver-shaft"[^>]*stroke="[^"]*"' "$QUIVER_CART" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_colors" -ge 2 ] ||
  fail "$QUIVER_CART should vary colors per arrow"
quiver_head_colors=$(grep -o 'class="quiver-head"[^>]*fill="[^"]*"' "$QUIVER_CART" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_head_colors" -eq 2 ] ||
  fail "$QUIVER_CART should vary head colors"
quiver_head_edges=$(grep -o 'class="quiver-head"[^>]*stroke="[^"]*"' "$QUIVER_CART" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_head_edges" -eq 2 ] ||
  fail "$QUIVER_CART should vary head outlines"
grep -q 'class="quiver-shaft"[^>]*stroke-linecap="square"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should use square shaft caps"
grep -q 'class="quiver-shaft"[^>]*stroke-linecap="round"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should vary quiver caps"
grep -q 'class="quiver-head"[^>]*stroke-linejoin="round"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should round arrowhead joins"
grep -q 'class="quiver-shaft"[^>]*stroke-dasharray="6 4"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should dash quiver shafts"
grep -q 'class="quiver-head"[^>]*stroke-dasharray="6 4"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should dash arrowhead outlines"
grep -q 'class="quiver-shaft"[^>]*stroke-opacity="0.5"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should fade shafts independently"
grep -q 'class="quiver-head"[^>]*fill-opacity="0.6"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should fade head fills"
grep -q 'class="quiver-head"[^>]*stroke-opacity="0.7"' "$QUIVER_CART" ||
  fail "$QUIVER_CART should fade head outlines"
quiver_head_shapes=$(grep -o 'class="quiver-head" points="[^"]*"' "$QUIVER_CART" |
  sort -u | wc -l | tr -d ' ')
[ "$quiver_head_shapes" -ge 3 ] ||
  fail "$QUIVER_CART should vary head sizes per arrow"
quiver_widths=$(grep -o 'class="quiver-shaft"[^>]*stroke-width="[^"]*"' "$QUIVER_CART" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_widths" -ge 2 ] ||
  fail "$QUIVER_CART should vary widths per arrow"
quiver_alphas=$(grep -o 'class="quiver-shaft"[^>]*stroke-opacity="[^"]*"' "$QUIVER_CART" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$quiver_alphas" -ge 3 ] ||
  fail "$QUIVER_CART should vary opacity per arrow"
grep -q 'class="legend"' "$QUIVER_CART" ||
  fail "$QUIVER_CART has no legend"
angled=$(grep -o 'class="quiver-arrow"[^>]*data-angle="[^"]*"' "$QUIVER_CART" |
  wc -l | tr -d ' ')
[ "$angled" -eq "$quiver_drawn" ] ||
  fail "$QUIVER_CART arrows are missing data-angle metadata"
if grep -Eqi 'nan|inf' "$QUIVER_CART"; then
  fail "$QUIVER_CART contains non-finite geometry"
fi

QUIVER_UV=examples/output/quiver-uv.svg
grep -q 'class="series series-quiver"[^>]*data-angles="uv"' "$QUIVER_UV" ||
  fail "$QUIVER_UV should use uv angles"
quiver_uv_drawn=$(grep -o 'data-drawn="[0-9]*"' "$QUIVER_UV" | head -1 |
  tr -dc '0-9')
quiver_uv_heads=$(grep -o 'class="quiver-head"' "$QUIVER_UV" | wc -l |
  tr -d ' ')
[ -n "$quiver_uv_drawn" ] && [ "$quiver_uv_heads" -eq "$quiver_uv_drawn" ] ||
  fail "$QUIVER_UV arrow heads do not match its drawn count"
grep -q 'class="quiver-shaft"[^>]*stroke="#b91c1c"[^>]*stroke-opacity="0.5"' "$QUIVER_UV" ||
  fail "$QUIVER_UV should style shafts from scalar fallbacks"
grep -q 'class="quiver-head"[^>]*fill="#047857" fill-opacity="0.75" stroke="#0f172a" stroke-width="1.5" stroke-opacity="0.75"' "$QUIVER_UV" ||
  fail "$QUIVER_UV should style heads from scalar fallbacks"

# Hexbin cells, counts, and colorbar labels must stay consistent.
HEXBIN=examples/output/hexbin.svg
grep -q 'class="series series-hexbin"' "$HEXBIN" ||
  fail "$HEXBIN has no hexbin series"
hexbin_points=$(grep -o 'data-points="[0-9]*"' "$HEXBIN" | head -1 |
  tr -dc '0-9')
hexbin_cells=$(grep -o 'class="hexbin-cell"' "$HEXBIN" | wc -l |
  tr -d ' ')
hexbin_bins=$(grep -o 'data-bins="[0-9]*"' "$HEXBIN" | head -1 |
  tr -dc '0-9')
[ -n "$hexbin_points" ] && [ -n "$hexbin_bins" ] ||
  fail "$HEXBIN is missing hexbin metadata"
[ "$hexbin_cells" -eq "$hexbin_bins" ] ||
  fail "$HEXBIN reports $hexbin_bins bins but draws $hexbin_cells cells"
[ "$hexbin_cells" -gt 0 ] || fail "$HEXBIN has no drawn cells"
hexbin_sum=$(grep -o 'class="hexbin-cell"[^>]*data-count="[0-9]*"' "$HEXBIN" |
  sed -E 's/.*data-count="([0-9]+)"/\1/' |
  awk '{ total += $1 } END { print total + 0 }')
[ "$hexbin_sum" -gt 0 ] && [ "$hexbin_sum" -le "$hexbin_points" ] ||
  fail "$HEXBIN cell counts do not fit its input point count"
grep -q 'class="hexbin-cell"[^>]*stroke-opacity="0.45"' "$HEXBIN" ||
  fail "$HEXBIN should fade cell outlines"
grep -q 'class="hexbin-cell"[^>]*fill="url(#hatch' "$HEXBIN" ||
  fail "$HEXBIN should hatch hexbin cells"
grep -q 'class="hexbin-cell"[^>]*stroke-linejoin="round"' "$HEXBIN" ||
  fail "$HEXBIN should join cell outlines"
grep -q 'class="hexbin-cell"[^>]*stroke-linecap="round"' "$HEXBIN" ||
  fail "$HEXBIN should cap cell outlines"
grep -q 'class="hexbin-cell"[^>]*stroke-dasharray="2 3"' "$HEXBIN" ||
  fail "$HEXBIN should dot cell outlines"
grep -q 'class="colorbar hexbin-colorbar"' "$HEXBIN" ||
  fail "$HEXBIN has no count colorbar"
grep -q 'class="series series-hexbin"[^>]*data-norm="log"' "$HEXBIN" ||
  fail "$HEXBIN should use log count normalization"
hexbin_ticks=$(grep -o 'data-ticks="[0-9]*"' "$HEXBIN" | head -1 |
  tr -dc '0-9')
hexbin_labels=$(grep -o 'class="colorbar-label"' "$HEXBIN" | wc -l |
  tr -d ' ')
[ "$hexbin_labels" -eq "$hexbin_ticks" ] ||
  fail "$HEXBIN has $hexbin_ticks colorbar ticks but $hexbin_labels labels"
if grep -Eqi 'nan|inf' "$HEXBIN"; then
  fail "$HEXBIN contains non-finite geometry"
fi

# Custom image extents and origins must survive into the SVG contract.
HEATMAP_EXTENT=examples/output/heatmap-extent.svg
grep -q 'class="heatmap" data-origin="lower" data-extent="100,280,20,70"' \
  "$HEATMAP_EXTENT" || fail "$HEATMAP_EXTENT is missing extent/origin metadata"
extent_cells=$(grep -o 'class="heatmap-cell"' "$HEATMAP_EXTENT" | wc -l |
  tr -d ' ')
[ "$extent_cells" -eq 54 ] ||
  fail "$HEATMAP_EXTENT should draw 54 extent-mapped cells"
grep -q 'class="colorbar"' "$HEATMAP_EXTENT" ||
  fail "$HEATMAP_EXTENT has no colorbar"

# Explicit contour coordinates must produce real isolines and labels.
CONTOUR_COORDS=examples/output/contour-coords.svg
grep -q 'class="contour-label"[^>]*font-size="11" fill="#1e3a8a"[^>]*>0.20</text>' \
  "$CONTOUR_COORDS" || fail "$CONTOUR_COORDS should style contour labels"
grep -q 'class="contour-label"[^>]*font-weight="bold"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should bold contour labels"
grep -q 'class="contour-label"[^>]*transform="rotate([^)]*)"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should rotate contour labels"
grep -q 'class="contour-label"[^>]*font-style="italic"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should italicize contour labels"
grep -q 'class="contour-label-background"[^>]*rx="6"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should vary contour label box corners"
grep -q 'class="contour-label-background"[^>]*stroke-linecap="square"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should cap contour label boxes"
grep -q 'class="contour-label-background"[^>]*fill="#eff6ff" fill-opacity="0.8" stroke="#1d4ed8" stroke-width="1"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should style per-level label backgrounds"
grep -q 'class="contour-label-background"[^>]*stroke-opacity="0.5" stroke-dasharray="2 3" stroke-linejoin="bevel"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should vary label background alpha, dash, and join"
contour_widths=$(grep -o 'class="contour-segment"[^>]*stroke-width="[^"]*"' "$CONTOUR_COORDS" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$contour_widths" -ge 3 ] ||
  fail "$CONTOUR_COORDS should vary contour line widths"
grep -q 'class="contour-segment"[^>]*stroke-dasharray="6 4"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should draw dashed contour levels"
grep -q 'class="contour-segment"[^>]*stroke-dasharray="2 3"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should draw dotted contour levels"
grep -q 'class="contour"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS has no contour series"
contour_colors=$(grep -o 'class="contour-segment"[^>]*stroke="[^"]*"' "$CONTOUR_COORDS" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$contour_colors" -ge 3 ] ||
  fail "$CONTOUR_COORDS should use per-level colors"
grep -q 'class="contour-segment"[^>]*stroke-opacity="0.6"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should fade contour levels"
grep -q 'class="contour-label"[^>]*fill-opacity="0.7"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should fade contour labels"
grep -q 'class="contour-label"[^>]*paint-order="stroke" stroke="#dbeafe" stroke-width="1.5" stroke-linejoin="round" stroke-opacity="0.5"' "$CONTOUR_COORDS" ||
  fail "$CONTOUR_COORDS should halo contour labels"
contour_label_colors=$(grep -o 'class="contour-label"[^>]*fill="[^"]*"' "$CONTOUR_COORDS" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$contour_label_colors" -ge 3 ] ||
  fail "$CONTOUR_COORDS should use per-level label colors"
contour_segments=$(grep -o 'class="contour-segment"' "$CONTOUR_COORDS" |
  wc -l | tr -d ' ')
[ "$contour_segments" -gt 0 ] ||
  fail "$CONTOUR_COORDS has no contour segments"
contour_labels=$(grep -o 'class="contour-label"' "$CONTOUR_COORDS" |
  wc -l | tr -d ' ')
[ "$contour_labels" -gt 0 ] ||
  fail "$CONTOUR_COORDS has no contour labels"

# Rectangular hist2d cells must agree with the reported grid and input.
HIST2D=examples/output/hist2d.svg
grep -q 'class="series series-hist2d"' "$HIST2D" ||
  fail "$HIST2D has no hist2d series"
hist2d_points=$(grep -o 'data-points="[0-9]*"' "$HIST2D" | head -1 |
  tr -dc '0-9')
hist2d_inside=$(grep -o 'data-inside="[0-9]*"' "$HIST2D" | head -1 |
  tr -dc '0-9')
hist2d_bins_x=$(grep -o 'data-bins-x="[0-9]*"' "$HIST2D" | head -1 |
  tr -dc '0-9')
hist2d_bins_y=$(grep -o 'data-bins-y="[0-9]*"' "$HIST2D" | head -1 |
  tr -dc '0-9')
[ -n "$hist2d_points" ] && [ -n "$hist2d_inside" ] &&
  [ -n "$hist2d_bins_x" ] && [ -n "$hist2d_bins_y" ] ||
  fail "$HIST2D is missing hist2d metadata"
[ "$hist2d_inside" -gt 0 ] && [ "$hist2d_inside" -le "$hist2d_points" ] ||
  fail "$HIST2D inside count does not fit its input"
hist2d_cells=$(grep -o 'class="hist2d-cell"' "$HIST2D" | wc -l |
  tr -d ' ')
[ "$hist2d_cells" -gt 0 ] ||
  fail "$HIST2D has no hist2d cells"
[ "$hist2d_cells" -le $((hist2d_bins_x * hist2d_bins_y)) ] ||
  fail "$HIST2D draws more cells than its grid"
grep -q 'data-show-empty="true"' "$HIST2D" ||
  fail "$HIST2D should include empty cells"
grep -q 'data-color-norm="log"' "$HIST2D" ||
  fail "$HIST2D should use log color normalization"
grep -q 'data-explicit-bins="true"' "$HIST2D" ||
  fail "$HIST2D should use explicit bin edges"
grep -q 'class="colorbar hist2d-colorbar"' "$HIST2D" ||
  fail "$HIST2D should keep its colorbar"
[ "$hist2d_cells" -eq $((hist2d_bins_x * hist2d_bins_y)) ] ||
  fail "$HIST2D should draw the complete hist2d grid"
hist2d_sum=$(grep -o 'class="hist2d-cell"[^>]*data-count="[0-9]*"' "$HIST2D" |
  sed -E 's/.*data-count="([0-9]+)"/\1/' |
  awk '{ total += $1 } END { print total + 0 }')
[ "$hist2d_sum" -eq "$hist2d_inside" ] ||
  fail "$HIST2D cell counts sum to $hist2d_sum, expected $hist2d_inside"
grep -q 'class="hist2d-cell"[^>]*stroke-opacity="0.4"' "$HIST2D" ||
  fail "$HIST2D should fade cell outlines"
grep -q 'class="hist2d-cell"[^>]*stroke-linejoin="round"' "$HIST2D" ||
  fail "$HIST2D should join cell outlines"
grep -q 'class="hist2d-cell"[^>]*stroke-linecap="square"' "$HIST2D" ||
  fail "$HIST2D should cap cell outlines"
grep -q 'class="hist2d-cell"[^>]*stroke-dasharray="6 4"' "$HIST2D" ||
  fail "$HIST2D should dash cell outlines"
grep -q 'class="hist2d-cell"[^>]*fill-opacity="0.72"' "$HIST2D" ||
  fail "$HIST2D should vary per-cell alpha"
grep -q 'class="hist2d-cell"[^>]*stroke-width="1.25"' "$HIST2D" ||
  fail "$HIST2D should vary per-cell outline width"
grep -q 'class="hist2d-cell"[^>]*stroke="#2563eb"' "$HIST2D" ||
  fail "$HIST2D should vary per-cell outline color"
grep -q 'class="hist2d-cell"[^>]*rx="2"' "$HIST2D" ||
  fail "$HIST2D should round heatmap cells"
grep -q 'class="hist2d-cell"[^>]*stroke-dasharray="2 3"' "$HIST2D" ||
  fail "$HIST2D should vary per-cell line styles"
grep -q 'class="hist2d-cell"[^>]*fill="url(#hatch' "$HIST2D" ||
  fail "$HIST2D should hatch heatmap cells"
grep -q 'class="colorbar hist2d-colorbar"' "$HIST2D" ||
  fail "$HIST2D has no hist2d colorbar"
hist2d_ticks=$(grep -o 'data-ticks="[0-9]*"' "$HIST2D" | head -1 |
  tr -dc '0-9')
hist2d_labels=$(grep -o 'class="colorbar-label"' "$HIST2D" | wc -l |
  tr -d ' ')
[ "$hist2d_labels" -eq "$hist2d_ticks" ] ||
  fail "$HIST2D has $hist2d_ticks colorbar ticks but $hist2d_labels labels"

# Numeric scatter colors must produce mapped points and a colorbar.
SCATTER_COLORS=examples/output/scatter-colors.svg
grep -q 'class="series series-scatter"[^>]*data-color-values="true"' \
  "$SCATTER_COLORS" || fail "$SCATTER_COLORS has no numeric color mapping"
grep -q 'class="title-background"[^>]*rx="6" fill="#f8fafc" fill-opacity="0.9" stroke="#94a3b8" stroke-width="1.5" stroke-opacity="0.8"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should back its title"
scatter_points=$(grep -o 'class="point"' "$SCATTER_COLORS" | wc -l |
  tr -d ' ')
[ "$scatter_points" -gt 100 ] ||
  fail "$SCATTER_COLORS has too few colored points"
scatter_fills=$(grep -o 'class="point"[^>]*fill="[^"]*"' "$SCATTER_COLORS" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_fills" -gt 1 ] ||
  fail "$SCATTER_COLORS maps every point to the same color"
grep -q 'class="point"[^>]*fill="url(#hatch' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should hatch points"
scatter_shapes=$(grep -oE '<(circle|rect|polygon) class="point"' "$SCATTER_COLORS" |
  sed -E 's/<([a-z]+).*/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_shapes" -eq 3 ] ||
  fail "$SCATTER_COLORS should mix circles, squares, and polygon markers"
grep -q 'class="point"[^>]*stroke-linejoin="round"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should join scatter markers"
grep -q 'class="point"[^>]*stroke-linecap="round"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should cap scatter marker outlines"
grep -q 'class="point"[^>]*stroke-dasharray="6 4"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should dash scatter marker outlines"
scatter_alphas=$(grep -o 'class="point"[^>]*fill-opacity="[^"]*"' "$SCATTER_COLORS" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_alphas" -gt 3 ] ||
  fail "$SCATTER_COLORS should vary per-point alpha"
grep -q 'class="point"[^>]*stroke-opacity="0.4"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should vary per-point edge alpha"
scatter_edges=$(grep -o 'class="point"[^>]*stroke="[^"]*"' "$SCATTER_COLORS" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_edges" -ge 2 ] ||
  fail "$SCATTER_COLORS should vary per-point edge colors"
scatter_widths=$(grep -o 'class="point"[^>]*stroke-width="[^"]*"' "$SCATTER_COLORS" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_widths" -ge 2 ] ||
  fail "$SCATTER_COLORS should vary per-point outline widths"
scatter_rotations=$(grep -o 'class="marker-rotation"' "$SCATTER_COLORS" |
  wc -l | tr -d ' ')
[ "$scatter_rotations" -gt 10 ] ||
  fail "$SCATTER_COLORS should rotate marker shapes"
scatter_sizes=$(grep -o 'class="point"[^>]*r="[^"]*"' "$SCATTER_COLORS" |
  sed -E 's/.*r="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$scatter_sizes" -ge 2 ] ||
  fail "$SCATTER_COLORS should vary marker sizes"
grep -q 'class="colorbar scatter-colorbar"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS has no scatter colorbar"
grep -q 'class="legend-frame"[^>]*rx="8"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should round its legend frame"
grep -q 'class="legend-frame"[^>]*stroke-dasharray="6 4"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should dash its legend frame"
grep -q 'class="legend-title"[^>]*font-style="italic"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should italicize its legend title"
grep -q 'class="legend-title-background"[^>]*rx="4" fill="url(#hatch-2e-fef3c7)" fill-opacity="0.8" stroke="#b45309" stroke-width="1.5" stroke-opacity="0.75"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should back its legend title"
grep -q 'class="legend-label-background"[^>]*rx="2" fill="url(#hatch-2f-f8fafc)" fill-opacity="0.8"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should back its legend labels"
grep -q '<circle [^>]*stroke="#0f172a" stroke-width="2" stroke-opacity="0.6"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should style legend swatch outlines"
grep -q '<circle [^>]*stroke="#0f172a" stroke-width="2" stroke-opacity="0.6" stroke-linecap="square"' "$SCATTER_COLORS" ||
  fail "$SCATTER_COLORS should cap legend swatch outlines"
scatter_ticks=$(grep -o 'data-ticks="[0-9]*"' "$SCATTER_COLORS" | head -1 |
  tr -dc '0-9')
scatter_labels=$(grep -o 'class="colorbar-label"' "$SCATTER_COLORS" | wc -l |
  tr -d ' ')
[ "$scatter_labels" -eq "$scatter_ticks" ] ||
  fail "$SCATTER_COLORS has $scatter_ticks colorbar ticks but $scatter_labels labels"

# Violin bodies, medians, quartiles, and extrema must stay consistent.
VIOLIN=examples/output/violinplot.svg
violin_bandwidths=$(grep -o 'data-bandwidth="[^"]*"' "$VIOLIN" |
  sed -E 's/.*="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_bandwidths" -ge 3 ] ||
  fail "$VIOLIN should vary per-sample KDE bandwidths"
grep -q 'class="series series-violin"' "$VIOLIN" ||
  fail "$VIOLIN has no violin series"
violin_groups=$(grep -o 'class="series series-violin"' "$VIOLIN" | wc -l |
  tr -d ' ')
violin_bodies=$(grep -o 'class="violin-body"' "$VIOLIN" | wc -l |
  tr -d ' ')
violin_medians=$(grep -o 'class="violin-median"' "$VIOLIN" | wc -l |
  tr -d ' ')
violin_quartiles=$(grep -o 'class="violin-quartile"' "$VIOLIN" | wc -l |
  tr -d ' ')
violin_extrema=$(grep -o 'class="violin-extrema"' "$VIOLIN" | wc -l |
  tr -d ' ')
[ "$violin_groups" -eq 3 ] && [ "$violin_bodies" -eq 3 ] ||
  fail "$VIOLIN should draw three violin bodies"
[ "$violin_medians" -eq 3 ] ||
  fail "$VIOLIN should draw one median per violin"
[ "$violin_quartiles" -eq 6 ] ||
  fail "$VIOLIN should draw two quartile marks per violin"
[ "$violin_extrema" -eq 6 ] ||
  fail "$VIOLIN should draw two extrema per violin"
grep -q 'data-points="80"' "$VIOLIN" ||
  fail "$VIOLIN should use 80 KDE points"
violin_widths=$(grep -o 'class="violin-body"[^>]*stroke-width="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_widths" -eq 3 ] ||
  fail "$VIOLIN should vary body outline widths"
grep -q 'class="violin-body"[^>]*stroke-dasharray="6 4"' "$VIOLIN" ||
  fail "$VIOLIN should dash one body outline"
grep -q 'class="violin-median"[^>]*stroke-dasharray="2 3"' "$VIOLIN" ||
  fail "$VIOLIN should dot its medians"
grep -q 'class="violin-center"[^>]*stroke-dasharray="6 4"' "$VIOLIN" ||
  fail "$VIOLIN should dash its centers"
grep -q 'class="violin-mean-line"[^>]*stroke-dasharray="2 3"' "$VIOLIN" ||
  fail "$VIOLIN should dot its mean lines"
grep -q 'class="violin-quartile"[^>]*stroke-width="[^"]*" stroke-linecap="round"/>' "$VIOLIN" ||
  fail "$VIOLIN should keep some solid quartiles"
grep -q 'class="violin-quartile"[^>]*stroke-dasharray="3 2"' "$VIOLIN" ||
  fail "$VIOLIN should dash some quartiles"
violin_median_colors=$(grep -o 'class="violin-median"[^>]*stroke="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_median_colors" -eq 3 ] ||
  fail "$VIOLIN should vary median colors"
violin_mean_colors=$(grep -o 'class="violin-mean-line"[^>]*stroke="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_mean_colors" -eq 3 ] ||
  fail "$VIOLIN should vary mean-line colors"

grep -q 'class="violin-mean-line"[^>]*stroke-width="2.5"[^>]*stroke-opacity="0.6" stroke-linecap="round"' "$VIOLIN" ||
  fail "$VIOLIN should style violin mean-line width, alpha, and cap"
violin_quartile_colors=$(grep -o 'class="violin-quartile"[^>]*stroke="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_quartile_colors" -eq 3 ] ||
  fail "$VIOLIN should vary quartile colors"
violin_center_colors=$(grep -o 'class="violin-center"[^>]*stroke="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_center_colors" -eq 3 ] ||
  fail "$VIOLIN should vary center colors"
violin_center_widths=$(grep -o 'class="violin-center"[^>]*stroke-width="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_center_widths" -eq 3 ] ||
  fail "$VIOLIN should vary center widths"
violin_extrema_colors=$(grep -o 'class="violin-extrema"[^>]*fill="[^"]*"' "$VIOLIN" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_extrema_colors" -eq 3 ] ||
  fail "$VIOLIN should vary extrema colors"
violin_extrema_shapes=$(grep -oE '<(circle|rect|polygon) class="violin-extrema"' "$VIOLIN" |
  sort -u | wc -l | tr -d ' ')
[ "$violin_extrema_shapes" -eq 3 ] ||
  fail "$VIOLIN should use three extrema marker shapes"
grep -q 'class="violin-extrema"[^>]*fill-opacity="0.6"' "$VIOLIN" ||
  fail "$VIOLIN should fade extrema markers"
violin_median_widths=$(grep -o 'class="violin-median"[^>]*stroke-width="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_median_widths" -eq 3 ] ||
  fail "$VIOLIN should vary median widths"
violin_quartile_widths=$(grep -o 'class="violin-quartile"[^>]*stroke-width="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_quartile_widths" -eq 3 ] ||
  fail "$VIOLIN should vary quartile widths"
violin_extrema_edges=$(grep -o 'class="violin-extrema"[^>]*stroke-width="[^"]*"' "$VIOLIN" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_extrema_edges" -eq 3 ] ||
  fail "$VIOLIN should outline extrema points"
grep -q 'class="violin-extrema"[^>]*stroke-linejoin="bevel"' "$VIOLIN" ||
  fail "$VIOLIN should vary violin extrema edge joins"
grep -q 'class="violin-extrema"[^>]*stroke-linecap="square"' "$VIOLIN" ||
  fail "$VIOLIN should cap violin extrema markers"
grep -q 'class="violin-extrema"[^>]*stroke-opacity="0.6"' "$VIOLIN" ||
  fail "$VIOLIN should fade violin extrema outlines independently"
grep -q 'class="violin-extrema"[^>]*stroke-dasharray="2 3"' "$VIOLIN" ||
  fail "$VIOLIN should vary violin extrema outline dashes"
grep -q 'class="violin-body"[^>]*stroke-linejoin="bevel"' "$VIOLIN" ||
  fail "$VIOLIN should vary violin body joins"
grep -q 'class="violin-median"[^>]*stroke-linecap="square"' "$VIOLIN" ||
  fail "$VIOLIN should style violin median caps"
grep -q 'class="violin-quartile"[^>]*stroke-linecap="round"' "$VIOLIN" ||
  fail "$VIOLIN should style violin quartile caps"
grep -q 'class="violin-center"[^>]*stroke-linecap="square"' "$VIOLIN" ||
  fail "$VIOLIN should style violin center caps"
VIOLIN_H=examples/output/violin-horizontal.svg
grep -q 'class="series series-violin"[^>]*data-orientation="horizontal"' \
  "$VIOLIN_H" || fail "$VIOLIN_H is not a horizontal violin plot"
for label in control shifted wide; do
  grep -q ">$label<" "$VIOLIN_H" ||
    fail "$VIOLIN_H is missing the $label category label"
done
violin_h_means=$(grep -o 'class="violin-mean-marker"' "$VIOLIN_H" | wc -l |
  tr -d ' ')
[ "$violin_h_means" -eq 3 ] ||
  fail "$VIOLIN_H should draw one mean marker per violin"
grep -q 'class="violin-mean-marker"[^>]*stroke-linejoin="bevel"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should vary violin mean marker joins"
grep -q 'class="violin-mean-marker"[^>]*stroke-linecap="square"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should cap violin mean markers"
grep -q 'class="violin-mean-marker"[^>]*fill-opacity="0.6"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should fade violin mean marker fills"
grep -q 'class="violin-mean-marker"[^>]*stroke-opacity="0.5"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should fade violin mean marker outlines"
grep -q 'class="violin-mean-marker"[^>]*stroke="#1e3a8a" stroke-width="3"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should style violin mean marker edge color and widths"
grep -q 'class="violin-mean-marker"[^>]*fill="#dcfce7"' "$VIOLIN_H" ||
  fail "$VIOLIN_H should vary violin mean marker fill colors"
violin_widths=$(grep -o 'class="series series-violin"[^>]*data-width="[^"]*"' "$VIOLIN_H" |
  sed -E 's/.*data-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_widths" -eq 3 ] ||
  fail "$VIOLIN_H should use three distinct violin widths"
violin_alphas=$(grep -o 'class="violin-body"[^>]*fill-opacity="[^"]*"' "$VIOLIN_H" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_alphas" -eq 3 ] ||
  fail "$VIOLIN_H should use three violin opacities"
violin_edges=$(grep -o 'class="violin-body"[^>]*stroke="[^"]*"' "$VIOLIN_H" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$violin_edges" -eq 3 ] ||
  fail "$VIOLIN_H should use three violin edge colors"
violin_means=$(grep -o 'class="violin-mean-line"' "$VIOLIN" | wc -l |
  tr -d ' ')
[ "$violin_means" -eq 3 ] ||
  fail "$VIOLIN should draw one mean line per violin"
grep -q 'data-showmeans="true"' "$VIOLIN" ||
  fail "$VIOLIN should advertise its mean lines"
grep -q 'class="violin-body"[^>]*fill="url(#hatch' "$VIOLIN" ||
  fail "$VIOLIN should hatch violin bodies"
if grep -Eqi 'nan|inf' "$VIOLIN"; then
  fail "$VIOLIN contains non-finite geometry"
fi

# Stackplot baseline metadata and all three layers must survive.
STACK_BASELINE=examples/output/stack-baseline.svg
grep -q 'class="fill-between" data-stack="true" data-baseline="wiggle"' \
  "$STACK_BASELINE" || fail "$STACK_BASELINE has no wiggle baseline metadata"
stack_polygons=$(grep -o 'class="fill-between"' "$STACK_BASELINE" | wc -l |
  tr -d ' ')
[ "$stack_polygons" -eq 3 ] ||
  fail "$STACK_BASELINE should draw three stacked layers"
for index in 1 2 3; do
  grep -q "data-baseline=\"wiggle\" data-index=\"$index\"" "$STACK_BASELINE" ||
    fail "$STACK_BASELINE is missing stack layer $index"
done
stack_alphas=$(grep -o 'class="fill-between"[^>]*fill-opacity="[^"]*"' "$STACK_BASELINE" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stack_alphas" -eq 3 ] ||
  fail "$STACK_BASELINE should vary layer opacity"
stack_edges=$(grep -o 'class="fill-between"[^>]*stroke="#[0-9a-f]*"' "$STACK_BASELINE" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stack_edges" -eq 3 ] ||
  fail "$STACK_BASELINE should vary layer edge colors"
stack_widths=$(grep -o 'class="fill-between"[^>]*stroke-width="[^"]*"' "$STACK_BASELINE" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$stack_widths" -eq 3 ] ||
  fail "$STACK_BASELINE should vary layer outline widths"
grep -q 'class="fill-between"[^>]*stroke-dasharray="6 4"' "$STACK_BASELINE" ||
  fail "$STACK_BASELINE should dash one layer"
grep -q 'class="fill-between"[^>]*stroke-dasharray="6 4" stroke-opacity="0.7"' "$STACK_BASELINE" ||
  fail "$STACK_BASELINE should vary stack edge alpha"
grep -q 'class="fill-between"[^>]*stroke-linejoin="bevel"' "$STACK_BASELINE" ||
  fail "$STACK_BASELINE should vary stack line joins"
grep -q 'class="fill-between"[^>]*stroke-linecap="square"' "$STACK_BASELINE" ||
  fail "$STACK_BASELINE should vary stack line caps"
stack_hatches=$(grep -o 'class="fill-between"[^>]*fill="url(#hatch-' "$STACK_BASELINE" |
  wc -l | tr -d ' ')
[ "$stack_hatches" -eq 2 ] ||
  fail "$STACK_BASELINE should hatch two layers"

BARS=examples/output/bars-grouped.svg
grep -q 'class="bar"[^>]*rx="4"' "$BARS" ||
  fail "$BARS should round bar corners"

# Horizontal bars expose hatch patterns in defs and fills.
BARH_HATCH=examples/output/barh-hatch.svg
grep -q 'class="barh"[^>]*stroke-opacity="0.65"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should apply scalar barh edge alpha"
grep -q 'class="barh"[^>]*stroke-opacity="0.75"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary barh line alpha"
grep -q 'class="barh"[^>]*stroke-linejoin="bevel"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary barh line joins"
grep -q 'class="barh"[^>]*stroke-linecap="square"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary barh line caps"
grep -q 'class="barh"[^>]*rx="4"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should round barh corners"
grep -q 'class="barh"[^>]*stroke-dasharray="6 4"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should apply scalar barh linestyle"
grep -q '<pattern id="hatch-' "$BARH_HATCH" ||
  fail "$BARH_HATCH has no hatch pattern definition"
barh_hatched=$(grep -o 'class="barh"[^>]*fill="url(#hatch-' "$BARH_HATCH" |
  wc -l | tr -d ' ')
[ "$barh_hatched" -eq 2 ] ||
  fail "$BARH_HATCH should hatch two bars"
barh_value_colors=$(grep -o 'class="barh-value"[^>]*fill="#[0-9a-f]*"' "$BARH_HATCH" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_value_colors" -eq 4 ] ||
  fail "$BARH_HATCH should vary value label colors"
grep -q 'class="barh-value"[^>]*font-size="12"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary value label sizes"
grep -q 'class="barh-value"[^>]*fill-opacity="0.95"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary value label opacity"
grep -q 'class="barh-value-background"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should back its value labels"
grep -q 'class="barh-value"[^>]*transform="rotate(8 ' "$BARH_HATCH" ||
  fail "$BARH_HATCH should rotate its value labels"
grep -q 'class="barh-value"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1" stroke-opacity="0.8"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should halo its value labels"
grep -q 'class="barh-value"[^>]*stroke-width="4" stroke-opacity="0.5"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary value-label halo opacity"
grep -q 'class="barh-value-background"[^>]*stroke="#6d28d9" stroke-width="4" stroke-opacity="0.45"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should outline its value boxes"
grep -q 'class="barh-value-background"[^>]*stroke-linecap="square"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should cap its value box outlines"
grep -q 'class="barh-value-background"[^>]*stroke-dasharray="6 4"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should dash its value backgrounds"
grep -q 'class="barh-value-background"[^>]*stroke-linejoin="bevel"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should join its value box outlines"
grep -q 'class="barh-value-background"[^>]*rx="7" fill="#ede9fe" fill-opacity="0.6"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary value-box arrays"
grep -q 'class="barh"[^>]*stroke-dasharray="6 4"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should dash one bar"
barh_alphas=$(grep -o 'class="barh"[^>]*fill-opacity="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_alphas" -eq 4 ] ||
  fail "$BARH_HATCH should vary bar opacity"
barh_heights=$(grep -o 'class="barh"[^>]*height="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*height="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_heights" -ge 3 ] ||
  fail "$BARH_HATCH should vary bar heights"
barh_edge_colors=$(grep -o 'class="barh"[^>]*stroke="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_edge_colors" -ge 3 ] ||
  fail "$BARH_HATCH should vary bar edge colors"
grep -q 'class="series series-barh" data-align="edge" data-left="true" data-xerr="true"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should use edge alignment, left origins, and x errors"
barh_lefts=$(grep -o 'class="barh" x="[^"]*"' "$BARH_HATCH" |
  sort -u | wc -l | tr -d ' ')
[ "$barh_lefts" -ge 3 ] ||
  fail "$BARH_HATCH should vary bar left origins"
barh_errors=$(grep -o 'class="barh-error"' "$BARH_HATCH" | wc -l | tr -d ' ')
[ "$barh_errors" -eq 2 ] ||
  fail "$BARH_HATCH should decimate horizontal error bars"
barh_caps=$(grep -o 'class="barh-error-cap"' "$BARH_HATCH" | wc -l | tr -d ' ')
[ "$barh_caps" -eq 4 ] ||
  fail "$BARH_HATCH should draw two caps per visible error bar"
barh_ecolors=$(grep -o 'class="barh-error"[^>]*stroke="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_ecolors" -eq 2 ] ||
  fail "$BARH_HATCH should vary error colors"
barh_ewidths=$(grep -o 'class="barh-error"[^>]*stroke-width="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_ewidths" -eq 2 ] ||
  fail "$BARH_HATCH should vary error widths"
barh_capsizes=$(grep -o 'class="barh-error-cap" x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*y1="([^"]*)" x2="[^"]*" y2="([^"]*)"/\1 \2/' |
  awk '{ d=$2-$1; if (d<0) d=-d; printf "%.2f\n", d }' |
  sort -u | wc -l | tr -d ' ')
[ "$barh_capsizes" -eq 2 ] ||
  fail "$BARH_HATCH should vary error cap sizes"
grep -q 'class="barh-error"[^>]*stroke-dasharray="2 3"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should dot its error lines"
grep -q 'class="barh-error"[^>]*stroke-dasharray="6 4"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary error line styles"
grep -q 'class="barh-error-cap"[^>]*stroke-linecap="round"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should vary error cap styles"
grep -q 'class="barh-error-cap"[^>]*stroke-linecap="butt"' "$BARH_HATCH" ||
  fail "$BARH_HATCH should use butt error caps"
barh_ealphas=$(grep -o 'class="barh-error"[^>]*stroke-opacity="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_ealphas" -eq 2 ] ||
  fail "$BARH_HATCH should vary error opacity"
barh_widths=$(grep -o 'class="barh"[^>]*stroke-width="[^"]*"' "$BARH_HATCH" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$barh_widths" -ge 3 ] ||
  fail "$BARH_HATCH should vary bar outline widths"

# Grouped bars support one color per bar within each series.
BARS_GROUPED=examples/output/bars-grouped.svg
grep -q 'class="bar"[^>]*stroke-opacity="0.6"' "$BARS_GROUPED" ||
  fail "$BARS_GROUPED should apply scalar bar edge alpha"
grep -q 'class="bar"[^>]*stroke-dasharray="6 4"' "$BARS_GROUPED" ||
  fail "$BARS_GROUPED should apply scalar bar linestyle"
grep -q 'class="series series-bar"[^>]*data-per-bar-colors="true"' \
  "$BARS_GROUPED" || fail "$BARS_GROUPED has no per-bar colors"
bar_fills=$(grep -o 'class="bar"[^>]*fill="[^"]*"' "$BARS_GROUPED" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_fills" -eq 8 ] ||
  fail "$BARS_GROUPED should use eight distinct bar fills"
grouped_edges=$(grep -o 'class="bar"[^>]*stroke="[^"]*"' "$BARS_GROUPED" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$grouped_edges" -ge 4 ] ||
  fail "$BARS_GROUPED should vary per-series bar edge colors"

# Grouped bars must carry both symmetric and asymmetric error geometry.
BAR_ERRORS=examples/output/bar-errors.svg
grep -q 'width="20" height="14"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should use taller legend handles"
grep -q 'stroke="#0f172a" stroke-width="1" stroke-opacity="0.75"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should outline and fade legend handles"
grep -q '<g class="series series-bar"[^>]*data-yerr="true"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS has no bar error metadata"
grep -q 'data-yerr-mode="asymmetric"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS has no asymmetric bar errors"
bar_rects=$(grep -o 'class="bar"' "$BAR_ERRORS" | wc -l | tr -d ' ')
bar_error_lines=$(grep -o 'class="bar-error"' "$BAR_ERRORS" | wc -l |
  tr -d ' ')
bar_error_caps=$(grep -o 'class="bar-error-cap"' "$BAR_ERRORS" | wc -l |
  tr -d ' ')
[ "$bar_rects" -eq 8 ] ||
  fail "$BAR_ERRORS should draw eight bars"
[ "$bar_error_lines" -eq 4 ] ||
  fail "$BAR_ERRORS should decimate to four error lines"
[ "$bar_error_caps" -eq 8 ] ||
  fail "$BAR_ERRORS should draw two caps per visible error line"
grep -q 'data-errorevery="2"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should advertise error decimation"
bar_error_colors=$(grep -o 'class="bar-error"[^>]*stroke="[^"]*"' "$BAR_ERRORS" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_error_colors" -eq 2 ] ||
  fail "$BAR_ERRORS should vary error colors"
bar_error_widths=$(grep -o 'class="bar-error"[^>]*stroke-width="[^"]*"' "$BAR_ERRORS" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_error_widths" -eq 2 ] ||
  fail "$BAR_ERRORS should vary error widths"
bar_error_alphas=$(grep -o 'class="bar-error"[^>]*stroke-opacity="[^"]*"' "$BAR_ERRORS" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_error_alphas" -eq 2 ] ||
  fail "$BAR_ERRORS should vary error opacity"
bar_cap_sizes=$(grep -o 'class="bar-error-cap" x1="[^"]*"[^>]*x2="[^"]*"' "$BAR_ERRORS" |
  sed -E 's/.*x1="([^"]*)"[^>]*x2="([^"]*)"/\1 \2/' |
  awk '{ d=$2-$1; if (d<0) d=-d; printf "%.2f\n", d }' |
  sort -u | wc -l | tr -d ' ')
[ "$bar_cap_sizes" -eq 2 ] ||
  fail "$BAR_ERRORS should vary cap sizes"
grep -q 'class="bar-error"[^>]*stroke-dasharray="6 4"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should dash its error lines"
grep -q 'class="bar-error"[^>]*stroke-dasharray="2 3"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should vary error line styles"
grep -q 'class="bar-error-cap"[^>]*stroke-linecap="round"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should vary error cap styles"
grep -q 'class="bar-error-cap"[^>]*stroke-linecap="square"' "$BAR_ERRORS" ||
  fail "$BAR_ERRORS should use square error caps"
if grep -Eqi 'nan|inf' "$BAR_ERRORS"; then
  fail "$BAR_ERRORS contains non-finite geometry"
fi

# Bar outlines use the requested three-pixel stroke.
BAR_VALUES=examples/output/bar-values.svg
bar_value_count=$(grep -o 'class="bar-value"' "$BAR_VALUES" | wc -l | tr -d ' ')
[ "$bar_value_count" -eq 4 ] ||
  fail "$BAR_VALUES should label four bars"
grep -q 'class="bar-value"[^>]*font-size="13" text-anchor="middle" fill="#7f1d1d" font-weight="bold"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should style and format its values"
grep -q 'class="bar-value-background"[^>]*rx="4" fill="#f8fafc" fill-opacity="0.9"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should back its value labels"
grep -q 'class="bar-value-background"[^>]*stroke-opacity="0.65" stroke-dasharray="6 4"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should style value background dashes"
grep -q 'class="bar-value-background"[^>]*stroke-linejoin="bevel"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should join its value box outlines"
grep -q 'class="bar-value-background"[^>]*stroke-linecap="square"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should cap its value box outlines"
grep -q 'class="bar-value"[^>]*transform="rotate(-12 ' "$BAR_VALUES" ||
  fail "$BAR_VALUES should rotate its value labels"
grep -q 'class="bar-value"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1" stroke-opacity="0.8"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should halo its value labels"
grep -q 'class="bar-value"[^>]*stroke-width="4" stroke-opacity="0.5"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should vary value-label halo opacity"
grep -q 'class="bar-value-background"[^>]*stroke="#6d28d9" stroke-width="4" stroke-opacity="0.45"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should outline its value boxes"
grep -q 'class="bar-value-background"[^>]*rx="7" fill="#ede9fe" fill-opacity="0.6"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should vary value-box arrays"
bar_value_colors=$(grep -o 'class="bar-value"[^>]*fill="#[0-9a-f]*"' "$BAR_VALUES" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_value_colors" -eq 4 ] ||
  fail "$BAR_VALUES should vary value colors"
bar_hatches=$(grep -o 'class="bar"[^>]*fill="url(#hatch-' "$BAR_VALUES" |
  wc -l | tr -d ' ')
[ "$bar_hatches" -eq 2 ] ||
  fail "$BAR_VALUES should hatch two bars"
grep -q 'class="bar"[^>]*stroke-dasharray="6 4"' "$BAR_VALUES" ||
  fail "$BAR_VALUES should dash one bar"
bar_alphas=$(grep -o 'class="bar"[^>]*fill-opacity="[^"]*"' "$BAR_VALUES" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_alphas" -eq 4 ] ||
  fail "$BAR_VALUES should vary bar opacity"

BAR_LAYOUT=examples/output/bar-layout.svg
grep -q 'class="series series-bar"' "$BAR_LAYOUT" ||
  fail "$BAR_LAYOUT has no bar series"
grep -q 'data-align="edge"' "$BAR_LAYOUT" ||
  fail "$BAR_LAYOUT should use edge alignment"
grep -q 'class="bar-value"[^>]*fill-opacity="0.45"' "$BAR_LAYOUT" ||
  fail "$BAR_LAYOUT should vary value label opacity"
bar_layout_widths=$(grep -o 'class="bar" x="[^"]*" y="[^"]*" width="[^"]*"' "$BAR_LAYOUT" |
  sed -E 's/.*width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_layout_widths" -ge 3 ] ||
  fail "$BAR_LAYOUT should vary per-bar widths"
bar_layout_bottoms=$(grep -o 'class="bar" x="[^"]*" y="[^"]*"' "$BAR_LAYOUT" |
  sed -E 's/.*y="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_layout_bottoms" -ge 3 ] ||
  fail "$BAR_LAYOUT should vary per-bar bottoms"

BAR_WIDTH=examples/output/bar-linewidth.svg
bar_width_rects=$(grep -o 'class="bar"' "$BAR_WIDTH" | wc -l | tr -d ' ')
[ "$bar_width_rects" -eq 8 ] ||
  fail "$BAR_WIDTH should draw eight bars"
bar_widths=$(grep -o 'class="bar"[^>]*stroke-width="[^"]*"' "$BAR_WIDTH" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$bar_widths" -ge 4 ] ||
  fail "$BAR_WIDTH should use per-bar outline widths"

# Broken horizontal bars expose one rectangle per range and an aligned title.
BROKEN_BARH=examples/output/broken-barh.svg
grep -q 'class="series series-broken-barh"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH has no broken-bar series"
broken_rects=$(grep -o 'class="broken-barh"' "$BROKEN_BARH" | wc -l |
  tr -d ' ')
[ "$broken_rects" -eq 7 ] ||
  fail "$BROKEN_BARH should draw seven range rectangles"
grep -q 'text-anchor="end">Project schedule</text>' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should use a right-aligned title"
grep -q 'class="legend"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH has no legend"
grep -q 'class="broken-barh"[^>]*rx="3"[^>]*stroke="#1e3a8a"[^>]*stroke-opacity="0.85" stroke-linejoin="round"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should style its rounded range outlines"
grep -q 'class="broken-barh"[^>]*stroke-linejoin="bevel" stroke-dasharray="6 4" stroke-linecap="round"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should vary line joins and caps"
grep -q 'class="broken-barh"[^>]*stroke-linecap="square"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should vary range cap arrays"
grep -q 'class="broken-barh"[^>]*rx="5"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should vary corner radii"
grep -q 'class="broken-barh"[^>]*stroke-opacity="0.8" stroke-dasharray="2 3"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should use scalar dotted outline fallbacks"
broken_colors=$(grep -o 'class="broken-barh"[^>]*fill="[^"]*"' "$BROKEN_BARH" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$broken_colors" -ge 5 ] ||
  fail "$BROKEN_BARH should vary range colors"
broken_hatches=$(grep -o 'class="broken-barh"[^>]*fill="url(#hatch-' "$BROKEN_BARH" |
  wc -l | tr -d ' ')
[ "$broken_hatches" -eq 4 ] ||
  fail "$BROKEN_BARH should hatch four ranges"
grep -q 'class="broken-barh"[^>]*stroke-dasharray="6 4"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should dash one range"
grep -q 'class="broken-barh"[^>]*stroke-dasharray="2 3"' "$BROKEN_BARH" ||
  fail "$BROKEN_BARH should dot one range"
broken_alphas=$(grep -o 'class="broken-barh"[^>]*fill-opacity="[^"]*"' "$BROKEN_BARH" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$broken_alphas" -ge 5 ] ||
  fail "$BROKEN_BARH should vary range opacity"

# Exploded pie slices must carry offsets, shadows, and percentage labels.
PIE_EXPLODE=examples/output/pie-explode.svg
grep -q 'data-pie="true"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE is not a pie SVG"
pie_slices=$(grep -o 'class="pie-slice"' "$PIE_EXPLODE" | wc -l | tr -d ' ')
pie_shadows=$(grep -o 'class="pie-shadow"' "$PIE_EXPLODE" | wc -l | tr -d ' ')
[ "$pie_slices" -eq 4 ] && [ "$pie_shadows" -eq 3 ] ||
  fail "$PIE_EXPLODE should draw four slices and three shadows"
grep -q 'class="pie-shadow"[^>]*fill="url(#hatch' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should hatch shadow slices"
grep -q 'data-explode="0"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should keep at least one slice unshifted"
grep -q 'class="pie-label-background"[^>]*rx="3" fill="url(#hatch-2e-f8fafc)" fill-opacity="0.85" stroke="#0f172a" stroke-width="1"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should back its labels"
grep -q 'class="pie-label-background"[^>]*stroke="#6d28d9" stroke-width="4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary label background edge widths"
grep -q 'class="pie-percent-background"[^>]*stroke="#334155" stroke-width="4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary percentage background edge widths"
grep -q 'class="pie-label-background"[^>]*stroke-linecap="square"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should cap label boxes"
grep -q 'class="pie-percent-background"[^>]*stroke-linecap="round"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should cap percentage boxes"
pie_label_bg_colors=$(grep -o 'class="pie-label-background"[^>]*fill="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_label_bg_colors" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary label background colors"
grep -q 'class="pie-label"[^>]*paint-order="stroke" stroke="#ffffff" stroke-width="1" stroke-opacity="0.5"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should halo its labels"
grep -q 'class="pie-percent"[^>]*paint-order="stroke" stroke="#0f172a" stroke-width="2" stroke-opacity="0.5"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should halo its percentages"
grep -q 'class="pie-label"[^>]*stroke="#ede9fe" stroke-width="4" stroke-opacity="0.85"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary label halo opacity"
grep -q 'class="pie-percent"[^>]*stroke="#475569" stroke-width="5" stroke-opacity="0.8"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary percentage halo opacity"
grep -q 'class="pie-label-background"[^>]*stroke="#6d28d9" stroke-width="4" stroke-opacity="0.7"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should fade label background outlines"
grep -q 'class="pie-percent-background"[^>]*stroke="#334155" stroke-width="4" stroke-opacity="0.55"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should fade percentage background outlines"
grep -q 'class="pie-label-background"[^>]*stroke-dasharray="6 4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dash label boxes"
grep -q 'class="pie-percent-background"[^>]*stroke-dasharray="2 3"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dot percent boxes"
grep -q 'class="pie-label-background"[^>]*stroke-linejoin="bevel"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should join label boxes"
grep -q 'class="pie-percent-background"[^>]*stroke-linejoin="bevel"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should join percent boxes"
grep -q 'class="pie-slice"[^>]*stroke-linejoin="bevel"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should join slice outlines"
grep -q 'class="pie-slice"[^>]*stroke-linecap="square"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should cap slice outlines"
grep -q 'class="pie-shadow"[^>]*stroke-linejoin="round"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should join shadow outlines"
grep -q 'class="pie-shadow"[^>]*stroke-linejoin="bevel"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary shadow line joins"
grep -q 'class="pie-shadow"[^>]*stroke-linecap="square"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should cap shadow outlines"
grep -q 'class="pie-slice"[^>]*stroke-dasharray="6 4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dash slice outlines"
grep -q 'class="pie-shadow"[^>]*stroke-dasharray="6 4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dash shadow outlines"
grep -q 'class="pie-label-line"[^>]*stroke-linecap="square"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary leader caps"
grep -q 'class="pie-label-line"[^>]*stroke-linejoin="bevel"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should join leader lines"
pie_halo_widths=$(grep -o 'class="pie-label"[^>]*stroke-width="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_halo_widths" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary label halo widths"
pie_pct_bg=$(grep -o 'class="pie-percent-background"' "$PIE_EXPLODE" | wc -l | tr -d ' ')
[ "$pie_pct_bg" -eq 4 ] ||
  fail "$PIE_EXPLODE should back every percentage"
grep -q 'class="pie-percent-background"[^>]*rx="2" fill="url(#hatch-2f-0f172a)" fill-opacity="0.55"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should style percentage backgrounds"
pie_pct_bg_colors=$(grep -o 'class="pie-percent-background"[^>]*fill="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_pct_bg_colors" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary percentage background colors"
grep -q 'class="pie-shadow"[^>]*fill="url(#hatch-2e-0f172a)" fill-opacity="0.2" stroke="#020617" stroke-width="1" stroke-opacity="0.6"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should style its shadows"
pie_shadow_colors=$(grep -o 'class="pie-shadow"[^>]*fill="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_shadow_colors" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary shadow colors"
grep -q 'class="pie-shadow"[^>]*stroke="#0f172a" stroke-width="4" stroke-opacity="0.9"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should vary shadow edge alpha"
grep -q 'data-explode="0.12"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should shift its largest slice"
pie_percent=$(grep -o 'class="pie-percent"' "$PIE_EXPLODE" | wc -l |
  tr -d ' ')
[ "$pie_percent" -eq 4 ] ||
  fail "$PIE_EXPLODE should label every slice percentage"
pie_widths=$(grep -o 'class="pie-slice"[^>]*stroke-width="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_widths" -eq 4 ] ||
  fail "$PIE_EXPLODE should vary slice outline widths"
pie_edges=$(grep -o 'class="pie-slice"[^>]*stroke="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_edges" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary slice outline colors"
pie_patterns=$(grep -o '<pattern id="hatch-' "$PIE_EXPLODE" | wc -l | tr -d ' ')
[ "$pie_patterns" -ge 4 ] ||
  fail "$PIE_EXPLODE should define hatch patterns for slices and shadows"
pie_hatched=$(grep -o 'class="pie-slice"[^>]*fill="url(#hatch-' "$PIE_EXPLODE" |
  wc -l | tr -d ' ')
[ "$pie_hatched" -eq 4 ] ||
  fail "$PIE_EXPLODE should fill every slice with its hatch"
pie_label_lengths=$(grep -o 'class="pie-label-line" x1="[^"]*" y1="[^"]*" x2="[^"]*" y2="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*x1="([^"]*)" y1="([^"]*)" x2="([^"]*)" y2="([^"]*)"/\1 \2 \3 \4/' |
  awk '{ dx=$3-$1; dy=$4-$2; printf "%.2f\n", sqrt(dx*dx+dy*dy) }' |
  sort -u | wc -l | tr -d ' ')
[ "$pie_label_lengths" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary slice label distances"
pie_pct_positions=$(grep -o 'class="pie-percent" x="[^"]*" y="[^"]*"' "$PIE_EXPLODE" |
  sort -u | wc -l | tr -d ' ')
[ "$pie_pct_positions" -eq 4 ] ||
  fail "$PIE_EXPLODE should vary percentage distances"
pie_leader_colors=$(grep -o 'class="pie-label-line"[^>]*stroke="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_leader_colors" -eq 4 ] ||
  fail "$PIE_EXPLODE should vary leader colors"
pie_leader_widths=$(grep -o 'class="pie-label-line"[^>]*stroke-width="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke-width="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_leader_widths" -eq 4 ] ||
  fail "$PIE_EXPLODE should vary leader widths"
grep -q 'class="pie-label-line"[^>]*stroke-dasharray="6 4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dash one leader"
grep -q 'class="pie-label-line"[^>]*stroke-dasharray="2 3"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should dot one leader"
pie_leader_alphas=$(grep -o 'class="pie-label-line"[^>]*stroke-opacity="[^"]*"' "$PIE_EXPLODE" |
  sed -E 's/.*stroke-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_leader_alphas" -ge 3 ] ||
  fail "$PIE_EXPLODE should vary leader opacity"

PIE_ROTATED=examples/output/pie-rotated.svg
grep -q 'data-rotatelabels="true"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should rotate its labels"
pie_rotated_labels=$(grep -o 'class="pie-label"[^>]*transform="rotate(' \
  "$PIE_ROTATED" | wc -l | tr -d ' ')
[ "$pie_rotated_labels" -eq 5 ] ||
  fail "$PIE_ROTATED should rotate all five pie labels"
grep -q 'class="pie-slice"[^>]*stroke="#1f2937" stroke-width="1.2"' \
  "$PIE_ROTATED" || fail "$PIE_ROTATED should style its wedge edges"
grep -q 'data-labelsize="12" data-labelcolor="#1f2937" data-pctsize="10" data-pctcolor="#f8fafc"' \
  "$PIE_ROTATED" || fail "$PIE_ROTATED should expose styled slice text"
grep -q 'class="pie-label"[^>]*font-style="italic"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should italicize some labels"
grep -q 'class="pie-label"[^>]*fill-opacity="0.8"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should fade some labels"
grep -q 'class="pie-percent"[^>]*font-style="italic" fill-opacity="0.9"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should italicize and fade percentages"
grep -q 'class="pie-slice"[^>]*stroke-opacity="0.6"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should fade its wedge edges"
pie_label_sizes=$(grep -o 'class="pie-label"[^>]*font-size="[^"]*"' "$PIE_ROTATED" |
  sed -E 's/.*font-size="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_label_sizes" -ge 4 ] ||
  fail "$PIE_ROTATED should vary label sizes"
pie_label_colors=$(grep -o 'class="pie-label"[^>]*fill="[^"]*"' "$PIE_ROTATED" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_label_colors" -ge 3 ] ||
  fail "$PIE_ROTATED should vary label colors"
pie_pct_sizes=$(grep -o 'class="pie-percent"[^>]*font-size="[^"]*"' "$PIE_ROTATED" |
  sed -E 's/.*font-size="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_pct_sizes" -ge 4 ] ||
  fail "$PIE_ROTATED should vary percentage sizes"
pie_pct_colors=$(grep -o 'class="pie-percent"[^>]*fill="[^"]*"' "$PIE_ROTATED" |
  sed -E 's/.*fill="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_pct_colors" -ge 2 ] ||
  fail "$PIE_ROTATED should vary percentage colors"
grep -q 'class="pie-label"[^>]*font-weight="bold"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should render bold slice labels"

grep -q 'class="pie-percent"[^>]*font-weight="bold"' "$PIE_ROTATED" ||
  fail "$PIE_ROTATED should render bold percentage labels"

# Counterclockwise pies keep every slice and advance angles upward.
PIE_COUNTER=examples/output/pie-counterclock.svg
grep -q 'data-counterclock="true"' "$PIE_COUNTER" ||
  fail "$PIE_COUNTER should run counterclockwise"
pie_counter_slices=$(grep -o 'class="pie-slice"' "$PIE_COUNTER" | wc -l |
  tr -d ' ')
[ "$pie_counter_slices" -eq 5 ] ||
  fail "$PIE_COUNTER should draw all five slices"
grep -q 'data-alpha="true"' "$PIE_COUNTER" ||
  fail "$PIE_COUNTER should advertise per-slice alpha"
pie_alphas=$(grep -o 'class="pie-slice"[^>]*fill-opacity="[^"]*"' "$PIE_COUNTER" |
  sed -E 's/.*fill-opacity="([^"]*)"/\1/' | sort -u | wc -l | tr -d ' ')
[ "$pie_alphas" -ge 3 ] ||
  fail "$PIE_COUNTER should vary slice opacity"
grep -q 'data-labeldistance="1.12" data-pctdistance="0.4"' "$PIE_EXPLODE" ||
  fail "$PIE_EXPLODE should expose its label and percentage distances"

# Equal aspect must produce a square plot box.
ASPECT=examples/output/aspect.svg
grep -q 'data-aspect="equal"' "$ASPECT" ||
  fail "$ASPECT does not advertise equal aspect"
aspect_width=$(grep -o 'data-plot-width="[0-9.]*"' "$ASPECT" | head -1 |
  tr -dc '0-9.')
aspect_height=$(grep -o 'data-plot-height="[0-9.]*"' "$ASPECT" | head -1 |
  tr -dc '0-9.')
[ -n "$aspect_width" ] && [ -n "$aspect_height" ] ||
  fail "$ASPECT is missing plot-box metadata"
awk -v width="$aspect_width" -v height="$aspect_height" \
  'BEGIN { difference = width - height; if (difference < 0) difference = -difference; exit difference > 0.002 }' ||
  fail "$ASPECT plot box should be square for equal data spans"
grep -q 'class="title-background"[^>]*fill="url(#hatch-2e-' "$ASPECT" ||
  fail "$ASPECT should hatch its title background"
grep -q 'class="xlabel-background"[^>]*fill="url(#hatch-2f-' "$ASPECT" ||
  fail "$ASPECT should hatch its xlabel background"
grep -q 'class="ylabel-background"[^>]*fill="url(#hatch-7c-' "$ASPECT" ||
  fail "$ASPECT should hatch its ylabel background"

if ! command -v rsvg-convert >/dev/null 2>&1; then
  echo "rsvg-convert not found; polar SVGs are in examples/output/"
  exit 0
fi

for svg in "${POLAR_SVGS[@]}"; do
  png="${svg%.svg}.png"
  rsvg-convert -z 2 "$svg" -o "$png"
  [ -s "$png" ] || fail "rasterization produced no output for $svg"
  echo "wrote $png"
done

# Rasterize the Cartesian feature examples too, so a reviewer can inspect
# marker density, minor grids, asymmetric caps, vector glyphs, hexagons,
# extent/origin placement, explicit contour coordinates, and equal aspect.
for svg in "$LINE" "$AXES3D" "$AXES3D_CLEAN" "$SUBPLOTS" "$ERRORBAR" "$ECDF" "$AXLINE" "$CONTROLS" "$HIST_H" \
  "$STEM" "$STEM_H" "$QUIVER_CART" "$QUIVER_UV" "$HEXBIN" "$HIST2D" \
  "$SCATTER_COLORS" "$VIOLIN" "$VIOLIN_H" "$STACK_BASELINE" "$BAR_ERRORS" \
  "$STEP_FILL" "$HIST_EDGES" \
  "$BAR_VALUES" "$BAR_LAYOUT" "$BAR_WIDTH" "$BARS_GROUPED" "$BARH_HATCH" "$ANNOTATIONS" "$BROKEN_BARH" \
  "$PIE_EXPLODE" "$PIE_ROTATED" "$PIE_COUNTER" "$HEATMAP_EXTENT" \
  "$CONTOUR_COORDS" \
  "$ASPECT" "$MINOR_SUB" "$EVENT" "$HIST_STYLES" "$HIST_BIN" "$BOX_H" "$IMSHOW"; do
  png="${svg%.svg}.png"
  rsvg-convert -z 2 "$svg" -o "$png"
  [ -s "$png" ] || fail "rasterization produced no output for $svg"
  echo "wrote $png"
done
