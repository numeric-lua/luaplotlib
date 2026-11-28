local plt = require("luaplotlib")

test("subplots hspace widens vertical gaps", function()
  local base = plt.subplots(2, 1, { width = 400, height = 700 })
  local spaced = plt.subplots(2, 1, {
    width = 400, height = 700, hspace = 30,
  })
  local function y2(fig)
    local svg = fig:to_svg()
    local y = svg:match('data%-row="2" data%-col="1" transform="translate%([%d%.%-]+ ([%d%.%-]+)%)')
    return tonumber(y)
  end
  assert_true(spaced:to_scene().hspace == 30)
  assert_true(y2(spaced) > y2(base))
end)

test("subplots hspace validates non-negative numbers", function()
  assert_error("subplots hspace must be non%-negative", function()
    plt.subplots(2, 1, { hspace = -1 })
  end)
end)
