local plt = require("luaplotlib")

local function bar_fig(opts, horizontal)
  local fig = plt.figure()
  local options = { show_values = true, valuebackgroundcolor = "#ffffff" }
  for key, value in pairs(opts or {}) do options[key] = value end
  if horizontal then
    fig:barh({ 1, 2, 3 }, { 2, 3, 4 }, options)
  else
    fig:bar({ 1, 2, 3 }, { 2, 3, 4 }, options)
  end
  return fig
end

local function check(fig, horizontal)
  local svg = fig:to_svg()
  local cls = horizontal and "barh" or "bar"
  assert_match(svg, 'class="' .. cls .. '%-value%-background"[^>]*stroke="#ff0000" stroke%-width="1" stroke%-opacity="0.7"')
  assert_match(svg, 'class="' .. cls .. '%-value%-background"[^>]*stroke="#0000ff" stroke%-width="5" stroke%-opacity="0.7"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.valuebackgroundedgecolor, "#000000")
  assert_equal(style.valuebackgroundedgewidth, 2)
  assert_equal(style.valuebackgroundedgealpha, 0.7)
  assert_equal(style.valuebackgroundedgecolors[2], "#00ff00")
  assert_equal(style.valuebackgroundedgewidths[3], 5)
end

test("bar value boxes accept outline styles and per-bar arrays", function()
  local fig = bar_fig({
    valuebackgroundedgecolor = "#000000",
    valuebackgroundedgewidth = 2,
    valuebackgroundedgealpha = 0.7,
    valuebackgroundedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuebackgroundedgewidths = { 1, 3, 5 },
  })
  check(fig, false)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgecolors = { "#ffffff" } })
  end)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgewidths = { 1 } })
  end)
  assert_error("must be >= 0", function()
    bar_fig({ valuebackgroundedgewidth = -1 })
  end)
  assert_error("must be <= 1", function()
    bar_fig({ valuebackgroundedgealpha = 2 })
  end)
  assert_error("must be a #RGB", function()
    bar_fig({ valuebackgroundedgecolor = "123" })
  end)
end)

test("barh value boxes accept outline styles and per-bar arrays", function()
  local fig = bar_fig({
    valuebackgroundedgecolor = "#000000",
    valuebackgroundedgewidth = 2,
    valuebackgroundedgealpha = 0.7,
    valuebackgroundedgecolors = { "#ff0000", "#00ff00", "#0000ff" },
    valuebackgroundedgewidths = { 1, 3, 5 },
  }, true)
  check(fig, true)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgecolors = { "#ffffff" } }, true)
  end)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgewidths = { 1 } }, true)
  end)
end)
