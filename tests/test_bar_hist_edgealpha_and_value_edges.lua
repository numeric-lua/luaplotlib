local plt = require("luaplotlib")

test("bar and barh accept scalar edgealpha fallback", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, { alpha = 0.8, edgealpha = 0.4 })
  fig:barh({ 1, 2 }, { 2, 5 }, { alpha = 0.7, edgealpha = 0.3 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar"[^>]*fill%-opacity="0.8" stroke%-opacity="0.4"')
  assert_match(svg, 'class="barh"[^>]*fill%-opacity="0.7" stroke%-opacity="0.3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.edgealpha, 0.4)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:bar({1},{2},{ edgealpha = 2 })
  end)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:barh({1},{2},{ edgealpha = 2 })
  end)
end)

test("histogram accepts scalar edgealpha fallback", function()
  local fig = plt.figure()
  fig:hist({ 1, 2, 2, 3, 4 }, { bins = 3, alpha = 0.6, edgealpha = 0.35 })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-bin"[^>]*fill%-opacity="0.6" stroke%-opacity="0.35"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.edgealpha, 0.35)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:hist({1,2,3},{ edgealpha = 2 })
  end)
  assert_error("requires histtype bar", function()
    local f = plt.figure(); f:hist({1,2,3},{ histtype = "step", edgealpha = 0.5 })
  end)
end)

test("polar bar accepts scalar edgealpha fallback", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 3, 4, 5 }, { alpha = 0.75, edgealpha = 0.45 })
  assert_match(fig:to_svg(), 'class="polar%-bar"[^>]*fill%-opacity="0.75" stroke%-opacity="0.45"')
  local scene = fig:to_scene()
  assert_equal(scene.polar.series[1].style.edgealpha, 0.45)
  assert_error("must be <= 1", function()
    local f = plt.figure(); f:polar_bar({0},{1},{ edgealpha = 2 })
  end)
end)

test("histogram value background edge alpha arrays", function()
  local fig = plt.figure()
  fig:hist({ 1, 2, 3 }, {
    bins = 3, show_values = true,
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundedgealpha = 0.9,
    valuebackgroundedgealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-value%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.2"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].valuebackgroundedgealphas[3], 0.8)
  assert_error("one entry per bin", function()
    local f = plt.figure(); f:hist({1,2,3},{ bins = 3, show_values = true,
      valuebackgroundedgealphas = { 0.5 } })
  end)
end)

test("polar bar value background edge alpha arrays", function()
  local fig = plt.figure({ width = 480, height = 480 })
  fig:polar_bar({ 0, 1, 2 }, { 3, 4, 5 }, {
    show_values = true,
    valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundedgealpha = 0.9,
    valuebackgroundedgealphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-bar%-value%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.2"')
  local scene = fig:to_scene()
  assert_equal(scene.polar.series[1].valuebackgroundedgealphas[3], 0.8)
  assert_error("one entry per bar", function()
    local f = plt.figure({ width = 480, height = 480 })
    f:polar_bar({0,1},{1,2},{ show_values = true,
      valuebackgroundedgealphas = { 0.5 } })
  end)
end)
