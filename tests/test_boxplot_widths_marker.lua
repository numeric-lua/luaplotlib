local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, opts or {})
  return fig
end

test("boxplot accepts median, whisker, and cap widths", function()
  local fig = box_fig({
    medianwidth = { 1, 3 },
    whiskerwidth = { 2, 4 },
    capwidth = { 5, 6 },
    showcaps = true,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-median"[^>]*stroke%-width="3"')
  assert_match(svg, 'class="box%-whisker"[^>]*stroke%-width="4"')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-width="6"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.medianwidth, 1)
  assert_equal(scenes[2].style.whiskerwidth, 4)
  assert_equal(scenes[2].style.capwidth, 6)
  assert_error("one entry per sample", function()
    fig:boxplot({ { 1, 2 }, { 2, 3 } }, { medianwidth = { 2 } })
  end)
  assert_error("must be >= 0", function()
    fig:boxplot({ { 1, 2 } }, { capwidth = -1 })
  end)
end)

test("boxplot accepts mean marker shape and size", function()
  local fig = box_fig({
    showmeans = true, meanline = false,
    meanmarker = { "diamond", "square" },
    meansize = { 3, 6 },
    edgecolors = { "#ff0000", "#00ff00" },
  })
  local svg = fig:to_svg()
  assert_contains(svg, '<polygon class="box-mean-marker"')
  assert_contains(svg, '<rect class="box-mean-marker"')
  assert_match(svg, 'class="box%-mean%-marker"[^>]*fill="#ff0000"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.meanmarker, "diamond")
  assert_equal(scenes[2].style.meansize, 6)
  assert_error("one entry per sample", function()
    fig:boxplot({ { 1, 2 }, { 2, 3 } }, { meanmarker = { "circle" } })
  end)
  assert_error("must be circle", function()
    fig:boxplot({ { 1, 2 } }, { meanmarker = "star" })
  end)
  assert_error("must be >= 0.1", function()
    fig:boxplot({ { 1, 2 } }, { meansize = 0 })
  end)
end)
