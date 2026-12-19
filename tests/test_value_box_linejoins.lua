local plt = require("luaplotlib")

test("bar and barh value boxes accept outline line joins", function()
  local fig = plt.figure()
  fig:bar({ 1, 2 }, { 3, 4 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinejoin = "round",
    valuebackgroundlinejoins = { "round", "bevel" },
  })
  fig:barh({ "a", "b" }, { 2, 3 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinejoin = "bevel",
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="bar%-value%-background"[^>]*stroke%-linejoin="round"')
  assert_match(svg, 'class="bar%-value%-background"[^>]*stroke%-linejoin="bevel"')
  assert_match(svg, 'class="barh%-value%-background"[^>]*stroke%-linejoin="bevel"')
  local scene = fig:to_scene()
  assert_equal(scene.series[1].style.valuebackgroundlinejoin, "round")
  assert_equal(scene.series[1].style.valuebackgroundlinejoins[2], "bevel")
  assert_equal(scene.series[2].style.valuebackgroundlinejoin, "bevel")
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:bar({1},{2},{ show_values = true,
      valuebackgroundlinejoin = "bad" })
  end)
  assert_error("one value per bar", function()
    local f = plt.figure(); f:bar({1,2},{2,3},{ show_values = true,
      valuebackgroundlinejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:barh({"a","b"},{2,3},{ show_values = true,
      valuebackgroundlinejoins = { "bad", "round" } })
  end)
end)

test("hist and polar bar value boxes accept outline line joins", function()
  local hist = plt.figure()
  hist:hist({ 1, 2, 3 }, {
    bins = 3, show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinejoin = "bevel",
    valuebackgroundlinejoins = { "round", "bevel", "miter" },
  })
  assert_match(hist:to_svg(), 'class="hist%-value%-background"[^>]*stroke%-linejoin="round"')
  local hstyle = hist:to_scene().series[1]
  assert_equal(hstyle.valuebackgroundlinejoin, "bevel")
  assert_equal(hstyle.valuebackgroundlinejoins[2], "bevel")

  local polar = plt.figure({ width = 480, height = 480 })
  polar:polar_bar({ 0, 1, 2 }, { 3, 4, 5 }, {
    show_values = true, valuebackgroundcolor = "#ffffff",
    valuebackgroundedgecolor = "#000000", valuebackgroundedgewidth = 1,
    valuebackgroundlinejoin = "round",
    valuebackgroundlinejoins = { "round", "bevel", "round" },
  })
  assert_match(polar:to_svg(), 'class="polar%-bar%-value%-background"[^>]*stroke%-linejoin="round"')
  local pstyle = polar:to_scene().polar.series[1]
  assert_equal(pstyle.valuebackgroundlinejoin, "round")
  assert_equal(pstyle.valuebackgroundlinejoins[2], "bevel")

  assert_error("one entry per bin", function()
    local f = plt.figure(); f:hist({1,2,3},{ bins = 3, show_values = true,
      valuebackgroundlinejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:hist({1,2,3},{ show_values = true,
      valuebackgroundlinejoin = "bad" })
  end)
  assert_error("one entry per bar", function()
    local f = plt.figure(); f:polar_bar({0,1},{1,2},{ show_values = true,
      valuebackgroundlinejoins = { "round" } })
  end)
  assert_error("must be miter, round, or bevel", function()
    local f = plt.figure(); f:polar_bar({0,1},{1,2},{ show_values = true,
      valuebackgroundlinejoins = { "bad", "round" } })
  end)
end)
