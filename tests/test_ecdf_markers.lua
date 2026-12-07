local plt = require("luaplotlib")

local function ecdf_fig(opts)
  local fig = plt.figure()
  fig:ecdf({ 3, 1, 2, 4 }, opts or {})
  return fig
end

test("ecdf accepts marker typography", function()
  local plain = ecdf_fig()
  assert_not_contains(plain:to_svg(), 'class="marker"')
  local fig = ecdf_fig({
    marker = "diamond", markersize = 7,
    markerfacecolor = "#ff0000", markeredgecolor = "#000000",
    markeredgewidth = 2,
  })
  local svg = fig:to_svg()
  assert_match(svg, '<polygon class="marker"[^>]*fill="#ff0000"')
  assert_match(svg, '<polygon class="marker"[^>]*stroke="#000000" stroke%-width="2"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.marker, "diamond")
  assert_equal(style.markersize, 7)
  assert_equal(style.markerfacecolor, "#ff0000")
  assert_equal(style.markeredgecolor, "#000000")
  assert_equal(style.markeredgewidth, 2)
  assert_error("marker must be", function()
    ecdf_fig({ marker = "star" })
  end)
  assert_error("markersize must be >= 0.1", function()
    ecdf_fig({ marker = "circle", markersize = 0 })
  end)
  assert_error("markerfacecolor must be a", function()
    ecdf_fig({ marker = "circle", markerfacecolor = "123" })
  end)
  assert_error("markeredgecolor must be a", function()
    ecdf_fig({ marker = "circle", markeredgecolor = "123" })
  end)
  assert_error("markeredgewidth must be >= 0", function()
    ecdf_fig({ marker = "circle", markeredgewidth = -1 })
  end)
end)
