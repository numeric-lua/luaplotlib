local plt = require("luaplotlib")

test("pie accepts one hatch per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, { hatch = { "/", "x", "." } })
  local svg = fig:to_svg()
  local patterns = 0
  for _ in svg:gmatch('<pattern id="hatch%-x%-') do patterns = patterns + 1 end
  assert_equal(patterns, 3)
  assert_contains(svg, 'class="pie-slice"')
  assert_match(svg, 'class="pie%-slice"[^>]*fill="url%(#hatch%-')
  local scene = fig:to_scene().pie
  assert_equal(scene.hatches[1], "/")
  assert_equal(scene.hatches[2], "x")
end)

test("pie hatch arrays validate length and names", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { hatch = { "/" } })
  end)
  assert_error("pie hatch must be", function()
    fig:pie({ 1, 2 }, { hatch = { "/", "bad" } })
  end)
end)
