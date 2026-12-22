local plt = require("luaplotlib")

test("broken_barh ranges accept caps, joins, and corners", function()
  local fig = plt.figure()
  fig:broken_barh({ { 1, 2 }, { 4, 1.5 }, { 7, 3 } }, { 0, 1 }, {
    edgecolor = "#000000", linewidth = 2,
    linecap = "square",
    linejoin = "miter",
    linejoins = { "round", "bevel", "round" },
    corners = { 0, 2, 4 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="broken%-barh"[^>]*data%-index="1"[^>]*stroke%-linejoin="round" stroke%-linecap="square"')
  assert_match(svg, 'class="broken%-barh"[^>]*data%-index="2"[^>]*stroke%-linejoin="bevel" stroke%-linecap="square"')
  assert_match(svg, 'class="broken%-barh"[^>]*data%-index="2"[^>]*rx="2"')
  assert_match(svg, 'class="broken%-barh"[^>]*data%-index="3"[^>]*rx="4"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linecap, "square")
  assert_equal(style.linejoins[1], "round")
  assert_equal(style.corners[3], 4)
  assert_error("must be round, butt, or square", function()
    plt.figure():broken_barh({{1,2}},{0,1},{ linecap = "bad" })
  end)
  assert_error("must be miter, round, or bevel", function()
    plt.figure():broken_barh({{1,2}},{0,1},{ linejoins = { "bad" } })
  end)
  assert_error("must be >= 0", function()
    plt.figure():broken_barh({{1,2}},{0,1},{ corners = { -1 } })
  end)
end)

test("broken_barh outlines accept independent line alpha", function()
  local fig = plt.figure()
  fig:broken_barh({ { 1, 2 }, { 4, 1.5 }, { 7, 3 } }, { 0, 1 }, {
    edgecolor = "#000000", edgealpha = 0.8,
    linealpha = 0.4,
    linealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="broken%-barh"[^>]*stroke%-opacity="0.2"')
  assert_match(svg, 'class="broken%-barh"[^>]*stroke%-opacity="0.5"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.linealpha, 0.4)
  assert_equal(style.linealphas[2], 0.5)
  assert_error("must be <= 1", function()
    plt.figure():broken_barh({{1,2}},{0,1},{ linealpha = 2 })
  end)
  assert_error("must have one entry per range", function()
    plt.figure():broken_barh({{1,2}},{0,1},{ linealphas = { 0.5, 0.6 } })
  end)
end)
