local plt = require("luaplotlib")

local function event_fig(opts)
  local fig = plt.figure()
  fig:eventplot({ { 1 }, { 2, 3 } }, opts or {})
  return fig
end

test("eventplot accepts per-event geometry and line styles", function()
  local fig = event_fig({
    eventlengths = { 0.4, 0.6, 0.8 },
    eventoffsets = { 1, 2, 3 },
    eventlinewidths = { 1, 2, 3 },
    eventlinestyles = { "dashed", "dotted", "solid" },
    eventalphas = { 0.2, 0.5, 0.8 },
  })
  local svg = fig:to_svg()
  assert_match(svg,
    'class="event" data%-row="1" data%-offset="1" data%-length="0.4"')
  assert_match(svg,
    'class="event" data%-row="2" data%-offset="3" data%-length="0.8"')
  assert_match(svg, 'class="event"[^>]*stroke%-width="1" stroke%-dasharray="6 4" stroke%-opacity="0.2"')
  assert_match(svg, 'class="event"[^>]*stroke%-width="2" stroke%-dasharray="1.5 3" stroke%-opacity="0.5"')
  assert_match(svg, 'class="event"[^>]*stroke%-width="3" stroke%-opacity="0.8"')
  local scene = fig:to_scene().series[1]
  assert_equal(scene.eventlengths[2], 0.6)
  assert_equal(scene.eventoffsets[3], 3)
  assert_equal(scene.eventlinewidths[1], 1)
  assert_equal(scene.eventlinestyles[2], "dotted")
  assert_equal(scene.eventalphas[3], 0.8)
  assert_error("one entry per event", function()
    event_fig({ eventlengths = { 0.5 } })
  end)
  assert_error("must be >= 1e%-06", function()
    event_fig({ eventlengths = { 0.5, 0.5, 0 } })
  end)
  assert_error("must be solid", function()
    event_fig({ eventlinestyles = { "solid", "wavy", "solid" } })
  end)
  assert_error("must be <= 1", function()
    event_fig({ eventalphas = { 0.5, 2, 0.5 } })
  end)
  assert_error("must be >= 0", function()
    event_fig({ eventlinewidths = { 1, -1, 1 } })
  end)
end)
