local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, opts or {})
  return fig
end

test("violin accepts median and quartile widths", function()
  local fig = violin_fig({
    medianwidth = { 1, 3 },
    quartilewidth = { 2, 4 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-median"[^>]*stroke%-width="3"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke%-width="4"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.medianwidth, 1)
  assert_equal(scenes[2].style.quartilewidth, 4)
  assert_error("one entry per sample", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { medianwidth = { 2 } })
  end)
  assert_error("must be >= 0", function()
    fig:violinplot({ { 1, 2 } }, { quartilewidth = -1 })
  end)
end)

test("violin accepts mean marker shape and size", function()
  local fig = violin_fig({
    showmeans = true, meanline = false,
    meanmarker = { "diamond", "square" },
    meansize = { 3, 6 },
  })
  local svg = fig:to_svg()
  assert_contains(svg, '<polygon class="violin-mean-marker"')
  assert_contains(svg, '<rect class="violin-mean-marker"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.meanmarker, "diamond")
  assert_equal(scenes[2].style.meansize, 6)
  assert_error("one entry per sample", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { meanmarker = { "circle" } })
  end)
  assert_error("must be circle", function()
    fig:violinplot({ { 1, 2 } }, { meanmarker = "star" })
  end)
  assert_error("must be >= 0.1", function()
    fig:violinplot({ { 1, 2 } }, { meansize = 0 })
  end)
end)

test("violin accepts extrema outline width", function()
  local fig = violin_fig({
    showextrema = true,
    extremaedgewidth = { 1, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-width="1"')
  assert_match(svg, 'class="violin%-extrema"[^>]*stroke%-width="3"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.extremaedgewidth, 1)
  assert_equal(scenes[2].style.extremaedgewidth, 3)
  assert_error("one entry per sample", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { extremaedgewidth = { 2 } })
  end)
  assert_error("must be >= 0", function()
    fig:violinplot({ { 1, 2 } }, { extremaedgewidth = -1 })
  end)
end)
