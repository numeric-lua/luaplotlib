local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, opts or {})
  return fig
end

test("violin accepts center color and width", function()
  local fig = violin_fig({
    centercolor = { "#ff0000", "#00ff00" },
    centerwidth = { 1, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-center"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="violin%-center"[^>]*stroke="#00ff00" stroke%-width="3"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.centercolor, "#ff0000")
  assert_equal(scenes[2].style.centerwidth, 3)
  assert_error("match the number of samples", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { centercolor = { "#ff0000" } })
  end)
  assert_error("must be >= 0", function()
    fig:violinplot({ { 1, 2 } }, { centerwidth = -1 })
  end)
end)

test("violin accepts extrema color and size", function()
  local fig = violin_fig({
    showextrema = true,
    extremacolor = { "#0000ff", "#ff00ff" },
    extremasize = { 2, 5 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-extrema"[^>]*r="2" fill="#0000ff"')
  assert_match(svg, 'class="violin%-extrema"[^>]*r="5" fill="#ff00ff"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.extremacolor, "#0000ff")
  assert_equal(scenes[2].style.extremasize, 5)
  assert_error("match the number of samples", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { extremasize = { 2 } })
  end)
  assert_error("must be >= 0", function()
    fig:violinplot({ { 1, 2 } }, { extremasize = -1 })
  end)
end)

test("violin accepts mean marker color", function()
  local fig = violin_fig({
    showmeans = true, meanline = false,
    meancolor = { "#123456", "#654321" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*fill="#123456"')
  assert_match(svg, 'class="violin%-mean%-marker"[^>]*fill="#654321"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.meancolor, "#123456")
  assert_error("must be a", function()
    fig:violinplot({ { 1, 2 } }, { meancolor = "123" })
  end)
end)
