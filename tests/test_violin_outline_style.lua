local plt = require("luaplotlib")

local function violin_fig(opts)
  local fig = plt.figure()
  fig:violinplot({ { 1, 2, 3, 4 }, { 2, 3, 4, 5 } }, opts or {})
  return fig
end

test("violinplot accepts per-sample outline widths and styles", function()
  local fig = violin_fig({
    linewidth = { 1, 3 },
    linestyle = { "solid", "dashed" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-body"[^>]*stroke%-width="1"')
  assert_match(svg, 'class="violin%-body"[^>]*stroke%-width="3"[^>]*stroke%-dasharray="6 4"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.linewidth, 1)
  assert_equal(scenes[2].style.linestyle, "dashed")
  assert_error("match the number of samples", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { linewidth = { 1 } })
  end)
  assert_error("must be solid", function()
    fig:violinplot({ { 1, 2 } }, { linestyle = "wavy" })
  end)
end)

test("violinplot accepts median, mean-line, and quartile colors", function()
  local fig = violin_fig({
    showmeans = true, meanline = true, showquartiles = true,
    mediancolor = { "#ff0000", "#00ff00" },
    meanlinecolor = { "#0000ff", "#ff00ff" },
    quartilecolor = { "#111111", "#222222" },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="violin%-median"[^>]*stroke="#ff0000"')
  assert_match(svg, 'class="violin%-median"[^>]*stroke="#00ff00"')
  assert_match(svg, 'class="violin%-mean%-line"[^>]*stroke="#0000ff"')
  assert_match(svg, 'class="violin%-quartile"[^>]*stroke="#222222"')
  local scenes = fig:to_scene().series
  assert_equal(scenes[1].style.mediancolor, "#ff0000")
  assert_equal(scenes[2].style.meanlinecolor, "#ff00ff")
  assert_equal(scenes[2].style.quartilecolor, "#222222")
  assert_error("match the number of samples", function()
    fig:violinplot({ { 1, 2 }, { 2, 3 } }, { mediancolor = { "#ff0000" } })
  end)
  assert_error("must be a", function()
    fig:violinplot({ { 1, 2 } }, { quartilecolor = "123" })
  end)
end)
