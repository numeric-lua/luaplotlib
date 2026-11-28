local plt = require("luaplotlib")

test("subplots wspace widens horizontal gaps", function()
  local base = plt.subplots(1, 2, { width = 700, height = 300 })
  local spaced = plt.subplots(1, 2, {
    width = 700, height = 300, wspace = 30,
  })
  local function x2(fig, row)
    local svg = fig:to_svg()
    local x = svg:match('data%-row="' .. row .. '" data%-col="2" transform="translate%(([%d%.%-]+) ')
    return tonumber(x)
  end
  local base_x, spaced_x = x2(base, 1), x2(spaced, 1)
  assert_true(base_x ~= nil and spaced_x ~= nil)
  assert_true(spaced_x > base_x)
  assert_equal(spaced:to_scene().wspace, 30)
end)

test("subplots wspace validates non-negative numbers", function()
  assert_error("subplots wspace must be non%-negative", function()
    plt.subplots(1, 2, { wspace = -1 })
  end)
end)
