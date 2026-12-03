local plt = require("luaplotlib")

local function box_fig(opts)
  local fig = plt.figure()
  fig:boxplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, opts or {})
  return fig
end

test("boxplot accepts outline widths and line styles", function()
  local fig = box_fig({
    linewidth = { 1, 3 },
    linestyle = { "solid", "dashed" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box"[^>]*stroke%-width="1"')
  assert_match(svg, 'class="box"[^>]*stroke%-width="3"[^>]*stroke%-dasharray="6 4"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.linewidth, 1)
  assert_equal(scenes[2].style.linestyle, "dashed")
  assert_error("one entry per sample", function()
    fig:boxplot({ { 1, 2 }, { 2, 3 } }, { linewidth = { 1 } })
  end)
  assert_error("must be solid", function()
    fig:boxplot({ { 1, 2 } }, { linestyle = "wavy" })
  end)
end)

test("boxplot accepts median and mean-line colors", function()
  local fig = box_fig({
    showmeans = true, meanline = true,
    mediancolor = { "#ff0000", "#00ff00" },
    meanlinecolor = { "#0000ff", "#ff00ff" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-median"[^>]*stroke="#ff0000"')
  assert_match(svg, 'class="box%-median"[^>]*stroke="#00ff00"')
  assert_match(svg, 'class="box%-mean%-line"[^>]*stroke="#0000ff"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.mediancolor, "#ff0000")
  assert_equal(scenes[2].style.meanlinecolor, "#ff00ff")
  assert_error("one entry per sample", function()
    fig:boxplot({ { 1, 2 }, { 2, 3 } }, { mediancolor = { "#ff0000" } })
  end)
  assert_error("must be a", function()
    fig:boxplot({ { 1, 2 } }, { meanlinecolor = "123" })
  end)
end)

test("boxplot accepts whisker cap styles", function()
  local fig = box_fig({ capstyle = { "round", "square" } })
  local svg = fig:to_svg()
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-linecap="round"')
  assert_match(svg, 'class="box%-cap"[^>]*stroke%-linecap="square"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.capstyle, "round")
  assert_equal(scenes[2].style.capstyle, "square")
  assert_error("one entry per sample", function()
    fig:boxplot({ { 1, 2 }, { 2, 3 } }, { capstyle = { "round" } })
  end)
  assert_error("must be round", function()
    fig:boxplot({ { 1, 2 } }, { capstyle = "flat" })
  end)
end)
