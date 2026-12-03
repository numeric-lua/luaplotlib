local plt = require("luaplotlib")

local function make_hist(opts)
  opts = opts or {}
  opts.bins = { 1, 2, 3, 4, 5, 6 }
  opts.histtype = "bar"
  local fig = plt.figure()
  fig:hist({ 1, 1, 2, 3, 4, 5 }, opts)
  return fig
end

local function bin_tags(fig)
  local tags = {}
  for tag in fig:to_svg():gmatch('<rect class="hist%-bin"[^>]*/>') do
    tags[#tags + 1] = tag
  end
  return tags
end

test("hist accepts per-bin colors", function()
  local fig = make_hist({
    colors = { "#ff0000", "#00ff00", "#0000ff", "#ffff00", "#ff00ff" },
  })
  local tags = bin_tags(fig)
  assert_contains(tags[1], 'fill="#ff0000"')
  assert_contains(tags[3], 'fill="#0000ff"')
  assert_equal(fig:to_scene().series[1].style.colors[2], "#00ff00")
  assert_error("one color per bin", function()
    make_hist({ colors = { "#ff0000" } })
  end)
end)

test("hist accepts per-bin hatches and line styles", function()
  local fig = make_hist({
    hatches = { "/", "\\", "|", "-", "+" },
    linestyles = { "solid", "dashed", "dotted", "solid", "dashed" },
  })
  local tags = bin_tags(fig)
  assert_contains(tags[1], 'fill="url(#')
  assert_contains(tags[2], 'fill="url(#')
  assert_contains(tags[2], 'stroke-dasharray="6 4"')
  assert_contains(tags[3], 'stroke-dasharray="2 3"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.hatches[2], "\\")
  assert_equal(style.linestyles[2], "dashed")
  assert_error("one pattern per bin", function()
    make_hist({ hatches = { "/" } })
  end)
  local plain = make_hist({
    hatches = { "/", false, "none", ".", "+" },
  })
  local plain_tags = bin_tags(plain)
  assert_contains(plain_tags[2], 'fill="#1f77b4"')
  assert_contains(plain_tags[3], 'fill="#1f77b4"')
  assert_error("must be solid", function()
    make_hist({ linestyles = { "solid", "wavy", "solid", "solid", "solid" } })
  end)
end)

test("hist accepts per-bin fill and edge opacity", function()
  local fig = make_hist({
    alpha = { 0.2, 0.4, 0.6, 0.8, 1 },
    edgealphas = { 1, 0.9, 0.7, 0.5, 0.3 },
  })
  local tags = bin_tags(fig)
  assert_contains(tags[1], 'fill-opacity="0.2"')
  assert_contains(tags[2], 'stroke-opacity="0.9"')
  assert_contains(tags[4], 'fill-opacity="0.8"')
  local style = fig:to_scene().series[1].style
  assert_equal(style.alphas[3], 0.6)
  assert_equal(style.edgealphas[3], 0.7)
  assert_error("one value per bin", function()
    make_hist({ alpha = { 0.5 } })
  end)
  assert_error("one value per bin", function()
    make_hist({ edgealphas = { 0.5 } })
  end)
end)
