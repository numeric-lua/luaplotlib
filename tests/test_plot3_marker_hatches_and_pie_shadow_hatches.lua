local plt = require("luaplotlib")

test("plot3 and pie shadow accept hatching options", function()
  local p3 = plt.figure3d({ width = 480, height = 360 })
  p3:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "circle", markerhatch = "/",
  })
  local svg = p3:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="url%(#hatch3d%-2f%-')
  assert_match(svg, '<pattern id="hatch3d%-2f%-')
  assert_equal(p3:to_scene().series[1].markerhatch, "/")
  p3 = plt.figure3d({ width = 480, height = 360 })
  p3:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "square", markerhatches = { "|", "-" },
  })
  svg = p3:to_svg()
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="url%(#hatch3d%-7c%-')
  assert_match(svg, 'class="line3d%-marker"[^>]*fill="url%(#hatch3d%-2d%-')
  assert_equal(p3:to_scene().series[1].markerhatches[2], "-")
  assert_error("must have one entry per point", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ marker = "circle", markerhatches = { "/" } })
  end)
  assert_error("must be /", function()
    plt.figure3d():plot({1,2},{1,2},{1,2},{ marker = "circle", markerhatch = "?" })
  end)
  local alias = plt.figure3d({ width = 480, height = 360 })
  alias:plot({ 1, 2 }, { 1, 2 }, { 1, 2 }, {
    marker = "circle", hatches = { "o", "x" },
  })
  assert_match(alias:to_svg(), 'class="line3d%-marker"[^>]*fill="url%(#hatch3d%-6f%-')

  local pie = plt.figure()
  pie:pie({ 1, 2 }, { shadow = true, shadow_hatch = "." })
  local psvg = pie:to_svg()
  assert_match(psvg, 'class="pie%-shadow"[^>]*fill="url%(#hatch%-2e%-')
  assert_match(psvg, '<pattern id="hatch%-2e%-')
  assert_equal(pie:to_scene().pie.shadow_hatch, ".")
  pie = plt.figure()
  pie:pie({ 1, 2 }, {
    shadow = true, shadow_hatches = { "o", "x" },
    shadow_colors = { "#111111", "#222222" },
  })
  psvg = pie:to_svg()
  assert_match(psvg, 'class="pie%-shadow"[^>]*fill="url%(#hatch%-6f%-')
  assert_match(psvg, 'class="pie%-shadow"[^>]*fill="url%(#hatch%-78%-')
  assert_equal(pie:to_scene().pie.shadow_hatches[2], "x")
  assert_error("must have one entry per slice", function()
    plt.figure():pie({1,2},{ shadow_hatches = { "." } })
  end)
  assert_error("must be /", function()
    plt.figure():pie({1,2},{ shadow_hatch = "?" })
  end)
end)
