local plt = require("luaplotlib")

local function pie_fig(opts)
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, opts or {})
  return fig
end

test("pie leader lines accept per-slice colors", function()
  local fig = pie_fig({ leader_color = { "#ff0000", "#00ff00", "#0000ff" } })
  local colors = {}
  for color in fig:to_svg():gmatch('class="pie%-label%-line"[^>]*stroke="([^"]*)"') do
    colors[#colors + 1] = color
  end
  assert_equal(colors[1], "#ff0000")
  assert_equal(colors[3], "#0000ff")
  assert_equal(fig:to_scene().pie.leader_colors[2], "#00ff00")
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { leader_color = { "#ff0000" } })
  end)
end)

test("pie leader lines accept widths and styles", function()
  local fig = pie_fig({
    leader_width = { 1, 2, 3 },
    leader_linestyle = { "solid", "dashed", "dotted" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-label%-line"[^>]*stroke%-width="3"')
  assert_contains(svg, 'stroke-dasharray="6 4"')
  assert_contains(svg, 'stroke-dasharray="2 3"')
  local scene = fig:to_scene().pie
  assert_equal(scene.leader_widths[2], 2)
  assert_equal(scene.leader_styles[3], "dotted")
  assert_error("leader_width%[2%] must be >= 0", function()
    fig:pie({ 1, 2 }, { leader_width = { 1, -1 } })
  end)
  assert_error("leader_linestyle must be solid", function()
    fig:pie({ 1, 2 }, { leader_linestyle = { "solid", "wavy" } })
  end)
end)

test("pie leader lines accept opacity", function()
  local fig = pie_fig({ leader_alpha = { 0.3, 0.6, 0.9 } })
  local alphas = {}
  for alpha in fig:to_svg():gmatch('class="pie%-label%-line"[^>]*stroke%-opacity="([%d%.]+)"') do
    alphas[#alphas + 1] = tonumber(alpha)
  end
  assert_equal(alphas[1], 0.3)
  assert_equal(alphas[3], 0.9)
  assert_equal(fig:to_scene().pie.leader_alphas[2], 0.6)
  assert_error("leader_alpha%[2%] must be <= 1", function()
    fig:pie({ 1, 2 }, { leader_alpha = { 0.5, 2 } })
  end)
end)

test("pie leader lines can be hidden per slice", function()
  local fig = pie_fig({ leader_visible = { true, false, true } })
  local lines = 0
  for _ in fig:to_svg():gmatch('class="pie%-label%-line"') do lines = lines + 1 end
  assert_equal(lines, 2)
  assert_equal(fig:to_scene().pie.leader_visibles[2], false)
  assert_error("leader_visible%[2%] must be a boolean", function()
    fig:pie({ 1, 2 }, { leader_visible = { true, "no" } })
  end)
end)
