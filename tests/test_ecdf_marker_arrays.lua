local plt = require("luaplotlib")

local function ecdf_fig(opts)
  local fig = plt.figure()
  local options = { marker = "square" }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:ecdf({ 3, 1, 2, 4 }, options)
  return fig
end

test("ecdf accepts per-point marker shape, size, outline, and rotation arrays", function()
  local fig = ecdf_fig({
    markers = { "square", "diamond", "triangle", "square" },
    markersizes = { 3, 4, 5, 6 },
    markeredgecolors = { "#ff0000", "#00ff00", "#0000ff", "#111111" },
    markeredgewidths = { 1, 2, 3, 4 },
    markerangles = { 0, 15, 30, 45 },
  })
  local svg = fig:to_svg()
  assert_match(svg, '<rect class="marker"[^>]*width="6" height="6"')
  assert_match(svg, '<rect class="marker"[^>]*width="12" height="12"')
  assert_match(svg, '<polygon class="marker"')
  assert_match(svg, 'class="marker"[^>]*stroke="#ff0000" stroke%-width="1"')
  assert_match(svg, 'class="marker"[^>]*stroke="#111111" stroke%-width="4"')
  assert_match(svg, 'rotate%(45 ')
  local style = fig:to_scene().series[1].style
  assert_equal(style.markers[2], "diamond")
  assert_equal(style.markersizes[3], 5)
  assert_equal(style.markeredgecolors[4], "#111111")
  assert_equal(style.markeredgewidths[3], 3)
  assert_equal(style.markerangles[2], 15)
  assert_error("marker array must match", function()
    ecdf_fig({ markers = { "circle" } })
  end)
  assert_error("markersizes must match", function()
    ecdf_fig({ markersizes = { 3 } })
  end)
  assert_error("markeredgecolors must match", function()
    ecdf_fig({ markeredgecolors = { "#ffffff" } })
  end)
  assert_error("markeredgewidths must match", function()
    ecdf_fig({ markeredgewidths = { 1 } })
  end)
  assert_error("markerangles must match", function()
    ecdf_fig({ markerangles = { 0 } })
  end)
end)
