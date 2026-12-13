local plt = require("luaplotlib")

local function halo_fig(kind, opts)
  local fig
  if kind == "polar" then
    fig = plt.figure({ width = 480, height = 480 })
    fig:polar({ 0, 1 }, { 2, 3 })
  elseif kind == "pie" then
    fig = plt.figure()
    fig:pie({ 1, 2, 3 })
  else
    fig = plt.figure()
    fig:scatter({ 1, 2 }, { 2, 3 })
  end
  local options = { halocolor = "#fff7ed", halowidth = 3, haloalpha = 0.8 }
  for key, value in pairs(opts or {}) do options[key] = value end
  fig:title("Series overview", options)
  return fig
end

test("figure titles accept text halos", function()
  local fig = halo_fig("cartesian")
  local svg = fig:to_svg()
  assert_match(svg, 'class="title"[^>]*paint%-order="stroke" stroke="#fff7ed" stroke%-width="3" stroke%-opacity="0.8"')
  local scene = fig:to_scene()
  assert_equal(scene.title_halocolor, "#fff7ed")
  assert_equal(scene.title_halowidth, 3)
  assert_equal(scene.title_haloalpha, 0.8)
  assert_match(halo_fig("polar"):to_svg(), 'class="title"[^>]*paint%-order="stroke" stroke="#fff7ed"')
  assert_match(halo_fig("pie"):to_svg(), 'class="title"[^>]*paint%-order="stroke" stroke="#fff7ed"')
  assert_error("halocolor must be a", function()
    halo_fig("cartesian", { halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    halo_fig("cartesian", { halowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    halo_fig("cartesian", { haloalpha = 2 })
  end)
end)

test("axis labels accept independent text halos", function()
  local fig = plt.figure()
  fig:scatter({ 1, 2 }, { 2, 3 })
  fig:xlabel("horizontal", {
    halocolor = "#f8fafc", halowidth = 2, haloalpha = 0.7,
  })
  fig:ylabel("vertical", {
    halocolor = "#0f172a", halowidth = 4, haloalpha = 0.9,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="xlabel"[^>]*paint%-order="stroke" stroke="#f8fafc" stroke%-width="2" stroke%-opacity="0.7"')
  assert_match(svg, 'class="ylabel"[^>]*paint%-order="stroke" stroke="#0f172a" stroke%-width="4" stroke%-opacity="0.9"')
  local scene = fig:to_scene()
  assert_equal(scene.xlabel_halocolor, "#f8fafc")
  assert_equal(scene.xlabel_halowidth, 2)
  assert_equal(scene.xlabel_haloalpha, 0.7)
  assert_equal(scene.ylabel_halocolor, "#0f172a")
  assert_equal(scene.ylabel_halowidth, 4)
  assert_equal(scene.ylabel_haloalpha, 0.9)
  assert_error("halocolor must be a", function()
    fig:xlabel("x", { halocolor = "123" })
  end)
  assert_error("must be >= 0", function()
    fig:ylabel("y", { halowidth = -1 })
  end)
  assert_error("must be <= 1", function()
    fig:xlabel("x", { haloalpha = 2 })
  end)
end)
