local plt = require("luaplotlib")

test("pie accepts one percentage color per slice", function()
  local fig = plt.figure()
  fig:pie({ 1, 2, 3 }, {
    autopct = true,
    pctcolor = { "#ff0000", "#00ff00", "#0000ff" },
  })
  local colors = {}
  for color in fig:to_svg():gmatch('class="pie%-percent"[^>]*fill="(#[%da-fA-F]+)"') do
    colors[#colors + 1] = color
  end
  assert_equal(colors[1], "#ff0000")
  assert_equal(colors[3], "#0000ff")
  assert_equal(fig:to_scene().pie.pctcolors[2], "#00ff00")
end)

test("pie pctcolor arrays validate length and colors", function()
  local fig = plt.figure()
  assert_error("one entry per slice", function()
    fig:pie({ 1, 2 }, { pctcolor = { "#ff0000" } })
  end)
  assert_error("must be a #RGB", function()
    fig:pie({ 1, 2 }, { pctcolor = { "#ff0000", "123" } })
  end)
end)
