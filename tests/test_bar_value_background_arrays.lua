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
  assert_match(svg, 'class="' .. cls .. '%-value%-background"[^>]*rx="1" fill="#ff0000" fill%-opacity="0.3"')
  assert_match(svg, 'class="' .. cls .. '%-value%-background"[^>]*rx="5" fill="#0000ff" fill%-opacity="0.9"')
  assert_match(svg, 'class="' .. cls .. '%-value%-background"[^>]*stroke="#000000" stroke%-width="1" stroke%-opacity="0.4"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.valuebackgroundcolors[2], "#00ff00")
  assert_equal(style.valuebackgroundalphas[3], 0.9)
  assert_equal(style.valuebackgroundpads[3], 3)
  assert_equal(style.valuebackgroundcorners[2], 3)
  assert_equal(style.valuebackgroundedgealphas[1], 0.4)
end

local opts = {
  valuebackgroundcolors = { "#ff0000", "#00ff00", "#0000ff" },
  valuebackgroundalphas = { 0.3, 0.6, 0.9 },
  valuebackgroundpads = { 1, 2, 3 },
  valuebackgroundcorners = { 1, 3, 5 },
  valuebackgroundedgecolor = "#000000",
  valuebackgroundedgewidths = { 1, 2, 3 },
  valuebackgroundedgealphas = { 0.4, 0.6, 0.8 },
}

test("bar value boxes accept per-bar fill, geometry, and edge arrays", function()
  local fig = bar_fig(opts)
  check(fig, false)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundcolors = { "#ffffff" } })
  end)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundpads = { 1 } })
  end)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgealphas = { 0.5 } })
  end)
  assert_error("must be <= 1", function()
    bar_fig({ valuebackgroundalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    bar_fig({ valuebackgroundcorners = { 1, -1, 1 } })
  end)
end)

test("barh value boxes accept per-bar fill, geometry, and edge arrays", function()
  local fig = bar_fig(opts, true)
  check(fig, true)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundcolors = { "#ffffff" } }, true)
  end)
  assert_error("one value per bar", function()
    bar_fig({ valuebackgroundedgealphas = { 0.5 } }, true)
  end)
end)
