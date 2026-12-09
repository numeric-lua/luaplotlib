local plt = require("luaplotlib")

local function hist_fig(opts)
  local fig = plt.figure()
  local options = {
    bins = { 1, 2, 3, 4, 5, 6 }, histtype = "bar", show_values = true,
  }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:hist({ 1, 1, 2, 3, 4, 5 }, options)
  return fig
end

test("hist value backgrounds accept per-bin arrays", function()
  local fig = hist_fig({
    valuerotations = { 0, -10, 10, -20, 20 },
    valuebackgroundcolors = { "#fef3c7", "#e0f2fe", "#ede9fe", "#dcfce7", "#fce7f3" },
    valuebackgroundalphas = { 0.3, 0.4, 0.5, 0.6, 0.7 },
    valuebackgroundpads = { 1, 2, 3, 4, 5 },
    valuebackgroundcorners = { 1, 2, 3, 4, 5 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="hist%-value%-background"[^>]*rx="1" fill="#fef3c7" fill%-opacity="0.3"')
  assert_match(svg, 'class="hist%-value%-background"[^>]*rx="5" fill="#fce7f3" fill%-opacity="0.7"')
  assert_match(svg, 'class="hist%-value"[^>]*transform="rotate%([%-]20 ')
  assert_match(svg, 'class="hist%-value"[^>]*transform="rotate%(20 ')
  local series = fig:to_scene().series[1]
  assert_equal(series.valuerotations[2], -10)
  assert_equal(series.valuebackgroundcolors[3], "#ede9fe")
  assert_equal(series.valuebackgroundalphas[4], 0.6)
  assert_equal(series.valuebackgroundpads[5], 5)
  assert_equal(series.valuebackgroundcorners[5], 5)
  assert_error("one entry per bin", function()
    hist_fig({ valuerotations = { 0 } })
  end)
  assert_error("one entry per bin", function()
    hist_fig({ valuebackgroundcolors = { "#ffffff" } })
  end)
  assert_error("must be <= 1", function()
    hist_fig({ valuebackgroundalphas = { 0.5, 2, 0.5, 0.5, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    hist_fig({ valuebackgroundpads = { 1, 2, -1, 4, 5 } })
  end)
  assert_error("must be >= 0", function()
    hist_fig({ valuebackgroundcorners = { 1, 2, 3, 4, -1 } })
  end)
end)
