local plt = require("luaplotlib")

local function hist_fig(opts)
  opts = opts or {}
  opts.bins = { 1, 2, 3, 4, 5, 6 }
  opts.histtype = "bar"
  local fig = plt.figure()
  fig:hist({ 1, 1, 2, 3, 4, 5 }, opts)
  return fig
end

local function values(fig)
  local out = {}
  for tag in fig:to_svg():gmatch('<text class="hist%-value"[^>]*>[^<]*</text>') do
    out[#out + 1] = tag
  end
  return out
end

test("hist accepts value labels and typography", function()
  local fig = hist_fig({
    show_values = true, valuecolor = "#ff0000",
    valuesize = 13, valueweight = "bold",
  })
  local tags = values(fig)
  assert_equal(#tags, 5)
  assert_contains(tags[1], 'font-size="13"')
  assert_contains(tags[1], 'fill="#ff0000"')
  assert_contains(tags[1], 'font-weight="bold"')
  local series = fig:to_scene().series[1]
  assert_equal(series.show_values, true)
  assert_equal(series.valuecolor, "#ff0000")
  assert_equal(series.valuesize, 13)
  assert_equal(series.valueweight, "bold")
end)

test("hist values accept string and function formats", function()
  local string_fig = hist_fig({
    show_values = true, valueformat = "%d units",
  })
  assert_contains(values(string_fig)[1], ">2 units</text>")

  local function_fig = hist_fig({
    show_values = true,
    valueformat = function(value) return "n=" .. tostring(value) end,
  })
  assert_contains(values(function_fig)[1], ">n=2</text>")
  assert_error("requires histtype bar", function()
    plt.figure():hist({ 1, 2 }, {
      show_values = true, histtype = "step",
    })
  end)
  assert_error("valueformat must be", function()
    hist_fig({ show_values = true, valueformat = 42 })
  end)
end)
