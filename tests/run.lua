-- luaplotlib test runner.
--
-- Run from the repository root:
--   luajit tests/run.lua
--   ./scripts/test.sh
--
-- The suite is dependency-free and inspects generated SVG as strings. It does
-- not load luatorch, numlua, or any image library.

local script = (arg and arg[0]) or "tests/run.lua"
script = script:gsub("\\", "/")
local prefix = script:match("^(.*)/tests/run%.lua$")
local root = prefix
if root == nil or root == "" then
  root = "."
end

package.path = root .. "/?.lua;" .. root .. "/?/init.lua;" .. package.path

local total = 0
local passed = 0
local failed = 0
local failures = {}
local current_file = "?"

local function show(value)
  if type(value) == "string" then
    return string.format("%q", value)
  end
  return tostring(value)
end

function assert_true(condition, message)
  if not condition then
    error(message or "expected a truthy value", 2)
  end
end

function assert_false(condition, message)
  if condition then
    error(message or "expected a falsy value", 2)
  end
end

function assert_equal(actual, expected, message)
  if actual ~= expected then
    error(string.format("%s: expected %s, got %s",
      message or "values differ", show(expected), show(actual)), 2)
  end
end

function assert_contains(haystack, needle, message)
  if type(haystack) ~= "string" or not haystack:find(needle, 1, true) then
    error((message or "expected text to be present: ") .. show(needle), 2)
  end
end

function assert_not_contains(haystack, needle, message)
  if type(haystack) == "string" and haystack:find(needle, 1, true) then
    error((message or "expected text to be absent: ") .. show(needle), 2)
  end
end

function assert_match(haystack, pattern, message)
  if type(haystack) ~= "string" or not haystack:match(pattern) then
    error(string.format("%s: %s did not match pattern %q",
      message or "pattern mismatch", show(haystack), pattern), 2)
  end
end

function assert_error(pattern, fn, message)
  local ok, err = pcall(fn)
  if ok then
    error((message or "expected an error") .. ", but the call succeeded", 2)
  end
  err = tostring(err)
  if not err:find(pattern) then
    error(string.format("%s: error %s did not match pattern %q",
      message or "unexpected error text", show(err), pattern), 2)
  end
end

function count_occurrences(text, needle)
  local count = 0
  local start_at = 1
  while true do
    local found = text:find(needle, start_at, true)
    if not found then
      break
    end
    count = count + 1
    start_at = found + #needle
  end
  return count
end

-- A small XML well-formedness check tailored to generated SVG. This is not a
-- full XML parser, but it catches mismatched tags, unbalanced roots, and
-- unescaped ampersands without external tools.
function assert_well_formed_svg(svg)
  assert_true(svg:match("^<%?xml") ~= nil, "missing XML declaration")
  assert_true(svg:sub(-1) == "\n", "generated SVG should end with a newline")
  assert_true(svg:sub(-7) == "</svg>\n", "generated SVG should close its root")

  local stack = {}
  local position = 1
  local roots = 0
  while true do
    local lt = svg:find("<", position, true)
    if not lt then
      break
    end
    local gt = svg:find(">", lt, true)
    assert_true(gt ~= nil, "unterminated XML tag")
    local raw = svg:sub(lt + 1, gt - 1)
    local first = raw:sub(1, 1)

    if first == "?" or first == "!" then
      -- XML declaration, doctype, or comment.
    else
      local closing = first == "/"
      local self_closing = raw:sub(-1) == "/"
      local name
      if closing then
        name = raw:match("^/%s*([%w:_%-%.]+)")
      else
        name = raw:match("^%s*([%w:_%-%.]+)")
      end
      assert_true(name ~= nil, "could not parse tag name from <" .. raw .. ">")
      if closing then
        assert_true(#stack > 0, "closing tag without an open element: " .. name)
        assert_equal(stack[#stack], name, "mismatched closing tag")
        stack[#stack] = nil
      else
        if #stack == 0 then
          roots = roots + 1
          assert_equal(name, "svg", "document root must be svg")
        end
        if not self_closing then
          stack[#stack + 1] = name
        end
      end
    end
    position = gt + 1
  end

  assert_equal(#stack, 0, "unclosed XML elements")
  assert_equal(roots, 1, "expected exactly one SVG root")

  local without_entities = svg
  without_entities = without_entities:gsub("&amp;", "")
  without_entities = without_entities:gsub("&lt;", "")
  without_entities = without_entities:gsub("&gt;", "")
  without_entities = without_entities:gsub("&quot;", "")
  without_entities = without_entities:gsub("&apos;", "")
  assert_not_contains(without_entities, "&", "unescaped XML ampersand")

  assert_not_contains(svg, "<script", "SVG must not contain scripts")
  assert_not_contains(svg, "href=", "SVG must be standalone (no external hrefs)")
end

function test(name, fn)
  total = total + 1
  local ok, err = pcall(fn)
  if ok then
    passed = passed + 1
    io.write(".")
  else
    failed = failed + 1
    io.write("F")
    failures[#failures + 1] = string.format("[%s] %s\n  %s",
      current_file, name, tostring(err):gsub("\n", "\n  "))
  end
  io.flush()
end

local output_dir = root .. "/tests/output"
local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end
os.execute("mkdir -p " .. shell_quote(output_dir))
TEST_OUTPUT_DIR = output_dir

local test_files = {
  "test_api.lua",
  "test_series.lua",
  "test_svg.lua",
  "test_scene.lua",
  "test_annotations.lua",
  "test_errors.lua",
  "test_subplots.lua",
  "test_heatmap.lua",
  "test_boxplot.lua",
  "test_contour.lua",
  "test_ticks.lua",
  "test_bar_polish.lua",
  "test_barh.lua",
  "test_date_html.lua",
  "test_tensor_matrix.lua",
  "test_twin.lua",
  "test_pie.lua",
  "test_polar.lua",
  "test_polar_polish.lua",
  "test_polar_heatmap.lua",
  "test_polar_annotations.lua",
  "test_polar_contour.lua",
  "test_polar_colorbar.lua",
  "test_polar_quiver.lua",
  "test_polar_streamplot.lua",
  "test_cartesian_isolation.lua",
  "test_polar_text.lua",
  "test_area_step_stem.lua",
  "test_errorbar_asymmetric.lua",
  "test_axline.lua",
  "test_markevery.lua",
  "test_tick_rotation.lua",
  "test_minorticks.lua",
  "test_reference_spans.lua",
  "test_grid_style.lua",
  "test_fill_where.lua",
  "test_hist_orientation.lua",
  "test_stem_style.lua",
  "test_twiny.lua",
  "test_style.lua",
  "test_axes3d.lua",
  "test_axes3d_controls.lua",
  "test_axes3d_styles.lua",
  "test_axes3d_text_style.lua",
  "test_colorbar_text_frame_style.lua",
  "test_axes3d_label_box_style.lua",
  "test_stem_baseline_style.lua",
  "test_fill_line_style.lua",
  "test_boxplot_line_styles.lua",
  "test_violin_line_styles.lua",
  "test_ecdf_markers.lua",
  "test_pie_text_edge_style.lua",
  "test_pie_per_slice_text.lua",
  "test_eventplot_event_styles.lua",
  "test_contour_level_styles.lua",
  "test_polar_contour_level_styles.lua",
  "test_polar_contour_label_arrays.lua",
  "test_contour_label_arrays.lua",
  "test_contour_label_background_arrays.lua",
  "test_boxplot_component_arrays.lua",
  "test_violin_component_arrays.lua",
  "test_step_fill_style.lua",
  "test_errorbar_per_point_styles.lua",
  "test_polar_errorbar_per_point_styles.lua",
  "test_polar_bar_value_background.lua",
  "test_hist_value_background.lua",
  "test_hist_value_background_arrays.lua",
  "test_polar_bar_value_background_arrays.lua",
  "test_legend_frame_handle_styles.lua",
  "test_pie_shadow_arrays.lua",
  "test_boxplot_flier_styles.lua",
  "test_violin_marker_styles.lua",
  "test_axes3d_scatter_styles.lua",
  "test_axes3d_line_markers.lua",
  "test_ecdf_marker_arrays.lua",
  "test_stem_marker_opacity_rotation.lua",
  "test_errorbar_marker_opacity_rotation.lua",
  "test_polar_errorbar_marker_opacity_rotation.lua",
  "test_polar_line_marker_styles.lua",
  "test_boxplot_mean_marker_styles.lua",
  "test_legend_title_background.lua",
  "test_title_background.lua",
  "test_colorbar_title_background.lua",
  "test_axis_label_background.lua",
  "test_pie_label_background.lua",
  "test_pie_percent_background.lua",
  "test_axes3d_title_background.lua",
  "test_axes3d_axis_label_background.lua",
  "test_ecdf_marker_opacity_rotation.lua",
  "test_plot_marker_styles.lua",
  "test_colorbar_tick_background.lua",
  "test_tick_label_background.lua",
  "test_polar_tick_background.lua",
  "test_axes3d_tick_background.lua",
  "test_legend_label_background.lua",
  "test_pie_text_halo.lua",
  "test_legend_text_halo.lua",
  "test_colorbar_text_halo.lua",
  "test_pie_text_halo_arrays.lua",
  "test_axes3d_text_halo.lua",
  "test_tick_label_halo.lua",
  "test_pie_label_background_arrays.lua",
  "test_pie_percent_background_arrays.lua",
  "test_legend_label_background_arrays.lua",
  "test_annotation_halo_arrow_edge.lua",
  "test_quiver_head_opacity.lua",
  "test_polar_quiver_head_opacity.lua",
  "test_polar_streamplot_arrow_styles.lua",
  "test_polar_bar_value_halo.lua",
  "test_bar_value_halo.lua",
  "test_barh_value_halo.lua",
  "test_hist_value_halo.lua",
  "test_halo_alpha_arrays.lua",
  "test_edgewidth_and_legend_halo_arrays.lua",
  "test_legend_label_handle_arrays.lua",
  "test_legend_swatch_arrays.lua",
  "test_pie_halo_box_opacity.lua",
  "test_colorbar_tick_background_arrays.lua",
  "test_colorbar_tick_halo_edge_arrays.lua",
  "test_colorbar_tick_geometry_arrays.lua",
  "test_title_background_outline_alpha.lua",
  "test_2d_text_box_outline_alpha.lua",
  "test_hist_value_background_outline.lua",
  "test_polar_bar_value_background_outline.lua",
  "test_bar_value_background_outline.lua",
  "test_legend_colorbar_halo_opacity.lua",
  "test_bar_value_background_arrays.lua",
  "test_axes3d_marker_opacity_styles.lua",
  "test_axes3d_surface_scalar_styles.lua",
  "test_axes3d_scalar_fallbacks.lua",
  "test_quiver_scalar_style_fallbacks.lua",
  "test_annotation_arrow_opacity_styles.lua",
  "test_colorbar_tick_typography_arrays.lua",
  "test_polar_axes_tick_typography.lua",
  "test_polar_axes_tick_colors.lua",
  "test_axes3d_marker_arrays.lua",
  "test_axes_style_alpha_caps.lua",
  "test_polar_axes_frame_halos.lua",
  "test_axis_label_style_backgrounds.lua",
  "test_span_outline_styles.lua",
  "test_legend_swatch_arrays_2.lua",
  "test_pie_shadow_and_legend_frame_alpha.lua",
  "test_stackplot_style_fallbacks.lua",
  "test_broken_barh_edge_styles.lua",
  "test_bar_hist_edgealpha_and_value_edges.lua",
  "test_polar_axes_grid_overrides.lua",
  "test_bar_error_arrays_and_linestyle.lua",
  "test_polar_grid_style_halo_alpha.lua",
  "test_grid_directional_styles.lua",
  "test_grid_minor_directional_styles.lua",
  "test_polar_bar_hist_line_styles.lua",
  "test_value_background_linestyles.lua",
  "test_text_box_dash_styles.lua",
  "test_title_axes_tick_box_dashes.lua",
  "test_pie_box_dashes_and_leader_caps.lua",
  "test_axes3d_box_dashes_and_polar_tick_bg_alpha.lua",
  "test_polar_tick_background_overrides.lua",
  "test_polar_tick_background_geometry.lua",
  "test_quiver_event_caps_and_polar_edge_colors.lua",
  "test_annotation_event_fill_styles.lua",
  "test_value_box_linejoins.lua",
  "test_text_box_linejoins.lua",
  "test_title_axes_tick_box_joins.lua",
  "test_pie_polar_linejoins.lua",
  "test_fill_spine_legend_linecaps_joins.lua",
  "test_hist2d_hexbin_edgealpha_and_joins.lua",
  "test_cell_pie_reference_linejoins_caps.lua",
  "test_arrow_head_linejoins.lua",
  "test_contour_caps_joins_shadow_linejoins.lua",
  "test_contour_arrays_streamplot_caps.lua",
  "test_colorbar_tick_lines.lua",
  "test_3d_linecaps.lua",
  "test_3d_linejoins.lua",
  "test_legend_handle_caps_joins.lua",
  "test_3d_marker_and_legend_edgejoins.lua",
  "test_quiver_linestyles_colorbar_tick_dashes.lua",
  "test_quiver_headlinestyles_ticklinealpha.lua",
  "test_pie_linestyles_ticklabelalpha.lua",
  "test_3d_marker_dashes_annotation_headstyle.lua",
  "test_2d_marker_linejoins.lua",
  "test_2d_marker_linestyles.lua",
  "test_boxplot_marker_joins_styles.lua",
  "test_violin_marker_joins_styles.lua",
  "test_stem_linecaps_and_marker_styles.lua",
  "test_step_caps_joins_fill_alpha.lua",
  "test_stackplot_line_styles.lua",
  "test_broken_barh_line_styles.lua",
  "test_bar_linejoins_caps.lua",
  "test_hist_ecdf_line_styles.lua",
  "test_boxplot_meanline_styles.lua",
  "test_violin_meanline_styles.lua",
  "test_boxplot_component_joins_caps.lua",
  "test_bar_linealpha.lua",
  "test_violin_component_joins_caps.lua",
  "test_contour_label_background_styles.lua",
  "test_polar_contour_label_backgrounds.lua",
  "test_polar_contour_label_background_arrays.lua",
  "test_polar_contour_label_background_styles.lua",
  "test_span_and_polar_label_corners.lua",
  "test_ecdf_marker_and_linealpha.lua",
  "test_linealpha_line_series.lua",
  "test_errorbar_capline_styles.lua",
  "test_contour_and_title_styles.lua",
  "test_background_linecaps.lua",
  "test_background_linecaps_pie_legend.lua",
  "test_value_box_and_3d_linecaps.lua",
  "test_frame_and_broken_barh_linecaps.lua",
  "test_3d_and_streamplot_caps_alpha.lua",
  "test_contour_box_caps_and_3d_box_join.lua",
  "test_pie_slice_caps_and_leader_joins.lua",
  "test_scatter_edgecaps.lua",
  "test_marker_edgecaps_line_families.lua",
  "test_ecdf_box_violin_marker_caps.lua",
  "test_3d_plot_and_violin_extrema_caps.lua",
  "test_polar_line_marker_alphas_faces.lua",
  "test_plot_marker_color_width_arrays.lua",
  "test_boxplot_meancolor_and_polar_aliases.lua",
  "test_plot3_marker_aliases_and_mean_alphas.lua",
  "test_box_violin_mean_marker_alphas.lua",
  "test_box_violin_mean_edge_widths.lua",
  "test_scatter_fill_edge_alphas.lua",
  "test_hist2d_hexbin_line_styles.lua",
  "test_imshow_cell_outline_styles.lua",
  "test_polar_heatmap_outline_styles.lua",
  "test_pie_leader_plural_arrays.lua",
  "test_bar_corner_radii.lua",
  "test_errorbar_stem_plural_marker_arrays.lua",
  "test_errorbar_stem_plural_sizes_widths.lua",
  "test_legend_edgecaps_and_3d_aliases.lua",
  "test_polar_errorbar_colorbar_scatter3_styles.lua",
  "test_violin_caps_width_arrays.lua",
  "test_ecdf_marker_scalar_and_plural_styles.lua",
  "test_scatter_plural_marker_aliases.lua",
  "test_scatter_plural_color_width_aliases.lua",
  "test_polar_line_caps_sizes_aliases.lua",
  "test_boxplot_caps_width_arrays.lua",
  "test_linewidths_plural_bars_hist.lua",
  "test_box_violin_plural_width_aliases.lua",
  "test_violin_plural_color_aliases.lua",
  "test_box_violin_plural_color_marker_aliases.lua",
  "test_scatter_sizes_and_box_flier_aliases.lua",
  "test_quiver_width_aliases_and_violin_extrema_edgecolor.lua",
  "test_errorbar_markers_and_quiver_heads.lua",
  "test_errorbar_linecaps_and_quiver_headedgewidths.lua",
  "test_errorbar_plural_error_arrays.lua",
  "test_quiver_plural_color_alpha_and_event_widths.lua",
  "test_eventplot_and_boxplot_plural_aliases.lua",
  "test_violin_meansizes_barh_colors_plot3_imshow_alphas.lua",
  "test_plural_alpha_aliases_and_matrix_alphas.lua",
  "test_violin_box_stem_plural_width_styles.lua",
  "test_width_height_plural_aliases.lua",
  "test_bottom_left_bandwidth_distance_aliases.lua",
  "test_matrix_linewidths_and_valueoffsets.lua",
  "test_hist_value_label_arrays.lua",
  "test_plot_reference_span_line_styles.lua",
  "test_heatmap_edge_matrices.lua",
  "test_heatmap_corners_and_linestyles.lua",
  "test_3d_plural_aliases_and_heatmap_linestyles.lua",
  "test_heatmap_hatches_and_quiver_pivots.lua",
  "test_quiver_scales_and_polar_hatches.lua",
  "test_violin_box_polar_bar_hatch.lua",
  "test_polar_bar_and_quiver_head_hatches.lua",
  "test_scatter_hatches.lua",
  "test_marker_hatches_and_scatter3_hatches.lua",
  "test_stem_ecdf_marker_hatches.lua",
  "test_plot3_marker_hatches_and_pie_shadow_hatches.lua",
  "test_bar_value_size_weight_arrays.lua",
  "test_bar_value_alpha_arrays.lua",
  "test_title_label_hatches_and_hist_value_alpha.lua",
  "test_axis_annotation_legend_background_hatches.lua",
  "test_arrow_and_colorbar_background_hatches.lua",
  "test_pie_background_hatches_and_legend_frame_hatch.lua",
  "test_3d_and_polar_axes_tick_background_hatches.lua",
  "test_hist_rwidth_norm_aliases_and_markerface_aliases.lua",
  "test_scatter_edge_and_markeredge_aliases.lua",
  "test_title_axis_label_halo.lua",
  "test_axes3d_scatter_arrays.lua",
  "test_axes3d_line_arrays.lua",
  "test_legend_handle_style.lua",
  "test_stem_style_arrays.lua",
  "test_boxplot_outline_style.lua",
  "test_violin_outline_style.lua",
  "test_violin_mark_style.lua",
  "test_hist_bin_styles.lua",
  "test_stackplot_styles.lua",
  "test_bar_bin_styles.lua",
  "test_barh_bin_styles.lua",
  "test_broken_barh_styles.lua",
  "test_polar_bar_values.lua",
  "test_polar_bar_label_style.lua",
  "test_quiver_arrow_style.lua",
  "test_polar_quiver_arrow_style.lua",
  "test_axes_style_minor.lua",
  "test_colorbar_tick_style.lua",
  "test_boxplot_widths_marker.lua",
  "test_violin_widths_marker.lua",
  "test_bar_value_background.lua",
  "test_hist_values.lua",
  "test_contour_label_style.lua",
  "test_polar_contour_labels.lua",
  "test_axes3d_surface_wire.lua",
  "test_axes3d_surface_cols.lua",
  "test_annotation_text_style.lua",
  "test_figure_text_style.lua",
  "test_axis_label_style.lua",
  "test_tick_label_style.lua",
  "test_subplots_text_style.lua",
  "test_axes3d_text_style.lua",
  "test_axes_style.lua",
  "test_polar_axes_style.lua",
  "test_polar_axes_style_extra.lua",
  "test_pie_leader_style.lua",
  "test_pie_shadow_style.lua",
  "test_errorbar_error_style.lua",
  "test_polar_errorbar_style.lua",
  "test_barh_xerr.lua",
  "test_barh_ecolors.lua",
  "test_barh_elinewidths.lua",
  "test_barh_capsizes.lua",
  "test_barh_errorevery.lua",
  "test_bar_ecolors.lua",
  "test_bar_elinewidths.lua",
  "test_bar_capsizes.lua",
  "test_bar_erroralpha.lua",
  "test_bar_errorevery.lua",
  "test_bar_error_linestyle.lua",
  "test_bar_error_capstyle.lua",
  "test_barh_error_linestyle.lua",
  "test_barh_error_capstyle.lua",
  "test_barh_erroralpha.lua",
  "test_colorbar_style.lua",
  "test_colorbar_frame_style.lua",
  "test_legend_text_style.lua",
  "test_legend_spacing_controls.lua",
  "test_bar_value_style.lua",
  "test_pie_linewidths.lua",
  "test_pie_edgecolors.lua",
  "test_pie_hatches.lua",
  "test_pie_labeldistances.lua",
  "test_pie_pctdistances.lua",
  "test_pie_labelsizes.lua",
  "test_pie_labelcolors.lua",
  "test_pie_labelweights.lua",
  "test_pie_pctsizes.lua",
  "test_pie_pctcolors.lua",
  "test_annotation_arrow_headwidth.lua",
  "test_annotation_arrow_linestyle.lua",
  "test_annotation_arrow_alpha.lua",
  "test_annotation_arrow_capstyle.lua",
  "test_annotation_arrow_shrink.lua",
  "test_quiver.lua",
  "test_hexbin.lua",
  "test_hist2d.lua",
  "test_scatter_colors.lua",
  "test_violinplot.lua",
  "test_stack_baseline.lua",
  "test_bar_errors.lua",
  "test_field_coordinates.lua",
  "test_aspect.lua",
  "test_minor_subdivisions.lua",
  "test_eventplot_layout.lua",
  "test_hist_styles.lua",
  "test_boxplot_orientation.lua",
  "test_imshow_colorbar.lua",
  "test_eventplot_colors.lua",
  "test_boxplot_means.lua",
  "test_violin_means.lua",
  "test_bar_linewidth.lua",
  "test_imshow_alpha.lua",
  "test_broken_barh.lua",
  "test_eventplot_labels.lua",
  "test_pie_explode.lua",
  "test_hist_linewidth.lua",
  "test_title_loc.lua",
  "test_legend_layout.lua",
  "test_legend_frame.lua",
  "test_errorbar_errorevery.lua",
  "test_marker_style.lua",
  "test_ecdf_complementary.lua",
  "test_bar_multicolor.lua",
  "test_annotation_background.lua",
  "test_labelpad.lua",
  "test_pie_distances.lua",
  "test_hist2d_empty.lua",
  "test_scatter_markers.lua",
  "test_annotation_rotation.lua",
  "test_error_stem_markers.lua",
  "test_eventplot_linestyle.lua",
  "test_barh_hatch.lua",
  "test_stem_horizontal.lua",
  "test_scatter_alpha.lua",
  "test_quiver_angles.lua",
  "test_tick_style.lua",
  "test_hist_hatch.lua",
  "test_violin_horizontal.lua",
  "test_pie_rotatelabels.lua",
  "test_fill_hatch.lua",
  "test_span_hatch.lua",
  "test_title_style.lua",
  "test_pie_edge.lua",
  "test_scatter_edgecolors.lua",
  "test_errorbar_limits.lua",
  "test_step_fill.lua",
  "test_hist_edges.lua",
  "test_axis_label_style.lua",
  "test_legend_spacing.lua",
  "test_errorbar_xlimits.lua",
  "test_scatter_linewidths.lua",
  "test_hexbin_norm.lua",
  "test_hist2d_lognorm.lua",
  "test_pie_label_style.lua",
  "test_quiver_colors.lua",
  "test_boxplot_notch.lua",
  "test_eventplot_eventcolors.lua",
  "test_boxplot_whis.lua",
  "test_pie_counterclock.lua",
  "test_hist2d_edges.lua",
  "test_errorbar_ecolors.lua",
  "test_legend_fontsize.lua",
  "test_boxplot_widths.lua",
  "test_violin_widths.lua",
  "test_errorbar_sizes.lua",
  "test_eventplot_widths.lua",
  "test_box_visibility.lua",
  "test_quiver_headwidth.lua",
  "test_legend_title_fontsize.lua",
  "test_bar_edgecolors.lua",
  "test_hist_edgecolors.lua",
  "test_box_colors_alpha.lua",
  "test_violin_alpha.lua",
  "test_quiver_linewidths.lua",
  "test_eventplot_alpha.lua",
  "test_bar_linewidths.lua",
  "test_hist_linewidths.lua",
  "test_box_edgecolors.lua",
  "test_violin_edgecolors.lua",
  "test_pie_alpha.lua",
  "test_polar_errorbar_arrays.lua",
  "test_polar_quiver_arrays.lua",
  "test_title_fontweight.lua",
  "test_axis_label_fontweight.lua",
  "test_legend_markerfirst.lua",
  "test_polar_bar_edges.lua",
  "test_polar_bar_alpha.lua",
  "test_pie_text_weight.lua",
  "test_legend_title_align.lua",
  "test_ticklabel_weight.lua",
  "test_annotation_fontweight.lua",
  "test_legend_fontweight.lua",
  "test_barh_heights.lua",
  "test_eventplot_linestyles.lua",
  "test_grid_zorder.lua",
  "test_contour_label_style.lua",
  "test_scatter_markerangle.lua",
  "test_box_showmedians.lua",
  "test_legend_title_weight.lua",
  "test_subplots_wspace.lua",
  "test_subplots_hspace.lua",
  "test_subplots_margins.lua",
  "test_quiver_head_array.lua",
  "test_stem_linewidths.lua",
  "test_polar_quiver_head_array.lua",
  "test_polar_quiver_headwidth.lua",
  "test_errorbar_capsizes.lua",
  "test_stem_markersizes.lua",
  "test_quiver_headwidth_array.lua",
  "test_polar_errorbar_capsizes.lua",
  "test_polar_quiver_headwidth_array.lua",
  "test_errorbar_marker_widths.lua",
  "test_stem_marker_widths.lua",
  "test_stem_marker_colors.lua",
  "test_bar_width_array.lua",
  "test_bar_bottom_array.lua",
  "test_bar_align_edge.lua",
  "test_barh_left_array.lua",
  "test_barh_align_edge.lua",
  "test_violin_bandwidths.lua",
  "test_contour_linewidths.lua",
  "test_contour_linestyles.lua",
  "test_quiver_alphas.lua",
  "test_polar_quiver_alphas.lua",
  "test_polar_contour_linewidths.lua",
  "test_polar_contour_linestyles.lua",
  "test_box_flier_sizes.lua",
  "test_box_flier_colors.lua",
  "test_box_flier_markers.lua",
  "test_export.lua",
}

print("luaplotlib test suite")
for _, file in ipairs(test_files) do
  current_file = file
  print("  " .. file)
  local path = root .. "/tests/" .. file
  local ok, err = pcall(dofile, path)
  if not ok then
    failed = failed + 1
    total = total + 1
    io.write("F")
    failures[#failures + 1] = string.format("[%s] unable to load test file\n  %s",
      file, tostring(err):gsub("\n", "\n  "))
  end
end
io.write("\n")

if #failures > 0 then
  io.write("\nfailures:\n")
  for i, failure in ipairs(failures) do
    io.write(string.format("%d. %s\n", i, failure))
  end
end

io.write(string.format("\n%d tests, %d passed, %d failed\n", total, passed, failed))
if failed > 0 then
  os.exit(1)
end
os.exit(0)
