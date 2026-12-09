local plt = require("luaplotlib")

local function error_fig(opts)
  local fig = plt.figure({ width = 480, height = 480 })
  local options = {}
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:polar_errorbar({ 0, 1, 2 }, { 2, 3, 4 }, { 0.2, 0.3, 0.4 }, options)
  return fig
end

test("polar errorbar accepts per-point stroke and cap styles", function()
  local fig = error_fig({
    elinestyles = { "dashed", "dotted", "solid" },
    errorcapstyles = { "round", "square", "butt" },
    erroralphas = { 0.3, 0.6, 0.9 },
    caplinecolor = { "#ff0000", "#00ff00", "#0000ff" },
    caplinewidth = { 1, 2, 3 },
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="polar%-errorbar[^"]*"[^>]*stroke%-opacity="0.3" stroke%-dasharray="6 4"')
  assert_match(svg, 'class="polar%-errorbar[^"]*"[^>]*stroke%-opacity="0.6" stroke%-dasharray="2 3"')
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.3" stroke%-linecap="round"')
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke="#00ff00" stroke%-width="2" stroke%-opacity="0.6" stroke%-linecap="square"')
  assert_match(svg, 'class="polar%-errorbar%-cap"[^>]*stroke="#0000ff" stroke%-width="3" stroke%-opacity="0.9" stroke%-linecap="butt"')
  local style = fig:to_scene().polar.series[1].style
  assert_equal(style.elinestyles[2], "dotted")
  assert_equal(style.errorcapstyles[3], "butt")
  assert_equal(style.erroralphas[1], 0.3)
  assert_equal(style.caplinecolors[2], "#00ff00")
  assert_equal(style.caplinewidths[3], 3)
  assert_error("must match the number of points", function()
    error_fig({ elinestyles = { "solid" } })
  end)
  assert_error("must be solid", function()
    error_fig({ elinestyles = { "solid", "wavy", "solid" } })
  end)
  assert_error("must be round", function()
    error_fig({ errorcapstyles = { "round", "bad", "butt" } })
  end)
  assert_error("must be <= 1", function()
    error_fig({ erroralphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("caplinecolor must be a", function()
    error_fig({ caplinecolor = "123" })
  end)
  assert_error("caplinewidth must be >= 0", function()
    error_fig({ caplinewidth = -1 })
  end)
end)
