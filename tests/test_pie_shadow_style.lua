local plt = require("luaplotlib")

test("pie shadow accepts color and opacity", function()
  local fig = plt.figure()
  fig:pie({ 1, 2 }, {
    shadow = true, shadow_color = "#334155", shadow_alpha = 0.4,
  })
  local svg = fig:to_svg()
  assert_match(svg, 'class="pie%-shadow"[^>]*fill="#334155" fill%-opacity="0.4"')
  local scene = fig:to_scene().pie
  assert_equal(scene.shadow_color, "#334155")
  assert_equal(scene.shadow_alpha, 0.4)
  assert_error("shadow_color must be a", function()
    fig:pie({ 1 }, { shadow = true, shadow_color = "123" })
  end)
  assert_error("shadow_alpha must be <= 1", function()
    fig:pie({ 1 }, { shadow = true, shadow_alpha = 2 })
  end)
end)

test("pie shadow accepts offsets", function()
  local base = plt.figure()
  base:pie({ 1 }, { shadow = true })
  local shifted = plt.figure()
  shifted:pie({ 1 }, {
    shadow = true, shadow_dx = 12, shadow_dy = -5,
  })
  local function path(fig)
    return fig:to_svg():match('class="pie%-shadow" d="([^"]*)"')
  end
  assert_true(path(base) ~= path(shifted))
  local scene = shifted:to_scene().pie
  assert_equal(scene.shadow_dx, 12)
  assert_equal(scene.shadow_dy, -5)
  assert_error("shadow_dx must be a number", function()
    shifted:pie({ 1 }, { shadow = true, shadow_dx = "x" })
  end)
  assert_error("shadow_dy must be a number", function()
    shifted:pie({ 1 }, { shadow = true, shadow_dy = "x" })
  end)
end)

test("pie shadow accepts one visibility per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, { shadow = { true, false, true } })
  local shadows = 0
  for _ in fig:to_svg():gmatch('class="pie%-shadow"') do
    shadows = shadows + 1
  end
  assert_equal(shadows, 2)
  local scene = fig:to_scene().pie
  assert_equal(scene.shadows[1], true)
  assert_equal(scene.shadows[2], false)
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { shadow = { true } })
  end)
end)
