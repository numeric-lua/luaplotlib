-- Public Figure object and series construction.

local colors = require("luaplotlib.colors")
local data = require("luaplotlib.data")
local polar = require("luaplotlib.polar")
local util = require("luaplotlib.util")

local Figure = {}
Figure.__index = Figure

local DEFAULT_DPI = 100
local DEFAULT_WIDTH_INCHES = 6.4
local DEFAULT_HEIGHT_INCHES = 4.8

local PLOT_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  marker = true,
  markers = true,
  markersize = true,
  markersizes = true,
  markevery = true,
  markerangle = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markerfillalpha = true,
  markerfillalphas = true,
  markeredgealpha = true,
  markeredgealphas = true,
  linealpha = true,
  alpha = true,
}

local POLAR_LINE_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  marker = true,
  markers = true,
  markersize = true,
  markersizes = true,
  size = true,
  s = true,
  markerangle = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markerfillalpha = true,
  markerfillalphas = true,
  markeredgealpha = true,
  markeredgealphas = true,
  linealpha = true,
  alpha = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_SCATTER_OPTIONS = {
  color = true,
  colors = true,
  markerfacecolor = true,
  markerfacecolors = true,
  label = true,
  size = true,
  sizes = true,
  s = true,
  markersize = true,
  markersizes = true,
  alpha = true,
  alphas = true,
  hatch = true,
  hatches = true,
  edgealpha = true,
  edgealphas = true,
  fillalpha = true,
  fillalphas = true,
  edgecolor = true,
  edgecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  edgejoin = true,
  edgejoins = true,
  edgecap = true,
  edgecaps = true,
  edgelinestyle = true,
  edgelinestyles = true,
  linewidth = true,
  linewidths = true,
  edgewidth = true,
  edgewidths = true,
  marker = true,
  markerangle = true,
  markerangles = true,
  markers = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_BAR_OPTIONS = {
  color = true,
  colors = true,
  label = true,
  width = true,
  widths = true,
  alpha = true,
  hatch = true,
  hatches = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  linewidth = true,
  linewidths = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  edgealpha = true,
  edgealphas = true,
  linealpha = true,
  linealphas = true,
  show_values = true,
  valuecolor = true,
  valuealpha = true,
  valuealphas = true,
  valuecolors = true,
  valuecolors = true,
  valuesize = true,
  valuesizes = true,
  valueweight = true,
  valueweights = true,
  valueformat = true,
  valuealpha = true,
  valueoffset = true,
  valueoffsets = true,
  valuerotation = true,
  valuebackgroundcolor = true,
  valuebackgroundalpha = true,
  valuebackgroundpad = true,
  valuebackgroundcorner = true,
  valuerotations = true,
  valuebackgroundcolors = true,
  valuebackgroundalphas = true,
  valuebackgroundpads = true,
  valuebackgroundcorners = true,
  valuebackgroundedgecolor = true,
  valuebackgroundedgewidth = true,
  valuebackgroundedgealpha = true,
  valuebackgroundedgealphas = true,
  valuebackgroundedgecolors = true,
  valuebackgroundedgewidths = true,
  valuebackgroundlinestyle = true,
  valuebackgroundlinestyles = true,
  valuebackgroundlinejoin = true,
  valuebackgroundlinejoins = true,
  valuebackgroundlinecap = true,
  valuebackgroundlinecaps = true,
  valuehalocolor = true,
  valuehalowidth = true,
  valuehaloalpha = true,
  valuehalocolors = true,
  valuehalowidths = true,
  valuehaloalphas = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_ANNOTATE_OPTIONS = {
  xytext = true,
  color = true,
  fontsize = true,
  fontweight = true,
  align = true,
  arrow = true,
  backgroundcolor = true,
  backgroundedgecolor = true,
  backgroundedgealpha = true,
  backgroundalpha = true,
  backgroundpad = true,
  backgroundradius = true,
  backgroundhatch = true,
  backgroundlinestyle = true,
  backgroundlinewidth = true,
  backgroundlinejoin = true,
  backgroundlinecap = true,
  fontstyle = true,
  textalpha = true,
  halocolor = true,
  halowidth = true,
  haloalpha = true,
  rotation = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_ERRORBAR_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  marker = true,
  markers = true,
  markersize = true,
  markersizes = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markeredgealpha = true,
  markeredgealphas = true,
  markerfillalpha = true,
  markerfillalphas = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  linealpha = true,
  alpha = true,
  capsize = true,
  capsizes = true,
  elinewidth = true,
  elinewidths = true,
  ecolor = true,
  ecolors = true,
  elinestyle = true,
  errorcapstyle = true,
  erroralpha = true,
  elinestyles = true,
  errorcapstyles = true,
  erroralphas = true,
  caplinecolor = true,
  caplinewidth = true,
  caplinealpha = true,
  caplinealphas = true,
  caplinecapstyle = true,
  caplinecapstyles = true,
  caplinelestyle = true,
  caplinelestyles = true,
  thetaerr = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_QUIVER_OPTIONS = {
  color = true,
  colors = true,
  label = true,
  linewidth = true,
  linewidths = true,
  alpha = true,
  alphas = true,
  shaftcolor = true,
  headcolor = true,
  headedgecolor = true,
  shaftcolors = true,
  headcolors = true,
  headedgecolors = true,
  headedgewidth = true,
  headedgewidths = true,
  headhatch = true,
  headhatches = true,
  headlinejoin = true,
  headlinejoins = true,
  headlinestyle = true,
  headlinestyles = true,
  shaftalpha = true,
  headalpha = true,
  headalphas = true,
  headfillalpha = true,
  headfillalphas = true,
  headedgealpha = true,
  headedgealphas = true,
  shaftalphas = true,
  capstyle = true,
  capstyles = true,
  linestyle = true,
  linestyles = true,
  head = true,
  heads = true,
  headwidth = true,
  headwidths = true,
  scale = true,
  scales = true,
  pivot = true,
  pivots = true,
  max_arrows = true,
  normalize = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_STREAMPLOT_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  linealpha = true,
  headedgealpha = true,
  headlinestyle = true,
  alpha = true,
  density = true,
  step = true,
  max_steps = true,
  max_lines = true,
  max_points = true,
  arrows = true,
  arrow_fraction = true,
  head = true,
  arrowcolor = true,
  arrowalpha = true,
  headwidth = true,
  headedgecolor = true,
  headedgewidth = true,
  headlinejoin = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_HEATMAP_OPTIONS = {
  vmin = true,
  vmax = true,
  rmin = true,
  rmax = true,
  theta_min = true,
  theta_max = true,
  alpha = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  linewidth = true,
  linewidths = true,
  edgealpha = true,
  edgealphas = true,
  linestyle = true,
  linestyles = true,
  hatch = true,
  hatches = true,
  linejoin = true,
  label = true,
  colorbar = true,
  colorbar_label = true,
  colorbar_ticks = true,
  colorbar_tick_values = true,
  degrees = true,
  theta_unit = true,
}

local POLAR_CONTOUR_OPTIONS = {
  vmin = true,
  vmax = true,
  levels = true,
  color = true,
  colors = true,
  alphas = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  linecaps = true,
  linejoins = true,
  alpha = true,
  label = true,
  labels = true,
  label_fontsize = true,
  label_color = true,
  label_format = true,
  label_weight = true,
  label_fontstyle = true,
  label_halo_color = true,
  labelalpha = true,
  label_halo_width = true,
  label_halo_alpha = true,
  label_backgroundcolor = true,
  label_backgroundalpha = true,
  label_backgroundpad = true,
  label_backgroundcorner = true,
  label_backgroundedgecolor = true,
  label_backgroundedgewidth = true,
  label_backgroundedgealpha = true,
  label_backgroundlinestyle = true,
  label_backgroundlinejoin = true,
  label_backgroundlinecap = true,
  label_backgroundcolors = true,
  label_backgroundalphas = true,
  label_backgroundpads = true,
  label_backgroundcorners = true,
  label_backgroundedgecolors = true,
  label_backgroundedgewidths = true,
  label_backgroundedgealphas = true,
  label_backgroundlinestyles = true,
  label_backgroundlinejoins = true,
  label_backgroundlinecaps = true,
  label_colors = true,
  labelalphas = true,
  label_halo_colors = true,
  label_halo_widths = true,
  label_halo_alphas = true,
  rmin = true,
  rmax = true,
  theta_min = true,
  theta_max = true,
  degrees = true,
  theta_unit = true,
}

local SCATTER_OPTIONS = {
  color = true,
  colors = true,
  markerfacecolor = true,
  markerfacecolors = true,
  label = true,
  size = true,
  sizes = true,
  s = true,
  markersize = true,
  markersizes = true,
  alpha = true,
  alphas = true,
  hatch = true,
  hatches = true,
  edgealpha = true,
  edgealphas = true,
  fillalpha = true,
  fillalphas = true,
  edgecolor = true,
  edgecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  edgejoin = true,
  edgejoins = true,
  edgecap = true,
  edgecaps = true,
  edgelinestyle = true,
  edgelinestyles = true,
  linewidth = true,
  linewidths = true,
  edgewidth = true,
  edgewidths = true,
  marker = true,
  markerangle = true,
  markerangles = true,
  markers = true,
  c = true,
  vmin = true,
  vmax = true,
  colorbar = true,
  colorbar_label = true,
  colorbar_ticks = true,
  colorbar_tick_values = true,
}

local HIST_OPTIONS = {
  bins = true,
  rwidth = true,
  rwidths = true,
  color = true,
  label = true,
  alpha = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  range = true,
  density = true,
  cumulative = true,
  orientation = true,
  histtype = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  colors = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  corner = true,
  corners = true,
  linealpha = true,
  linealphas = true,
  edgealpha = true,
  edgealphas = true,
  show_values = true,
  valuecolor = true,
  valuealpha = true,
  valuealphas = true,
  valuecolors = true,
  valuesize = true,
  valuesizes = true,
  valueweight = true,
  valueweights = true,
  valueformat = true,
  valueoffset = true,
  valueoffsets = true,
  valuerotation = true,
  valuebackgroundcolor = true,
  valuebackgroundalpha = true,
  valuebackgroundpad = true,
  valuebackgroundcorner = true,
  valuerotations = true,
  valuebackgroundcolors = true,
  valuebackgroundalphas = true,
  valuebackgroundpads = true,
  valuebackgroundcorners = true,
  valuehalocolor = true,
  valuehalowidth = true,
  valuehaloalpha = true,
  valuehalocolors = true,
  valuehalowidths = true,
  valuehaloalphas = true,
  valuebackgroundedgecolor = true,
  valuebackgroundedgewidth = true,
  valuebackgroundedgealpha = true,
  valuebackgroundedgealphas = true,
  valuebackgroundedgecolors = true,
  valuebackgroundedgewidths = true,
  valuebackgroundlinestyle = true,
  valuebackgroundlinestyles = true,
  valuebackgroundlinejoin = true,
  valuebackgroundlinejoins = true,
  valuebackgroundlinecap = true,
  valuebackgroundlinecaps = true,
}

local HIST2D_OPTIONS = {
  bins = true,
  range = true,
  density = true,
  vmin = true,
  vmax = true,
  color_norm = true,
  norm = true,
  colorbar = true,
  colorbar_label = true,
  colorbar_ticks = true,
  colorbar_tick_values = true,
  alpha = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  edgealpha = true,
  edgealphas = true,
  linejoin = true,
  linecap = true,
  linealpha = true,
  linestyle = true,
  linestyles = true,
  corner = true,
  corners = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  show_empty = true,
  label = true,
}

local BAR_OPTIONS = {
  color = true,
  label = true,
  labels = true,
  series_labels = true,
  colors = true,
  width = true,
  widths = true,
  bottom = true,
  bottoms = true,
  align = true,
  linewidth = true,
  linewidths = true,
  alpha = true,
  edgecolor = true,
  edgecolors = true,
  stacked = true,
  grouped = true,
  bar_colors = true,
  show_values = true,
  valuecolor = true,
  valuealpha = true,
  valuealphas = true,
  valuecolors = true,
  valuesize = true,
  valuesizes = true,
  valueweight = true,
  valueweights = true,
  valueoffset = true,
  valueoffsets = true,
  valueformat = true,
  valuerotation = true,
  valuebackgroundcolor = true,
  valuebackgroundalpha = true,
  valuebackgroundpad = true,
  valuebackgroundcorner = true,
  valuebackgroundcolors = true,
  valuebackgroundalphas = true,
  valuebackgroundpads = true,
  valuebackgroundcorners = true,
  valuebackgroundedgecolor = true,
  valuebackgroundedgewidth = true,
  valuebackgroundedgealpha = true,
  valuebackgroundedgealphas = true,
  valuebackgroundedgecolors = true,
  valuebackgroundedgewidths = true,
  valuebackgroundlinestyle = true,
  valuebackgroundlinestyles = true,
  valuebackgroundlinejoin = true,
  valuebackgroundlinejoins = true,
  valuebackgroundlinecap = true,
  valuebackgroundlinecaps = true,
  valuehalocolor = true,
  valuehalowidth = true,
  valuehaloalpha = true,
  valuehalocolors = true,
  valuehalowidths = true,
  valuehaloalphas = true,
  valuecolors = true,
  hatch = true,
  hatches = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  corner = true,
  corners = true,
  alphas = true,
  edgealpha = true,
  edgealphas = true,
  linealpha = true,
  linealphas = true,
  yerr = true,
  ecolor = true,
  elinewidth = true,
  capsize = true,
  errorevery = true,
  erroralpha = true,
  elinestyle = true,
  errorcapstyle = true,
  elinestyles = true,
  errorcapstyles = true,
}

local FILL_OPTIONS = {
  color = true,
  label = true,
  alpha = true,
  edgecolor = true,
  hatch = true,
  where = true,
  interpolate = true,
  showline = true,
  linecolor = true,
  linewidth = true,
  linestyle = true,
  linealpha = true,
  edgealpha = true,
  linejoin = true,
  linecap = true,
}

local STEP_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linejoin = true,
  linecap = true,
  where = true,
  alpha = true,
  fill = true,
  fillalpha = true,
  fillcolor = true,
  fillhatch = true,
  filledgecolor = true,
  filledgewidth = true,
  filledgealpha = true,
  filllinestyle = true,
  filllinejoin = true,
  filllinecap = true,
}

local ECDF_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  linealpha = true,
  where = true,
  alpha = true,
  complementary = true,
  marker = true,
  markersize = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgewidth = true,
  markers = true,
  markersizes = true,
  markeredgecolors = true,
  markeredgewidths = true,
  markerangle = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markeredgealpha = true,
  markeredgealphas = true,
  markerfillalpha = true,
  markerfillalphas = true,
}

local STEM_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linewidths = true,
  linestyle = true,
  capstyle = true,
  capstyles = true,
  marker = true,
  markersize = true,
  markersizes = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markeredgealpha = true,
  markeredgealphas = true,
  markerfillalpha = true,
  markerfillalphas = true,
  markerangle = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  colors = true,
  linestyles = true,
  markers = true,
  base = true,
  orientation = true,
  linealpha = true,
  alpha = true,
  showbaseline = true,
  baselinecolor = true,
  baselinelinewidth = true,
  baselinelinestyle = true,
  baselinealpha = true,
}

local STACK_OPTIONS = {
  labels = true,
  colors = true,
  alpha = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  edgealpha = true,
  edgealphas = true,
  linewidth = true,
  linewidths = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  linealpha = true,
  linealphas = true,
  hatch = true,
  hatches = true,
  baseline = true,
}

local VIOLIN_OPTIONS = {
  positions = true,
  width = true,
  widths = true,
  points = true,
  bandwidth = true,
  bandwidths = true,
  showextrema = true,
  showmedians = true,
  showquartiles = true,
  showmeans = true,
  meanline = true,
  orientation = true,
  colors = true,
  color = true,
  labels = true,
  label = true,
  alpha = true,
  edgecolor = true,
  edgecolors = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  linestyle = true,
  linestyles = true,
  bodylinejoin = true,
  bodylinejoins = true,
  medianlinecap = true,
  medianlinecaps = true,
  quartilelinecap = true,
  quartilelinecaps = true,
  centerlinecap = true,
  centerlinecaps = true,
  mediancolor = true,
  mediancolors = true,
  meanlinecolor = true,
  meanlinecolors = true,
  quartilecolor = true,
  quartilecolors = true,
  centercolor = true,
  centercolors = true,
  centerwidth = true,
  centerwidths = true,
  extremacolor = true,
  extremacolors = true,
  extremasize = true,
  extremasizes = true,
  extremaedgewidth = true,
  extremaedgewidths = true,
  extremaedgejoin = true,
  extremaedgejoins = true,
  extremaedgecap = true,
  extremaedgecaps = true,
  extremaedgealpha = true,
  extremaedgealphas = true,
  extremaedgelinestyle = true,
  extremaedgelinestyles = true,
  extremamarker = true,
  extremamarkers = true,
  extremaedgecolor = true,
  extremaedgecolors = true,
  extremaalpha = true,
  extremaalphas = true,
  meanmarkeredgecolor = true,
  meanmarkeredgecolors = true,
  meanmarkeredgewidth = true,
  meanmarkeredgewidths = true,
  meanmarkeredgejoin = true,
  meanmarkeredgejoins = true,
  meanmarkeredgecap = true,
  meanmarkeredgecaps = true,
  meanmarkeralpha = true,
  meanmarkeralphas = true,
  meanmarkeredgealpha = true,
  meanmarkeredgealphas = true,
  meanmarkerangles = true,
  meancolor = true,
  meancolors = true,
  medianwidth = true,
  medianwidths = true,
  quartilewidth = true,
  quartilewidths = true,
  meanmarker = true,
  meanmarkers = true,
  meansize = true,
  meansizes = true,
  medianlinestyle = true,
  quartilelinestyle = true,
  centerlinestyle = true,
  meanlinestyle = true,
  bodyalpha = true,
  medianlinestyles = true,
  quartilelinestyles = true,
  centerlinestyles = true,
  meanlinestyles = true,
  meanlinewidth = true,
  meanlinewidths = true,
  meanlinealpha = true,
  meanlinealphas = true,
  meanlinecap = true,
  meanlinecaps = true,
  bodyalphas = true,
}

local PIE_OPTIONS = {
  labels = true,
  colors = true,
  color = true,
  alpha = true,
  startangle = true,
  counterclock = true,
  autopct = true,
  radius = true,
  inner_radius = true,
  explode = true,
  shadow = true,
  shadow_color = true,
  shadow_alpha = true,
  shadow_dx = true,
  shadow_dy = true,
  shadow_colors = true,
  shadow_alphas = true,
  shadow_hatch = true,
  shadow_hatches = true,
  shadow_offsets = true,
  shadow_edgecolor = true,
  shadow_edgewidth = true,
  shadow_linejoin = true,
  shadow_linejoins = true,
  shadow_linecap = true,
  shadow_linecaps = true,
  shadow_linestyle = true,
  shadow_linestyles = true,
  shadow_edgealpha = true,
  shadow_edgecolors = true,
  shadow_edgewidths = true,
  shadow_edgealphas = true,
  edgecolor = true,
  edgecolors = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  linestyle = true,
  linestyles = true,
  linewidth = true,
  hatch = true,
  labelsize = true,
  labelcolor = true,
  labelweight = true,
  pctsize = true,
  pctcolor = true,
  pctweight = true,
  labelalpha = true,
  labelbackgroundcolor = true,
  labelbackgroundalpha = true,
  labelbackgroundpad = true,
  labelbackgroundcorner = true,
  labelbackgroundedgecolor = true,
  labelbackgroundedgewidth = true,
  labelbackgroundedgealpha = true,
  labelbackgroundedgealphas = true,
  labelbackgroundlinestyle = true,
  labelbackgroundlinestyles = true,
  labelbackgroundlinejoin = true,
  labelbackgroundlinejoins = true,
  labelbackgroundlinecap = true,
  labelbackgroundlinecaps = true,
  labelbackgroundcolors = true,
  labelbackgroundhatch = true,
  labelbackgroundhatches = true,
  labelbackgroundalphas = true,
  labelbackgroundpads = true,
  labelbackgroundcorners = true,
  labelbackgroundedgecolors = true,
  labelbackgroundedgewidths = true,
  pctalpha = true,
  pctbackgroundcolor = true,
  pctbackgroundalpha = true,
  pctbackgroundpad = true,
  pctbackgroundcorner = true,
  pctbackgroundedgecolor = true,
  pctbackgroundedgewidth = true,
  pctbackgroundcolors = true,
  pctbackgroundhatch = true,
  pctbackgroundhatches = true,
  pctbackgroundalphas = true,
  pctbackgroundpads = true,
  pctbackgroundcorners = true,
  pctbackgroundedgecolors = true,
  pctbackgroundedgewidths = true,
  pctbackgroundedgealpha = true,
  pctbackgroundedgealphas = true,
  pctbackgroundlinestyle = true,
  pctbackgroundlinestyles = true,
  pctbackgroundlinejoin = true,
  pctbackgroundlinejoins = true,
  pctbackgroundlinecap = true,
  pctbackgroundlinecaps = true,
  labelhalocolor = true,
  labelhalowidth = true,
  pcthalocolor = true,
  pcthalowidth = true,
  haloalpha = true,
  labelhalocolors = true,
  labelhalowidths = true,
  labelhaloalphas = true,
  pcthalocolors = true,
  pcthalowidths = true,
  pcthaloalphas = true,
  haloalphas = true,
  labelfontstyle = true,
  pctfontstyle = true,
  edgealpha = true,
  labelalphas = true,
  pctalphas = true,
  labelfontstyles = true,
  pctfontstyles = true,
  edgealphas = true,
  labeldistance = true,
  labeldistances = true,
  pctdistance = true,
  pctdistances = true,
  leader_color = true,
  leader_colors = true,
  leader_width = true,
  leader_widths = true,
  leader_linestyle = true,
  leader_linestyles = true,
  leader_capstyle = true,
  leader_capstyles = true,
  leader_linejoin = true,
  leader_linejoins = true,
  leader_alpha = true,
  leader_alphas = true,
  leader_visible = true,
  leader_visibles = true,
  rotatelabels = true,
  legend = true,
}

local BARH_OPTIONS = {
  color = true,
  colors = true,
  label = true,
  labels = true,
  height = true,
  heights = true,
  left = true,
  lefts = true,
  align = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  corner = true,
  corners = true,
  alphas = true,
  edgealpha = true,
  edgealphas = true,
  linealpha = true,
  linealphas = true,
  alpha = true,
  edgecolor = true,
  edgecolors = true,
  bar_colors = true,
  show_values = true,
  valuecolor = true,
  valuealpha = true,
  valuealphas = true,
  valuecolors = true,
  valuesize = true,
  valuesizes = true,
  valueweight = true,
  valueweights = true,
  valueoffset = true,
  valueoffsets = true,
  valueformat = true,
  valuerotation = true,
  valuebackgroundcolor = true,
  valuebackgroundalpha = true,
  valuebackgroundpad = true,
  valuebackgroundcorner = true,
  valuebackgroundcolors = true,
  valuebackgroundalphas = true,
  valuebackgroundpads = true,
  valuebackgroundcorners = true,
  valuebackgroundedgecolor = true,
  valuebackgroundedgewidth = true,
  valuebackgroundedgealpha = true,
  valuebackgroundedgealphas = true,
  valuebackgroundedgecolors = true,
  valuebackgroundedgewidths = true,
  valuebackgroundlinestyle = true,
  valuebackgroundlinestyles = true,
  valuebackgroundlinejoin = true,
  valuebackgroundlinejoins = true,
  valuebackgroundlinecap = true,
  valuebackgroundlinecaps = true,
  valuehalocolor = true,
  valuehalowidth = true,
  valuehaloalpha = true,
  valuehalocolors = true,
  valuehalowidths = true,
  valuehaloalphas = true,
  valuecolors = true,
  xerr = true,
  ecolor = true,
  elinewidth = true,
  capsize = true,
  errorevery = true,
  erroralpha = true,
  elinestyle = true,
  errorcapstyle = true,
  elinestyles = true,
  errorcapstyles = true,
}

local BROKEN_BARH_OPTIONS = {
  color = true,
  colors = true,
  label = true,
  alpha = true,
  alphas = true,
  edgecolor = true,
  edgecolors = true,
  edgealpha = true,
  edgealphas = true,
  linewidth = true,
  linewidths = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
  linejoins = true,
  linecap = true,
  linecaps = true,
  linealpha = true,
  linealphas = true,
  corner = true,
  corners = true,
  hatch = true,
  hatches = true,
}

local IMAGE_OPTIONS = {
  vmin = true,
  vmax = true,
  colorbar = true,
  colorbar_label = true,
  colorbar_ticks = true,
  colorbar_tick_values = true,
  alpha = true,
  alphas = true,
  label = true,
  extent = true,
  origin = true,
  edgecolor = true,
  edgecolors = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  edgealpha = true,
  corner = true,
  corners = true,
  edgealphas = true,
  linestyle = true,
  linestyles = true,
  linejoin = true,
}

local CONTOUR_OPTIONS = {
  levels = true,
  color = true,
  colors = true,
  alphas = true,
  linewidth = true,
  label = true,
  labels = true,
  label_fontsize = true,
  label_color = true,
  label_format = true,
  label_rotation = true,
  label_weight = true,
  label_fontstyle = true,
  label_backgroundcolor = true,
  label_backgroundalpha = true,
  label_backgroundpad = true,
  label_backgroundedgecolor = true,
  label_backgroundedgewidth = true,
  label_backgroundcorner = true,
  label_backgroundedgealpha = true,
  label_backgroundlinestyle = true,
  label_backgroundlinejoin = true,
  label_backgroundlinecap = true,
  label_backgroundcolors = true,
  label_backgroundalphas = true,
  label_backgroundpads = true,
  label_backgroundedgecolors = true,
  label_backgroundedgewidths = true,
  label_backgroundcorners = true,
  label_backgroundedgealphas = true,
  label_backgroundlinestyles = true,
  label_backgroundlinejoins = true,
  label_backgroundlinecaps = true,
  labelalpha = true,
  label_halo_color = true,
  label_halo_width = true,
  label_halo_alpha = true,
  label_colors = true,
  labelalphas = true,
  label_halo_colors = true,
  label_halo_widths = true,
  label_halo_alphas = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  linecaps = true,
  linejoins = true,
  x = true,
  y = true,
}

local HEXBIN_OPTIONS = {
  gridsize = true,
  mincnt = true,
  vmin = true,
  vmax = true,
  norm = true,
  color_norm = true,
  colorbar = true,
  colorbar_label = true,
  colorbar_ticks = true,
  colorbar_tick_values = true,
  alpha = true,
  edgecolor = true,
  edgealpha = true,
  linejoin = true,
  linecap = true,
  linealpha = true,
  linestyle = true,
  hatch = true,
  linewidth = true,
  label = true,
}

local QUIVER_OPTIONS = {
  color = true,
  colors = true,
  label = true,
  linewidth = true,
  linewidths = true,
  alpha = true,
  alphas = true,
  shaftcolor = true,
  headcolor = true,
  headedgecolor = true,
  shaftcolors = true,
  headcolors = true,
  headedgecolors = true,
  headedgewidth = true,
  headedgewidths = true,
  headhatch = true,
  headhatches = true,
  headlinejoin = true,
  headlinejoins = true,
  headlinestyle = true,
  headlinestyles = true,
  shaftalpha = true,
  headalpha = true,
  headalphas = true,
  headfillalpha = true,
  headfillalphas = true,
  headedgealpha = true,
  headedgealphas = true,
  shaftalphas = true,
  capstyle = true,
  capstyles = true,
  linestyle = true,
  linestyles = true,
  head = true,
  heads = true,
  headwidth = true,
  headwidths = true,
  scale = true,
  scales = true,
  pivot = true,
  pivots = true,
  max_arrows = true,
  normalize = true,
  angles = true,
}


local BOX_OPTIONS = {
  color = true,
  label = true,
  labels = true,
  width = true,
  widths = true,
  orientation = true,
  showmeans = true,
  meanline = true,
  notch = true,
  showmedians = true,
  whis = true,
  showfliers = true,
  showbox = true,
  showwhiskers = true,
  showcaps = true,
  flier_marker = true,
  flier_markers = true,
  flier_markersize = true,
  flier_markersizes = true,
  flier_color = true,
  flier_colors = true,
  flier_edgecolor = true,
  flier_edgecolors = true,
  flier_edgejoin = true,
  flier_edgejoins = true,
  flier_edgecap = true,
  flier_edgecaps = true,
  flier_edgelinestyle = true,
  flier_edgelinestyles = true,
  flier_edgewidth = true,
  flier_edgewidths = true,
  flier_alpha = true,
  flier_alphas = true,
  flier_markerangle = true,
  flier_markerangles = true,
  colors = true,
  edgecolors = true,
  alpha = true,
  linewidth = true,
  linewidths = true,
  hatch = true,
  hatches = true,
  linestyle = true,
  linestyles = true,
  mediancolor = true,
  mediancolors = true,
  meanlinecolor = true,
  meanlinecolors = true,
  meancolor = true,
  meancolors = true,
  meanlinestyle = true,
  meanlinestyles = true,
  meanlinewidth = true,
  meanlinewidths = true,
  meanlinealpha = true,
  meanlinealphas = true,
  meanlinecap = true,
  meanlinecaps = true,
  medianlinecap = true,
  medianlinecaps = true,
  boxlinejoin = true,
  boxlinejoins = true,
  whiskerlinecap = true,
  whiskerlinecaps = true,
  capstyle = true,
  medianwidth = true,
  medianwidths = true,
  whiskerwidth = true,
  whiskerwidths = true,
  capwidth = true,
  capwidths = true,
  meanmarker = true,
  meanmarkers = true,
  meansize = true,
  meansizes = true,
  meanmarkeredgecolor = true,
  meanmarkeredgecolors = true,
  meanmarkeredgewidth = true,
  meanmarkeredgewidths = true,
  meanmarkeredgejoin = true,
  meanmarkeredgejoins = true,
  meanmarkeredgecap = true,
  meanmarkeredgecaps = true,
  meanmarkeralpha = true,
  meanmarkeralphas = true,
  meanmarkeredgealpha = true,
  meanmarkeredgealphas = true,
  meanmarkerangle = true,
  meanmarkerangles = true,
  boxlinestyle = true,
  whiskerlinestyle = true,
  caplinestyle = true,
  medianlinestyle = true,
  boxalpha = true,
  boxlinestyles = true,
  medianlinestyles = true,
  whiskerlinestyles = true,
  caplinestyles = true,
  boxalphas = true,
}

local ERRORBAR_OPTIONS = {
  color = true,
  label = true,
  linewidth = true,
  linestyle = true,
  linecap = true,
  linejoin = true,
  marker = true,
  markers = true,
  markersize = true,
  markersizes = true,
  markerfacecolor = true,
  markerfacecolors = true,
  markeredgecolor = true,
  markeredgecolors = true,
  markeredgewidth = true,
  markeredgewidths = true,
  markeredgejoin = true,
  markeredgejoins = true,
  markeredgecap = true,
  markeredgecaps = true,
  markeredgelinestyle = true,
  markeredgelinestyles = true,
  markeredgealpha = true,
  markeredgealphas = true,
  markerfillalpha = true,
  markerfillalphas = true,
  markerangles = true,
  markerhatch = true,
  markerhatches = true,
  linealpha = true,
  alpha = true,
  capsize = true,
  capsizes = true,
  elinewidth = true,
  elinewidths = true,
  ecolor = true,
  ecolors = true,
  errorevery = true,
  elinestyle = true,
  errorcapstyle = true,
  erroralpha = true,
  elinestyles = true,
  errorcapstyles = true,
  erroralphas = true,
  caplinecolor = true,
  caplinewidth = true,
  caplinealpha = true,
  caplinealphas = true,
  caplinecapstyle = true,
  caplinecapstyles = true,
  caplinelestyle = true,
  caplinelestyles = true,
  lolims = true,
  uplims = true,
  xlolims = true,
  xuplims = true,
}

local ANNOTATE_OPTIONS = {
  xytext = true,
  color = true,
  fontsize = true,
  fontweight = true,
  align = true,
  arrow = true,
  backgroundcolor = true,
  backgroundedgecolor = true,
  backgroundedgealpha = true,
  backgroundalpha = true,
  backgroundpad = true,
  backgroundradius = true,
  backgroundhatch = true,
  backgroundlinestyle = true,
  backgroundlinewidth = true,
  backgroundlinejoin = true,
  backgroundlinecap = true,
  fontstyle = true,
  textalpha = true,
  halocolor = true,
  halowidth = true,
  haloalpha = true,
  rotation = true,
}

local ARROW_OPTIONS = {
  color = true,
  linewidth = true,
  width = true,
  head = true,
  headsize = true,
  headwidth = true,
  headedgecolor = true,
  headedgewidth = true,
  headlinejoin = true,
  headlinestyle = true,
  headcolor = true,
  headhatch = true,
  headalpha = true,
  headfillalpha = true,
  headedgealpha = true,
  shaftalpha = true,
  linestyle = true,
  alpha = true,
  capstyle = true,
  shrink = true,
}

local ANNOTATION_ALIGNS = {
  left = true,
  center = true,
  right = true,
}

local DEFAULT_ANNOTATION_COLOR = "#222222"
local DEFAULT_ANNOTATION_FONTSIZE = 12
local DEFAULT_ARROW_LINEWIDTH = 1.5
local DEFAULT_ARROW_HEAD = 8

local MARKERS = {
  circle = true, o = true, point = true, dot = true,
  square = true, s = true,
  triangle = true, ["^"] = true,
  diamond = true, D = true,
  cross = true, ["+"] = true,
  x = true, X = true,
}

local LINESTYLES = {
  solid = true,
  dashed = true,
  dotted = true,
  none = true,
}

local HATCH_TYPES = {
  ["/"] = true,
  ["\\"] = true,
  ["|"] = true,
  ["-"] = true,
  ["+"] = true,
  x = true,
  ["."] = true,
  o = true,
}

local QUIVER_PIVOTS = {
  tail = true,
  middle = true,
  tip = true,
}

local LEGEND_LOCATIONS = {
  ["upper right"] = true,
  ["upper left"] = true,
  ["lower right"] = true,
  ["lower left"] = true,
  ["upper center"] = true,
  ["lower center"] = true,
  ["center left"] = true,
  ["center right"] = true,
  ["center"] = true,
  ["best"] = true,
}

local TITLE_LOCATIONS = {
  left = true,
  center = true,
  right = true,
}

local SCALES = {
  linear = true,
  log = true,
}

local function fail(message)
  util.fail(message, 3)
end

local function checked_scale(value, name, allow_default)
  if value == nil then
    if allow_default then
      return "linear"
    end
    fail(name .. " requires 'linear' or 'log'")
  end
  if type(value) ~= "string" or not SCALES[value] then
    fail(name .. " must be 'linear' or 'log', got " .. tostring(value))
  end
  return value
end

local function checked_style(self, opts, context)
  local color
  if opts.color == nil then
    color = colors.next(self._color_serial)
  else
    color = util.check_color(opts.color, context .. " color")
  end
  self._color_serial = self._color_serial + 1

  local label = opts.label
  if label ~= nil then
    util.check_string(label, context .. " label", true)
  end

  local alpha = 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, context .. " alpha")
  end

  local edgecolor = opts.edgecolor
  if edgecolor ~= nil then
    edgecolor = util.check_color(edgecolor, context .. " edgecolor")
  end

  return {
    color = color,
    label = label,
    alpha = alpha,
    edgecolor = edgecolor,
  }
end

local function checked_marker(value, context)
  if value == nil or value == false then
    return nil
  end
  if value == true then
    return "circle"
  end
  if type(value) ~= "string" or not MARKERS[value] then
    fail(context .. " marker must be circle, square, triangle, diamond, cross, x, true, or false")
  end
  return value
end

-- Normalize one marker (string/true/false) or one marker per data point.
local function checked_markers(value, count, context)
  if type(value) ~= "table" then
    return nil, checked_marker(value, context) or "circle"
  end
  if #value ~= count then
    fail(context .. " marker array must match the number of points")
  end
  local markers = {}
  for index = 1, count do
    local marker = checked_marker(value[index], context)
    if marker == nil then
      fail(string.format("%s marker[%d] must be a marker name or true",
        context, index))
    end
    markers[index] = marker
  end
  return markers, markers[1] or "circle"
end

local function checked_marker_widths(value, count, context)
  if type(value) ~= "table" then return nil end
  if #value ~= count then
    fail(context .. " markeredgewidth array must match the number of points")
  end
  local widths = {}
  for index = 1, #value do
    widths[index] = util.check_number(value[index],
      context .. " markeredgewidth[" .. index .. "]", 0)
  end
  return widths
end

local function checked_marker_join(value, context, name)
  if value ~= "miter" and value ~= "round" and value ~= "bevel" then
    fail(context .. " " .. name .. " must be miter, round, or bevel")
  end
  return value
end

local function checked_marker_joins(value, count, context, name)
  if value == nil then return nil end
  if type(value) ~= "table" or #value ~= count then
    fail(context .. " " .. name .. " must match the number of points")
  end
  local out = {}
  for index = 1, count do
    out[index] = checked_marker_join(value[index], context,
      name .. "[" .. index .. "]")
  end
  return out
end

local function checked_marker_cap(value, context, name)
  if value ~= "round" and value ~= "butt" and value ~= "square" then
    fail(context .. " " .. name .. " must be round, butt, or square")
  end
  return value
end

local function checked_marker_caps(value, count, context, name)
  if value == nil then return nil end
  if type(value) ~= "table" or #value ~= count then
    fail(context .. " " .. name .. " must match the number of points")
  end
  local out = {}
  for index = 1, count do
    out[index] = checked_marker_cap(value[index], context,
      name .. "[" .. index .. "]")
  end
  return out
end

local function checked_marker_linestyle(value, context, name)
  if value ~= "solid" and value ~= "dashed" and value ~= "dotted" and
      value ~= "none" then
    fail(context .. " " .. name ..
      " must be solid, dashed, dotted, or none")
  end
  return value
end

local function checked_marker_linestyles(value, count, context, name)
  if value == nil then return nil end
  if type(value) ~= "table" or #value ~= count then
    fail(context .. " " .. name .. " must match the number of points")
  end
  local out = {}
  for index = 1, count do
    out[index] = checked_marker_linestyle(value[index], context,
      name .. "[" .. index .. "]")
  end
  return out
end

local function checked_marker_style(opts, context, style)
  if opts.markerfacecolor ~= nil then
    style.markerfacecolor = util.check_color(opts.markerfacecolor,
      context .. " markerfacecolor")
  end
  if opts.markeredgecolor ~= nil then
    style.markeredgecolor = util.check_color(opts.markeredgecolor,
      context .. " markeredgecolor")
  end
  if opts.markeredgewidth ~= nil then
    style.markeredgewidth = util.check_number(opts.markeredgewidth,
      context .. " markeredgewidth", 0)
  end
  if opts.markeredgejoin ~= nil then
    style.markeredgejoin = checked_marker_join(opts.markeredgejoin, context,
      "markeredgejoin")
  end
  if opts.markeredgelinestyle ~= nil then
    style.markeredgelinestyle = checked_marker_linestyle(
      opts.markeredgelinestyle, context, "markeredgelinestyle")
  end
  return style
end

-- Normalize markevery into a sorted list of one-based point indices. An integer
-- is a stride starting at the first point; a table is an explicit index list.
local function checked_markevery(value, count, context)
  if value == nil then
    return nil
  end
  local indices = {}
  if type(value) == "number" then
    local stride = util.check_integer(value, context .. " markevery", 1)
    for index = 1, count, stride do
      indices[#indices + 1] = index
    end
  elseif type(value) == "table" then
    if #value == 0 then
      fail(context .. " markevery index table must not be empty")
    end
    local seen = {}
    for position = 1, #value do
      local index = util.check_integer(value[position],
        string.format("%s markevery[%d]", context, position), 1, count)
      if not seen[index] then
        seen[index] = true
        indices[#indices + 1] = index
      end
    end
    table.sort(indices)
  else
    fail(context .. " markevery must be a positive integer or an index table")
  end
  return indices
end

local function checked_xytext(value)
  if value == nil then
    return nil
  end
  if type(value) ~= "table" then
    fail("annotate xytext must be a {x, y} table")
  end

  local x, y = value[1], value[2]
  if x == nil and y == nil and (value.x ~= nil or value.y ~= nil) then
    x, y = value.x, value.y
  end
  if value[3] ~= nil or (value[1] ~= nil and value[2] == nil) then
    fail("annotate xytext must contain exactly two coordinates")
  end
  if x == nil then
    fail("annotate xytext requires an x coordinate")
  end
  if y == nil then
    fail("annotate xytext requires a y coordinate")
  end

  return {
    util.check_number(x, "annotate xytext x"),
    util.check_number(y, "annotate xytext y"),
  }
end

local function checked_arrow(value, color)
  if value == nil or value == false then
    return nil
  end
  if value == true then
    return {
      color = color,
      linewidth = DEFAULT_ARROW_LINEWIDTH,
      head = DEFAULT_ARROW_HEAD,
      headwidth = 0.5,
      linestyle = "solid",
      alpha = 1,
      capstyle = "round",
      shrink = 0,
    }
  end
  if type(value) ~= "table" then
    fail("annotate arrow must be a boolean or an options table")
  end

  value = util.check_options(value, ARROW_OPTIONS, "annotate arrow")
  local arrow_color = color
  if value.color ~= nil then
    arrow_color = util.check_color(value.color, "annotate arrow color")
  end

  local linewidth = DEFAULT_ARROW_LINEWIDTH
  local width = value.linewidth
  if width == nil then width = value.width end
  if width ~= nil then
    linewidth = util.check_number(width, "annotate arrow linewidth", 0)
  end

  local head = DEFAULT_ARROW_HEAD
  local head_value = value.head
  if head_value == nil then head_value = value.headsize end
  if head_value ~= nil then
    head = util.check_number(head_value, "annotate arrow head", 0)
  end
  local headwidth = 0.5
  if value.headwidth ~= nil then
    headwidth = util.check_number(value.headwidth,
      "annotate arrow headwidth", 0)
  end
  local linestyle = value.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("annotate arrow linestyle must be solid, dashed, or dotted")
  end
  local alpha = 1
  if value.alpha ~= nil then
    alpha = util.check_alpha(value.alpha, "annotate arrow alpha")
  end
  local capstyle = value.capstyle or "round"
  if capstyle ~= "round" and capstyle ~= "butt" and capstyle ~= "square" then
    fail("annotate arrow capstyle must be round, butt, or square")
  end
  local shrink = 0
  if value.shrink ~= nil then
    shrink = util.check_number(value.shrink, "annotate arrow shrink", 0)
  end
  local headedgecolor
  if value.headedgecolor ~= nil then
    headedgecolor = util.check_color(value.headedgecolor,
      "annotate arrow headedgecolor")
  end
  local headedgewidth = 1
  if value.headedgewidth ~= nil then
    headedgewidth = util.check_number(value.headedgewidth,
      "annotate arrow headedgewidth", 0)
  end
  local headlinejoin = value.headlinejoin or "miter"
  if headlinejoin ~= "miter" and headlinejoin ~= "round" and
      headlinejoin ~= "bevel" then
    fail("annotate arrow headlinejoin must be miter, round, or bevel")
  end
  local headlinestyle = value.headlinestyle or "solid"
  if headlinestyle ~= "solid" and headlinestyle ~= "dashed" and
      headlinestyle ~= "dotted" and headlinestyle ~= "none" then
    fail("annotate arrow headlinestyle must be solid, dashed, dotted, or none")
  end
  local headcolor
  if value.headcolor ~= nil then
    headcolor = util.check_color(value.headcolor,
      "annotate arrow headcolor")
  end
  local headhatch
  if value.headhatch ~= nil then
    if type(value.headhatch) ~= "string" or
        not HATCH_TYPES[value.headhatch] then
      fail("annotate arrow headhatch must be /, \\, |, -, +, x, ., or o")
    end
    headhatch = value.headhatch
  end
  local headalpha
  if value.headalpha ~= nil then
    headalpha = util.check_alpha(value.headalpha,
      "annotate arrow headalpha")
  end
  local headfillalpha
  if value.headfillalpha ~= nil then
    headfillalpha = util.check_alpha(value.headfillalpha,
      "annotate arrow headfillalpha")
  end
  local headedgealpha
  if value.headedgealpha ~= nil then
    headedgealpha = util.check_alpha(value.headedgealpha,
      "annotate arrow headedgealpha")
  end
  local shaftalpha
  if value.shaftalpha ~= nil then
    shaftalpha = util.check_alpha(value.shaftalpha,
      "annotate arrow shaftalpha")
  end

  return {
    color = arrow_color,
    linewidth = linewidth,
    head = head,
    headwidth = headwidth,
    linestyle = linestyle,
    alpha = alpha,
    capstyle = capstyle,
    shrink = shrink,
    headedgecolor = headedgecolor,
    headedgewidth = headedgewidth,
    headlinejoin = headlinejoin,
    headlinestyle = headlinestyle,
    headcolor = headcolor,
    headhatch = headhatch,
    headalpha = headalpha,
    headfillalpha = headfillalpha,
    headedgealpha = headedgealpha,
    shaftalpha = shaftalpha,
  }
end

-- Normalize an optional annotation background box.  Supplying
-- `backgroundcolor` enables the box; the edge, alpha, and padding are optional.
local function checked_annotation_rotation(opts, context)
  local rotation = 0
  if opts.rotation ~= nil then
    rotation = util.check_number(opts.rotation, context .. " rotation",
      -180, 180)
  end
  return rotation
end

local function checked_annotation_background(opts, context)
  if opts.backgroundcolor == nil then
    if opts.backgroundedgecolor ~= nil or
        opts.backgroundedgealpha ~= nil or opts.backgroundalpha ~= nil or
        opts.backgroundpad ~= nil or opts.backgroundradius ~= nil or
        opts.backgroundhatch ~= nil or
        opts.backgroundlinestyle ~= nil or opts.backgroundlinewidth ~= nil then
      fail(context .. " background options require backgroundcolor")
    end
    return nil
  end
  local color = util.check_color(opts.backgroundcolor,
    context .. " backgroundcolor")
  local edgecolor = nil
  if opts.backgroundedgecolor ~= nil then
    edgecolor = util.check_color(opts.backgroundedgecolor,
      context .. " backgroundedgecolor")
  end
  local edgealpha = 1
  if opts.backgroundedgealpha ~= nil then
    edgealpha = util.check_alpha(opts.backgroundedgealpha,
      context .. " backgroundedgealpha")
  end
  local alpha = 1
  if opts.backgroundalpha ~= nil then
    alpha = util.check_alpha(opts.backgroundalpha,
      context .. " backgroundalpha")
  end
  local pad = 3
  if opts.backgroundpad ~= nil then
    pad = util.check_number(opts.backgroundpad,
      context .. " backgroundpad", 0)
  end
  local radius = 2
  if opts.backgroundradius ~= nil then
    radius = util.check_number(opts.backgroundradius,
      context .. " backgroundradius", 0)
  end
  local linestyle = "solid"
  if opts.backgroundlinestyle ~= nil then
    linestyle = opts.backgroundlinestyle
    if linestyle ~= "solid" and linestyle ~= "dashed" and
        linestyle ~= "dotted" then
      fail(context .. " backgroundlinestyle must be solid, dashed, or dotted")
    end
  end
  local linewidth = 1
  if opts.backgroundlinewidth ~= nil then
    linewidth = util.check_number(opts.backgroundlinewidth,
      context .. " backgroundlinewidth", 0)
  end
  local linejoin = opts.backgroundlinejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail(context .. " backgroundlinejoin must be miter, round, or bevel")
  end
  local linecap = opts.backgroundlinecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail(context .. " backgroundlinecap must be round, butt, or square")
  end
  local hatch
  if opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.backgroundhatch] then
      fail(context .. " backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.backgroundhatch
  end
  return { color = color, edgecolor = edgecolor, edgealpha = edgealpha,
    alpha = alpha, pad = pad, radius = radius, linestyle = linestyle,
    linewidth = linewidth, linejoin = linejoin, linecap = linecap,
    hatch = hatch }
end

local function checked_limit_flags(value, count, name)
  if value == nil then return nil end
  local flags = {}
  if type(value) == "boolean" then
    for index = 1, count do flags[index] = value end
    return flags
  end
  if type(value) ~= "table" or #value ~= count then
    fail(name .. " must be a boolean or one boolean per point")
  end
  for index = 1, count do
    util.check_boolean(value[index], name .. "[" .. index .. "]")
    flags[index] = value[index]
  end
  return flags
end

-- Normalize symmetric or asymmetric error input into one lower and one upper
-- value per point. Symmetric input is a non-negative number or a flat numeric
-- sequence. Asymmetric input is either { lower = ..., upper = ... } or a
-- two-element { lower_sequence, upper_sequence }; each side may be a scalar or
-- a sequence.
local function error_components(value, count, name)
  if value == nil then
    fail(name .. " is required")
  end

  local lower_raw, upper_raw
  local asymmetric = false
  if type(value) == "number" then
    lower_raw, upper_raw = value, value
  elseif type(value) == "table" then
    local has_named = value.lower ~= nil or value.upper ~= nil
    local has_pair = type(value[1]) == "table" or type(value[2]) == "table"
    if has_named and has_pair then
      fail(name .. " must use either lower/upper fields or two sequences, not both")
    end
    if has_named then
      if value.lower == nil or value.upper == nil then
        fail(name .. " asymmetric table requires both lower and upper")
      end
      lower_raw, upper_raw = value.lower, value.upper
      asymmetric = true
    elseif has_pair then
      if #value ~= 2 then
        fail(name .. " asymmetric table must contain exactly two sequences")
      end
      lower_raw, upper_raw = value[1], value[2]
      asymmetric = true
    else
      lower_raw, upper_raw = value, value
    end
  else
    fail(name .. " must be a number, a numeric sequence, or an asymmetric table")
  end

  local function side(raw, side_name)
    local result
    if type(raw) == "number" then
      result = {}
      for index = 1, count do result[index] = raw end
    else
      result = data.sequence(raw, side_name)
    end
    if #result ~= count then
      fail(string.format("%s must have the same length as x and y (%d ~= %d)",
        side_name, #result, count))
    end
    for index, error in ipairs(result) do
      if error < 0 then
        fail(string.format("%s[%d] must be non-negative", side_name, index))
      end
    end
    return result
  end

  local lower = side(lower_raw, name .. " lower")
  local upper = side(upper_raw, name .. " upper")
  return lower, upper, asymmetric
end

-- Shared validation for heat-style colorbars (imshow-like series).  A colorbar
-- is enabled by default when the caller maps a scalar value to the heat
-- palette.  Explicit tick values and a tick count are mutually exclusive.
local function checked_colorbar_options(opts, context, default_enabled)
  local colorbar = opts.colorbar
  if colorbar == nil then colorbar = default_enabled end
  util.check_boolean(colorbar, context .. " colorbar")

  local label = opts.colorbar_label
  if label ~= nil then
    util.check_string(label, context .. " colorbar_label", true)
  end

  local ticks = nil
  if opts.colorbar_ticks ~= nil then
    ticks = util.check_integer(opts.colorbar_ticks,
      context .. " colorbar_ticks", 2, 10)
  end

  local tick_values = nil
  if opts.colorbar_tick_values ~= nil then
    if ticks ~= nil then
      fail(context .. " colorbar_ticks and colorbar_tick_values cannot both be set")
    end
    if type(opts.colorbar_tick_values) ~= "table" or
        #opts.colorbar_tick_values == 0 then
      fail(context .. " colorbar_tick_values must be a non-empty table")
    end
    tick_values = {}
    for index = 1, #opts.colorbar_tick_values do
      tick_values[index] = util.check_number(
        opts.colorbar_tick_values[index],
        context .. " colorbar_tick_values[" .. index .. "]")
    end
  end
  return colorbar, label, ticks, tick_values
end

-- Resolve automatic or explicit vmin/vmax for a scalar value range.  A
-- degenerate range is padded so the palette still spans a visible interval.
local function checked_value_range(opts, minimum, maximum, context)
  if opts.vmin ~= nil then
    minimum = util.check_number(opts.vmin, context .. " vmin")
  end
  if opts.vmax ~= nil then
    maximum = util.check_number(opts.vmax, context .. " vmax")
  end
  if minimum == nil then minimum = 0 end
  if maximum == nil then maximum = minimum + 1 end
  if maximum <= minimum then
    if opts.vmin ~= nil or opts.vmax ~= nil then
      fail(context .. " vmax must be greater than vmin")
    elseif minimum == maximum then
      minimum, maximum = minimum - 0.5, maximum + 0.5
    else
      fail(context .. " vmax must be greater than vmin")
    end
  end
  return minimum, maximum
end

function Figure.new(opts)
  opts = util.check_options(opts, {
    width = true,
    height = true,
    dpi = true,
    xscale = true,
    yscale = true,
  }, "figure")

  local dpi = DEFAULT_DPI
  if opts.dpi ~= nil then
    dpi = util.check_number(opts.dpi, "figure dpi", 1)
  end

  local width
  if opts.width == nil then
    width = math.floor(DEFAULT_WIDTH_INCHES * dpi + 0.5)
  else
    width = util.check_number(opts.width, "figure width", 1)
  end

  local height
  if opts.height == nil then
    height = math.floor(DEFAULT_HEIGHT_INCHES * dpi + 0.5)
  else
    height = util.check_number(opts.height, "figure height", 1)
  end

  return setmetatable({
    width = width,
    height = height,
    dpi = dpi,
    _series = {},
    _annotations = {},
    _color_serial = 0,
    _polar_axes_style = {
      frame_color = "#333333", frame_width = 1,
      frame_linestyle = "solid",
      grid_color = "#d9d9d9", grid_width = 1,
      grid_linestyle = "solid", grid_alpha = 1,
      tick_color = "#222222", tick_fontsize = nil,
      tick_weight = "normal",
    },
    _axes_style = {
      spinecolor = "#333333", spinelinewidth = 1,
      spinelinstyles = "solid",
      tickcolor = "#333333", tickwidth = 1, ticklength = 5,
      minortickcolor = nil, minortickwidth = nil, minorticklength = nil,
      ticklabelpad = 0,
    },
    _colorbar_style = {
      width = 16, ticksize = 10, tickcolor = "#222222",
      labelsize = 11, labelcolor = "#222222",
      framecolor = "#333333", framelinewidth = 1, framealpha = 1,
      ticklength = 4, labelpad = 4, titlepad = 14,
      tickformat = nil, tickweight = "normal",
      tickfontstyle = "normal", tickalpha = 1,
      titleweight = "normal", titlefontstyle = "normal", titlealpha = 1,
      titlebackgroundcolor = nil, titlebackgroundalpha = 0.9,
      titlebackgroundpad = 2, titlebackgroundcorner = 2,
      titlebackgroundedgecolor = nil, titlebackgroundedgewidth = 1,
      tickbackgroundcolor = nil, tickbackgroundalpha = 0.9,
      tickbackgroundpad = 2, tickbackgroundcorner = 2,
      tickbackgroundedgecolor = nil, tickbackgroundedgewidth = 1,
      titlehalocolor = nil, titlehalowidth = 2.5,
      tickhalocolor = nil, tickhalowidth = 2.5, haloalpha = 1,
      framelinestyle = "solid", tickrotation = 0,
    },
    _title = nil,
    _title_loc = "center",
    _title_fontsize = 18,
    _title_color = "#222222",
    _title_fontweight = "normal",
    _title_fontstyle = "normal",
    _title_alpha = 1,
    _twin = nil,
    _twiny = nil,
    _xlabel = nil,
    _ylabel = nil,
    _xlabel_pad = 0,
    _ylabel_pad = 0,
    _xlabel_fontsize = 13,
    _ylabel_fontsize = 13,
    _xlabel_color = "#222222",
    _ylabel_color = "#222222",
    _xlabel_fontweight = "normal",
    _ylabel_fontweight = "normal",
    _xlabel_fontstyle = "normal",
    _ylabel_fontstyle = "normal",
    _xlabel_alpha = 1,
    _ylabel_alpha = 1,
    _xlim = nil,
    _ylim = nil,
    _xscale = checked_scale(opts.xscale, "figure xscale", true),
    _yscale = checked_scale(opts.yscale, "figure yscale", true),
    _grid = false,
    _grid_opts = {
      color = "#d9d9d9", linewidth = 1, linestyle = "solid", alpha = 1,
      minor = false,
    },
    _minorticks = { enabled = false, axis = "both", subdivisions = 5 },
    _facecolor = "#ffffff",
    _aria_label = nil,
    _legend_requested = false,
    _legend_opts = {
      loc = "upper right", frame = true, framealpha = 0.92,
      facecolor = "#ffffff", edgecolor = "#bbbbbb",
      borderpad = 8, handlelength = 20, fontsize = 11, markerfirst = true,
    },
    _category_ticks = nil,
    _category_axis = "x",
    _colorbar = false,
    _aspect = nil,
    _xtick_rotation = 0,
    _ytick_rotation = 0,
    _ticklabelsize = 11,
    _ticklabelcolor = "#222222",
    _ticklabelweight = "normal",
    _ticklabel_fontstyle = "normal",
    _ticklabel_alpha = 1,
    _xticks = nil,
    _yticks = nil,
    _xtick_format = nil,
    _ytick_format = nil,
    _xdate_format = nil,
  }, Figure)
end

function Figure:plot(x, y, opts)
  opts = util.check_options(opts, PLOT_OPTIONS, "plot")
  local xv = data.sequence(x, "plot x")
  local yv = data.sequence(y, "plot y")
  if #xv ~= #yv then
    fail(string.format("plot x and y must have the same length (%d ~= %d)", #xv, #yv))
  end

  local linewidth = 2
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "plot linewidth", 0)
  end

  local linestyle = opts.linestyle or "solid"
  if type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("plot linestyle must be one of solid, dashed, dotted, or none")
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("plot linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("plot linejoin must be miter, round, or bevel")
  end

  local marker = checked_marker(opts.marker, "plot")
  local markersize = 4
  if opts.markersize ~= nil then
    markersize = util.check_number(opts.markersize, "plot markersize", 0.1)
  end

  local markers, marker_value = checked_markers(opts.markers, #xv, "plot")
  if markers ~= nil then marker = marker_value end
  local markersizes
  if type(opts.markersize) == "table" then
    if #opts.markersize ~= #xv then
      fail("plot markersize array must match the number of points")
    end
    markersizes = {}
    for index = 1, #xv do
      markersizes[index] = util.check_number(opts.markersize[index],
        "plot markersize[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  elseif opts.markersizes ~= nil then
    if type(opts.markersizes) ~= "table" or #opts.markersizes ~= #xv then
      fail("plot markersizes must match the number of points")
    end
    markersizes = {}
    for index = 1, #xv do
      markersizes[index] = util.check_number(opts.markersizes[index],
        "plot markersizes[" .. index .. "]", 0.1)
    end
  end
  local markerangles
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= #xv then
      fail("plot markerangles must match the number of points")
    end
    markerangles = {}
    for index = 1, #xv do
      markerangles[index] = util.check_number(opts.markerangles[index],
        "plot markerangles[" .. index .. "]")
    end
  elseif opts.markerangle ~= nil then
    local value = util.check_number(opts.markerangle, "plot markerangle")
    markerangles = {}
    for index = 1, #xv do markerangles[index] = value end
  end
  local markerfacecolors
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= #xv then
      fail("plot markerfacecolors must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolors[index],
        "plot markerfacecolors[" .. index .. "]")
    end
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #xv then
      fail("plot markerfacecolor array must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "plot markerfacecolor[" .. index .. "]")
    end
  end
  local markeredgecolors
  if opts.markeredgecolors ~= nil then
    if type(opts.markeredgecolors) ~= "table" or
        #opts.markeredgecolors ~= #xv then
      fail("plot markeredgecolors must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #xv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolors[index],
        "plot markeredgecolors[" .. index .. "]")
    end
  elseif type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= #xv then
      fail("plot markeredgecolor array must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #xv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolor[index],
        "plot markeredgecolor[" .. index .. "]")
    end
  end
  local markeredgewidths
  if opts.markeredgewidths ~= nil then
    if type(opts.markeredgewidths) ~= "table" or
        #opts.markeredgewidths ~= #xv then
      fail("plot markeredgewidths must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #xv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidths[index],
        "plot markeredgewidths[" .. index .. "]", 0)
    end
  elseif type(opts.markeredgewidth) == "table" then
    if #opts.markeredgewidth ~= #xv then
      fail("plot markeredgewidth array must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #xv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidth[index],
        "plot markeredgewidth[" .. index .. "]", 0)
    end
  end
  local markerfillalpha
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "plot markerfillalpha")
  end
  local markerfillalphas
  if opts.markerfillalphas ~= nil then
    if type(opts.markerfillalphas) ~= "table" or
        #opts.markerfillalphas ~= #xv then
      fail("plot markerfillalphas must match the number of points")
    end
    markerfillalphas = {}
    for index = 1, #xv do
      markerfillalphas[index] = util.check_alpha(opts.markerfillalphas[index],
        "plot markerfillalphas[" .. index .. "]")
    end
  end
  local markeredgealpha
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "plot markeredgealpha")
  end
  local markeredgealphas
  if opts.markeredgealphas ~= nil then
    if type(opts.markeredgealphas) ~= "table" or
        #opts.markeredgealphas ~= #xv then
      fail("plot markeredgealphas must match the number of points")
    end
    markeredgealphas = {}
    for index = 1, #xv do
      markeredgealphas[index] = util.check_alpha(opts.markeredgealphas[index],
        "plot markeredgealphas[" .. index .. "]")
    end
  end
  local markeredgejoins = checked_marker_joins(opts.markeredgejoins, #xv,
    "plot", "markeredgejoins")
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "plot",
      "markeredgecap")
  end
  local markeredgecaps = checked_marker_caps(opts.markeredgecaps, #xv,
    "plot", "markeredgecaps")
  local markeredgelinestyles = checked_marker_linestyles(
    opts.markeredgelinestyles, #xv, "plot", "markeredgelinestyles")
  local style = checked_style(self, opts, "plot")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("plot markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= #xv then
      fail("plot markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, #xv do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("plot markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  local marker_opts = opts
  if markerfacecolors ~= nil or markeredgecolors ~= nil or
      markeredgewidths ~= nil then
    marker_opts = {}
    for key, value in pairs(opts) do marker_opts[key] = value end
    if markerfacecolors ~= nil then
      marker_opts.markerfacecolor = markerfacecolors[1]
    end
    if markeredgecolors ~= nil then
      marker_opts.markeredgecolor = markeredgecolors[1]
    end
    if markeredgewidths ~= nil then
      marker_opts.markeredgewidth = markeredgewidths[1]
    end
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "plot linealpha")
  end
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.linecap = linecap
  style.linejoin = linejoin
  style.marker = marker
  style.markers = markers
  style.markersize = markersize
  style.markersizes = markersizes
  style.markerangles = markerangles
  style.markerfillalpha = markerfillalpha
  style.markerfillalphas = markerfillalphas
  style.markeredgealpha = markeredgealpha
  style.markeredgealphas = markeredgealphas
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyles = markeredgelinestyles
  style.markerfacecolors = markerfacecolors
  style.markeredgecolors = markeredgecolors
  style.markeredgewidths = markeredgewidths
  style.markevery = checked_markevery(opts.markevery, #xv, "plot")
  checked_marker_style(marker_opts, "plot", style)

  self._series[#self._series + 1] = {
    kind = "line",
    x = xv,
    y = yv,
    style = style,
  }
  return self
end

-- Draw a Cartesian vector field.  `u` and `v` are the vector components in
-- data coordinates; directions and lengths are projected through the current
-- x/y transforms so the glyphs remain legible on linear and log axes.  Large
-- fields are decimated deterministically with `max_arrows`.
function Figure:quiver(x, y, u, v, opts)
  opts = util.check_options(opts, QUIVER_OPTIONS, "quiver")
  local xv = data.sequence(x, "quiver x")
  local yv = data.sequence(y, "quiver y")
  local uv = data.sequence(u, "quiver u")
  local vv = data.sequence(v, "quiver v")
  local count = #xv
  if #yv ~= count or #uv ~= count or #vv ~= count then
    fail(string.format(
      "quiver x, y, u, and v must have the same length (%d, %d, %d, %d)",
      count, #yv, #uv, #vv))
  end

  local shaftcolor
  if opts.shaftcolor ~= nil then
    shaftcolor = util.check_color(opts.shaftcolor, "quiver shaftcolor")
  end
  local headcolor
  if opts.headcolor ~= nil then
    headcolor = util.check_color(opts.headcolor, "quiver headcolor")
  end
  local headedgecolor
  if opts.headedgecolor ~= nil then
    headedgecolor = util.check_color(opts.headedgecolor,
      "quiver headedgecolor")
  end
  local shaftalpha
  if opts.shaftalpha ~= nil then
    shaftalpha = util.check_alpha(opts.shaftalpha, "quiver shaftalpha")
  end
  local headalpha
  if opts.headalpha ~= nil then
    headalpha = util.check_alpha(opts.headalpha, "quiver headalpha")
  end
  local point_linewidths
  local linewidth = 1.2
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= count then
      fail("quiver linewidth array must match the number of vectors")
    end
    point_linewidths = {}
    for index = 1, count do
      point_linewidths[index] = util.check_number(linewidth_arg[index],
        "quiver linewidth[" .. index .. "]", 0)
    end
    linewidth = point_linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg, "quiver linewidth", 0)
  end
  local heads
  local head = 6
  local head_arg = opts.head
  if opts.heads ~= nil then head_arg = opts.heads end
  if type(head_arg) == "table" then
    if #head_arg ~= count then
      fail("quiver head array must match the number of vectors")
    end
    heads = {}
    for index = 1, count do
      heads[index] = util.check_number(head_arg[index],
        "quiver head[" .. index .. "]", 0)
    end
    head = heads[1]
  elseif head_arg ~= nil then
    head = util.check_number(head_arg, "quiver head", 0)
  end
  local headwidths
  local headwidth = 0.9
  local headwidth_arg = opts.headwidth
  if opts.headwidths ~= nil then headwidth_arg = opts.headwidths end
  if type(headwidth_arg) == "table" then
    if #headwidth_arg ~= count then
      fail("quiver headwidth array must match the number of vectors")
    end
    headwidths = {}
    for index = 1, count do
      headwidths[index] = util.check_number(headwidth_arg[index],
        "quiver headwidth[" .. index .. "]", 0)
    end
    headwidth = headwidths[1]
  elseif headwidth_arg ~= nil then
    headwidth = util.check_number(headwidth_arg, "quiver headwidth", 0)
  end
  local scale = nil
  if opts.scale ~= nil then
    scale = util.check_number(opts.scale, "quiver scale", 0)
    if scale <= 0 then
      fail("quiver scale must be positive")
    end
  end
  local headhatch
  if opts.headhatch ~= nil then
    if type(opts.headhatch) ~= "string" or not HATCH_TYPES[opts.headhatch] then
      fail("quiver headhatch must be /, \\, |, -, +, x, ., or o")
    end
    headhatch = opts.headhatch
  end
  local headhatches
  if opts.headhatches ~= nil then
    if type(opts.headhatches) ~= "table" or #opts.headhatches ~= count then
      fail("quiver headhatches must match the number of vectors")
    end
    headhatches = {}
    for index = 1, count do
      local value = opts.headhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("quiver headhatches must be /, \\, |, -, +, x, ., or o")
      end
      headhatches[index] = value
    end
  end
  local scales
  if opts.scales ~= nil then
    if type(opts.scales) ~= "table" or #opts.scales ~= count then
      fail("quiver scales must match the number of vectors")
    end
    scales = {}
    for index = 1, count do
      local value = util.check_number(opts.scales[index],
        "quiver scales[" .. index .. "]", 0)
      if value <= 0 then fail("quiver scales must be positive") end
      scales[index] = value
    end
  end
  local pivot = opts.pivot or "tail"
  if type(pivot) ~= "string" or not QUIVER_PIVOTS[pivot] then
    fail("quiver pivot must be 'tail', 'middle', or 'tip'")
  end
  local pivots
  if opts.pivots ~= nil then
    if type(opts.pivots) ~= "table" or #opts.pivots ~= count then
      fail("quiver pivots must match the number of vectors")
    end
    pivots = {}
    for index = 1, count do
      local value = opts.pivots[index]
      if type(value) ~= "string" or not QUIVER_PIVOTS[value] then
        fail("quiver pivots must be 'tail', 'middle', or 'tip'")
      end
      pivots[index] = value
    end
    pivot = pivots[1]
  end
  local max_arrows = 512
  if opts.max_arrows ~= nil then
    max_arrows = util.check_integer(opts.max_arrows,
      "quiver max_arrows", 1, 4096)
  end
  local normalize = false
  if opts.normalize ~= nil then
    normalize = util.check_boolean(opts.normalize, "quiver normalize")
  end
  local angles = opts.angles or "xy"
  if angles ~= "xy" and angles ~= "uv" then
    fail("quiver angles must be 'xy' or 'uv'")
  end

  local style_opts = opts
  local point_colors
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= count then
      fail("quiver colors must match the number of vectors")
    end
    point_colors = {}
    for index = 1, count do
      point_colors[index] = util.check_color(opts.colors[index],
        "quiver colors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  elseif type(opts.color) == "table" then
    if #opts.color ~= count then
      fail("quiver color array must match the number of vectors")
    end
    point_colors = {}
    for index = 1, count do
      point_colors[index] = util.check_color(opts.color[index],
        "quiver color[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  end
  local alphas
  if opts.alphas ~= nil then
    if type(opts.alphas) ~= "table" or #opts.alphas ~= count then
      fail("quiver alphas must match the number of vectors")
    end
    alphas = {}
    for index = 1, count do
      alphas[index] = util.check_alpha(opts.alphas[index],
        "quiver alphas[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = alphas[1]
  elseif type(opts.alpha) == "table" then
    if #opts.alpha ~= count then
      fail("quiver alpha array must match the number of vectors")
    end
    alphas = {}
    for index = 1, count do
      alphas[index] = util.check_alpha(opts.alpha[index],
        "quiver alpha[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = alphas[1]
  end
  local function color_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= count then
      fail(name .. " must match the number of vectors")
    end
    local checked = {}
    for index = 1, count do
      checked[index] = util.check_color(value[index],
        name .. "[" .. index .. "]")
    end
    return checked
  end
  local shaftcolors = color_array(opts.shaftcolors, "quiver shaftcolors")
  local headcolors = color_array(opts.headcolors, "quiver headcolors")
  local headedgecolors = color_array(opts.headedgecolors,
    "quiver headedgecolors")
  local headedgewidths
  local headedgewidth = 1
  local headedgewidth_arg = opts.headedgewidth
  if opts.headedgewidths ~= nil then
    headedgewidth_arg = opts.headedgewidths
  end
  if type(headedgewidth_arg) == "table" then
    if #headedgewidth_arg ~= count then
      fail("quiver headedgewidth must match the number of vectors")
    end
    headedgewidths = {}
    for index = 1, count do
      headedgewidths[index] = util.check_number(headedgewidth_arg[index],
        "quiver headedgewidth[" .. index .. "]", 0)
    end
    headedgewidth = headedgewidths[1]
  elseif headedgewidth_arg ~= nil then
    headedgewidth = util.check_number(headedgewidth_arg,
      "quiver headedgewidth", 0)
  end
  local function alpha_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= count then
      fail(name .. " must match the number of vectors")
    end
    local checked = {}
    for index = 1, count do
      checked[index] = util.check_alpha(value[index],
        name .. "[" .. index .. "]")
    end
    return checked
  end
  local headfillalpha
  if opts.headfillalpha ~= nil then
    headfillalpha = util.check_alpha(opts.headfillalpha,
      "quiver headfillalpha")
  end
  local headfillalphas = alpha_array(opts.headfillalphas,
    "quiver headfillalphas")
  local headedgealpha
  if opts.headedgealpha ~= nil then
    headedgealpha = util.check_alpha(opts.headedgealpha,
      "quiver headedgealpha")
  end
  local headedgealphas = alpha_array(opts.headedgealphas,
    "quiver headedgealphas")
  local shaftalphas = alpha_array(opts.shaftalphas, "quiver shaftalphas")
  local headalphas = alpha_array(opts.headalphas, "quiver headalphas")
  local capstyle = opts.capstyle or "round"
  if capstyle ~= "round" and capstyle ~= "butt" and capstyle ~= "square" then
    fail("quiver capstyle must be round, butt, or square")
  end
  local capstyles
  if opts.capstyles ~= nil then
    if type(opts.capstyles) ~= "table" or #opts.capstyles ~= count then
      fail("quiver capstyles must match the number of vectors")
    end
    capstyles = {}
    for index = 1, #opts.capstyles do
      local value = opts.capstyles[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("quiver capstyles[" .. index .. "] must be round, butt, or square")
      end
      capstyles[index] = value
    end
  end
  local headlinejoin = opts.headlinejoin or "miter"
  if headlinejoin ~= "miter" and headlinejoin ~= "round" and
      headlinejoin ~= "bevel" then
    fail("quiver headlinejoin must be miter, round, or bevel")
  end
  local headlinejoins
  if opts.headlinejoins ~= nil then
    if type(opts.headlinejoins) ~= "table" or
        #opts.headlinejoins ~= count then
      fail("quiver headlinejoins must match the number of vectors")
    end
    headlinejoins = {}
    for index = 1, #opts.headlinejoins do
      local value = opts.headlinejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("quiver headlinejoins[" .. index .. "] must be miter, round, or bevel")
      end
      headlinejoins[index] = value
    end
  end
  local linestyle = opts.linestyle or "solid"
  if not LINESTYLES[linestyle] then
    fail("quiver linestyle must be one of solid, dashed, dotted, or none")
  end
  local linestyles
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= count then
      fail("quiver linestyles must match the number of vectors")
    end
    linestyles = {}
    for index = 1, #opts.linestyles do
      local value = opts.linestyles[index]
      if not LINESTYLES[value] then
        fail("quiver linestyles[" .. index ..
          "] must be solid, dashed, dotted, or none")
      end
      linestyles[index] = value
    end
  end
  local headlinestyle = opts.headlinestyle or "solid"
  if not LINESTYLES[headlinestyle] then
    fail("quiver headlinestyle must be one of solid, dashed, dotted, or none")
  end
  local headlinestyles
  if opts.headlinestyles ~= nil then
    if type(opts.headlinestyles) ~= "table" or
        #opts.headlinestyles ~= count then
      fail("quiver headlinestyles must match the number of vectors")
    end
    headlinestyles = {}
    for index = 1, #opts.headlinestyles do
      local value = opts.headlinestyles[index]
      if not LINESTYLES[value] then
        fail("quiver headlinestyles[" .. index ..
          "] must be solid, dashed, dotted, or none")
      end
      headlinestyles[index] = value
    end
  end
  local style = checked_style(self, style_opts, "quiver")
  style.linewidth = linewidth
  style.linewidths = point_linewidths
  style.capstyle = capstyle
  style.capstyles = capstyles
  style.headlinejoin = headlinejoin
  style.headlinejoins = headlinejoins
  style.linestyle = linestyle
  style.linestyles = linestyles
  style.headlinestyle = headlinestyle
  style.headlinestyles = headlinestyles
  style.head = head
  style.heads = heads
  style.headwidth = headwidth
  style.headwidths = headwidths
  style.colors = point_colors
  style.alphas = alphas
  style.shaftcolor = shaftcolor
  style.headcolor = headcolor
  style.headedgecolor = headedgecolor
  style.shaftalpha = shaftalpha
  style.headalpha = headalpha
  style.headalphas = headalphas
  style.shaftcolors = shaftcolors
  style.headcolors = headcolors
  style.headedgecolors = headedgecolors
  style.headedgewidth = headedgewidth
  style.headedgewidths = headedgewidths
  style.headhatch = headhatch
  style.headhatches = headhatches
  style.headfillalpha = headfillalpha
  style.headfillalphas = headfillalphas
  style.headedgealpha = headedgealpha
  style.headedgealphas = headedgealphas
  style.shaftalphas = shaftalphas
  style.capstyle = capstyle

  self._series[#self._series + 1] = {
    kind = "quiver",
    x = xv,
    y = yv,
    u = uv,
    v = vv,
    scale = scale,
    pivot = pivot,
    pivots = pivots,
    scales = scales,
    max_arrows = max_arrows,
    normalize = normalize,
    angles = angles,
    style = style,
  }
  return self
end

-- Resolve the theta unit shared by every polar series and annotation method.
local function checked_theta_unit(opts, name)
  local unit = opts.theta_unit
  if unit ~= nil then
    if unit ~= "radians" and unit ~= "degrees" then
      fail(name .. " unit must be 'radians' or 'degrees'")
    end
    if opts.degrees ~= nil then
      fail(name .. " degrees and theta_unit cannot both be set")
    end
  elseif opts.degrees ~= nil then
    util.check_boolean(opts.degrees, name .. " degrees")
    unit = opts.degrees and "degrees" or "radians"
  else
    unit = "radians"
  end
  return unit
end

local function checked_theta_values(value, opts, name)
  local values = data.sequence(value, name)
  if checked_theta_unit(opts, name) == "degrees" then
    for index = 1, #values do
      values[index] = values[index] * math.pi / 180
    end
  end
  return values
end

-- Scalar theta values are accepted by annotations, which mark one point
-- rather than a whole series.
local function checked_theta_scalar(value, opts, name)
  local number = util.check_number(value, name)
  if checked_theta_unit(opts, name) == "degrees" then
    number = number * math.pi / 180
  end
  return number
end

-- Resolve the rectangular (theta, r) domain shared by polar field plots
-- (heatmaps and contours).  Angles are returned in radians; `name` prefixes
-- validation errors so callers keep their own wording.
local function checked_field_extent(opts, name)
  local rmin = 0
  if opts.rmin ~= nil then
    rmin = util.check_number(opts.rmin, name .. " rmin", 0)
  end
  local rmax = nil
  if opts.rmax ~= nil then
    rmax = util.check_number(opts.rmax, name .. " rmax", 0)
    if rmax <= rmin then
      fail(name .. " rmax must be greater than rmin")
    end
  end

  local unit = checked_theta_unit(opts, name)
  local theta_min, theta_max
  if unit == "degrees" then
    theta_min = opts.theta_min == nil and 0 or
      util.check_number(opts.theta_min, name .. " theta_min")
    theta_max = opts.theta_max == nil and 360 or
      util.check_number(opts.theta_max, name .. " theta_max")
    theta_min = theta_min * math.pi / 180
    theta_max = theta_max * math.pi / 180
  else
    theta_min = opts.theta_min == nil and 0 or
      util.check_number(opts.theta_min, name .. " theta_min")
    theta_max = opts.theta_max == nil and 2 * math.pi or
      util.check_number(opts.theta_max, name .. " theta_max")
  end
  if theta_max <= theta_min then
    fail(name .. " theta_max must be greater than theta_min")
  end
  if theta_max - theta_min > 2 * math.pi + 1e-9 then
    fail(name .. " theta span must be at most 2*pi radians")
  end
  return rmin, rmax, theta_min, theta_max
end

local function ensure_polar_state(self)
  if self._pie ~= nil then
    fail("cannot combine pie and polar plots in one figure")
  end
  if #self._series > 0 then
    fail("cannot mix cartesian and polar series in one figure; create a separate figure")
  end
  if #self._annotations > 0 then
    fail("cannot mix cartesian annotations and polar series in one figure; create a separate figure")
  end
  return polar.ensure(self)
end

-- Add a polar line series.  Theta values are radians and r values share the
-- same length.  A figure is either Cartesian or polar; mixing the two is
-- rejected so that a typo cannot silently produce an empty plot.
function Figure:polar(theta, r, opts)
  opts = util.check_options(opts, POLAR_LINE_OPTIONS, "polar")
  local tv = checked_theta_values(theta, opts, "polar theta")
  local rv = data.sequence(r, "polar r")
  if #tv ~= #rv then
    fail(string.format(
      "polar theta and r must have the same length (%d ~= %d)", #tv, #rv))
  end

  local linewidth = 2
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "polar linewidth", 0)
  end
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("polar linestyle must be one of solid, dashed, dotted, or none")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("polar linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("polar linejoin must be miter, round, or bevel")
  end
  local marker = checked_marker(opts.marker, "polar")
  local markersize = 4
  local markers, marker_value = checked_markers(opts.markers, #tv, "polar")
  if markers ~= nil then marker = marker_value end
  local markersizes
  if opts.markersizes ~= nil then
    if type(opts.markersizes) ~= "table" or #opts.markersizes ~= #tv then
      fail("polar markersizes must match the number of points")
    end
    markersizes = {}
    for index = 1, #tv do
      markersizes[index] = util.check_number(opts.markersizes[index],
        "polar markersizes[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  else
    local size_arg = opts.markersize
    if size_arg == nil then size_arg = opts.size end
    if size_arg == nil then size_arg = opts.s end
    if type(size_arg) == "table" then
      if #size_arg ~= #tv then
        fail("polar markersize array must match the number of points")
      end
      markersizes = {}
      for index = 1, #tv do
        markersizes[index] = util.check_number(size_arg[index],
          "polar markersize[" .. index .. "]", 0.1)
      end
      markersize = markersizes[1]
    elseif size_arg ~= nil then
      markersize = util.check_number(size_arg, "polar markersize", 0.1)
    end
  end
  local markerangles
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= #tv then
      fail("polar markerangles must match the number of points")
    end
    markerangles = {}
    for index = 1, #tv do
      markerangles[index] = util.check_number(opts.markerangles[index],
        "polar markerangles[" .. index .. "]")
    end
  elseif opts.markerangle ~= nil then
    local value = util.check_number(opts.markerangle, "polar markerangle")
    markerangles = {}
    for index = 1, #tv do markerangles[index] = value end
  end
  local markerfacecolor
  if opts.markerfacecolor ~= nil and type(opts.markerfacecolor) ~= "table" then
    markerfacecolor = util.check_color(opts.markerfacecolor,
      "polar markerfacecolor")
  end
  local markerfacecolors
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= #tv then
      fail("polar markerfacecolors must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #tv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolors[index],
        "polar markerfacecolors[" .. index .. "]")
    end
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #tv then
      fail("polar markerfacecolor array must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #tv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "polar markerfacecolor[" .. index .. "]")
    end
  end
  local markeredgecolors
  if type(opts.markeredgecolors) == "table" then
    if #opts.markeredgecolors ~= #tv then
      fail("polar markeredgecolors must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #tv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolors[index],
        "polar markeredgecolors[" .. index .. "]")
    end
  elseif type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= #tv then
      fail("polar markeredgecolor array must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #tv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolor[index],
        "polar markeredgecolor[" .. index .. "]")
    end
  elseif opts.markeredgecolor ~= nil then
    local value = util.check_color(opts.markeredgecolor,
      "polar markeredgecolor")
    markeredgecolors = {}
    for index = 1, #tv do markeredgecolors[index] = value end
  end
  local markeredgewidths
  if type(opts.markeredgewidths) == "table" then
    if #opts.markeredgewidths ~= #tv then
      fail("polar markeredgewidths must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #tv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidths[index],
        "polar markeredgewidths[" .. index .. "]", 0)
    end
  elseif type(opts.markeredgewidth) == "table" then
    if #opts.markeredgewidth ~= #tv then
      fail("polar markeredgewidth array must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #tv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidth[index],
        "polar markeredgewidth[" .. index .. "]", 0)
    end
  elseif opts.markeredgewidth ~= nil then
    local value = util.check_number(opts.markeredgewidth,
      "polar markeredgewidth", 0)
    markeredgewidths = {}
    for index = 1, #tv do markeredgewidths[index] = value end
  end
  local markeredgejoin
  if opts.markeredgejoin ~= nil then
    markeredgejoin = checked_marker_join(opts.markeredgejoin, "polar",
      "markeredgejoin")
  end
  local markeredgejoins = checked_marker_joins(opts.markeredgejoins, #tv,
    "polar", "markeredgejoins")
  local markeredgealpha
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "polar markeredgealpha")
  end
  local markeredgealphas
  if opts.markeredgealphas ~= nil then
    if type(opts.markeredgealphas) ~= "table" or
        #opts.markeredgealphas ~= #tv then
      fail("polar markeredgealphas must match the number of points")
    end
    markeredgealphas = {}
    for index = 1, #tv do
      markeredgealphas[index] = util.check_alpha(opts.markeredgealphas[index],
        "polar markeredgealphas[" .. index .. "]")
    end
  end
  local markerfillalpha
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "polar markerfillalpha")
  end
  local markerfillalphas
  if opts.markerfillalphas ~= nil then
    if type(opts.markerfillalphas) ~= "table" or
        #opts.markerfillalphas ~= #tv then
      fail("polar markerfillalphas must match the number of points")
    end
    markerfillalphas = {}
    for index = 1, #tv do
      markerfillalphas[index] = util.check_alpha(opts.markerfillalphas[index],
        "polar markerfillalphas[" .. index .. "]")
    end
  end
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "polar",
      "markeredgecap")
  end
  local markeredgecaps = checked_marker_caps(opts.markeredgecaps, #tv,
    "polar", "markeredgecaps")
  local markeredgelinestyle
  if opts.markeredgelinestyle ~= nil then
    markeredgelinestyle = checked_marker_linestyle(opts.markeredgelinestyle,
      "polar", "markeredgelinestyle")
  end
  local markeredgelinestyles = checked_marker_linestyles(
    opts.markeredgelinestyles, #tv, "polar", "markeredgelinestyles")
  local style = checked_style(self, opts, "polar")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("polar markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= #tv then
      fail("polar markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, #tv do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("polar markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "polar linealpha")
  end
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.linecap = linecap
  style.linejoin = linejoin
  style.marker = marker
  style.markers = markers
  style.markersize = markersize
  style.markersizes = markersizes
  style.markerangles = markerangles
  style.markerfacecolor = markerfacecolor
  style.markerfacecolors = markerfacecolors
  style.markeredgecolors = markeredgecolors
  style.markeredgewidths = markeredgewidths
  style.markeredgejoin = markeredgejoin
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyle = markeredgelinestyle
  style.markeredgelinestyles = markeredgelinestyles
  style.markeredgealpha = markeredgealpha
  style.markeredgealphas = markeredgealphas
  style.markerfillalpha = markerfillalpha
  style.markerfillalphas = markerfillalphas

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "line",
    theta = tv,
    r = rv,
    style = style,
  }
  return self
end

-- Add a polar scatter series.  Sizes are marker radii in SVG user units and
-- colors may be a single value or one value per point.
function Figure:polar_scatter(theta, r, opts)
  opts = util.check_options(opts, POLAR_SCATTER_OPTIONS, "polar scatter")
  if opts.markeredgecolor ~= nil then opts.edgecolor = opts.markeredgecolor end
  if opts.markeredgecolors ~= nil then opts.edgecolors = opts.markeredgecolors end
  if opts.markeredgewidths ~= nil then opts.linewidths = opts.markeredgewidths
  elseif opts.edgewidths ~= nil then opts.linewidths = opts.edgewidths end
  if opts.markeredgewidth ~= nil then opts.linewidth = opts.markeredgewidth
  elseif opts.edgewidth ~= nil then opts.linewidth = opts.edgewidth end
  if opts.markerfacecolors ~= nil then opts.colors = opts.markerfacecolors end
  if opts.markerfacecolor ~= nil then opts.color = opts.markerfacecolor end
  local tv = checked_theta_values(theta, opts, "polar scatter theta")
  local rv = data.sequence(r, "polar scatter r")
  if #tv ~= #rv then
    fail(string.format(
      "polar scatter theta and r must have the same length (%d ~= %d)",
      #tv, #rv))
  end

  local radius = 4
  local radii
  if opts.markersizes ~= nil or opts.sizes ~= nil then
    local size_list = opts.markersizes
    local size_name = "polar scatter markersizes"
    if size_list == nil then
      size_list = opts.sizes
      size_name = "polar scatter sizes"
    end
    if type(size_list) ~= "table" or #size_list ~= #tv then
      fail(size_name .. " must match the number of points")
    end
    radii = {}
    for index = 1, #tv do
      radii[index] = util.check_number(size_list[index],
        size_name .. "[" .. index .. "]", 0.1)
    end
    radius = radii[1]
  else
    local radius_arg = opts.size
    if radius_arg == nil then radius_arg = opts.markersize end
    if radius_arg == nil then radius_arg = opts.s end
    if type(radius_arg) == "table" then
      if #radius_arg ~= #tv then
        fail("polar scatter size array must match the number of points")
      end
      radii = {}
      for index = 1, #radius_arg do
        radii[index] = util.check_number(radius_arg[index],
          "polar scatter size", 0.1)
      end
      radius = radii[1] or radius
    elseif radius_arg ~= nil then
      radius = util.check_number(radius_arg, "polar scatter size", 0.1)
    end
  end

  local markerangles
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= #tv then
      fail("polar scatter markerangles must match the number of points")
    end
    markerangles = {}
    for index = 1, #tv do
      markerangles[index] = util.check_number(opts.markerangles[index],
        "polar scatter markerangles[" .. index .. "]")
    end
  elseif opts.markerangle ~= nil then
    if type(opts.markerangle) == "table" then
      if #opts.markerangle ~= #tv then
        fail("polar scatter markerangle array must match the number of points")
      end
      markerangles = {}
      for index = 1, #opts.markerangle do
        markerangles[index] = util.check_number(opts.markerangle[index],
          "polar scatter markerangle[" .. index .. "]")
      end
    else
      local angle = util.check_number(opts.markerangle,
        "polar scatter markerangle")
      markerangles = {}
      for index = 1, #tv do markerangles[index] = angle end
    end
  end
  local point_linewidths
  local linewidth = 1
  if opts.linewidths ~= nil then
    if type(opts.linewidths) ~= "table" or #opts.linewidths ~= #tv then
      fail("polar scatter linewidths must match the number of points")
    end
    point_linewidths = {}
    for index = 1, #tv do
      point_linewidths[index] = util.check_number(opts.linewidths[index],
        "polar scatter linewidths[" .. index .. "]", 0)
    end
    linewidth = point_linewidths[1] or 1
  elseif type(opts.linewidth) == "table" then
    if #opts.linewidth ~= #tv then
      fail("polar scatter linewidth array must match the number of points")
    end
    point_linewidths = {}
    for index = 1, #opts.linewidth do
      point_linewidths[index] = util.check_number(opts.linewidth[index],
        "polar scatter linewidth[" .. index .. "]", 0)
    end
    linewidth = point_linewidths[1] or 1
  elseif opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "polar scatter linewidth", 0)
  end

  local point_colors
  local style_opts = opts
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #tv then
      fail("polar scatter colors must match the number of points")
    end
    point_colors = {}
    for index = 1, #tv do
      point_colors[index] = util.check_color(opts.colors[index],
        "polar scatter colors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  elseif type(opts.color) == "table" then
    if #opts.color ~= #tv then
      fail("polar scatter color array must match the number of points")
    end
    point_colors = {}
    for index = 1, #opts.color do
      point_colors[index] = util.check_color(opts.color[index],
        "polar scatter color")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  end

  local point_edgecolors
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= #tv then
      fail("polar scatter edgecolors must match the number of points")
    end
    point_edgecolors = {}
    for index = 1, #tv do
      point_edgecolors[index] = util.check_color(opts.edgecolors[index],
        "polar scatter edgecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.edgecolor = point_edgecolors[1]
  elseif type(opts.edgecolor) == "table" then
    if #opts.edgecolor ~= #tv then
      fail("polar scatter edgecolor array must match the number of points")
    end
    point_edgecolors = {}
    for index = 1, #opts.edgecolor do
      point_edgecolors[index] = util.check_color(opts.edgecolor[index],
        "polar scatter edgecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.edgecolor = point_edgecolors[1]
  end
  local point_alphas
  local alpha_arg = opts.alpha
  if opts.alphas ~= nil then alpha_arg = opts.alphas end
  if type(alpha_arg) == "table" then
    if #alpha_arg ~= #tv then
      fail("polar scatter alpha array must match the number of points")
    end
    point_alphas = {}
    for index = 1, #tv do
      point_alphas[index] = util.check_alpha(alpha_arg[index],
        "polar scatter alpha[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = 1
  end
  local edgealpha
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "polar scatter edgealpha")
  end
  local edgealphas
  if opts.edgealphas ~= nil then
    if type(opts.edgealphas) ~= "table" or #opts.edgealphas ~= #tv then
      fail("polar scatter edgealphas must match the number of points")
    end
    edgealphas = {}
    for index = 1, #tv do
      edgealphas[index] = util.check_alpha(opts.edgealphas[index],
        "polar scatter edgealphas[" .. index .. "]")
    end
  end
  local fillalpha
  if opts.fillalpha ~= nil then
    fillalpha = util.check_alpha(opts.fillalpha, "polar scatter fillalpha")
  end
  local fillalphas
  if opts.fillalphas ~= nil then
    if type(opts.fillalphas) ~= "table" or #opts.fillalphas ~= #tv then
      fail("polar scatter fillalphas must match the number of points")
    end
    fillalphas = {}
    for index = 1, #tv do
      fillalphas[index] = util.check_alpha(opts.fillalphas[index],
        "polar scatter fillalphas[" .. index .. "]")
    end
  end
  local edgejoin
  if opts.edgejoin ~= nil then
    edgejoin = checked_marker_join(opts.edgejoin, "polar scatter", "edgejoin")
  end
  local edgejoins = checked_marker_joins(opts.edgejoins, #tv,
    "polar scatter", "edgejoins")
  local edgecap
  if opts.edgecap ~= nil then
    if opts.edgecap ~= "round" and opts.edgecap ~= "butt" and
        opts.edgecap ~= "square" then
      fail("polar scatter edgecap must be round, butt, or square")
    end
    edgecap = opts.edgecap
  end
  local edgecaps
  if opts.edgecaps ~= nil then
    if type(opts.edgecaps) ~= "table" or #opts.edgecaps ~= #tv then
      fail("polar scatter edgecaps must match the number of points")
    end
    edgecaps = {}
    for index = 1, #opts.edgecaps do
      local value = opts.edgecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("polar scatter edgecaps[" .. index ..
          "] must be round, butt, or square")
      end
      edgecaps[index] = value
    end
  end
  local edgelinestyle
  if opts.edgelinestyle ~= nil then
    edgelinestyle = checked_marker_linestyle(opts.edgelinestyle,
      "polar scatter", "edgelinestyle")
  end
  local edgelinestyles = checked_marker_linestyles(opts.edgelinestyles, #tv,
    "polar scatter", "edgelinestyles")
  local style = checked_style(self, style_opts, "polar scatter")
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("polar scatter hatch must be /, \\, |, -, +, x, ., or o")
    end
    style.hatch = opts.hatch
  end
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= #tv then
      fail("polar scatter hatches must match the number of points")
    end
    style.hatches = {}
    for index = 1, #tv do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("polar scatter hatches must be /, \\, |, -, +, x, ., or o")
      end
      style.hatches[index] = value
    end
  end
  local marker_list, marker
  if opts.markers ~= nil then
    marker_list, marker = checked_markers(opts.markers, #tv, "polar scatter")
  else
    marker_list, marker = checked_markers(opts.marker, #tv,
      "polar scatter")
  end
  style.marker = marker
  style.markers = marker_list
  style.radius = radius
  style.radii = radii
  style.colors = point_colors
  style.edgecolors = point_edgecolors
  style.edgejoin = edgejoin
  style.edgejoins = edgejoins
  style.edgecap = edgecap
  style.edgecaps = edgecaps
  style.edgelinestyle = edgelinestyle
  style.edgelinestyles = edgelinestyles
  style.alphas = point_alphas
  style.edgealpha = edgealpha
  style.edgealphas = edgealphas
  style.fillalpha = fillalpha
  style.fillalphas = fillalphas
  style.linewidth = linewidth
  style.linewidths = point_linewidths
  style.markerangles = markerangles

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "scatter",
    theta = tv,
    r = rv,
    style = style,
  }
  return self
end

-- Add polar bars.  Each bar is a wedge spanning `width` radians (0.8 by
-- default) from its theta position; widths may also be a per-bar array.
function Figure:polar_bar(theta, r, opts)
  opts = util.check_options(opts, POLAR_BAR_OPTIONS, "polar bar")
  local tv = checked_theta_values(theta, opts, "polar bar theta")
  local rv = data.sequence(r, "polar bar r")
  if #tv ~= #rv then
    fail(string.format(
      "polar bar theta and r must have the same length (%d ~= %d)",
      #tv, #rv))
  end
  for index = 1, #rv do
    if rv[index] < 0 then
      fail("polar bar r values must be non-negative")
    end
  end

  local function checked_width(value)
    local width = util.check_number(value, "polar bar width")
    if width <= 0 then
      fail("polar bar width must be positive")
    end
    if width > 2 * math.pi + 1e-12 then
      fail("polar bar width must be at most 2*pi radians")
    end
    return width
  end

  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("polar bar hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= #tv then
      fail("polar bar hatches must match the number of bars")
    end
    hatches = {}
    for index = 1, #tv do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("polar bar hatches must be /, \\, |, -, +, x, ., or o")
      end
      hatches[index] = value
    end
  end
  local widths = {}
  local width_arg = opts.width
  if opts.widths ~= nil then width_arg = opts.widths end
  if width_arg == nil then
    for index = 1, #tv do widths[index] = 0.8 end
  elseif type(width_arg) == "table" then
    if #width_arg ~= #tv then
      fail("polar bar width array must match the number of bars")
    end
    for index = 1, #tv do
      widths[index] = checked_width(width_arg[index])
    end
  else
    local width = checked_width(width_arg)
    for index = 1, #tv do widths[index] = width end
  end

  local bar_colors
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #tv then
      fail("polar bar colors must have one entry per bar")
    end
    if opts.color ~= nil then
      fail("polar bar color and colors cannot both be set")
    end
    bar_colors = {}
    for index = 1, #tv do
      bar_colors[index] = util.check_color(opts.colors[index],
        "polar bar colors[" .. index .. "]")
    end
  end

  local edgecolors
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= #tv then
      fail("polar bar edgecolors must have one entry per bar")
    end
    edgecolors = {}
    for index = 1, #tv do
      edgecolors[index] = util.check_color(opts.edgecolors[index],
        "polar bar edgecolors[" .. index .. "]")
    end
  end
  local linewidths
  local linewidth = 1
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= #tv then
      fail("polar bar linewidth array must match the number of bars")
    end
    linewidths = {}
    for index = 1, #tv do
      linewidths[index] = util.check_number(linewidth_arg[index],
        "polar bar linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg, "polar bar linewidth", 0)
  end
  local alphas
  local alpha = 1
  local alpha_arg = opts.alpha
  if opts.alphas ~= nil then alpha_arg = opts.alphas end
  if type(alpha_arg) == "table" then
    if #alpha_arg ~= #tv then
      fail("polar bar alpha array must match the number of bars")
    end
    alphas = {}
    for index = 1, #tv do
      alphas[index] = util.check_alpha(alpha_arg[index],
        "polar bar alpha[" .. index .. "]")
    end
    alpha = alphas[1]
  elseif alpha_arg ~= nil then
    alpha = util.check_alpha(alpha_arg, "polar bar alpha")
  end
  local linestyles
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= #tv then
      fail("polar bar linestyles must have one style per bar")
    end
    linestyles = {}
    for index = 1, #opts.linestyles do
      local value = opts.linestyles[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail("polar bar linestyles must be solid, dashed, or dotted")
      end
      linestyles[index] = value
    end
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("polar bar linestyle must be solid, dashed, or dotted")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and
      linejoin ~= "bevel" then
    fail("polar bar linejoin must be miter, round, or bevel")
  end
  local linejoins
  if opts.linejoins ~= nil then
    if type(opts.linejoins) ~= "table" or #opts.linejoins ~= #tv then
      fail("polar bar linejoins must have one entry per bar")
    end
    linejoins = {}
    for index = 1, #opts.linejoins do
      local value = opts.linejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("polar bar linejoins[" .. index ..
          "] must be miter, round, or bevel")
      end
      linejoins[index] = value
    end
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("polar bar linecap must be round, butt, or square")
  end
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha, "polar bar linealpha")
  end
  local linealphas
  if opts.linealphas ~= nil then
    if type(opts.linealphas) ~= "table" or #opts.linealphas ~= #tv then
      fail("polar bar linealphas must have one entry per bar")
    end
    linealphas = {}
    for index = 1, #opts.linealphas do
      linealphas[index] = util.check_alpha(opts.linealphas[index],
        "polar bar linealphas[" .. index .. "]")
    end
  end
  local linecaps
  if opts.linecaps ~= nil then
    if type(opts.linecaps) ~= "table" or #opts.linecaps ~= #tv then
      fail("polar bar linecaps must have one entry per bar")
    end
    linecaps = {}
    for index = 1, #opts.linecaps do
      local value = opts.linecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("polar bar linecaps[" .. index ..
          "] must be round, butt, or square")
      end
      linecaps[index] = value
    end
  end
  local edgealphas
  if opts.edgealphas ~= nil then
    if type(opts.edgealphas) ~= "table" or #opts.edgealphas ~= #tv then
      fail("polar bar edgealphas must have one value per bar")
    end
    edgealphas = {}
    for index = 1, #opts.edgealphas do
      edgealphas[index] = util.check_alpha(opts.edgealphas[index],
        "polar bar edgealphas[" .. index .. "]")
    end
  end
  local edgealpha
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "polar bar edgealpha")
  end
  local valuecolors
  if opts.valuecolors ~= nil then
    if type(opts.valuecolors) ~= "table" or #opts.valuecolors ~= #tv then
      fail("polar bar valuecolors must have one color per bar")
    end
    valuecolors = {}
    for index = 1, #opts.valuecolors do
      valuecolors[index] = util.check_color(opts.valuecolors[index],
        "polar bar valuecolors[" .. index .. "]")
    end
  end
  local style_opts = opts
  if bar_colors ~= nil or type(opts.alpha) == "table" then
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    if bar_colors ~= nil then style_opts.color = bar_colors[1] end
    if type(opts.alpha) == "table" then style_opts.alpha = alpha end
  end
  local style = checked_style(self, style_opts, "polar bar")
  style.linewidth = linewidth
  style.linewidths = linewidths
  style.edgecolors = edgecolors
  style.hatch = hatch
  style.hatches = hatches
  style.alpha = alpha
  style.alphas = alphas
  style.linestyles = linestyles
  style.linestyle = linestyle
  style.linejoin = linejoin
  style.linejoins = linejoins
  style.linecap = linecap
  style.linecaps = linecaps
  style.linealpha = linealpha
  style.linealphas = linealphas
  style.edgealphas = edgealphas
  style.edgealpha = edgealpha

  local show_values = opts.show_values == true
  if opts.show_values ~= nil then
    util.check_boolean(opts.show_values, "polar bar show_values")
  end
  local valuecolor = opts.valuecolor and
    util.check_color(opts.valuecolor, "polar bar valuecolor") or "#222222"
  local valuesize = 10
  if opts.valuesize ~= nil then
    valuesize = util.check_number(opts.valuesize,
      "polar bar valuesize", 0.1)
  end
  local valueweight = "normal"
  if opts.valueweight ~= nil then
    if opts.valueweight ~= "normal" and opts.valueweight ~= "bold" then
      fail("polar bar valueweight must be 'normal' or 'bold'")
    end
    valueweight = opts.valueweight
  end
  local valuesizes
  if opts.valuesizes ~= nil then
    if type(opts.valuesizes) ~= "table" or #opts.valuesizes ~= #tv then
      fail("polar bar valuesizes must match the number of bars")
    end
    valuesizes = {}
    for index = 1, #tv do
      valuesizes[index] = util.check_number(opts.valuesizes[index],
        "polar bar valuesizes[" .. index .. "]", 0.1)
    end
    valuesize = valuesizes[1]
  end
  local valueweights
  if opts.valueweights ~= nil then
    if type(opts.valueweights) ~= "table" or #opts.valueweights ~= #tv then
      fail("polar bar valueweights must match the number of bars")
    end
    valueweights = {}
    for index = 1, #tv do
      local weight = opts.valueweights[index]
      if weight ~= "normal" and weight ~= "bold" then
        fail("polar bar valueweights must be 'normal' or 'bold'")
      end
      valueweights[index] = weight
    end
    valueweight = valueweights[1]
  end
  local valueformat = opts.valueformat
  if valueformat ~= nil then
    if type(valueformat) ~= "string" and type(valueformat) ~= "function" then
      fail("polar bar valueformat must be a format string or function")
    end
  end
  local valuealpha = 1
  if opts.valuealpha ~= nil then
    valuealpha = util.check_alpha(opts.valuealpha, "polar bar valuealpha")
  end
  local valuealphas
  if opts.valuealphas ~= nil then
    if type(opts.valuealphas) ~= "table" or #opts.valuealphas ~= #tv then
      fail("polar bar valuealphas must match the number of bars")
    end
    valuealphas = {}
    for index = 1, #tv do
      valuealphas[index] = util.check_alpha(opts.valuealphas[index],
        "polar bar valuealphas[" .. index .. "]")
    end
    valuealpha = valuealphas[1]
  end
  local valueoffset = 0
  if opts.valueoffset ~= nil then
    valueoffset = util.check_number(opts.valueoffset,
      "polar bar valueoffset", 0)
  end
  local valueoffsets
  if opts.valueoffsets ~= nil then
    if type(opts.valueoffsets) ~= "table" or #opts.valueoffsets ~= #tv then
      fail("polar bar valueoffsets must match the number of bars")
    end
    valueoffsets = {}
    for i = 1, #tv do
      valueoffsets[i] = util.check_number(opts.valueoffsets[i],
        "polar bar valueoffsets[" .. i .. "]", 0)
    end
    valueoffset = valueoffsets[1]
  end
  local valuerotation = 0
  if opts.valuerotation ~= nil then
    valuerotation = util.check_number(opts.valuerotation,
      "polar bar valuerotation")
  end
  local valuebackgroundcolor
  if opts.valuebackgroundcolor ~= nil then
    valuebackgroundcolor = util.check_color(opts.valuebackgroundcolor,
      "polar bar valuebackgroundcolor")
  end
  local valuebackgroundalpha = 0.85
  if opts.valuebackgroundalpha ~= nil then
    valuebackgroundalpha = util.check_alpha(opts.valuebackgroundalpha,
      "polar bar valuebackgroundalpha")
  end
  local valuebackgroundpad = 3
  if opts.valuebackgroundpad ~= nil then
    valuebackgroundpad = util.check_number(opts.valuebackgroundpad,
      "polar bar valuebackgroundpad", 0)
  end
  local valuebackgroundcorner = 3
  if opts.valuebackgroundcorner ~= nil then
    valuebackgroundcorner = util.check_number(opts.valuebackgroundcorner,
      "polar bar valuebackgroundcorner", 0)
  end
  local valuebackgroundedgecolor
  if opts.valuebackgroundedgecolor ~= nil then
    valuebackgroundedgecolor = util.check_color(
      opts.valuebackgroundedgecolor, "polar bar valuebackgroundedgecolor")
  end
  local valuebackgroundedgewidth = 1
  if opts.valuebackgroundedgewidth ~= nil then
    valuebackgroundedgewidth = util.check_number(
      opts.valuebackgroundedgewidth, "polar bar valuebackgroundedgewidth", 0)
  end
  local valuebackgroundlinestyle = opts.valuebackgroundlinestyle or "solid"
  if valuebackgroundlinestyle ~= "solid" and
      valuebackgroundlinestyle ~= "dashed" and
      valuebackgroundlinestyle ~= "dotted" then
    fail("polar bar valuebackgroundlinestyle must be solid, dashed, or dotted")
  end
  local valuebackgroundlinejoin = opts.valuebackgroundlinejoin or "miter"
  if valuebackgroundlinejoin ~= "miter" and
      valuebackgroundlinejoin ~= "round" and
      valuebackgroundlinejoin ~= "bevel" then
    fail("polar bar valuebackgroundlinejoin must be miter, round, or bevel")
  end
  local valuebackgroundlinecap = opts.valuebackgroundlinecap or "butt"
  if valuebackgroundlinecap ~= "round" and valuebackgroundlinecap ~= "butt" and
      valuebackgroundlinecap ~= "square" then
    fail("polar bar valuebackgroundlinecap must be round, butt, or square")
  end
  local valuebackgroundedgealpha = 1
  if opts.valuebackgroundedgealpha ~= nil then
    valuebackgroundedgealpha = util.check_alpha(
      opts.valuebackgroundedgealpha, "polar bar valuebackgroundedgealpha")
  end
  local function per_bar_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #tv then
      fail("polar bar " .. name .. " must have one entry per bar")
    end
    local out = {}
    for index = 1, #tv do
      out[index] = checker(value[index],
        "polar bar " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local valuehalocolor
  if opts.valuehalocolor ~= nil then
    valuehalocolor = util.check_color(opts.valuehalocolor,
      "polar bar valuehalocolor")
  end
  local valuehalowidth = 2.5
  if opts.valuehalowidth ~= nil then
    valuehalowidth = util.check_number(opts.valuehalowidth,
      "polar bar valuehalowidth", 0)
  end
  local valuehaloalpha = 1
  if opts.valuehaloalpha ~= nil then
    valuehaloalpha = util.check_alpha(opts.valuehaloalpha,
      "polar bar valuehaloalpha")
  end
  local valuehalocolors = per_bar_array(opts.valuehalocolors,
    "valuehalocolors", util.check_color)
  local valuehalowidths = per_bar_array(opts.valuehalowidths,
    "valuehalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuehaloalphas = per_bar_array(opts.valuehaloalphas,
    "valuehaloalphas", util.check_alpha)
  local valuerotations = per_bar_array(opts.valuerotations, "valuerotations",
    function(value, name) return util.check_number(value, name) end)
  local valuebackgroundcolors = per_bar_array(opts.valuebackgroundcolors,
    "valuebackgroundcolors", util.check_color)
  local valuebackgroundalphas = per_bar_array(opts.valuebackgroundalphas,
    "valuebackgroundalphas", util.check_alpha)
  local valuebackgroundpads = per_bar_array(opts.valuebackgroundpads,
    "valuebackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuebackgroundcorners = per_bar_array(opts.valuebackgroundcorners,
    "valuebackgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuebackgroundedgecolors = per_bar_array(
    opts.valuebackgroundedgecolors, "valuebackgroundedgecolors",
    util.check_color)
  local valuebackgroundedgewidths = per_bar_array(
    opts.valuebackgroundedgewidths, "valuebackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local valuebackgroundedgealphas = per_bar_array(
    opts.valuebackgroundedgealphas, "valuebackgroundedgealphas",
    util.check_alpha)
  local valuebackgroundlinestyles = per_bar_array(
    opts.valuebackgroundlinestyles, "valuebackgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local valuebackgroundlinejoins = per_bar_array(
    opts.valuebackgroundlinejoins, "valuebackgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local valuebackgroundlinecaps = per_bar_array(
    opts.valuebackgroundlinecaps, "valuebackgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "bar",
    theta = tv,
    r = rv,
    widths = widths,
    colors = bar_colors,
    show_values = show_values,
    valuecolor = valuecolor,
    valuesize = valuesize,
    valueweight = valueweight,
    valueformat = valueformat,
    valuecolors = valuecolors,
    valuealpha = valuealpha,
    valuealphas = valuealphas,
    valueoffset = valueoffset,
      valueoffsets = valueoffsets,
    valuesizes = valuesizes, valueweights = valueweights,
    valuerotation = valuerotation,
    valuebackgroundcolor = valuebackgroundcolor,
    valuebackgroundalpha = valuebackgroundalpha,
    valuebackgroundpad = valuebackgroundpad,
    valuebackgroundcorner = valuebackgroundcorner,
    valuerotations = valuerotations,
    valuebackgroundcolors = valuebackgroundcolors,
    valuebackgroundalphas = valuebackgroundalphas,
    valuebackgroundpads = valuebackgroundpads,
    valuebackgroundcorners = valuebackgroundcorners,
    valuebackgroundedgecolor = valuebackgroundedgecolor,
    valuebackgroundedgewidth = valuebackgroundedgewidth,
    valuebackgroundedgealpha = valuebackgroundedgealpha,
    valuebackgroundedgecolors = valuebackgroundedgecolors,
    valuebackgroundedgewidths = valuebackgroundedgewidths,
    valuebackgroundedgealphas = valuebackgroundedgealphas,
    valuebackgroundlinestyle = valuebackgroundlinestyle,
    valuebackgroundlinestyles = valuebackgroundlinestyles,
    valuebackgroundlinejoin = valuebackgroundlinejoin,
    valuebackgroundlinejoins = valuebackgroundlinejoins,
    valuebackgroundlinecap = valuebackgroundlinecap,
    valuebackgroundlinecaps = valuebackgroundlinecaps,
    valuehalocolor = valuehalocolor,
    valuehalowidth = valuehalowidth,
    valuehaloalpha = valuehaloalpha,
    valuehalocolors = valuehalocolors,
    valuehalowidths = valuehalowidths,
    valuehaloalphas = valuehaloalphas,
    style = style,
  }
  return self
end

-- Add radial and/or angular error bars to polar points.  `rerr` is a scalar or
-- one non-negative radial error per point.  Angular errors use the `thetaerr`
-- option, with the same scalar-or-array rules; they are interpreted in the
-- same unit as `theta`.
function Figure:polar_errorbar(theta, r, rerr, opts)
  opts = util.check_options(opts, POLAR_ERRORBAR_OPTIONS, "polar errorbar")
  local tv = checked_theta_values(theta, opts, "polar errorbar theta")
  local rv = data.sequence(r, "polar errorbar r")
  if #tv ~= #rv then
    fail(string.format(
      "polar errorbar theta and r must have the same length (%d ~= %d)",
      #tv, #rv))
  end
  if rerr == nil then
    fail("polar errorbar requires rerr")
  end

  local angular_unit = checked_theta_unit(opts, "polar errorbar")
  local function errors(value, name, angular)
    local result
    if type(value) == "number" then
      util.check_number(value, name)
      result = {}
      for index = 1, #tv do result[index] = value end
    else
      result = data.sequence(value, name)
    end
    if #result ~= #tv then
      fail(string.format("%s must have one entry per point (%d ~= %d)",
        name, #result, #tv))
    end
    for index = 1, #result do
      local error = util.check_number(result[index],
        name .. "[" .. index .. "]")
      if error < 0 then
        fail(name .. "[" .. index .. "] must be non-negative")
      end
      if angular then
        if angular_unit == "degrees" then
          error = error * math.pi / 180
        end
        if error > 2 * math.pi + 1e-12 then
          fail(name .. " must be at most 2*pi radians")
        end
      end
      result[index] = error
    end
    return result
  end

  local radial = errors(rerr, "polar errorbar rerr", false)
  local angular
  if opts.thetaerr ~= nil then
    angular = errors(opts.thetaerr, "polar errorbar thetaerr", true)
  end

  local linewidth = 1.5
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "polar errorbar linewidth", 0)
  end
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("polar errorbar linestyle must be one of solid, dashed, dotted, or none")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("polar errorbar linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("polar errorbar linejoin must be miter, round, or bevel")
  end
  local marker = checked_marker(opts.marker == nil and "circle" or opts.marker,
    "polar errorbar")
  local markers
  if opts.markers ~= nil then
    markers, marker = checked_markers(opts.markers, #tv, "polar errorbar")
  end
  local markersizes
  local markersize = 4
  local markersize_arg = opts.markersize
  if opts.markersizes ~= nil then markersize_arg = opts.markersizes end
  if type(markersize_arg) == "table" then
    if #markersize_arg ~= #tv then
      fail("polar errorbar markersize array must match the number of points")
    end
    markersizes = {}
    for index = 1, #tv do
      markersizes[index] = util.check_number(markersize_arg[index],
        "polar errorbar markersize[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  elseif markersize_arg ~= nil then
    markersize = util.check_number(markersize_arg,
      "polar errorbar markersize", 0.1)
  end
  local capsizes
  local capsize = 4
  local capsize_arg = opts.capsize
  if opts.capsizes ~= nil then capsize_arg = opts.capsizes end
  if type(capsize_arg) == "table" then
    if #capsize_arg ~= #tv then
      fail("polar errorbar capsize array must match the number of points")
    end
    capsizes = {}
    for index = 1, #tv do
      capsizes[index] = util.check_number(capsize_arg[index],
        "polar errorbar capsize[" .. index .. "]", 0)
    end
    capsize = capsizes[1]
  elseif capsize_arg ~= nil then
    capsize = util.check_number(capsize_arg, "polar errorbar capsize", 0)
  end
  local elinewidths
  local elinewidth = 1
  local elinewidth_arg = opts.elinewidth
  if opts.elinewidths ~= nil then elinewidth_arg = opts.elinewidths end
  if type(elinewidth_arg) == "table" then
    if #elinewidth_arg ~= #tv then
      fail("polar errorbar elinewidth array must match the number of points")
    end
    elinewidths = {}
    for index = 1, #tv do
      elinewidths[index] = util.check_number(elinewidth_arg[index],
        "polar errorbar elinewidth[" .. index .. "]", 0)
    end
    elinewidth = elinewidths[1]
  elseif elinewidth_arg ~= nil then
    elinewidth = util.check_number(elinewidth_arg, "polar errorbar elinewidth", 0)
  end
  local style_opts = opts
  local ecolors
  if opts.ecolors ~= nil then
    if type(opts.ecolors) ~= "table" or #opts.ecolors ~= #tv then
      fail("polar errorbar ecolors must match the number of points")
    end
    ecolors = {}
    for index = 1, #tv do
      ecolors[index] = util.check_color(opts.ecolors[index],
        "polar errorbar ecolors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.ecolor = ecolors[1]
  elseif type(opts.ecolor) == "table" then
    if #opts.ecolor ~= #tv then
      fail("polar errorbar ecolor array must match the number of points")
    end
    ecolors = {}
    for index = 1, #opts.ecolor do
      ecolors[index] = util.check_color(opts.ecolor[index],
        "polar errorbar ecolor[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.ecolor = ecolors[1]
  end
  local markeredgewidths
  if opts.markeredgewidths ~= nil then
    if type(opts.markeredgewidths) ~= "table" or
        #opts.markeredgewidths ~= #tv then
      fail("polar errorbar markeredgewidths must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #tv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidths[index],
        "polar errorbar markeredgewidths[" .. index .. "]", 0)
    end
  else
    markeredgewidths = checked_marker_widths(opts.markeredgewidth, #tv,
      "polar errorbar")
  end
  if markeredgewidths ~= nil then
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgewidth = markeredgewidths[1]
  end

  local markerfacecolors
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= #tv then
      fail("polar errorbar markerfacecolors must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #tv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolors[index],
        "polar errorbar markerfacecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #tv then
      fail("polar errorbar markerfacecolor array must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #opts.markerfacecolor do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "polar errorbar markerfacecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  end
  local markeredgecolors
  if opts.markeredgecolors ~= nil then
    if type(opts.markeredgecolors) ~= "table" or
        #opts.markeredgecolors ~= #tv then
      fail("polar errorbar markeredgecolors must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #tv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolors[index],
        "polar errorbar markeredgecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgecolor = markeredgecolors[1]
  elseif type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= #tv then
      fail("polar errorbar markeredgecolor array must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #opts.markeredgecolor do
      markeredgecolors[index] = util.check_color(opts.markeredgecolor[index],
        "polar errorbar markeredgecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgecolor = markeredgecolors[1]
  end
  local elinestyle = opts.elinestyle or "solid"
  if elinestyle ~= "solid" and elinestyle ~= "dashed" and
      elinestyle ~= "dotted" then
    fail("polar errorbar elinestyle must be solid, dashed, or dotted")
  end
  local errorcapstyle = opts.errorcapstyle or "round"
  if errorcapstyle ~= "round" and errorcapstyle ~= "butt" and
      errorcapstyle ~= "square" then
    fail("polar errorbar errorcapstyle must be round, butt, or square")
  end
  local erroralpha = 1
  if opts.erroralpha ~= nil then
    erroralpha = util.check_alpha(opts.erroralpha, "polar errorbar erroralpha")
  end
  local function per_point_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #tv then
      fail("polar errorbar " .. name .. " must match the number of points")
    end
    local out = {}
    for index = 1, #tv do
      out[index] = checker(value[index],
        "polar errorbar " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local markeredgealpha
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "polar errorbar markeredgealpha")
  end
  local markeredgealphas = per_point_array(opts.markeredgealphas,
    "markeredgealphas", util.check_alpha)
  local markeredgejoins = per_point_array(opts.markeredgejoins,
    "markeredgejoins", function(value, name)
      return checked_marker_join(value, "polar errorbar", name)
    end)
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "polar errorbar",
      "markeredgecap")
  end
  local markeredgecaps = per_point_array(opts.markeredgecaps,
    "markeredgecaps", function(value, name)
      return checked_marker_cap(value, "polar errorbar", name)
    end)
  local markeredgelinestyles = per_point_array(opts.markeredgelinestyles,
    "markeredgelinestyles", function(value, name)
      return checked_marker_linestyle(value, "polar errorbar", name)
    end)
  local markerfillalpha
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "polar errorbar markerfillalpha")
  end
  local markerfillalphas = per_point_array(opts.markerfillalphas,
    "markerfillalphas", util.check_alpha)
  local markerangles = per_point_array(opts.markerangles, "markerangles",
    function(value, name) return util.check_number(value, name) end)
  local elinestyles = per_point_array(opts.elinestyles, "elinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local errorcapstyles = per_point_array(opts.errorcapstyles,
    "errorcapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local erroralphas = per_point_array(opts.erroralphas, "erroralphas",
    util.check_alpha)
  local caplinecolors
  if type(opts.caplinecolor) == "table" then
    caplinecolors = per_point_array(opts.caplinecolor, "caplinecolor",
      util.check_color)
  end
  local caplinewidths
  if type(opts.caplinewidth) == "table" then
    caplinewidths = per_point_array(opts.caplinewidth, "caplinewidth",
      function(value, name) return util.check_number(value, name, 0) end)
  end
  local caplinecolor
  if caplinecolors ~= nil then
    caplinecolor = caplinecolors[1]
  elseif opts.caplinecolor ~= nil then
    caplinecolor = util.check_color(opts.caplinecolor,
      "polar errorbar caplinecolor")
  end
  local caplinewidth
  if caplinewidths ~= nil then
    caplinewidth = caplinewidths[1]
  elseif opts.caplinewidth ~= nil then
    caplinewidth = util.check_number(opts.caplinewidth,
      "polar errorbar caplinewidth", 0)
  end
  local caplinealpha
  if opts.caplinealpha ~= nil then
    caplinealpha = util.check_alpha(opts.caplinealpha,
      "polar errorbar caplinealpha")
  end
  local caplinealphas = per_point_array(opts.caplinealphas, "caplinealphas",
    util.check_alpha)
  local caplinecapstyle
  if opts.caplinecapstyle ~= nil then
    if opts.caplinecapstyle ~= "round" and opts.caplinecapstyle ~= "butt" and
        opts.caplinecapstyle ~= "square" then
      fail("polar errorbar caplinecapstyle must be round, butt, or square")
    end
    caplinecapstyle = opts.caplinecapstyle
  end
  local caplinecapstyles = per_point_array(opts.caplinecapstyles,
    "caplinecapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local caplinelestyle
  if opts.caplinelestyle ~= nil then
    if opts.caplinelestyle ~= "solid" and opts.caplinelestyle ~= "dashed" and
        opts.caplinelestyle ~= "dotted" then
      fail("polar errorbar caplinelestyle must be solid, dashed, or dotted")
    end
    caplinelestyle = opts.caplinelestyle
  end
  local caplinelestyles = per_point_array(opts.caplinelestyles,
    "caplinelestyles", function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local style = checked_style(self, style_opts, "polar errorbar")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("polar errorbar markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= #tv then
      fail("polar errorbar markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, #tv do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("polar errorbar markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha,
      "polar errorbar linealpha")
  end
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.marker = marker
  style.markers = markers
  style.markersize = markersize
  style.markersizes = markersizes
  checked_marker_style(style_opts, "errorbar", style)
  style.markeredgewidths = markeredgewidths
  style.markerfacecolors = markerfacecolors
  style.markeredgecolors = markeredgecolors
  style.markeredgealpha = markeredgealpha
  style.markeredgealphas = markeredgealphas
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyles = markeredgelinestyles
  style.markerfillalpha = markerfillalpha
  style.markerfillalphas = markerfillalphas
  style.markerangles = markerangles
  style.elinestyle = elinestyle
  style.errorcapstyle = errorcapstyle
  style.erroralpha = erroralpha
  style.elinestyles = elinestyles
  style.errorcapstyles = errorcapstyles
  style.erroralphas = erroralphas
  style.caplinecolor = caplinecolor
  style.caplinecolors = caplinecolors
  style.caplinewidth = caplinewidth
  style.caplinewidths = caplinewidths
  style.caplinealpha = caplinealpha
  style.caplinealphas = caplinealphas
  style.linecap = linecap
  style.linejoin = linejoin
  style.caplinecapstyle = caplinecapstyle
  style.caplinecapstyles = caplinecapstyles
  style.caplinelestyle = caplinelestyle
  style.caplinelestyles = caplinelestyles
  style.capsize = capsize
  style.capsizes = capsizes
  style.elinewidth = elinewidth
  style.elinewidths = elinewidths
  style.ecolors = ecolors
  if style_opts.ecolor ~= nil then
    style.ecolor = util.check_color(style_opts.ecolor, "polar errorbar ecolor")
  else
    style.ecolor = style.color
  end

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "errorbar",
    theta = tv,
    r = rv,
    rerr = radial,
    thetaerr = angular,
    style = style,
  }
  return self
end

-- Draw one arrow per (theta, r) position.  `u` is the component in the
-- direction of increasing data theta (counterclockwise by default) and `v` is
-- the radial component pointing outward; both keep their sign.  Arrow glyphs
-- are sized in SVG user units, so `scale` is user units per unit magnitude and
-- defaults to an automatic scale whose longest arrow is 18 units.  Large
-- fields are decimated deterministically to `max_arrows` glyphs.
function Figure:polar_quiver(theta, r, u, v, opts)
  opts = util.check_options(opts, POLAR_QUIVER_OPTIONS, "polar quiver")
  local tv = checked_theta_values(theta, opts, "polar quiver theta")
  local rv = data.sequence(r, "polar quiver r")
  local uv = data.sequence(u, "polar quiver u")
  local vv = data.sequence(v, "polar quiver v")
  local count = #tv
  if #rv ~= count or #uv ~= count or #vv ~= count then
    fail(string.format(
      "polar quiver theta, r, u, and v must have the same length " ..
      "(%d, %d, %d, %d)", count, #rv, #uv, #vv))
  end

  local shaftcolor
  if opts.shaftcolor ~= nil then
    shaftcolor = util.check_color(opts.shaftcolor, "polar quiver shaftcolor")
  end
  local headcolor
  if opts.headcolor ~= nil then
    headcolor = util.check_color(opts.headcolor, "polar quiver headcolor")
  end
  local headedgecolor
  if opts.headedgecolor ~= nil then
    headedgecolor = util.check_color(opts.headedgecolor,
      "polar quiver headedgecolor")
  end
  local shaftalpha
  if opts.shaftalpha ~= nil then
    shaftalpha = util.check_alpha(opts.shaftalpha, "polar quiver shaftalpha")
  end
  local headalpha
  if opts.headalpha ~= nil then
    headalpha = util.check_alpha(opts.headalpha, "polar quiver headalpha")
  end
  local linewidths
  local linewidth = 1.2
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= count then
      fail("polar quiver linewidth array must match the number of vectors")
    end
    linewidths = {}
    for index = 1, count do
      linewidths[index] = util.check_number(linewidth_arg[index],
        "polar quiver linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg,
      "polar quiver linewidth", 0)
  end
  local heads
  local head = 5
  local head_arg = opts.head
  if opts.heads ~= nil then head_arg = opts.heads end
  if type(head_arg) == "table" then
    if #head_arg ~= count then
      fail("polar quiver head array must match the number of vectors")
    end
    heads = {}
    for index = 1, count do
      heads[index] = util.check_number(head_arg[index],
        "polar quiver head[" .. index .. "]", 0)
    end
    head = heads[1]
  elseif head_arg ~= nil then
    head = util.check_number(head_arg, "polar quiver head", 0)
  end
  local headwidths
  local headwidth = 0.9
  local headwidth_arg = opts.headwidth
  if opts.headwidths ~= nil then headwidth_arg = opts.headwidths end
  if type(headwidth_arg) == "table" then
    if #headwidth_arg ~= count then
      fail("polar quiver headwidth array must match the number of vectors")
    end
    headwidths = {}
    for index = 1, count do
      headwidths[index] = util.check_number(headwidth_arg[index],
        "polar quiver headwidth[" .. index .. "]", 0)
    end
    headwidth = headwidths[1]
  elseif headwidth_arg ~= nil then
    headwidth = util.check_number(headwidth_arg,
      "polar quiver headwidth", 0)
  end
  local scale = nil
  if opts.scale ~= nil then
    scale = util.check_number(opts.scale, "polar quiver scale")
    if scale <= 0 then
      fail("polar quiver scale must be positive")
    end
  end
  local headhatch
  if opts.headhatch ~= nil then
    if type(opts.headhatch) ~= "string" or not HATCH_TYPES[opts.headhatch] then
      fail("polar quiver headhatch must be /, \\, |, -, +, x, ., or o")
    end
    headhatch = opts.headhatch
  end
  local headhatches
  if opts.headhatches ~= nil then
    if type(opts.headhatches) ~= "table" or #opts.headhatches ~= count then
      fail("polar quiver headhatches must match the number of vectors")
    end
    headhatches = {}
    for index = 1, count do
      local value = opts.headhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("polar quiver headhatches must be /, \\, |, -, +, x, ., or o")
      end
      headhatches[index] = value
    end
  end
  local scales
  if opts.scales ~= nil then
    if type(opts.scales) ~= "table" or #opts.scales ~= count then
      fail("polar quiver scales must match the number of vectors")
    end
    scales = {}
    for index = 1, count do
      local value = util.check_number(opts.scales[index],
        "polar quiver scales[" .. index .. "]", 0)
      if value <= 0 then fail("polar quiver scales must be positive") end
      scales[index] = value
    end
  end
  local pivot = opts.pivot or "tail"
  if type(pivot) ~= "string" or not QUIVER_PIVOTS[pivot] then
    fail("polar quiver pivot must be 'tail', 'middle', or 'tip'")
  end
  local pivots
  if opts.pivots ~= nil then
    if type(opts.pivots) ~= "table" or #opts.pivots ~= count then
      fail("polar quiver pivots must match the number of vectors")
    end
    pivots = {}
    for index = 1, count do
      local value = opts.pivots[index]
      if type(value) ~= "string" or not QUIVER_PIVOTS[value] then
        fail("polar quiver pivots must be 'tail', 'middle', or 'tip'")
      end
      pivots[index] = value
    end
    pivot = pivots[1]
  end
  local max_arrows = 512
  if opts.max_arrows ~= nil then
    max_arrows = util.check_integer(opts.max_arrows,
      "polar quiver max_arrows", 1, 4096)
  end
  local normalize = false
  if opts.normalize ~= nil then
    normalize = util.check_boolean(opts.normalize,
      "polar quiver normalize")
  end

  local style_opts = opts
  local point_colors
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= count then
      fail("polar quiver colors must match the number of vectors")
    end
    point_colors = {}
    for index = 1, count do
      point_colors[index] = util.check_color(opts.colors[index],
        "polar quiver colors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  elseif type(opts.color) == "table" then
    if #opts.color ~= count then
      fail("polar quiver color array must match the number of vectors")
    end
    point_colors = {}
    for index = 1, count do
      point_colors[index] = util.check_color(opts.color[index],
        "polar quiver color[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  end
  local alphas
  if opts.alphas ~= nil then
    if type(opts.alphas) ~= "table" or #opts.alphas ~= count then
      fail("polar quiver alphas must match the number of vectors")
    end
    alphas = {}
    for index = 1, count do
      alphas[index] = util.check_alpha(opts.alphas[index],
        "polar quiver alphas[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = alphas[1]
  elseif type(opts.alpha) == "table" then
    if #opts.alpha ~= count then
      fail("polar quiver alpha array must match the number of vectors")
    end
    alphas = {}
    for index = 1, count do
      alphas[index] = util.check_alpha(opts.alpha[index],
        "polar quiver alpha[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = alphas[1]
  end
  local function color_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= count then
      fail(name .. " must match the number of vectors")
    end
    local checked = {}
    for index = 1, count do
      checked[index] = util.check_color(value[index],
        name .. "[" .. index .. "]")
    end
    return checked
  end
  local shaftcolors = color_array(opts.shaftcolors,
    "polar quiver shaftcolors")
  local headcolors = color_array(opts.headcolors, "polar quiver headcolors")
  local headedgecolors = color_array(opts.headedgecolors,
    "polar quiver headedgecolors")
  local headedgewidths
  local headedgewidth = 1
  local headedgewidth_arg = opts.headedgewidth
  if opts.headedgewidths ~= nil then
    headedgewidth_arg = opts.headedgewidths
  end
  if type(headedgewidth_arg) == "table" then
    if #headedgewidth_arg ~= count then
      fail("polar quiver headedgewidth must match the number of vectors")
    end
    headedgewidths = {}
    for index = 1, count do
      headedgewidths[index] = util.check_number(headedgewidth_arg[index],
        "polar quiver headedgewidth[" .. index .. "]", 0)
    end
    headedgewidth = headedgewidths[1]
  elseif headedgewidth_arg ~= nil then
    headedgewidth = util.check_number(headedgewidth_arg,
      "polar quiver headedgewidth", 0)
  end
  local function alpha_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= count then
      fail(name .. " must match the number of vectors")
    end
    local checked = {}
    for index = 1, count do
      checked[index] = util.check_alpha(value[index],
        name .. "[" .. index .. "]")
    end
    return checked
  end
  local headfillalpha
  if opts.headfillalpha ~= nil then
    headfillalpha = util.check_alpha(opts.headfillalpha,
      "polar quiver headfillalpha")
  end
  local headfillalphas = alpha_array(opts.headfillalphas,
    "polar quiver headfillalphas")
  local headedgealpha
  if opts.headedgealpha ~= nil then
    headedgealpha = util.check_alpha(opts.headedgealpha,
      "polar quiver headedgealpha")
  end
  local headedgealphas = alpha_array(opts.headedgealphas,
    "polar quiver headedgealphas")
  local shaftalphas = alpha_array(opts.shaftalphas,
    "polar quiver shaftalphas")
  local headalphas = alpha_array(opts.headalphas,
    "polar quiver headalphas")
  local capstyle = opts.capstyle or "round"
  if capstyle ~= "round" and capstyle ~= "butt" and capstyle ~= "square" then
    fail("polar quiver capstyle must be round, butt, or square")
  end
  local capstyles
  if opts.capstyles ~= nil then
    if type(opts.capstyles) ~= "table" or #opts.capstyles ~= count then
      fail("polar quiver capstyles must match the number of vectors")
    end
    capstyles = {}
    for index = 1, #opts.capstyles do
      local value = opts.capstyles[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("polar quiver capstyles[" .. index .. "] must be round, butt, or square")
      end
      capstyles[index] = value
    end
  end
  local headlinejoin = opts.headlinejoin or "miter"
  if headlinejoin ~= "miter" and headlinejoin ~= "round" and
      headlinejoin ~= "bevel" then
    fail("polar quiver headlinejoin must be miter, round, or bevel")
  end
  local headlinejoins
  if opts.headlinejoins ~= nil then
    if type(opts.headlinejoins) ~= "table" or
        #opts.headlinejoins ~= count then
      fail("polar quiver headlinejoins must match the number of vectors")
    end
    headlinejoins = {}
    for index = 1, #opts.headlinejoins do
      local value = opts.headlinejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("polar quiver headlinejoins[" .. index .. "] must be miter, round, or bevel")
      end
      headlinejoins[index] = value
    end
  end
  local linestyle = opts.linestyle or "solid"
  if not LINESTYLES[linestyle] then
    fail("polar quiver linestyle must be one of solid, dashed, dotted, or none")
  end
  local linestyles
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= count then
      fail("polar quiver linestyles must match the number of vectors")
    end
    linestyles = {}
    for index = 1, #opts.linestyles do
      local value = opts.linestyles[index]
      if not LINESTYLES[value] then
        fail("polar quiver linestyles[" .. index ..
          "] must be solid, dashed, dotted, or none")
      end
      linestyles[index] = value
    end
  end
  local headlinestyle = opts.headlinestyle or "solid"
  if not LINESTYLES[headlinestyle] then
    fail("polar quiver headlinestyle must be one of solid, dashed, dotted, or none")
  end
  local headlinestyles
  if opts.headlinestyles ~= nil then
    if type(opts.headlinestyles) ~= "table" or
        #opts.headlinestyles ~= count then
      fail("polar quiver headlinestyles must match the number of vectors")
    end
    headlinestyles = {}
    for index = 1, #opts.headlinestyles do
      local value = opts.headlinestyles[index]
      if not LINESTYLES[value] then
        fail("polar quiver headlinestyles[" .. index ..
          "] must be solid, dashed, dotted, or none")
      end
      headlinestyles[index] = value
    end
  end
  local style = checked_style(self, style_opts, "polar quiver")
  style.linewidth = linewidth
  style.linewidths = linewidths
  style.colors = point_colors
  style.alphas = alphas
  style.capstyle = capstyle
  style.capstyles = capstyles
  style.headlinejoin = headlinejoin
  style.headlinejoins = headlinejoins
  style.linestyle = linestyle
  style.linestyles = linestyles
  style.headlinestyle = headlinestyle
  style.headlinestyles = headlinestyles
  style.head = head
  style.heads = heads
  style.headwidth = headwidth
  style.headwidths = headwidths
  style.shaftcolor = shaftcolor
  style.headcolor = headcolor
  style.headedgecolor = headedgecolor
  style.shaftalpha = shaftalpha
  style.headalpha = headalpha
  style.headalphas = headalphas
  style.shaftcolors = shaftcolors
  style.headcolors = headcolors
  style.headedgecolors = headedgecolors
  style.headedgewidth = headedgewidth
  style.headedgewidths = headedgewidths
  style.headhatch = headhatch
  style.headhatches = headhatches
  style.headfillalpha = headfillalpha
  style.headfillalphas = headfillalphas
  style.headedgealpha = headedgealpha
  style.headedgealphas = headedgealphas
  style.shaftalphas = shaftalphas
  style.capstyle = capstyle

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "quiver",
    theta = tv,
    r = rv,
    u = uv,
    v = vv,
    scale = scale,
    pivot = pivot,
    pivots = pivots,
    scales = scales,
    max_arrows = max_arrows,
    normalize = normalize,
    style = style,
  }
  return self
end

-- Draw streamlines of a polar vector field sampled on a regular grid.
-- `theta` and `r` are the strictly increasing grid coordinates and `u`/`v`
-- are rows-by-columns matrices of the local tangential/radial components
-- sampled at every grid node.  Long fields are integrated with a fixed
-- physical step, seeded deterministically, and capped by `max_lines` and
-- `max_points` so SVG output stays bounded.
function Figure:polar_streamplot(theta, r, u, v, opts)
  opts = util.check_options(opts, POLAR_STREAMPLOT_OPTIONS,
    "polar streamplot")
  local tv = checked_theta_values(theta, opts, "polar streamplot theta")
  local rv = data.sequence(r, "polar streamplot r")
  if #tv < 2 then
    fail("polar streamplot theta must have at least two grid values")
  end
  if #rv < 2 then
    fail("polar streamplot r must have at least two grid values")
  end
  if rv[1] < 0 then
    fail("polar streamplot r values must be non-negative")
  end
  for index = 2, #tv do
    if tv[index] <= tv[index - 1] then
      fail("polar streamplot theta grid must be strictly increasing")
    end
  end
  for index = 2, #rv do
    if rv[index] <= rv[index - 1] then
      fail("polar streamplot r grid must be strictly increasing")
    end
  end
  if tv[#tv] - tv[1] > 2 * math.pi + 1e-9 then
    fail("polar streamplot theta span must be at most 2*pi radians")
  end

  local rows, cols = #rv, #tv
  local urows, ucols, um = data.matrix(u, "polar streamplot u")
  local vrows, vcols, vm = data.matrix(v, "polar streamplot v")
  if urows ~= rows or ucols ~= cols or vrows ~= rows or vcols ~= cols then
    fail(string.format(
      "polar streamplot u and v must be %d-by-%d matrices matching r and " ..
      "theta (got %d-by-%d and %d-by-%d)",
      rows, cols, urows, ucols, vrows, vcols))
  end

  local linewidth = 1.5
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth,
      "polar streamplot linewidth", 0)
  end
  local head = 6
  if opts.head ~= nil then
    head = util.check_number(opts.head, "polar streamplot head", 0)
  end
  local density = 1
  if opts.density ~= nil then
    density = util.check_number(opts.density,
      "polar streamplot density", 0.1, 10)
  end
  local step = nil
  if opts.step ~= nil then
    step = util.check_number(opts.step, "polar streamplot step")
    if step <= 0 then
      fail("polar streamplot step must be positive")
    end
  end
  local max_steps = 300
  if opts.max_steps ~= nil then
    max_steps = util.check_integer(opts.max_steps,
      "polar streamplot max_steps", 10, 5000)
  end
  local max_lines = 64
  if opts.max_lines ~= nil then
    max_lines = util.check_integer(opts.max_lines,
      "polar streamplot max_lines", 1, 512)
  end
  local max_points = 8000
  if opts.max_points ~= nil then
    max_points = util.check_integer(opts.max_points,
      "polar streamplot max_points", 100, 200000)
  end
  local arrows = true
  if opts.arrows ~= nil then
    arrows = util.check_boolean(opts.arrows, "polar streamplot arrows")
  end
  local arrow_fraction = 0.5
  if opts.arrow_fraction ~= nil then
    arrow_fraction = util.check_number(opts.arrow_fraction,
      "polar streamplot arrow_fraction", 0.05, 0.95)
  end
  local arrowcolor
  if opts.arrowcolor ~= nil then
    arrowcolor = util.check_color(opts.arrowcolor,
      "polar streamplot arrowcolor")
  end
  local arrowalpha
  if opts.arrowalpha ~= nil then
    arrowalpha = util.check_alpha(opts.arrowalpha,
      "polar streamplot arrowalpha")
  end
  local headwidth = 0.45
  if opts.headwidth ~= nil then
    headwidth = util.check_number(opts.headwidth,
      "polar streamplot headwidth", 0)
  end
  local headedgecolor
  if opts.headedgecolor ~= nil then
    headedgecolor = util.check_color(opts.headedgecolor,
      "polar streamplot headedgecolor")
  end
  local headedgewidth = 1
  if opts.headedgewidth ~= nil then
    headedgewidth = util.check_number(opts.headedgewidth,
      "polar streamplot headedgewidth", 0)
  end
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha,
      "polar streamplot linealpha")
  end
  local headedgealpha
  if opts.headedgealpha ~= nil then
    headedgealpha = util.check_alpha(opts.headedgealpha,
      "polar streamplot headedgealpha")
  end
  local headlinestyle = opts.headlinestyle or "solid"
  if headlinestyle ~= "solid" and headlinestyle ~= "dashed" and
      headlinestyle ~= "dotted" then
    fail("polar streamplot headlinestyle must be solid, dashed, or dotted")
  end
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("polar streamplot linestyle must be one of solid, dashed, dotted, " ..
      "or none")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("polar streamplot linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("polar streamplot linejoin must be miter, round, or bevel")
  end
  local headlinejoin = opts.headlinejoin or "miter"
  if headlinejoin ~= "miter" and headlinejoin ~= "round" and
      headlinejoin ~= "bevel" then
    fail("polar streamplot headlinejoin must be miter, round, or bevel")
  end

  local style = checked_style(self, opts, "polar streamplot")
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.linecap = linecap
  style.linejoin = linejoin
  style.linealpha = linealpha
  style.headlinejoin = headlinejoin
  style.headedgealpha = headedgealpha
  style.headlinestyle = headlinestyle
  style.head = head
  style.arrowcolor = arrowcolor
  style.arrowalpha = arrowalpha
  style.headwidth = headwidth
  style.headedgecolor = headedgecolor
  style.headedgewidth = headedgewidth

  local state = ensure_polar_state(self)
  state.series[#state.series + 1] = {
    kind = "streamplot",
    theta = tv,
    r = rv,
    u = um,
    v = vm,
    density = density,
    step = step,
    max_steps = max_steps,
    max_lines = max_lines,
    max_points = max_points,
    arrows = arrows,
    arrow_fraction = arrow_fraction,
    style = style,
  }
  return self
end

-- Project a rectangular value matrix into an annular polar heatmap.  Rows
-- run from the inner radius to the outer radius and columns sweep from
-- theta_min to theta_max.  The matrix is rendered beneath line/scatter/bar
-- series, so callers can overlay contours or curves on the field.
function Figure:polar_heatmap(values, opts)
  opts = util.check_options(opts, POLAR_HEATMAP_OPTIONS, "polar heatmap")
  local rows, cols, matrix = data.matrix(values, "polar heatmap values")

  local minimum, maximum = math.huge, -math.huge
  for row = 1, rows do
    for col = 1, cols do
      local value = matrix[row][col]
      if value < minimum then minimum = value end
      if value > maximum then maximum = value end
    end
  end
  if opts.vmin ~= nil then
    minimum = util.check_number(opts.vmin, "polar heatmap vmin")
  end
  if opts.vmax ~= nil then
    maximum = util.check_number(opts.vmax, "polar heatmap vmax")
  end
  if maximum <= minimum then maximum = minimum + 1 end

  local rmin, rmax, theta_min, theta_max =
    checked_field_extent(opts, "polar heatmap")

  local alpha = 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, "polar heatmap alpha")
  end
  local alphas
  if opts.alphas ~= nil then
    local alpha_rows, alpha_cols, alpha_matrix = data.matrix(opts.alphas,
      "polar heatmap alphas")
    if alpha_rows ~= rows or alpha_cols ~= cols then
      fail("polar heatmap alphas must match the value matrix shape")
    end
    alphas = {}
    for row = 1, rows do
      alphas[row] = {}
      for col = 1, cols do
        alphas[row][col] = util.check_alpha(alpha_matrix[row][col],
          string.format("polar heatmap alphas[%d][%d]", row, col))
      end
    end
  end
  if opts.label ~= nil then
    util.check_string(opts.label, "polar heatmap label", true)
  end
  local linewidths_grid
  if opts.linewidths ~= nil then
    local width_rows, width_cols, width_matrix = data.matrix(opts.linewidths,
      "polar heatmap linewidths")
    if width_rows ~= rows or width_cols ~= cols then
      fail("polar heatmap linewidths must match the value matrix shape")
    end
    linewidths_grid = {}
    for row = 1, rows do
      linewidths_grid[row] = {}
      for col = 1, cols do
        linewidths_grid[row][col] = util.check_number(width_matrix[row][col],
          string.format("polar heatmap linewidths[%d][%d]", row, col), 0)
      end
    end
  end

  local edgecolors_grid
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= rows then
      fail("polar heatmap edgecolors must match the value matrix shape")
    end
    edgecolors_grid = {}
    for row = 1, rows do
      local color_row = opts.edgecolors[row]
      if type(color_row) ~= "table" or #color_row ~= cols then
        fail("polar heatmap edgecolors must match the value matrix shape")
      end
      edgecolors_grid[row] = {}
      for col = 1, cols do
        edgecolors_grid[row][col] = util.check_color(color_row[col],
          string.format("polar heatmap edgecolors[%d][%d]", row, col))
      end
    end
  end
  local edgealphas_grid
  if opts.edgealphas ~= nil then
    local ea_rows, ea_cols, ea_matrix = data.matrix(opts.edgealphas,
      "polar heatmap edgealphas")
    if ea_rows ~= rows or ea_cols ~= cols then
      fail("polar heatmap edgealphas must match the value matrix shape")
    end
    edgealphas_grid = {}
    for row = 1, rows do
      edgealphas_grid[row] = {}
      for col = 1, cols do
        edgealphas_grid[row][col] = util.check_alpha(ea_matrix[row][col],
          string.format("polar heatmap edgealphas[%d][%d]", row, col))
      end
    end
  end
  local linestyles_grid
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= rows then
      fail("polar heatmap linestyles must match the value matrix shape")
    end
    linestyles_grid = {}
    for row = 1, rows do
      local style_row = opts.linestyles[row]
      if type(style_row) ~= "table" or #style_row ~= cols then
        fail("polar heatmap linestyles must match the value matrix shape")
      end
      linestyles_grid[row] = {}
      for col = 1, cols do
        local value = style_row[col]
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("polar heatmap linestyles must be solid, dashed, or dotted")
        end
        linestyles_grid[row][col] = value
      end
    end
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("polar heatmap hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches_grid
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= rows then
      fail("polar heatmap hatches must match the value matrix shape")
    end
    hatches_grid = {}
    for row = 1, rows do
      local hatch_row = opts.hatches[row]
      if type(hatch_row) ~= "table" or #hatch_row ~= cols then
        fail("polar heatmap hatches must match the value matrix shape")
      end
      hatches_grid[row] = {}
      for col = 1, cols do
        local value = hatch_row[col]
        if type(value) ~= "string" or not HATCH_TYPES[value] then
          fail("polar heatmap hatches must be /, \\, |, -, +, x, ., or o")
        end
        hatches_grid[row][col] = value
      end
    end
  end
  local colorbar = false
  if opts.colorbar ~= nil then
    util.check_boolean(opts.colorbar, "polar heatmap colorbar")
    colorbar = opts.colorbar
  end
  if opts.colorbar_label ~= nil then
    util.check_string(opts.colorbar_label,
      "polar heatmap colorbar_label", true)
  end
  local colorbar_ticks = 3
  if opts.colorbar_ticks ~= nil then
    colorbar_ticks = util.check_integer(opts.colorbar_ticks,
      "polar heatmap colorbar_ticks", 2, 9)
  end
  local colorbar_tick_values = nil
  if opts.colorbar_tick_values ~= nil then
    if opts.colorbar_ticks ~= nil then
      fail("polar heatmap colorbar_ticks and colorbar_tick_values cannot both be set")
    end
    local values = opts.colorbar_tick_values
    if type(values) ~= "table" then
      fail("polar heatmap colorbar_tick_values must be a table")
    end
    if #values < 2 or #values > 12 then
      fail("polar heatmap colorbar_tick_values must have 2 to 12 entries")
    end
    local tolerance = math.max(math.abs(maximum - minimum), 1) * 1e-9
    colorbar_tick_values = {}
    for index = 1, #values do
      local value = util.check_number(values[index],
        "polar heatmap colorbar_tick_values[" .. index .. "]")
      if index > 1 and value <= colorbar_tick_values[index - 1] then
        fail(string.format(
          "polar heatmap colorbar_tick_values[%d] must be greater than colorbar_tick_values[%d]",
          index, index - 1))
      end
      if value < minimum - tolerance or value > maximum + tolerance then
        fail(string.format(
          "polar heatmap colorbar_tick_values[%d] must be within vmin and vmax",
          index))
      end
      colorbar_tick_values[index] = value
    end
  end

  local edgecolor
  if opts.edgecolor ~= nil then
    edgecolor = util.check_color(opts.edgecolor,
      "polar heatmap edgecolor")
  end
  local linewidth = 0.35
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth,
      "polar heatmap linewidth", 0)
  end
  local edgealpha
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha,
      "polar heatmap edgealpha")
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("polar heatmap linestyle must be solid, dashed, or dotted")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and
      linejoin ~= "bevel" then
    fail("polar heatmap linejoin must be miter, round, or bevel")
  end
  local state = ensure_polar_state(self)
  state.heatmaps[#state.heatmaps + 1] = {
    kind = "heatmap",
    rows = rows,
    cols = cols,
    values = matrix,
    vmin = minimum,
    vmax = maximum,
    rmin = rmin,
    rmax = rmax,
    theta_min = theta_min,
    theta_max = theta_max,
    alpha = alpha,
    alphas = alphas,
    linewidths = linewidths_grid,
    edgecolors = edgecolors_grid,
    edgealphas = edgealphas_grid,
    linestyles = linestyles_grid,
    hatch = hatch, hatches = hatches_grid,
    edgecolor = edgecolor,
    linewidth = linewidth,
    edgealpha = edgealpha,
    linestyle = linestyle,
    linejoin = linejoin,
    label = opts.label,
    colorbar = colorbar,
    colorbar_label = opts.colorbar_label,
    colorbar_ticks = colorbar_ticks,
    colorbar_tick_values = colorbar_tick_values,
  }
  return self
end

-- Project contour isolines of a rectangular value matrix onto the polar axes.
-- The matrix shares the heatmap orientation: rows run from the inner radius to
-- the outer radius and columns sweep from theta_min to theta_max.  Marching
-- squares runs over the matrix corners, so the contours span the full field
-- extent and can be overlaid on a heatmap from the same matrix.
function Figure:polar_contour(values, opts)
  opts = util.check_options(opts, POLAR_CONTOUR_OPTIONS, "polar contour")
  local rows, cols, matrix = data.matrix(values, "polar contour values")
  if rows < 2 or cols < 2 then
    fail("polar contour values must be at least 2x2")
  end

  local minimum, maximum = math.huge, -math.huge
  for row = 1, rows do
    for col = 1, cols do
      local value = matrix[row][col]
      if value < minimum then minimum = value end
      if value > maximum then maximum = value end
    end
  end
  if opts.vmin ~= nil then
    minimum = util.check_number(opts.vmin, "polar contour vmin")
  end
  if opts.vmax ~= nil then
    maximum = util.check_number(opts.vmax, "polar contour vmax")
  end
  if maximum <= minimum then maximum = minimum + 1 end

  local levels = opts.levels
  if levels == nil then levels = 5 end
  if type(levels) == "number" then
    levels = util.check_integer(levels, "polar contour levels", 1, 50)
    local list = {}
    for index = 1, levels do
      list[index] = minimum + (maximum - minimum) * index / (levels + 1)
    end
    levels = list
  elseif type(levels) ~= "table" or #levels == 0 then
    fail("polar contour levels must be a positive count or a non-empty table")
  end
  local checked_levels = {}
  for index = 1, #levels do
    checked_levels[index] = util.check_number(levels[index],
      "polar contour levels[" .. index .. "]")
  end

  local linewidths
  local linewidth = 1.5
  if type(opts.linewidth) == "table" then
    if #opts.linewidth ~= #checked_levels then
      fail("polar contour linewidth array must match the number of levels")
    end
    linewidths = {}
    for index = 1, #opts.linewidth do
      linewidths[index] = util.check_number(opts.linewidth[index],
        "polar contour linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "polar contour linewidth", 0)
  end
  local linestyles
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) == "table" then
    if #linestyle ~= #checked_levels then
      fail("polar contour linestyle array must match the number of levels")
    end
    linestyles = {}
    for index = 1, #linestyle do
      if not LINESTYLES[linestyle[index]] then
        fail("polar contour linestyle must be one of solid, dashed, dotted, or none")
      end
      linestyles[index] = linestyle[index]
    end
    linestyle = linestyles[1]
  elseif not LINESTYLES[linestyle] then
    fail("polar contour linestyle must be one of solid, dashed, dotted, or none")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("polar contour linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("polar contour linejoin must be miter, round, or bevel")
  end
  local linecaps
  if opts.linecaps ~= nil then
    if type(opts.linecaps) ~= "table" or
        #opts.linecaps ~= #checked_levels then
      fail("polar contour linecaps must match the number of levels")
    end
    linecaps = {}
    for index = 1, #opts.linecaps do
      local value = opts.linecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("polar contour linecaps[" .. index .. "] must be round, butt, or square")
      end
      linecaps[index] = value
    end
    linecap = linecaps[1]
  end
  local linejoins
  if opts.linejoins ~= nil then
    if type(opts.linejoins) ~= "table" or
        #opts.linejoins ~= #checked_levels then
      fail("polar contour linejoins must match the number of levels")
    end
    linejoins = {}
    for index = 1, #opts.linejoins do
      local value = opts.linejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("polar contour linejoins[" .. index .. "] must be miter, round, or bevel")
      end
      linejoins[index] = value
    end
    linejoin = linejoins[1]
  end
  local alpha = 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, "polar contour alpha")
  end
  if opts.labels ~= nil then
    util.check_boolean(opts.labels, "polar contour labels")
  end
  if opts.label ~= nil then
    util.check_string(opts.label, "polar contour label", true)
  end

  local color = opts.color and
    util.check_color(opts.color, "polar contour color") or
    colors.next(self._color_serial)
  if opts.color == nil then self._color_serial = self._color_serial + 1 end
  local level_colors
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #checked_levels then
      fail("polar contour colors must have one entry per level")
    end
    level_colors = {}
    for index = 1, #opts.colors do
      level_colors[index] = util.check_color(opts.colors[index],
        "polar contour colors[" .. index .. "]")
    end
    color = level_colors[1]
  end
  local level_alphas
  if opts.alphas ~= nil then
    if type(opts.alphas) ~= "table" or #opts.alphas ~= #checked_levels then
      fail("polar contour alphas must have one entry per level")
    end
    level_alphas = {}
    for index = 1, #opts.alphas do
      level_alphas[index] = util.check_alpha(opts.alphas[index],
        "polar contour alphas[" .. index .. "]")
    end
    alpha = level_alphas[1]
  end

  local rmin, rmax, theta_min, theta_max =
    checked_field_extent(opts, "polar contour")

  -- Segment endpoints are stored in normalized field coordinates (0..1 on
  -- both axes) so a later polar_config.rmax stretches contours and heatmaps
  -- together.  The renderer and scene exporter map them to data radians and
  -- radii.
  local column_scale = cols - 1
  local row_scale = rows - 1
  local level_data = {}
  for level_index = 1, #checked_levels do
    local level = checked_levels[level_index]
    local segments = {}
    local function crossing(a, b, x0, y0, x1, y1)
      local da, db = a - level, b - level
      if da == 0 or db == 0 or da * db > 0 then return nil end
      local t = da / (da - db)
      return {
        (x0 + (x1 - x0) * t) / column_scale,
        (y0 + (y1 - y0) * t) / row_scale,
      }
    end
    for row = 1, rows - 1 do
      for col = 1, cols - 1 do
        local x0, y0 = col - 1, row - 1
        local v0, v1 = matrix[row][col], matrix[row][col + 1]
        local v2, v3 = matrix[row + 1][col + 1], matrix[row + 1][col]
        local intersections = {}
        local function add(point)
          if point ~= nil then intersections[#intersections + 1] = point end
        end
        add(crossing(v0, v1, x0, y0, x0 + 1, y0))
        add(crossing(v1, v2, x0 + 1, y0, x0 + 1, y0 + 1))
        add(crossing(v2, v3, x0 + 1, y0 + 1, x0, y0 + 1))
        add(crossing(v3, v0, x0, y0 + 1, x0, y0))
        if #intersections == 2 then
          segments[#segments + 1] = {
            intersections[1][1], intersections[1][2],
            intersections[2][1], intersections[2][2],
          }
        elseif #intersections == 4 then
          segments[#segments + 1] = {
            intersections[1][1], intersections[1][2],
            intersections[2][1], intersections[2][2],
          }
          segments[#segments + 1] = {
            intersections[3][1], intersections[3][2],
            intersections[4][1], intersections[4][2],
          }
        end
      end
    end
    level_data[#level_data + 1] = {
      level = level,
      segments = segments,
      linewidth = linewidths and linewidths[level_index] or linewidth,
      linestyle = linestyles and linestyles[level_index] or linestyle,
      color = level_colors and level_colors[level_index] or color,
      alpha = level_alphas and level_alphas[level_index] or alpha,
    }
  end

  local label_fontsize = 10
  if opts.label_fontsize ~= nil then
    label_fontsize = util.check_number(opts.label_fontsize,
      "polar contour label_fontsize", 0.1)
  end
  local label_color = opts.label_color and
    util.check_color(opts.label_color, "polar contour label_color") or nil
  local label_format = opts.label_format
  if label_format ~= nil then
    util.check_string(label_format, "polar contour label_format", false)
  end
  local label_weight = opts.label_weight or "normal"
  if label_weight ~= "normal" and label_weight ~= "bold" then
    fail("polar contour label_weight must be 'normal' or 'bold'")
  end
  local label_fontstyle = opts.label_fontstyle or "normal"
  if label_fontstyle ~= "normal" and label_fontstyle ~= "italic" then
    fail("polar contour label_fontstyle must be 'normal' or 'italic'")
  end
  local label_halo_color = "#ffffff"
  if opts.label_halo_color ~= nil then
    label_halo_color = util.check_color(opts.label_halo_color,
      "polar contour label_halo_color")
  end
  local label_backgroundcolor
  if opts.label_backgroundcolor ~= nil then
    label_backgroundcolor = util.check_color(opts.label_backgroundcolor,
      "polar contour label_backgroundcolor")
  end
  local label_backgroundalpha = 1
  if opts.label_backgroundalpha ~= nil then
    label_backgroundalpha = util.check_alpha(opts.label_backgroundalpha,
      "polar contour label_backgroundalpha")
  end
  local label_backgroundpad = 2
  if opts.label_backgroundpad ~= nil then
    label_backgroundpad = util.check_number(opts.label_backgroundpad,
      "polar contour label_backgroundpad", 0)
  end
  local label_backgroundcorner = 2
  if opts.label_backgroundcorner ~= nil then
    label_backgroundcorner = util.check_number(opts.label_backgroundcorner,
      "polar contour label_backgroundcorner", 0)
  end
  local label_backgroundedgecolor
  if opts.label_backgroundedgecolor ~= nil then
    label_backgroundedgecolor = util.check_color(
      opts.label_backgroundedgecolor,
      "polar contour label_backgroundedgecolor")
  end
  local label_backgroundedgewidth = 0
  if opts.label_backgroundedgewidth ~= nil then
    label_backgroundedgewidth = util.check_number(
      opts.label_backgroundedgewidth,
      "polar contour label_backgroundedgewidth", 0)
  end
  local label_backgroundedgealpha = 1
  if opts.label_backgroundedgealpha ~= nil then
    label_backgroundedgealpha = util.check_alpha(
      opts.label_backgroundedgealpha,
      "polar contour label_backgroundedgealpha")
  end
  local label_backgroundlinestyle = opts.label_backgroundlinestyle or "solid"
  if label_backgroundlinestyle ~= "solid" and
      label_backgroundlinestyle ~= "dashed" and
      label_backgroundlinestyle ~= "dotted" then
    fail("polar contour label_backgroundlinestyle must be solid, dashed, or dotted")
  end
  local label_backgroundlinejoin = opts.label_backgroundlinejoin or "miter"
  if label_backgroundlinejoin ~= "miter" and
      label_backgroundlinejoin ~= "round" and
      label_backgroundlinejoin ~= "bevel" then
    fail("polar contour label_backgroundlinejoin must be miter, round, or bevel")
  end
  local label_backgroundlinecap = opts.label_backgroundlinecap or "butt"
  if label_backgroundlinecap ~= "round" and
      label_backgroundlinecap ~= "butt" and
      label_backgroundlinecap ~= "square" then
    fail("polar contour label_backgroundlinecap must be round, butt, or square")
  end
  local labelalpha = 1
  if opts.labelalpha ~= nil then
    labelalpha = util.check_alpha(opts.labelalpha,
      "polar contour labelalpha")
  end
  local label_halo_width = 2.5
  if opts.label_halo_width ~= nil then
    label_halo_width = util.check_number(opts.label_halo_width,
      "polar contour label_halo_width", 0)
  end
  local label_halo_alpha = 1
  if opts.label_halo_alpha ~= nil then
    label_halo_alpha = util.check_alpha(opts.label_halo_alpha,
      "polar contour label_halo_alpha")
  end
  local function label_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #checked_levels then
      fail("polar contour " .. name .. " must have one entry per level")
    end
    local out = {}
    for index = 1, #checked_levels do
      out[index] = checker(value[index],
        "polar contour " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local label_colors = label_array(opts.label_colors, "label_colors",
    util.check_color)
  local label_alphas = label_array(opts.labelalphas, "labelalphas",
    util.check_alpha)
  local label_halo_colors = label_array(opts.label_halo_colors,
    "label_halo_colors", util.check_color)
  local label_halo_widths = label_array(opts.label_halo_widths,
    "label_halo_widths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local label_halo_alphas = label_array(opts.label_halo_alphas,
    "label_halo_alphas", util.check_alpha)
  local label_backgroundcolors = label_array(opts.label_backgroundcolors,
    "label_backgroundcolors", util.check_color)
  local label_backgroundalphas = label_array(opts.label_backgroundalphas,
    "label_backgroundalphas", util.check_alpha)
  local label_backgroundpads = label_array(opts.label_backgroundpads,
    "label_backgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local label_backgroundcorners = label_array(opts.label_backgroundcorners,
    "label_backgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local label_backgroundedgecolors = label_array(
    opts.label_backgroundedgecolors, "label_backgroundedgecolors",
    util.check_color)
  local label_backgroundedgewidths = label_array(
    opts.label_backgroundedgewidths, "label_backgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local label_backgroundedgealphas = label_array(
    opts.label_backgroundedgealphas, "label_backgroundedgealphas",
    util.check_alpha)
  local label_backgroundlinestyles = label_array(
    opts.label_backgroundlinestyles, "label_backgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local label_backgroundlinejoins = label_array(
    opts.label_backgroundlinejoins, "label_backgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local label_backgroundlinecaps = label_array(
    opts.label_backgroundlinecaps, "label_backgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local state = ensure_polar_state(self)
  state.contours[#state.contours + 1] = {
    kind = "contour",
    rows = rows,
    cols = cols,
    levels = level_data,
    vmin = minimum,
    vmax = maximum,
    rmin = rmin,
    rmax = rmax,
    theta_min = theta_min,
    theta_max = theta_max,
    labels = opts.labels == true,
    label_fontsize = label_fontsize,
    label_color = label_color,
    label_format = label_format,
    label_weight = label_weight,
    label_fontstyle = label_fontstyle,
    label_halo_color = label_halo_color,
    labelalpha = labelalpha,
    label_halo_width = label_halo_width,
    label_halo_alpha = label_halo_alpha,
    label_backgroundcolor = label_backgroundcolor,
    label_backgroundalpha = label_backgroundalpha,
    label_backgroundpad = label_backgroundpad,
    label_backgroundcorner = label_backgroundcorner,
    label_backgroundedgecolor = label_backgroundedgecolor,
    label_backgroundedgewidth = label_backgroundedgewidth,
    label_backgroundcolors = label_backgroundcolors,
    label_backgroundalphas = label_backgroundalphas,
    label_backgroundpads = label_backgroundpads,
    label_backgroundcorners = label_backgroundcorners,
    label_backgroundedgecolors = label_backgroundedgecolors,
    label_backgroundedgewidths = label_backgroundedgewidths,
    label_backgroundedgealpha = label_backgroundedgealpha,
    label_backgroundlinestyle = label_backgroundlinestyle,
    label_backgroundlinejoin = label_backgroundlinejoin,
    label_backgroundlinecap = label_backgroundlinecap,
    label_backgroundedgealphas = label_backgroundedgealphas,
    label_backgroundlinestyles = label_backgroundlinestyles,
    label_backgroundlinejoins = label_backgroundlinejoins,
    label_backgroundlinecaps = label_backgroundlinecaps,
    label_colors = label_colors,
    labelalphas = label_alphas,
    label_halo_colors = label_halo_colors,
    label_halo_widths = label_halo_widths,
    label_halo_alphas = label_halo_alphas,
    style = {
      color = color,
      label = opts.label,
      linewidth = linewidth,
      linestyle = linestyle,
      linecap = linecap,
      linejoin = linejoin,
      linecaps = linecaps,
      linejoins = linejoins,
      alpha = alpha,
    },
  }
  return self
end

-- Matplotlib-style alias: a heatmap is the natural pcolormesh projection for
-- a polar axes because every cell is already a (theta, r) quad.
function Figure:polar_pcolormesh(values, opts)
  return self:polar_heatmap(values, opts)
end

-- Add text at a data (theta, r) position.  `xytext` optionally moves the text
-- to another polar coordinate and draws a leader arrow back to the target;
-- degrees/theta_unit apply to both angles.
function Figure:polar_annotate(text, theta, r, opts)
  util.check_string(text, "polar annotate text", true)
  if r == nil then
    fail("polar annotate requires text, theta, and r")
  end
  opts = util.check_options(opts, POLAR_ANNOTATE_OPTIONS, "polar annotate")
  local target_theta = checked_theta_scalar(theta, opts, "polar annotate theta")
  local target_r = util.check_number(r, "polar annotate r")

  local xytext = checked_xytext(opts.xytext)
  if xytext ~= nil then
    local text_theta = util.check_number(xytext[1],
      "polar annotate xytext theta")
    local text_r = util.check_number(xytext[2], "polar annotate xytext r")
    if checked_theta_unit(opts, "polar annotate") == "degrees" then
      text_theta = text_theta * math.pi / 180
    end
    xytext = { text_theta, text_r }
  end

  local color = DEFAULT_ANNOTATION_COLOR
  if opts.color ~= nil then
    color = util.check_color(opts.color, "polar annotate color")
  end
  local fontsize = DEFAULT_ANNOTATION_FONTSIZE
  if opts.fontsize ~= nil then
    fontsize = util.check_number(opts.fontsize, "polar annotate fontsize", 0.1)
  end
  local fontweight = "normal"
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      fail("polar annotate fontweight must be 'normal' or 'bold'")
    end
    fontweight = opts.fontweight
  end
  local fontstyle = opts.fontstyle or "normal"
  if fontstyle ~= "normal" and fontstyle ~= "italic" then
    fail("polar annotate fontstyle must be 'normal' or 'italic'")
  end
  local textalpha = 1
  if opts.textalpha ~= nil then
    textalpha = util.check_alpha(opts.textalpha, "polar annotate textalpha")
  end
  local align = opts.align or "left"
  if type(align) ~= "string" or not ANNOTATION_ALIGNS[align] then
    fail("polar annotate align must be one of left, center, or right")
  end

  local state = ensure_polar_state(self)
  state.annotations[#state.annotations + 1] = {
    text = text,
    theta = target_theta,
    r = target_r,
    xytext = xytext,
    color = color,
    fontsize = fontsize,
    fontweight = fontweight,
    align = align,
    rotation = checked_annotation_rotation(opts, "polar annotate"),
    fontstyle = fontstyle,
    textalpha = textalpha,
    halocolor = halocolor,
    halowidth = halowidth,
    haloalpha = haloalpha,
    arrow = checked_arrow(opts.arrow, color),
    background = checked_annotation_background(opts, "polar annotate"),
  }
  return self
end

-- Configure polar orientation, radial limits, and explicit angular/radial
-- grids.  Theta grid values are in degrees of the data theta coordinate;
-- theta_zero accepts E/N/W/S or a display offset in radians.
function Figure:polar_config(opts)
  if self._pie ~= nil then
    fail("cannot combine pie and polar plots in one figure")
  end
  if #self._series > 0 then
    fail("cannot mix cartesian and polar series in one figure; create a separate figure")
  end
  if #self._annotations > 0 then
    fail("cannot mix cartesian annotations and polar axes in one figure; create a separate figure")
  end
  polar.configure(self, opts)
  return self
end

function Figure:scatter(x, y, opts)
  opts = util.check_options(opts, SCATTER_OPTIONS, "scatter")
  if opts.markeredgecolor ~= nil then opts.edgecolor = opts.markeredgecolor end
  if opts.markeredgecolors ~= nil then opts.edgecolors = opts.markeredgecolors end
  if opts.markeredgewidths ~= nil then opts.linewidths = opts.markeredgewidths
  elseif opts.edgewidths ~= nil then opts.linewidths = opts.edgewidths end
  if opts.markeredgewidth ~= nil then opts.linewidth = opts.markeredgewidth
  elseif opts.edgewidth ~= nil then opts.linewidth = opts.edgewidth end
  if opts.markerfacecolors ~= nil then opts.colors = opts.markerfacecolors end
  if opts.markerfacecolor ~= nil then opts.color = opts.markerfacecolor end
  local xv = data.sequence(x, "scatter x")
  local yv = data.sequence(y, "scatter y")
  if #xv ~= #yv then
    fail(string.format("scatter x and y must have the same length (%d ~= %d)", #xv, #yv))
  end

  local radius = 4
  local radii
  if opts.markersizes ~= nil or opts.sizes ~= nil then
    local size_list = opts.markersizes
    local size_name = "scatter markersizes"
    if size_list == nil then
      size_list = opts.sizes
      size_name = "scatter sizes"
    end
    if type(size_list) ~= "table" or #size_list ~= #xv then
      fail(size_name .. " must match the number of points")
    end
    radii = {}
    for i = 1, #xv do
      radii[i] = util.check_number(size_list[i],
        size_name .. "[" .. i .. "]", 0.1)
    end
    radius = radii[1]
  else
    local radius_arg = opts.size
    if radius_arg == nil then
      radius_arg = opts.markersize
    end
    if radius_arg == nil then
      radius_arg = opts.s
    end
    if type(radius_arg) == "table" then
      if #radius_arg ~= #xv then
        fail("scatter size array must match the number of points")
      end
      radii = {}
      for i = 1, #radius_arg do
        radii[i] = util.check_number(radius_arg[i], "scatter size", 0.1)
      end
      radius = radii[1] or radius
    elseif radius_arg ~= nil then
      radius = util.check_number(radius_arg, "scatter size", 0.1)
    end
  end

  local markerangles
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= #xv then
      fail("scatter markerangles must match the number of points")
    end
    markerangles = {}
    for index = 1, #xv do
      markerangles[index] = util.check_number(opts.markerangles[index],
        "scatter markerangles[" .. index .. "]")
    end
  elseif opts.markerangle ~= nil then
    if type(opts.markerangle) == "table" then
      if #opts.markerangle ~= #xv then
        fail("scatter markerangle array must match the number of points")
      end
      markerangles = {}
      for index = 1, #opts.markerangle do
        markerangles[index] = util.check_number(opts.markerangle[index],
          "scatter markerangle[" .. index .. "]")
      end
    else
      local angle = util.check_number(opts.markerangle, "scatter markerangle")
      markerangles = {}
      for index = 1, #xv do markerangles[index] = angle end
    end
  end
  local point_linewidths
  local linewidth = 1
  if opts.linewidths ~= nil then
    if type(opts.linewidths) ~= "table" or #opts.linewidths ~= #xv then
      fail("scatter linewidths must match the number of points")
    end
    point_linewidths = {}
    for index = 1, #xv do
      point_linewidths[index] = util.check_number(opts.linewidths[index],
        "scatter linewidths[" .. index .. "]", 0)
    end
    linewidth = point_linewidths[1] or 1
  elseif type(opts.linewidth) == "table" then
    if #opts.linewidth ~= #xv then
      fail("scatter linewidth array must match the number of points")
    end
    point_linewidths = {}
    for index = 1, #opts.linewidth do
      point_linewidths[index] = util.check_number(opts.linewidth[index],
        "scatter linewidth[" .. index .. "]", 0)
    end
    linewidth = point_linewidths[1] or 1
  elseif opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "scatter linewidth", 0)
  end

  local point_colors
  local style_opts = opts
  local color_values, color_vmin, color_vmax
  local colorbar, colorbar_label, colorbar_ticks, colorbar_tick_values
  local c_option = opts.vmin ~= nil or opts.vmax ~= nil or
    opts.colorbar ~= nil or opts.colorbar_label ~= nil or
    opts.colorbar_ticks ~= nil or opts.colorbar_tick_values ~= nil

  if opts.colors ~= nil then
    if opts.c ~= nil then
      fail("scatter colors and c cannot both be set")
    end
    if type(opts.colors) ~= "table" or #opts.colors ~= #xv then
      fail("scatter colors must match the number of points")
    end
    point_colors = {}
    for index = 1, #xv do
      point_colors[index] = util.check_color(opts.colors[index],
        "scatter colors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  elseif opts.c ~= nil then
    if opts.color ~= nil then
      fail("scatter color and c cannot both be set")
    end
    if type(opts.c) ~= "table" then
      fail("scatter c must be a table of numeric values")
    end
    if #opts.c ~= #xv then
      fail("scatter c must match the number of points")
    end
    color_values = {}
    local minimum, maximum
    for i = 1, #opts.c do
      local value = util.check_number(opts.c[i],
        "scatter c[" .. i .. "]")
      color_values[i] = value
      if minimum == nil or value < minimum then minimum = value end
      if maximum == nil or value > maximum then maximum = value end
    end
    color_vmin, color_vmax = checked_value_range(opts, minimum, maximum,
      "scatter")
    colorbar, colorbar_label, colorbar_ticks, colorbar_tick_values =
      checked_colorbar_options(opts, "scatter", true)
    point_colors = {}
    for i = 1, #color_values do
      point_colors[i] = colors.heat(color_values[i], color_vmin, color_vmax)
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
    style_opts.c = nil
  elseif c_option then
    fail("scatter vmin, vmax, and colorbar options require c")
  elseif type(opts.color) == "table" then
    if #opts.color ~= #xv then
      fail("scatter color array must match the number of points")
    end
    point_colors = {}
    for i = 1, #opts.color do
      point_colors[i] = util.check_color(opts.color[i], "scatter color")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.color = point_colors[1]
  end
  local point_edgecolors
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= #xv then
      fail("scatter edgecolors must match the number of points")
    end
    point_edgecolors = {}
    for index = 1, #xv do
      point_edgecolors[index] = util.check_color(opts.edgecolors[index],
        "scatter edgecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.edgecolor = point_edgecolors[1]
  elseif type(opts.edgecolor) == "table" then
    if #opts.edgecolor ~= #xv then
      fail("scatter edgecolor array must match the number of points")
    end
    point_edgecolors = {}
    for index = 1, #opts.edgecolor do
      point_edgecolors[index] = util.check_color(opts.edgecolor[index],
        "scatter edgecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.edgecolor = point_edgecolors[1]
  end
  local point_alphas
  local alpha_arg = opts.alpha
  if opts.alphas ~= nil then alpha_arg = opts.alphas end
  if type(alpha_arg) == "table" then
    if #alpha_arg ~= #xv then
      fail("scatter alpha array must match the number of points")
    end
    point_alphas = {}
    for index = 1, #xv do
      point_alphas[index] = util.check_alpha(alpha_arg[index],
        "scatter alpha[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.alpha = 1
  end
  local edgealpha
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "scatter edgealpha")
  end
  local edgealphas
  if opts.edgealphas ~= nil then
    if type(opts.edgealphas) ~= "table" or #opts.edgealphas ~= #xv then
      fail("scatter edgealphas must match the number of points")
    end
    edgealphas = {}
    for index = 1, #xv do
      edgealphas[index] = util.check_alpha(opts.edgealphas[index],
        "scatter edgealphas[" .. index .. "]")
    end
  end
  local fillalpha
  if opts.fillalpha ~= nil then
    fillalpha = util.check_alpha(opts.fillalpha, "scatter fillalpha")
  end
  local fillalphas
  if opts.fillalphas ~= nil then
    if type(opts.fillalphas) ~= "table" or #opts.fillalphas ~= #xv then
      fail("scatter fillalphas must match the number of points")
    end
    fillalphas = {}
    for index = 1, #xv do
      fillalphas[index] = util.check_alpha(opts.fillalphas[index],
        "scatter fillalphas[" .. index .. "]")
    end
  end
  local edgejoin
  if opts.edgejoin ~= nil then
    edgejoin = checked_marker_join(opts.edgejoin, "scatter", "edgejoin")
  end
  local edgejoins = checked_marker_joins(opts.edgejoins, #xv, "scatter",
    "edgejoins")
  local edgecap
  if opts.edgecap ~= nil then
    if opts.edgecap ~= "round" and opts.edgecap ~= "butt" and
        opts.edgecap ~= "square" then
      fail("scatter edgecap must be round, butt, or square")
    end
    edgecap = opts.edgecap
  end
  local edgecaps
  if opts.edgecaps ~= nil then
    if type(opts.edgecaps) ~= "table" or #opts.edgecaps ~= #xv then
      fail("scatter edgecaps must match the number of points")
    end
    edgecaps = {}
    for index = 1, #opts.edgecaps do
      local value = opts.edgecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("scatter edgecaps[" .. index .. "] must be round, butt, or square")
      end
      edgecaps[index] = value
    end
  end
  local edgelinestyle
  if opts.edgelinestyle ~= nil then
    edgelinestyle = checked_marker_linestyle(opts.edgelinestyle, "scatter",
      "edgelinestyle")
  end
  local edgelinestyles = checked_marker_linestyles(opts.edgelinestyles, #xv,
    "scatter", "edgelinestyles")
  local style = checked_style(self, style_opts, "scatter")
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("scatter hatch must be /, \\, |, -, +, x, ., or o")
    end
    style.hatch = opts.hatch
  end
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= #xv then
      fail("scatter hatches must match the number of points")
    end
    style.hatches = {}
    for index = 1, #xv do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("scatter hatches must be /, \\, |, -, +, x, ., or o")
      end
      style.hatches[index] = value
    end
  end
  local marker_list, marker
  if opts.markers ~= nil then
    marker_list, marker = checked_markers(opts.markers, #xv, "scatter")
  else
    marker_list, marker = checked_markers(opts.marker, #xv, "scatter")
  end
  style.marker = marker
  style.markers = marker_list
  style.radius = radius
  style.radii = radii
  style.colors = point_colors
  style.edgecolors = point_edgecolors
  style.edgejoin = edgejoin
  style.edgejoins = edgejoins
  style.edgecap = edgecap
  style.edgecaps = edgecaps
  style.edgelinestyle = edgelinestyle
  style.edgelinestyles = edgelinestyles
  style.alphas = point_alphas
  style.edgealpha = edgealpha
  style.edgealphas = edgealphas
  style.fillalpha = fillalpha
  style.fillalphas = fillalphas
  style.linewidth = linewidth
  style.linewidths = point_linewidths
  style.markerangles = markerangles

  if colorbar then self._colorbar = true end
  self._series[#self._series + 1] = {
    kind = "scatter",
    x = xv,
    y = yv,
    style = style,
    color_values = color_values,
    vmin = color_vmin,
    vmax = color_vmax,
    colorbar = colorbar,
    colorbar_label = colorbar_label,
    colorbar_ticks = colorbar_ticks,
    colorbar_tick_values = colorbar_tick_values,
  }
  return self
end

local EVENT_OPTIONS = {
  color = true, colors = true, eventcolors = true,
  label = true, labels = true,
  linewidth = true,
  linewidths = true, linestyle = true, linestyles = true,
  alpha = true, alphas = true,
  orientation = true, lineoffsets = true, linelengths = true,
  eventlengths = true, eventoffsets = true, eventlinewidths = true,
  eventlinestyles = true, eventalphas = true, capstyle = true,
  capstyles = true,
  eventcapstyles = true,
}

-- Normalize one eventplot layout value into one entry per event row. A scalar
-- is repeated for every row; a table must already have one entry per row.
local function event_layout(value, count, name, default, minimum)
  local result = {}
  if value == nil then
    for index = 1, count do result[index] = default(index) end
  elseif type(value) == "number" then
    local checked = util.check_number(value, "eventplot " .. name, minimum)
    for index = 1, count do result[index] = checked end
  elseif type(value) == "table" then
    if #value ~= count then
      fail(string.format("eventplot %s must have one entry per row (%d ~= %d)",
        name, #value, count))
    end
    for index = 1, count do
      result[index] = util.check_number(value[index],
        string.format("eventplot %s[%d]", name, index), minimum)
    end
  else
    fail("eventplot " .. name .. " must be a number or a table")
  end
  return result
end

function Figure:eventplot(positions, opts)
  opts = util.check_options(opts, EVENT_OPTIONS, "eventplot")
  local rows = {}
  if type(positions) ~= "table" then
    fail("eventplot positions must be a table")
  end
  if #positions > 0 and (type(positions[1]) == "table" or
      data.is_tensor_like(positions[1])) then
    for i = 1, #positions do
      rows[i] = data.sequence(positions[i], "eventplot row")
    end
  else
    rows[1] = data.sequence(positions, "eventplot positions")
  end
  local orientation = opts.orientation or "vertical"
  if orientation ~= "vertical" and orientation ~= "horizontal" then
    fail("eventplot orientation must be 'vertical' or 'horizontal'")
  end
  local lineoffsets = event_layout(opts.lineoffsets, #rows, "lineoffsets",
    function(index) return index end)
  local linelengths = event_layout(opts.linelengths, #rows, "linelengths",
    function() return 0.8 end, 0.000001)
  local row_labels = nil
  if opts.labels ~= nil then
    row_labels = data.labels(opts.labels, "eventplot labels")
    if #row_labels ~= #rows then
      fail("eventplot labels must have one entry per row")
    end
  end
  local row_colors = nil
  if opts.colors ~= nil then
    if opts.color ~= nil then
      fail("eventplot colors and color cannot both be set")
    end
    if type(opts.colors) ~= "table" or #opts.colors ~= #rows then
      fail("eventplot colors must have one entry per row")
    end
    row_colors = {}
    for index = 1, #rows do
      row_colors[index] = util.check_color(opts.colors[index],
        "eventplot colors[" .. index .. "]")
    end
  end
  local total_events = 0
  for index = 1, #rows do total_events = total_events + #rows[index] end
  local function event_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= total_events then
      fail("eventplot " .. name .. " must have one entry per event")
    end
    local out = {}
    for index = 1, total_events do
      out[index] = checker(value[index],
        "eventplot " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local event_colors = nil
  if opts.eventcolors ~= nil then
    if type(opts.eventcolors) ~= "table" or
        #opts.eventcolors ~= total_events then
      fail("eventplot eventcolors must have one entry per event")
    end
    event_colors = {}
    for index = 1, total_events do
      event_colors[index] = util.check_color(opts.eventcolors[index],
        "eventplot eventcolors[" .. index .. "]")
    end
  end
  local event_lengths = event_array(opts.eventlengths, "eventlengths",
    function(value, name) return util.check_number(value, name, 0.000001) end)
  local event_offsets = event_array(opts.eventoffsets, "eventoffsets",
    function(value, name) return util.check_number(value, name) end)
  local event_widths = event_array(opts.eventlinewidths, "eventlinewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local event_styles = event_array(opts.eventlinestyles, "eventlinestyles",
    function(value, name)
      if not LINESTYLES[value] then
        fail(name .. " must be solid, dashed, dotted, or none")
      end
      return value
    end)
  local event_alphas = event_array(opts.eventalphas, "eventalphas",
    function(value, name) return util.check_alpha(value, name) end)
  local event_capstyles = event_array(opts.eventcapstyles,
    "eventcapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local row_linewidths
  local row_alphas
  local alpha_value = 1
  local alpha_arg = opts.alpha
  if opts.alphas ~= nil then alpha_arg = opts.alphas end
  if type(alpha_arg) == "table" then
    if #alpha_arg ~= #rows then
      fail("eventplot alpha array must have one entry per row")
    end
    row_alphas = {}
    for index = 1, #rows do
      row_alphas[index] = util.check_alpha(alpha_arg[index],
        "eventplot alpha[" .. index .. "]")
    end
    alpha_value = row_alphas[1]
  elseif alpha_arg ~= nil then
    alpha_value = util.check_alpha(alpha_arg, "eventplot alpha")
  end
  local linewidth = opts.linewidth
  if opts.linewidths ~= nil then linewidth = opts.linewidths end
  if type(linewidth) == "table" then
    if #linewidth ~= #rows then
      fail("eventplot linewidth array must have one entry per row")
    end
    row_linewidths = {}
    for index = 1, #linewidth do
      row_linewidths[index] = util.check_number(linewidth[index],
        "eventplot linewidth[" .. index .. "]", 0)
    end
    linewidth = row_linewidths[1]
  elseif linewidth == nil then
    linewidth = 2
  else
    linewidth = util.check_number(linewidth, "eventplot linewidth", 0)
  end
  local row_linestyles
  local linestyle = opts.linestyle or "solid"
  if opts.linestyles ~= nil then linestyle = opts.linestyles end
  if type(linestyle) == "table" then
    if #linestyle ~= #rows then
      fail("eventplot linestyle array must have one entry per row")
    end
    row_linestyles = {}
    for index = 1, #rows do
      local value = linestyle[index]
      if type(value) ~= "string" or not LINESTYLES[value] then
        fail("eventplot linestyle must be one of solid, dashed, dotted, or none")
      end
      row_linestyles[index] = value
    end
    linestyle = row_linestyles[1]
  elseif type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("eventplot linestyle must be one of solid, dashed, dotted, or none")
  end
  local style_opts = opts
  if type(alpha_arg) == "table" or type(linestyle) == "table" or
      opts.linestyles ~= nil then
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    if type(alpha_arg) == "table" then style_opts.alpha = alpha_value end
    if opts.linestyles ~= nil then style_opts.linestyle = linestyle end
  end
  local row_capstyles
  local capstyle = opts.capstyle or "butt"
  if opts.capstyles ~= nil then capstyle = opts.capstyles end
  if type(capstyle) == "table" then
    if #capstyle ~= #rows then
      fail("eventplot capstyle array must have one entry per row")
    end
    row_capstyles = {}
    for index = 1, #capstyle do
      local value = capstyle[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("eventplot capstyle[" .. index .. "] must be round, butt, or square")
      end
      row_capstyles[index] = value
    end
    capstyle = row_capstyles[1]
  elseif capstyle ~= "round" and capstyle ~= "butt" and capstyle ~= "square" then
    fail("eventplot capstyle must be round, butt, or square")
  end
  local style = checked_style(self, style_opts, "eventplot")
  style.capstyle = capstyle
  style.capstyles = row_capstyles
  style.linewidth = linewidth
  style.linewidths = row_linewidths
  style.alpha = alpha_value
  style.alphas = row_alphas
  style.linestyle = linestyle
  style.linestyles = row_linestyles
  if row_colors ~= nil then style.color = row_colors[1] end
  self._series[#self._series + 1] = {
    kind = "eventplot", rows = rows, orientation = orientation,
    lineoffsets = lineoffsets, linelengths = linelengths,
    colors = row_colors, eventcolors = event_colors,
    eventlengths = event_lengths, eventoffsets = event_offsets,
    eventlinewidths = event_widths, eventlinestyles = event_styles,
    eventalphas = event_alphas, eventcapstyles = event_capstyles,
    labels = row_labels, style = style,
  }
  if row_labels ~= nil then
    local ticks = {}
    for index = 1, #rows do
      ticks[index] = { position = lineoffsets[index], label = row_labels[index] }
    end
    self._category_ticks = ticks
    self._category_axis = orientation == "horizontal" and "x" or "y"
  end
  return self
end

function Figure:ecdf(values, opts)
  opts = util.check_options(opts, ECDF_OPTIONS, "ecdf")
  local sorted = data.sequence(values, "ecdf values")
  table.sort(sorted)
  local count = #sorted
  if count == 0 then fail("ecdf requires at least one value") end
  local complementary = opts.complementary == true
  if opts.complementary ~= nil then
    util.check_boolean(opts.complementary, "ecdf complementary")
  end
  local xs, ys = {}, {}
  for i = 1, count do
    xs[i] = sorted[i]
    ys[i] = complementary and (count - i + 1) / count or i / count
  end
  local style = checked_style(self, opts, "ecdf")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("ecdf markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= count then
      fail("ecdf markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, count do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("ecdf markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  style.linewidth = opts.linewidth or 2
  if opts.linecap ~= nil then
    if opts.linecap ~= "round" and opts.linecap ~= "butt" and
        opts.linecap ~= "square" then
      fail("ecdf linecap must be round, butt, or square")
    end
    style.linecap = opts.linecap
  end
  if opts.linejoin ~= nil then
    if opts.linejoin ~= "miter" and opts.linejoin ~= "round" and
        opts.linejoin ~= "bevel" then
      fail("ecdf linejoin must be miter, round, or bevel")
    end
    style.linejoin = opts.linejoin
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "ecdf linealpha")
  end
  style.marker = checked_marker(opts.marker, "ecdf")
  style.markersize = 4
  if type(opts.markersize) == "table" then
    if #opts.markersize ~= count then
      fail("ecdf markersize must match the number of points")
    end
    style.markersizes = {}
    for index = 1, count do
      style.markersizes[index] = util.check_number(opts.markersize[index],
        "ecdf markersize[" .. index .. "]", 0.1)
    end
    style.markersize = style.markersizes[1]
  elseif opts.markersize ~= nil then
    style.markersize = util.check_number(opts.markersize,
      "ecdf markersize", 0.1)
  end
  if opts.markers ~= nil then
    local ecdf_markers, ecdf_marker = checked_markers(opts.markers, count,
      "ecdf")
    style.markers = ecdf_markers
    style.marker = ecdf_marker
  end
  if opts.markersizes ~= nil then
    if type(opts.markersizes) ~= "table" or #opts.markersizes ~= count then
      fail("ecdf markersizes must match the number of points")
    end
    style.markersizes = {}
    for index = 1, count do
      style.markersizes[index] = util.check_number(opts.markersizes[index],
        "ecdf markersizes[" .. index .. "]", 0.1)
    end
  end
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= count then
      fail("ecdf markerfacecolors must match the number of points")
    end
    style.markerfacecolors = {}
    for index = 1, count do
      style.markerfacecolors[index] = util.check_color(
        opts.markerfacecolors[index],
        "ecdf markerfacecolors[" .. index .. "]")
    end
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= count then
      fail("ecdf markerfacecolor must match the number of points")
    end
    style.markerfacecolors = {}
    for index = 1, count do
      style.markerfacecolors[index] = util.check_color(
        opts.markerfacecolor[index],
        "ecdf markerfacecolor[" .. index .. "]")
    end
    style.markerfacecolor = style.markerfacecolors[1]
  elseif opts.markerfacecolor ~= nil then
    style.markerfacecolor = util.check_color(opts.markerfacecolor,
      "ecdf markerfacecolor")
  end
  if type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= count then
      fail("ecdf markeredgecolor must match the number of points")
    end
    style.markeredgecolors = {}
    for index = 1, count do
      style.markeredgecolors[index] = util.check_color(
        opts.markeredgecolor[index],
        "ecdf markeredgecolor[" .. index .. "]")
    end
    style.markeredgecolor = style.markeredgecolors[1]
  elseif opts.markeredgecolor ~= nil then
    style.markeredgecolor = util.check_color(opts.markeredgecolor,
      "ecdf markeredgecolor")
  end
  if type(opts.markeredgewidth) == "table" then
    if #opts.markeredgewidth ~= count then
      fail("ecdf markeredgewidth must match the number of points")
    end
    style.markeredgewidths = {}
    for index = 1, count do
      style.markeredgewidths[index] = util.check_number(
        opts.markeredgewidth[index],
        "ecdf markeredgewidth[" .. index .. "]", 0)
    end
    style.markeredgewidth = style.markeredgewidths[1]
  elseif opts.markeredgewidth ~= nil then
    style.markeredgewidth = util.check_number(opts.markeredgewidth,
      "ecdf markeredgewidth", 0)
  end
  local markeredgejoin
  if opts.markeredgejoin ~= nil then
    markeredgejoin = checked_marker_join(opts.markeredgejoin, "ecdf",
      "markeredgejoin")
  end
  if opts.markeredgecolors ~= nil then
    if type(opts.markeredgecolors) ~= "table" or
        #opts.markeredgecolors ~= count then
      fail("ecdf markeredgecolors must match the number of points")
    end
    style.markeredgecolors = {}
    for index = 1, count do
      style.markeredgecolors[index] = util.check_color(
        opts.markeredgecolors[index],
        "ecdf markeredgecolors[" .. index .. "]")
    end
  end
  if opts.markeredgewidths ~= nil then
    if type(opts.markeredgewidths) ~= "table" or
        #opts.markeredgewidths ~= count then
      fail("ecdf markeredgewidths must match the number of points")
    end
    style.markeredgewidths = {}
    for index = 1, count do
      style.markeredgewidths[index] = util.check_number(
        opts.markeredgewidths[index],
        "ecdf markeredgewidths[" .. index .. "]", 0)
    end
  end
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= count then
      fail("ecdf markerangles must match the number of points")
    end
    style.markerangles = {}
    for index = 1, count do
      style.markerangles[index] = util.check_number(opts.markerangles[index],
        "ecdf markerangles[" .. index .. "]")
    end
  elseif opts.markerangle ~= nil then
    style.markerangle = util.check_number(opts.markerangle, "ecdf markerangle")
  end
  if opts.markeredgealpha ~= nil then
    style.markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "ecdf markeredgealpha")
  end
  if opts.markeredgealphas ~= nil then
    if type(opts.markeredgealphas) ~= "table" or
        #opts.markeredgealphas ~= count then
      fail("ecdf markeredgealphas must match the number of points")
    end
    style.markeredgealphas = {}
    for index = 1, count do
      style.markeredgealphas[index] = util.check_alpha(
        opts.markeredgealphas[index],
        "ecdf markeredgealphas[" .. index .. "]")
    end
  end
  if opts.markerfillalpha ~= nil then
    style.markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "ecdf markerfillalpha")
  end
  if opts.markerfillalphas ~= nil then
    if type(opts.markerfillalphas) ~= "table" or
        #opts.markerfillalphas ~= count then
      fail("ecdf markerfillalphas must match the number of points")
    end
    style.markerfillalphas = {}
    for index = 1, count do
      style.markerfillalphas[index] = util.check_alpha(
        opts.markerfillalphas[index],
        "ecdf markerfillalphas[" .. index .. "]")
    end
  end
  local markeredgejoins = checked_marker_joins(opts.markeredgejoins, count,
    "ecdf", "markeredgejoins")
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "ecdf",
      "markeredgecap")
  end
  local markeredgecaps = checked_marker_caps(opts.markeredgecaps, count,
    "ecdf", "markeredgecaps")
  local markeredgelinestyles = checked_marker_linestyles(
    opts.markeredgelinestyles, count, "ecdf", "markeredgelinestyles")
  local ecdf_marker_opts = opts
  if type(opts.markerfacecolor) == "table" or
      type(opts.markeredgecolor) == "table" or
      type(opts.markeredgewidth) == "table" then
    ecdf_marker_opts = {}
    for key, value in pairs(opts) do ecdf_marker_opts[key] = value end
    if type(opts.markerfacecolor) == "table" then
      ecdf_marker_opts.markerfacecolor = style.markerfacecolor
    end
    if type(opts.markeredgecolor) == "table" then
      ecdf_marker_opts.markeredgecolor = style.markeredgecolor
    end
    if type(opts.markeredgewidth) == "table" then
      ecdf_marker_opts.markeredgewidth = style.markeredgewidth
    end
  end
  checked_marker_style(ecdf_marker_opts, "ecdf", style)
  style.markeredgejoin = markeredgejoin
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyles = markeredgelinestyles
  self._series[#self._series + 1] = {
    kind = "step", x = xs, y = ys, where = "post",
    ecdf = true, complementary = complementary, style = style,
  }
  return self
end

function Figure:hist(values, opts)
  opts = util.check_options(opts, HIST_OPTIONS, "hist")
  local values_v = data.sequence(values, "hist values")

  local bins = 10
  local explicit_edges
  if opts.bins ~= nil then
    if type(opts.bins) == "table" then
      if #opts.bins < 2 then
        fail("hist bins must be a count or at least two explicit edges")
      end
      explicit_edges = {}
      for index = 1, #opts.bins do
        explicit_edges[index] = util.check_number(opts.bins[index],
          "hist bins[" .. index .. "]")
        if index > 1 and explicit_edges[index] <= explicit_edges[index - 1] then
          fail("hist bin edges must be strictly increasing")
        end
      end
      bins = #explicit_edges - 1
    else
      bins = util.check_integer(opts.bins, "hist bins", 1, 1000)
    end
  end

  local lo, hi
  if explicit_edges ~= nil then
    if opts.range ~= nil then
      fail("hist range cannot be combined with explicit bin edges")
    end
    lo, hi = explicit_edges[1], explicit_edges[#explicit_edges]
  elseif opts.range ~= nil then
    local range = opts.range
    if type(range) ~= "table" or #range ~= 2 then
      fail("hist range must be a {min, max} table")
    end
    lo = util.check_number(range[1], "hist range min")
    hi = util.check_number(range[2], "hist range max")
    if lo >= hi then
      fail("hist range min must be less than range max")
    end
  else
    lo, hi = values_v[1], values_v[1]
    for i = 2, #values_v do
      if values_v[i] < lo then lo = values_v[i] end
      if values_v[i] > hi then hi = values_v[i] end
    end
    if lo == hi then
      local pad = math.abs(lo) * 0.5
      if pad == 0 then pad = 0.5 end
      lo, hi = lo - pad, hi + pad
    end
  end

  local density = opts.density == true
  local cumulative = opts.cumulative == true
  if opts.density ~= nil and type(opts.density) ~= "boolean" then
    fail("hist density must be a boolean")
  end
  if opts.cumulative ~= nil and type(opts.cumulative) ~= "boolean" then
    fail("hist cumulative must be a boolean")
  end
  local orientation = "vertical"
  if opts.orientation ~= nil then
    if opts.orientation ~= "vertical" and opts.orientation ~= "horizontal" then
      fail("hist orientation must be 'vertical' or 'horizontal'")
    end
    orientation = opts.orientation
  end
  local histtype = opts.histtype or "bar"
  if histtype ~= "bar" and histtype ~= "step" and histtype ~= "stepfilled" then
    fail("hist histtype must be 'bar', 'step', or 'stepfilled'")
  end
  local rwidth
  if opts.rwidth ~= nil then
    if histtype ~= "bar" then
      fail("hist rwidth requires histtype bar")
    end
    rwidth = util.check_number(opts.rwidth, "hist rwidth", 0, 1)
    if rwidth <= 0 then fail("hist rwidth must be positive") end
  end
  local rwidths
  if opts.rwidths ~= nil then
    if histtype ~= "bar" then
      fail("hist rwidths require histtype bar")
    end
    if type(opts.rwidths) ~= "table" or #opts.rwidths ~= bins then
      fail("hist rwidths must have one entry per bin")
    end
    rwidths = {}
    for index = 1, bins do
      local value = util.check_number(opts.rwidths[index],
        "hist rwidths[" .. index .. "]", 0, 1)
      if value <= 0 then fail("hist rwidths must be positive") end
      rwidths[index] = value
    end
    rwidth = rwidths[1]
  end
  local linewidths
  local linewidth = histtype == "step" and 1.5 or 1
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if histtype ~= "bar" then
      fail("hist linewidth arrays require histtype bar")
    end
    if #linewidth_arg ~= bins then
      fail("hist linewidth must have one value per bin")
    end
    linewidths = {}
    for index = 1, #linewidth_arg do
      linewidths[index] = util.check_number(linewidth_arg[index],
        "hist linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg, "hist linewidth", 0)
  end
  local hatch = opts.hatch
  if hatch ~= nil then
    if type(hatch) ~= "string" or not HATCH_TYPES[hatch] then
      fail("hist hatch must be /, \\, |, -, +, x, ., or o")
    end
    if histtype == "step" then
      fail("hist hatch requires bar or stepfilled histtype")
    end
  end
  local edgecolors = nil
  if opts.edgecolors ~= nil then
    if histtype ~= "bar" then
      fail("hist edgecolors require histtype bar")
    end
    if type(opts.edgecolors) ~= "table" or
        #opts.edgecolors ~= bins then
      fail("hist edgecolors must have one color per bin")
    end
    edgecolors = {}
    for index = 1, #opts.edgecolors do
      edgecolors[index] = util.check_color(opts.edgecolors[index],
        "hist edgecolors[" .. index .. "]")
    end
  end
  local edges = {}
  if explicit_edges ~= nil then
    for index = 1, #explicit_edges do edges[index] = explicit_edges[index] end
  else
    local bin_width = (hi - lo) / bins
    for i = 0, bins do edges[i + 1] = lo + i * bin_width end
  end
  local counts = {}
  for i = 1, bins do counts[i] = 0 end
  for i = 1, #values_v do
    local value = values_v[i]
    if value >= lo and value <= hi then
      local index = 1
      while index < bins and value >= edges[index + 1] do
        index = index + 1
      end
      counts[index] = counts[index] + 1
    end
  end

  if density then
    local total = 0
    for i = 1, bins do total = total + counts[i] end
    if total > 0 then
      for i = 1, bins do
        local width = edges[i + 1] - edges[i]
        counts[i] = counts[i] / (total * width)
      end
    end
  end
  if cumulative then
    for i = 2, bins do counts[i] = counts[i] + counts[i - 1] end
  end

  local hist_colors
  if opts.colors ~= nil then
    if histtype ~= "bar" then
      fail("hist colors require histtype bar")
    end
    if type(opts.colors) ~= "table" or #opts.colors ~= bins then
      fail("hist colors must have one color per bin")
    end
    hist_colors = {}
    for index = 1, #opts.colors do
      hist_colors[index] = util.check_color(opts.colors[index],
        "hist colors[" .. index .. "]")
    end
  end
  local hatches
  if opts.hatches ~= nil then
    if histtype ~= "bar" then
      fail("hist hatches require histtype bar")
    end
    if type(opts.hatches) ~= "table" or #opts.hatches ~= bins then
      fail("hist hatches must have one pattern per bin")
    end
    hatches = {}
    for index = 1, #opts.hatches do
      local value = opts.hatches[index]
      if value == "none" then value = false end
      if value ~= false and (type(value) ~= "string" or
          not HATCH_TYPES[value]) then
        fail("hist hatches must be /, \\, |, -, +, x, ., o, none, or false")
      end
      hatches[index] = value
    end
  end
  local linestyles
  if opts.linestyles ~= nil then
    if histtype ~= "bar" then
      fail("hist linestyles require histtype bar")
    end
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= bins then
      fail("hist linestyles must have one style per bin")
    end
    linestyles = {}
    for index = 1, #opts.linestyles do
      local value = opts.linestyles[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail("hist linestyles must be solid, dashed, or dotted")
      end
      linestyles[index] = value
    end
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("hist linestyle must be solid, dashed, or dotted")
  end
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "hist corner", 0)
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and
      linejoin ~= "bevel" then
    fail("hist linejoin must be miter, round, or bevel")
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and
      linecap ~= "square" then
    fail("hist linecap must be round, butt, or square")
  end
  local function hist_per_bin(value, name, checker)
    if value == nil then return nil end
    if histtype ~= "bar" then
      fail("hist " .. name .. " arrays require histtype bar")
    end
    if type(value) ~= "table" or #value ~= bins then
      fail("hist " .. name .. " must have one entry per bin")
    end
    local out = {}
    for index = 1, bins do
      out[index] = checker(value[index],
        "hist " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local corners = hist_per_bin(opts.corners, "corners",
    function(value, name) return util.check_number(value, name, 0) end)
  local linejoins = hist_per_bin(opts.linejoins, "linejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local linecaps = hist_per_bin(opts.linecaps, "linecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha, "hist linealpha")
  end
  local linealphas = hist_per_bin(opts.linealphas, "linealphas",
    util.check_alpha)
  local style_opts = opts
  local alphas
  local alpha_arg = opts.alpha
  if opts.alphas ~= nil then alpha_arg = opts.alphas end
  if type(alpha_arg) == "table" then
    if histtype ~= "bar" then
      fail("hist alpha arrays require histtype bar")
    end
    if #alpha_arg ~= bins then
      fail("hist alpha must have one value per bin")
    end
    alphas = {}
    for index = 1, bins do
      alphas[index] = util.check_alpha(alpha_arg[index],
        "hist alpha[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.alpha = alphas[1]
  end
  local edgealphas
  if opts.edgealphas ~= nil then
    if histtype ~= "bar" then
      fail("hist edgealphas require histtype bar")
    end
    if type(opts.edgealphas) ~= "table" or #opts.edgealphas ~= bins then
      fail("hist edgealphas must have one value per bin")
    end
    edgealphas = {}
    for index = 1, #opts.edgealphas do
      edgealphas[index] = util.check_alpha(opts.edgealphas[index],
        "hist edgealphas[" .. index .. "]")
    end
  end
  local edgealpha
  if opts.edgealpha ~= nil then
    if histtype ~= "bar" then
      fail("hist edgealpha requires histtype bar")
    end
    edgealpha = util.check_alpha(opts.edgealpha, "hist edgealpha")
  end
  local show_values = opts.show_values == true
  if opts.show_values ~= nil then
    util.check_boolean(opts.show_values, "hist show_values")
  end
  if show_values and histtype ~= "bar" then
    fail("hist show_values requires histtype bar")
  end
  local valuecolor = opts.valuecolor and
    util.check_color(opts.valuecolor, "hist valuecolor") or "#222222"
  local valuesize = 10
  if opts.valuesize ~= nil then
    valuesize = util.check_number(opts.valuesize, "hist valuesize", 0.1)
  end
  local valueweight = "normal"
  if opts.valueweight ~= nil then
    if opts.valueweight ~= "normal" and opts.valueweight ~= "bold" then
      fail("hist valueweight must be 'normal' or 'bold'")
    end
    valueweight = opts.valueweight
  end
  local valuecolors
  if opts.valuecolors ~= nil then
    if type(opts.valuecolors) ~= "table" or #opts.valuecolors ~= bins then
      fail("hist valuecolors must have one entry per bin")
    end
    valuecolors = {}
    for index = 1, bins do
      valuecolors[index] = util.check_color(opts.valuecolors[index],
        "hist valuecolors[" .. index .. "]")
    end
  end
  local valuesizes
  if opts.valuesizes ~= nil then
    if type(opts.valuesizes) ~= "table" or #opts.valuesizes ~= bins then
      fail("hist valuesizes must have one entry per bin")
    end
    valuesizes = {}
    for index = 1, bins do
      valuesizes[index] = util.check_number(opts.valuesizes[index],
        "hist valuesizes[" .. index .. "]", 0.1)
    end
  end
  local valueweights
  if opts.valueweights ~= nil then
    if type(opts.valueweights) ~= "table" or #opts.valueweights ~= bins then
      fail("hist valueweights must have one entry per bin")
    end
    valueweights = {}
    for index = 1, bins do
      local weight = opts.valueweights[index]
      if weight ~= "normal" and weight ~= "bold" then
        fail("hist valueweights must be 'normal' or 'bold'")
      end
      valueweights[index] = weight
    end
  end
  local valuealpha = 1
  if opts.valuealpha ~= nil then
    valuealpha = util.check_alpha(opts.valuealpha, "hist valuealpha")
  end
  local valuealphas
  if opts.valuealphas ~= nil then
    if type(opts.valuealphas) ~= "table" or #opts.valuealphas ~= bins then
      fail("hist valuealphas must have one entry per bin")
    end
    valuealphas = {}
    for index = 1, bins do
      valuealphas[index] = util.check_alpha(opts.valuealphas[index],
        "hist valuealphas[" .. index .. "]")
    end
    valuealpha = valuealphas[1]
  end
  local valueoffset = 4
  if opts.valueoffset ~= nil then
    valueoffset = util.check_number(opts.valueoffset, "hist valueoffset", 0)
  end
  local valueoffsets
  if opts.valueoffsets ~= nil then
    if type(opts.valueoffsets) ~= "table" or #opts.valueoffsets ~= bins then
      fail("hist valueoffsets must have one entry per bin")
    end
    valueoffsets = {}
    for index = 1, bins do
      valueoffsets[index] = util.check_number(opts.valueoffsets[index],
        "hist valueoffsets[" .. index .. "]", 0)
    end
    valueoffset = valueoffsets[1]
  end
  local valueformat = opts.valueformat
  if valueformat ~= nil then
    if type(valueformat) ~= "string" and type(valueformat) ~= "function" then
      fail("hist valueformat must be a format string or function")
    end
  end
  local valuerotation = 0
  if opts.valuerotation ~= nil then
    valuerotation = util.check_number(opts.valuerotation,
      "hist valuerotation")
  end
  local valuebackgroundcolor
  if opts.valuebackgroundcolor ~= nil then
    valuebackgroundcolor = util.check_color(opts.valuebackgroundcolor,
      "hist valuebackgroundcolor")
  end
  local valuebackgroundalpha = 0.85
  if opts.valuebackgroundalpha ~= nil then
    valuebackgroundalpha = util.check_alpha(opts.valuebackgroundalpha,
      "hist valuebackgroundalpha")
  end
  local valuebackgroundpad = 3
  if opts.valuebackgroundpad ~= nil then
    valuebackgroundpad = util.check_number(opts.valuebackgroundpad,
      "hist valuebackgroundpad", 0)
  end
  local valuebackgroundcorner = 3
  if opts.valuebackgroundcorner ~= nil then
    valuebackgroundcorner = util.check_number(opts.valuebackgroundcorner,
      "hist valuebackgroundcorner", 0)
  end
  local valuebackgroundedgecolor
  if opts.valuebackgroundedgecolor ~= nil then
    valuebackgroundedgecolor = util.check_color(
      opts.valuebackgroundedgecolor, "hist valuebackgroundedgecolor")
  end
  local valuebackgroundedgewidth = 1
  if opts.valuebackgroundedgewidth ~= nil then
    valuebackgroundedgewidth = util.check_number(
      opts.valuebackgroundedgewidth, "hist valuebackgroundedgewidth", 0)
  end
  local valuebackgroundlinestyle = opts.valuebackgroundlinestyle or "solid"
  if valuebackgroundlinestyle ~= "solid" and
      valuebackgroundlinestyle ~= "dashed" and
      valuebackgroundlinestyle ~= "dotted" then
    fail("hist valuebackgroundlinestyle must be solid, dashed, or dotted")
  end
  local valuebackgroundlinejoin = opts.valuebackgroundlinejoin or "miter"
  if valuebackgroundlinejoin ~= "miter" and
      valuebackgroundlinejoin ~= "round" and
      valuebackgroundlinejoin ~= "bevel" then
    fail("hist valuebackgroundlinejoin must be miter, round, or bevel")
  end
  local valuebackgroundlinecap = opts.valuebackgroundlinecap or "butt"
  if valuebackgroundlinecap ~= "round" and valuebackgroundlinecap ~= "butt" and
      valuebackgroundlinecap ~= "square" then
    fail("hist valuebackgroundlinecap must be round, butt, or square")
  end
  local valuebackgroundedgealpha = 1
  if opts.valuebackgroundedgealpha ~= nil then
    valuebackgroundedgealpha = util.check_alpha(
      opts.valuebackgroundedgealpha, "hist valuebackgroundedgealpha")
  end
  local valuehalocolor
  if opts.valuehalocolor ~= nil then
    valuehalocolor = util.check_color(opts.valuehalocolor,
      "hist valuehalocolor")
  end
  local valuehalowidth = 2.5
  if opts.valuehalowidth ~= nil then
    valuehalowidth = util.check_number(opts.valuehalowidth,
      "hist valuehalowidth", 0)
  end
  local valuehaloalpha = 1
  if opts.valuehaloalpha ~= nil then
    valuehaloalpha = util.check_alpha(opts.valuehaloalpha,
      "hist valuehaloalpha")
  end
  local function per_bin_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= bins then
      fail("hist " .. name .. " must have one entry per bin")
    end
    local out = {}
    for index = 1, bins do
      out[index] = checker(value[index],
        "hist " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local valuerotations = per_bin_array(opts.valuerotations, "valuerotations",
    function(value, name) return util.check_number(value, name) end)
  local valuebackgroundcolors = per_bin_array(opts.valuebackgroundcolors,
    "valuebackgroundcolors", util.check_color)
  local valuebackgroundalphas = per_bin_array(opts.valuebackgroundalphas,
    "valuebackgroundalphas", util.check_alpha)
  local valuebackgroundpads = per_bin_array(opts.valuebackgroundpads,
    "valuebackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuebackgroundcorners = per_bin_array(opts.valuebackgroundcorners,
    "valuebackgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuebackgroundedgecolors = per_bin_array(
    opts.valuebackgroundedgecolors, "valuebackgroundedgecolors",
    util.check_color)
  local valuebackgroundedgewidths = per_bin_array(
    opts.valuebackgroundedgewidths, "valuebackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local valuebackgroundedgealphas = per_bin_array(
    opts.valuebackgroundedgealphas, "valuebackgroundedgealphas",
    util.check_alpha)
  local valuebackgroundlinestyles = per_bin_array(
    opts.valuebackgroundlinestyles, "valuebackgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local valuebackgroundlinejoins = per_bin_array(
    opts.valuebackgroundlinejoins, "valuebackgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local valuebackgroundlinecaps = per_bin_array(
    opts.valuebackgroundlinecaps, "valuebackgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local valuehalocolors = per_bin_array(opts.valuehalocolors,
    "valuehalocolors", util.check_color)
  local valuehalowidths = per_bin_array(opts.valuehalowidths,
    "valuehalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local valuehaloalphas = per_bin_array(opts.valuehaloalphas,
    "valuehaloalphas", util.check_alpha)
  local style = checked_style(self, style_opts, "hist")
  style.bins = bins
  style.linewidth = linewidth
  style.linewidths = linewidths
  style.hatch = hatch
  style.hatches = hatches
  style.colors = hist_colors
  style.linestyles = linestyles
  style.linestyle = linestyle
  style.corner = corner
  style.corners = corners
  style.linejoin = linejoin
  style.linejoins = linejoins
  style.linecap = linecap
  style.linecaps = linecaps
  style.linealpha = linealpha
  style.linealphas = linealphas
  style.alphas = alphas
  style.edgealphas = edgealphas
  style.edgealpha = edgealpha
  style.edgecolors = edgecolors

  self._series[#self._series + 1] = {
    kind = "hist",
    edges = edges,
    counts = counts,
    density = density,
    cumulative = cumulative,
    orientation = orientation,
    histtype = histtype,
    rwidth = rwidth, rwidths = rwidths,
    show_values = show_values,
    valuecolor = valuecolor,
    valuesize = valuesize,
    valueweight = valueweight,
    valuecolors = valuecolors,
    valuesizes = valuesizes,
    valueweights = valueweights,
    valuealpha = valuealpha,
    valuealphas = valuealphas,
    valueoffset = valueoffset,
    valueoffsets = valueoffsets,
    valueformat = valueformat,
    valuerotation = valuerotation,
    valuebackgroundcolor = valuebackgroundcolor,
    valuebackgroundalpha = valuebackgroundalpha,
    valuebackgroundpad = valuebackgroundpad,
    valuebackgroundcorner = valuebackgroundcorner,
    valuerotations = valuerotations,
    valuebackgroundcolors = valuebackgroundcolors,
    valuebackgroundalphas = valuebackgroundalphas,
    valuebackgroundpads = valuebackgroundpads,
    valuebackgroundcorners = valuebackgroundcorners,
    valuebackgroundedgecolor = valuebackgroundedgecolor,
    valuebackgroundedgewidth = valuebackgroundedgewidth,
    valuebackgroundedgealpha = valuebackgroundedgealpha,
    valuebackgroundedgecolors = valuebackgroundedgecolors,
    valuebackgroundedgewidths = valuebackgroundedgewidths,
    valuebackgroundedgealphas = valuebackgroundedgealphas,
    valuebackgroundlinestyle = valuebackgroundlinestyle,
    valuebackgroundlinestyles = valuebackgroundlinestyles,
    valuebackgroundlinejoin = valuebackgroundlinejoin,
    valuebackgroundlinejoins = valuebackgroundlinejoins,
    valuebackgroundlinecap = valuebackgroundlinecap,
    valuebackgroundlinecaps = valuebackgroundlinecaps,
    valuehalocolor = valuehalocolor,
    valuehalowidth = valuehalowidth,
    valuehaloalpha = valuehaloalpha,
    valuehalocolors = valuehalocolors,
    valuehalowidths = valuehalowidths,
    valuehaloalphas = valuehaloalphas,
    style = style,
  }
  return self
end

-- Rectangular two-dimensional histogram.  Paired samples are counted into a
-- regular x/y grid and non-empty cells are colored with the shared heat
-- palette.  `bins` is a count or `{ nx, ny }`; `range` may pin the rectangle to
-- `{ xmin, xmax, ymin, ymax }`.  Density normalizes each cell by the in-range
-- sample count and cell area.  Empty bins are omitted.
function Figure:hist2d(x, y, opts)
  opts = util.check_options(opts, HIST2D_OPTIONS, "hist2d")
  local xv = data.sequence(x, "hist2d x")
  local yv = data.sequence(y, "hist2d y")
  if #xv ~= #yv then
    fail(string.format("hist2d x and y must have the same length (%d ~= %d)",
      #xv, #yv))
  end
  if #xv == 0 then
    fail("hist2d requires at least one point")
  end

  local bins_x, bins_y = 10, 10
  local explicit_x_edges, explicit_y_edges
  if opts.bins ~= nil then
    if type(opts.bins) == "table" then
      if #opts.bins ~= 2 then
        fail("hist2d bins must be a count, {nx, ny}, or edge tables")
      end
      local function read_edges(value, name)
        if type(value) ~= "table" then return nil end
        if #value < 2 then
          fail(name .. " must have at least two explicit edges")
        end
        local edges = {}
        for index = 1, #value do
          edges[index] = util.check_number(value[index],
            name .. "[" .. index .. "]")
          if index > 1 and edges[index] <= edges[index - 1] then
            fail(name .. " must be strictly increasing")
          end
        end
        return edges
      end
      explicit_x_edges = read_edges(opts.bins[1], "hist2d x bin edges")
      explicit_y_edges = read_edges(opts.bins[2], "hist2d y bin edges")
      if explicit_x_edges ~= nil then
        bins_x = #explicit_x_edges - 1
      else
        bins_x = util.check_integer(opts.bins[1], "hist2d bins x", 1, 200)
      end
      if explicit_y_edges ~= nil then
        bins_y = #explicit_y_edges - 1
      else
        bins_y = util.check_integer(opts.bins[2], "hist2d bins y", 1, 200)
      end
    else
      bins_x = util.check_integer(opts.bins, "hist2d bins", 1, 200)
      bins_y = bins_x
    end
  end
  if opts.range ~= nil and
      (explicit_x_edges ~= nil or explicit_y_edges ~= nil) then
    fail("hist2d range cannot be combined with explicit bin edges")
  end

  local minimum_x, maximum_x = xv[1], xv[1]
  local minimum_y, maximum_y = yv[1], yv[1]
  for index = 2, #xv do
    if xv[index] < minimum_x then minimum_x = xv[index] end
    if xv[index] > maximum_x then maximum_x = xv[index] end
    if yv[index] < minimum_y then minimum_y = yv[index] end
    if yv[index] > maximum_y then maximum_y = yv[index] end
  end

  if opts.range ~= nil then
    if type(opts.range) ~= "table" or #opts.range ~= 4 then
      fail("hist2d range must be a {xmin, xmax, ymin, ymax} table")
    end
    minimum_x = util.check_number(opts.range[1], "hist2d range xmin")
    maximum_x = util.check_number(opts.range[2], "hist2d range xmax")
    minimum_y = util.check_number(opts.range[3], "hist2d range ymin")
    maximum_y = util.check_number(opts.range[4], "hist2d range ymax")
    if maximum_x <= minimum_x then
      fail("hist2d range xmax must be greater than xmin")
    end
    if maximum_y <= minimum_y then
      fail("hist2d range ymax must be greater than ymin")
    end
  else
    if minimum_x == maximum_x then
      local pad = math.abs(minimum_x) * 0.5
      if pad == 0 then pad = 0.5 end
      minimum_x, maximum_x = minimum_x - pad, maximum_x + pad
    end
    if minimum_y == maximum_y then
      local pad = math.abs(minimum_y) * 0.5
      if pad == 0 then pad = 0.5 end
      minimum_y, maximum_y = minimum_y - pad, maximum_y + pad
    end
  end

  local density = opts.density == true
  if opts.density ~= nil then
    util.check_boolean(opts.density, "hist2d density")
  end
  local show_empty = opts.show_empty == true
  if opts.show_empty ~= nil then
    util.check_boolean(opts.show_empty, "hist2d show_empty")
  end

  local edges_x, edges_y = {}, {}
  if explicit_x_edges ~= nil then
    for index = 1, #explicit_x_edges do edges_x[index] = explicit_x_edges[index] end
    minimum_x, maximum_x = edges_x[1], edges_x[#edges_x]
  else
    local span_x = maximum_x - minimum_x
    local width_x = span_x / bins_x
    for index = 0, bins_x do
      edges_x[index + 1] = minimum_x + index * width_x
    end
  end
  if explicit_y_edges ~= nil then
    for index = 1, #explicit_y_edges do edges_y[index] = explicit_y_edges[index] end
    minimum_y, maximum_y = edges_y[1], edges_y[#edges_y]
  else
    local span_y = maximum_y - minimum_y
    local width_y = span_y / bins_y
    for index = 0, bins_y do
      edges_y[index + 1] = minimum_y + index * width_y
    end
  end
  local function bin_index(edges, value)
    local index = 1
    while index < #edges - 1 and value >= edges[index + 1] do
      index = index + 1
    end
    return index
  end

  local counts = {}
  for row = 1, bins_y do
    counts[row] = {}
    for column = 1, bins_x do counts[row][column] = 0 end
  end
  local inside = 0
  for index = 1, #xv do
    local px, py = xv[index], yv[index]
    if px >= minimum_x and px <= maximum_x and
        py >= minimum_y and py <= maximum_y then
      local column = bin_index(edges_x, px)
      local row = bin_index(edges_y, py)
      if column < 1 then column = 1 elseif column > bins_x then column = bins_x end
      if row < 1 then row = 1 elseif row > bins_y then row = bins_y end
      counts[row][column] = counts[row][column] + 1
      inside = inside + 1
    end
  end

  local function cell_value(count, area)
    if not density then return count end
    if inside == 0 then return 0 end
    return count / (inside * area)
  end

  local cells = {}
  local maximum_value = 0
  for row = 1, bins_y do
    for column = 1, bins_x do
      local count = counts[row][column]
      if count > 0 or show_empty then
        local area = (edges_x[column + 1] - edges_x[column]) *
          (edges_y[row + 1] - edges_y[row])
        local value = cell_value(count, area)
        if value > maximum_value then maximum_value = value end
        cells[#cells + 1] = {
          row = row,
          column = column,
          count = count,
          value = value,
          x0 = edges_x[column],
          x1 = edges_x[column + 1],
          y0 = edges_y[row],
          y1 = edges_y[row + 1],
        }
      end
    end
  end

  if maximum_value == 0 then maximum_value = 1 end
  local vmin, vmax = checked_value_range(opts, 0, maximum_value, "hist2d")
  local color_norm = opts.color_norm or opts.norm or "linear"
  if color_norm ~= "linear" and color_norm ~= "log" then
    fail("hist2d color_norm must be 'linear' or 'log'")
  end
  if color_norm == "log" and vmin < 0 then
    fail("hist2d log color_norm requires vmin >= 0")
  end
  local color_vmin = color_norm == "log" and math.log(1 + vmin) or vmin
  local color_vmax = color_norm == "log" and math.log(1 + vmax) or vmax
  if color_vmax <= color_vmin then
    fail("hist2d color range must be positive")
  end
  for _, cell in ipairs(cells) do
    cell.color_value = color_norm == "log" and math.log(1 + cell.value) or
      cell.value
  end
  local colorbar, colorbar_label, colorbar_ticks, colorbar_tick_values =
    checked_colorbar_options(opts, "hist2d", true)
  if color_norm == "log" and colorbar_tick_values ~= nil then
    for _, value in ipairs(colorbar_tick_values) do
      if value < 0 then
        fail("hist2d log color_norm requires non-negative colorbar tick values")
      end
    end
  end

  local linewidths_grid
  if opts.linewidths ~= nil then
    local width_rows, width_cols, width_matrix = data.matrix(opts.linewidths,
      "hist2d linewidths")
    if width_rows ~= bins_y or width_cols ~= bins_x then
      fail("hist2d linewidths must match the bins_y x bins_x grid")
    end
    linewidths_grid = {}
    for row = 1, bins_y do
      linewidths_grid[row] = {}
      for col = 1, bins_x do
        linewidths_grid[row][col] = util.check_number(width_matrix[row][col],
          string.format("hist2d linewidths[%d][%d]", row, col), 0)
      end
    end
  end
  local edgecolors_grid
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= bins_y then
      fail("hist2d edgecolors must match the bins_y x bins_x grid")
    end
    edgecolors_grid = {}
    for row = 1, bins_y do
      local color_row = opts.edgecolors[row]
      if type(color_row) ~= "table" or #color_row ~= bins_x then
        fail("hist2d edgecolors must match the bins_y x bins_x grid")
      end
      edgecolors_grid[row] = {}
      for col = 1, bins_x do
        edgecolors_grid[row][col] = util.check_color(color_row[col],
          string.format("hist2d edgecolors[%d][%d]", row, col))
      end
    end
  end
  local edgealphas_grid
  if opts.edgealphas ~= nil then
    local ea_rows, ea_cols, ea_matrix = data.matrix(opts.edgealphas,
      "hist2d edgealphas")
    if ea_rows ~= bins_y or ea_cols ~= bins_x then
      fail("hist2d edgealphas must match the bins_y x bins_x grid")
    end
    edgealphas_grid = {}
    for row = 1, bins_y do
      edgealphas_grid[row] = {}
      for col = 1, bins_x do
        edgealphas_grid[row][col] = util.check_alpha(ea_matrix[row][col],
          string.format("hist2d edgealphas[%d][%d]", row, col))
      end
    end
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("hist2d hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches_grid
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= bins_y then
      fail("hist2d hatches must match the bins_y x bins_x grid")
    end
    hatches_grid = {}
    for row = 1, bins_y do
      local hatch_row = opts.hatches[row]
      if type(hatch_row) ~= "table" or #hatch_row ~= bins_x then
        fail("hist2d hatches must match the bins_y x bins_x grid")
      end
      hatches_grid[row] = {}
      for col = 1, bins_x do
        local value = hatch_row[col]
        if type(value) ~= "string" or not HATCH_TYPES[value] then
          fail("hist2d hatches must be /, \\, |, -, +, x, ., or o")
        end
        hatches_grid[row][col] = value
      end
    end
  end
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "hist2d corner", 0)
  end
  local corners_grid
  if opts.corners ~= nil then
    local corner_rows, corner_cols, corner_matrix = data.matrix(opts.corners,
      "hist2d corners")
    if corner_rows ~= bins_y or corner_cols ~= bins_x then
      fail("hist2d corners must match the bins_y x bins_x grid")
    end
    corners_grid = {}
    for row = 1, bins_y do
      corners_grid[row] = {}
      for col = 1, bins_x do
        corners_grid[row][col] = util.check_number(corner_matrix[row][col],
          string.format("hist2d corners[%d][%d]", row, col), 0)
      end
    end
  end
  local linestyles_grid
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= bins_y then
      fail("hist2d linestyles must match the bins_y x bins_x grid")
    end
    linestyles_grid = {}
    for row = 1, bins_y do
      local style_row = opts.linestyles[row]
      if type(style_row) ~= "table" or #style_row ~= bins_x then
        fail("hist2d linestyles must match the bins_y x bins_x grid")
      end
      linestyles_grid[row] = {}
      for col = 1, bins_x do
        local value = style_row[col]
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("hist2d linestyles must be solid, dashed, or dotted")
        end
        linestyles_grid[row][col] = value
      end
    end
  end
  local alphas
  if opts.alphas ~= nil then
    local alpha_rows, alpha_cols, alpha_matrix = data.matrix(opts.alphas,
      "hist2d alphas")
    if alpha_rows ~= bins_y or alpha_cols ~= bins_x then
      fail("hist2d alphas must match the bins_y x bins_x grid")
    end
    alphas = {}
    for row = 1, bins_y do
      alphas[row] = {}
      for col = 1, bins_x do
        alphas[row][col] = util.check_alpha(alpha_matrix[row][col],
          string.format("hist2d alphas[%d][%d]", row, col))
      end
    end
  end
  local style = checked_style(self, opts, "hist2d")
  local edgecolor = opts.edgecolor
  if edgecolor ~= nil then
    edgecolor = util.check_color(edgecolor, "hist2d edgecolor")
  else
    edgecolor = "#ffffff"
  end
  local linewidth = 0.5
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "hist2d linewidth", 0)
  end
  if opts.edgealpha ~= nil then
    style.edgealpha = util.check_alpha(opts.edgealpha, "hist2d edgealpha")
  end
  style.linejoin = opts.linejoin or "miter"
  if style.linejoin ~= "miter" and style.linejoin ~= "round" and
      style.linejoin ~= "bevel" then
    fail("hist2d linejoin must be miter, round, or bevel")
  end
  style.linecap = opts.linecap or "butt"
  if style.linecap ~= "round" and style.linecap ~= "butt" and
      style.linecap ~= "square" then
    fail("hist2d linecap must be round, butt, or square")
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "hist2d linealpha")
  end
  style.linestyle = opts.linestyle or "solid"
  if style.linestyle ~= "solid" and style.linestyle ~= "dashed" and
      style.linestyle ~= "dotted" then
    fail("hist2d linestyle must be solid, dashed, or dotted")
  end
  if colorbar then self._colorbar = true end

  self._series[#self._series + 1] = {
    kind = "hist2d",
    x = xv,
    alphas = alphas,
    linewidths = linewidths_grid,
    edgecolors = edgecolors_grid,
    edgealphas = edgealphas_grid,
    corner = corner, corners = corners_grid,
    linestyles = linestyles_grid,
    hatch = hatch, hatches = hatches_grid,
    y = yv,
    cells = cells,
    edges_x = edges_x,
    edges_y = edges_y,
    bins_x = bins_x,
    bins_y = bins_y,
    point_count = #xv,
    inside_count = inside,
    density = density,
    show_empty = show_empty,
    explicit_edges = explicit_x_edges ~= nil or explicit_y_edges ~= nil,
    vmin = vmin,
    vmax = vmax,
    color_norm = color_norm,
    color_vmin = color_vmin,
    color_vmax = color_vmax,
    colorbar = colorbar,
    colorbar_label = colorbar_label,
    colorbar_ticks = colorbar_ticks,
    colorbar_tick_values = colorbar_tick_values,
    style = style,
    edgecolor = edgecolor,
    linewidth = linewidth,
  }
  return self
end

-- Aggregate scattered points into regular pointy-top hexagons.  `gridsize`
-- is the number of hexagons across the x span; rows are derived from the
-- y span so every cell stays regular in data coordinates.  Cell counts are
-- rendered with the shared heat palette and can add a vertical colorbar.
function Figure:hexbin(x, y, opts)
  opts = util.check_options(opts, HEXBIN_OPTIONS, "hexbin")
  local xv = data.sequence(x, "hexbin x")
  local yv = data.sequence(y, "hexbin y")
  if #xv ~= #yv then
    fail(string.format("hexbin x and y must have the same length (%d ~= %d)",
      #xv, #yv))
  end
  if #xv == 0 then
    fail("hexbin requires at least one point")
  end

  local gridsize = 20
  if opts.gridsize ~= nil then
    gridsize = util.check_integer(opts.gridsize, "hexbin gridsize", 2, 200)
  end
  local mincnt = 1
  if opts.mincnt ~= nil then
    mincnt = util.check_integer(opts.mincnt, "hexbin mincnt", 1, #xv)
  end

  local minimum_x, maximum_x = xv[1], xv[1]
  local minimum_y, maximum_y = yv[1], yv[1]
  for index = 2, #xv do
    if xv[index] < minimum_x then minimum_x = xv[index] end
    if xv[index] > maximum_x then maximum_x = xv[index] end
    if yv[index] < minimum_y then minimum_y = yv[index] end
    if yv[index] > maximum_y then maximum_y = yv[index] end
  end
  if minimum_x == maximum_x then
    local pad = math.abs(minimum_x) * 0.5
    if pad == 0 then pad = 0.5 end
    minimum_x, maximum_x = minimum_x - pad, maximum_x + pad
  end
  if minimum_y == maximum_y then
    local pad = math.abs(minimum_y) * 0.5
    if pad == 0 then pad = 0.5 end
    minimum_y, maximum_y = minimum_y - pad, maximum_y + pad
  end

  local span_x = maximum_x - minimum_x
  local span_y = maximum_y - minimum_y
  local width = span_x / gridsize
  local radius = width / math.sqrt(3)
  local row_step = 1.5 * radius
  local rows = math.ceil(span_y / row_step) + 3

  local bins = {}
  local bin_order = {}
  local function bin_for(row, column)
    local key = tostring(row) .. ":" .. tostring(column)
    local bin = bins[key]
    if bin == nil then
      bin = {
        row = row,
        column = column,
        x = minimum_x + width / 2 + (row % 2) * width / 2 + column * width,
        y = minimum_y + radius + row * row_step,
        count = 0,
      }
      bins[key] = bin
      bin_order[#bin_order + 1] = bin
    end
    return bin
  end

  for index = 1, #xv do
    local px, py = xv[index], yv[index]
    local row_guess = math.floor((py - (minimum_y + radius)) / row_step)
    local best, best_distance
    for row = row_guess - 1, row_guess + 1 do
      if row >= 0 and row < rows then
        local offset = (row % 2) * width / 2
        local column_guess = math.floor((px - (minimum_x + width / 2 + offset)) /
          width)
        for column = column_guess - 1, column_guess + 1 do
          local cx = minimum_x + width / 2 + offset + column * width
          local cy = minimum_y + radius + row * row_step
          local dx, dy = px - cx, py - cy
          local distance = dx * dx + dy * dy
          if best_distance == nil or distance < best_distance then
            best_distance = distance
            best = bin_for(row, column)
          end
        end
      end
    end
    best.count = best.count + 1
  end

  local cells = {}
  local count_minimum, count_maximum
  for _, bin in ipairs(bin_order) do
    if bin.count >= mincnt and bin.count > 0 then
      cells[#cells + 1] = bin
      if count_minimum == nil or bin.count < count_minimum then
        count_minimum = bin.count
      end
      if count_maximum == nil or bin.count > count_maximum then
        count_maximum = bin.count
      end
    end
  end

  local vmin = count_minimum
  local vmax = count_maximum
  if vmin == nil then
    vmin = 0
    vmax = 1
  elseif vmin == vmax then
    vmin = vmin - 0.5
    vmax = vmax + 0.5
  end
  if opts.vmin ~= nil then
    vmin = util.check_number(opts.vmin, "hexbin vmin")
  end
  if opts.vmax ~= nil then
    vmax = util.check_number(opts.vmax, "hexbin vmax")
  end
  if vmax <= vmin then
    fail("hexbin vmax must be greater than vmin")
  end
  local norm = opts.norm or opts.color_norm or "linear"
  if norm ~= "linear" and norm ~= "log" then
    fail("hexbin norm must be 'linear' or 'log'")
  end
  if norm == "log" and vmin < 0 then
    fail("hexbin log norm requires vmin >= 0")
  end
  local color_vmin = norm == "log" and math.log(1 + vmin) or vmin
  local color_vmax = norm == "log" and math.log(1 + vmax) or vmax
  if color_vmax <= color_vmin then
    fail("hexbin color range must be positive")
  end
  for _, bin in ipairs(cells) do
    bin.color_value = norm == "log" and math.log(1 + bin.count) or bin.count
  end

  local colorbar = opts.colorbar
  if colorbar == nil then colorbar = true end
  util.check_boolean(colorbar, "hexbin colorbar")
  local colorbar_label = opts.colorbar_label
  if colorbar_label ~= nil then
    util.check_string(colorbar_label, "hexbin colorbar_label", true)
  end
  local colorbar_ticks = nil
  if opts.colorbar_ticks ~= nil then
    colorbar_ticks = util.check_integer(opts.colorbar_ticks,
      "hexbin colorbar_ticks", 2, 10)
  end
  local colorbar_tick_values = nil
  if opts.colorbar_tick_values ~= nil then
    if colorbar_ticks ~= nil then
      fail("hexbin colorbar_ticks and colorbar_tick_values cannot both be set")
    end
    if type(opts.colorbar_tick_values) ~= "table" or
        #opts.colorbar_tick_values == 0 then
      fail("hexbin colorbar_tick_values must be a non-empty table")
    end
    colorbar_tick_values = {}
    for index = 1, #opts.colorbar_tick_values do
      colorbar_tick_values[index] = util.check_number(
        opts.colorbar_tick_values[index],
        "hexbin colorbar_tick_values[" .. index .. "]")
      if norm == "log" and colorbar_tick_values[index] < 0 then
        fail("hexbin log norm requires non-negative colorbar tick values")
      end
    end
  end

  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("hexbin hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local style = checked_style(self, opts, "hexbin")
  local edgecolor = opts.edgecolor
  if edgecolor ~= nil then
    edgecolor = util.check_color(edgecolor, "hexbin edgecolor")
  else
    edgecolor = "#ffffff"
  end
  local linewidth = 0.5
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "hexbin linewidth", 0)
  end
  if opts.edgealpha ~= nil then
    style.edgealpha = util.check_alpha(opts.edgealpha, "hexbin edgealpha")
  end
  style.linejoin = opts.linejoin or "miter"
  if style.linejoin ~= "miter" and style.linejoin ~= "round" and
      style.linejoin ~= "bevel" then
    fail("hexbin linejoin must be miter, round, or bevel")
  end
  style.linecap = opts.linecap or "butt"
  if style.linecap ~= "round" and style.linecap ~= "butt" and
      style.linecap ~= "square" then
    fail("hexbin linecap must be round, butt, or square")
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "hexbin linealpha")
  end
  style.linestyle = opts.linestyle or "solid"
  if style.linestyle ~= "solid" and style.linestyle ~= "dashed" and
      style.linestyle ~= "dotted" then
    fail("hexbin linestyle must be solid, dashed, or dotted")
  end

  self._colorbar = colorbar
  self._series[#self._series + 1] = {
    kind = "hexbin",
    hatch = hatch,
    cells = cells,
    vmin = vmin,
    vmax = vmax,
    norm = norm,
    color_vmin = color_vmin,
    color_vmax = color_vmax,
    gridsize = gridsize,
    mincnt = mincnt,
    width = width,
    radius = radius,
    point_count = #xv,
    x = xv,
    y = yv,
    colorbar = colorbar,
    colorbar_label = colorbar_label,
    colorbar_ticks = colorbar_ticks,
    colorbar_tick_values = colorbar_tick_values,
    style = style,
    edgecolor = edgecolor,
    linewidth = linewidth,
  }
  return self
end

-- A table is treated as bar options only when every key is a supported option.
-- Series tables use numeric keys, and series descriptors use keys such as
-- values/label/color, so both remain distinguishable from a trailing opts table.
local function bar_options_table(value)
  if type(value) ~= "table" or data.is_tensor_like(value) then
    return false
  end
  for key in pairs(value) do
    if type(key) ~= "string" or not BAR_OPTIONS[key] then
      return false
    end
  end
  return true
end

-- True when a single bar values argument contains several series rather than
-- one numeric sequence. Both arrays of series and label -> series maps work.
local function bar_series_container(value)
  if type(value) ~= "table" or data.is_tensor_like(value) then
    return false
  end
  if #value > 0 then
    local first = value[1]
    return type(first) == "table" or type(first) == "userdata"
  end
  if next(value) == nil then
    return false
  end
  -- Array wrappers such as { data = {...}, n = ... } are one sequence.
  if value.data ~= nil or value.n ~= nil or value.size ~= nil
      or value.shape ~= nil or value.ndim ~= nil then
    return false
  end
  -- A single descriptor such as { values = {...}, label = "..." }.
  if value.values ~= nil or value.y ~= nil then
    return false
  end
  for _, item in pairs(value) do
    if type(item) ~= "table" and type(item) ~= "userdata" then
      return false
    end
  end
  return true
end

local function checked_series_labels(value, name, count)
  if type(value) ~= "table" then
    fail(name .. " must be a table of series labels")
  end
  if #value ~= count then
    fail(string.format("%s must match the number of value series (%d ~= %d)",
      name, #value, count))
  end
  local labels = {}
  for i = 1, count do
    labels[i] = util.check_string(value[i], string.format("%s[%d]", name, i), true)
  end
  return labels
end

-- Values may be one numeric sequence (the original API), a list of sequences,
-- a list of { values = ..., label = ... } descriptors, or a label -> sequence
-- map. A trailing options table is shared by every series.
function Figure:bar(labels_or_x, values, opts, ...)
  local raw_args = {}
  if values ~= nil then raw_args[#raw_args + 1] = values end
  if opts ~= nil then raw_args[#raw_args + 1] = opts end
  local extra_count = select("#", ...)
  for i = 1, extra_count do
    local extra = select(i, ...)
    if extra ~= nil then raw_args[#raw_args + 1] = extra end
  end
  if #raw_args == 0 then
    fail("bar requires values as its second argument")
  end

  opts = nil
  if #raw_args > 1 then
    local last = raw_args[#raw_args]
    if type(last) == "table" then
      if bar_options_table(last) then
        opts = table.remove(raw_args)
      end
    elseif type(last) ~= "userdata" and #raw_args == 2 then
      -- Preserve the original error for a non-table third options argument.
      opts = table.remove(raw_args)
    end
  end
  opts = util.check_options(opts, BAR_OPTIONS, "bar")

  local raw_series = {}
  local fallback_labels
  if #raw_args > 1 then
    raw_series = raw_args
  else
    local value = raw_args[1]
    if bar_series_container(value) then
      if #value > 0 then
        for i = 1, #value do raw_series[i] = value[i] end
      else
        local keys = {}
        for key in pairs(value) do keys[#keys + 1] = key end
        table.sort(keys, function(a, b)
          return tostring(a) < tostring(b)
        end)
        fallback_labels = {}
        for i, key in ipairs(keys) do
          raw_series[i] = value[key]
          fallback_labels[i] = tostring(key)
        end
      end
    else
      raw_series[1] = value
    end
  end

  local series_values = {}
  local series_meta = {}
  for i, raw in ipairs(raw_series) do
    local source = raw
    local meta = { label = fallback_labels and fallback_labels[i] or nil }
    if type(raw) == "table" and not data.is_tensor_like(raw) then
      local descriptor_values = raw.values
      if descriptor_values == nil then descriptor_values = raw.y end
      if descriptor_values ~= nil then
        source = descriptor_values
        if raw.label ~= nil then meta.label = raw.label end
        meta.color = raw.color
        meta.edgecolor = raw.edgecolor
        meta.alpha = raw.alpha
      end
    end
    local name = "bar values"
    if #raw_series > 1 then
      name = string.format("bar values[%d]", i)
    end
    series_values[i] = data.sequence(source, name)
    series_meta[i] = meta
  end
  local series_count = #series_values

  local kind, xv
  if type(labels_or_x) == "table" and #labels_or_x > 0 then
    kind, xv = data.bar_x(labels_or_x, "bar labels_or_x")
  else
    kind = "numeric"
    xv = data.sequence(labels_or_x, "bar x")
  end

  for i = 1, series_count do
    local yv = series_values[i]
    if #xv ~= #yv then
      fail(string.format(
        "bar labels/x and values must have the same length (%d ~= %d)",
        #xv, #yv))
    end
  end

  if opts.stacked ~= nil then
    util.check_boolean(opts.stacked, "bar stacked")
  end
  if opts.grouped ~= nil then
    util.check_boolean(opts.grouped, "bar grouped")
  end
  if opts.stacked and opts.grouped then
    fail("bar stacked and grouped cannot both be true")
  end

  local label_list
  local raw_labels = opts.labels
  if raw_labels == nil then raw_labels = opts.series_labels end
  if raw_labels == nil and type(opts.label) == "table" then
    raw_labels = opts.label
  end
  if raw_labels ~= nil then
    label_list = checked_series_labels(raw_labels, "bar labels", series_count)
  end
  if series_count > 1 and opts.label ~= nil and type(opts.label) ~= "table"
      and label_list == nil then
    fail("bar label is ambiguous for multiple series; use labels instead")
  end

  local color_list
  local raw_colors = opts.colors
  if raw_colors == nil and type(opts.color) == "table" then
    raw_colors = opts.color
  end
  if raw_colors ~= nil then
    if type(raw_colors) ~= "table" then
      fail("bar colors must be a table of per-series colors")
    end
    if #raw_colors ~= series_count then
      fail(string.format(
        "bar colors must match the number of value series (%d ~= %d)",
        #raw_colors, series_count))
    end
    color_list = {}
    for i = 1, series_count do
      color_list[i] = util.check_color(raw_colors[i],
        string.format("bar colors[%d]", i))
    end
  end
  local global_color
  if type(opts.color) == "string" then
    global_color = opts.color
  elseif opts.color ~= nil and type(opts.color) ~= "table" then
    util.check_color(opts.color, "bar color")
  end

  local width_fractions
  local width_fraction = 0.8
  local width_arg = opts.width
  if opts.widths ~= nil then width_arg = opts.widths end
  if type(width_arg) == "table" then
    if #width_arg ~= #xv then
      fail("bar width array must match the number of bars")
    end
    width_fractions = {}
    for index = 1, #xv do
      width_fractions[index] = util.check_number(width_arg[index],
        "bar width[" .. index .. "]", 0.01, 1)
    end
    width_fraction = width_fractions[1]
  elseif width_arg ~= nil then
    width_fraction = util.check_number(width_arg, "bar width", 0.01, 1)
  end
  local align = opts.align or "center"
  if align ~= "center" and align ~= "edge" then
    fail("bar align must be 'center' or 'edge'")
  end
  local bottoms
  local bottom_arg = opts.bottom
  if opts.bottoms ~= nil then bottom_arg = opts.bottoms end
  if bottom_arg ~= nil then
    if opts.stacked then fail("bar stacked and bottom cannot both be set") end
    if type(bottom_arg) == "table" then
      if #bottom_arg ~= #xv then
        fail("bar bottom array must match the number of bars")
      end
      bottoms = {}
      for index = 1, #xv do
        bottoms[index] = util.check_number(bottom_arg[index],
          "bar bottom[" .. index .. "]")
      end
    else
      local bottom = util.check_number(bottom_arg, "bar bottom")
      bottoms = {}
      for index = 1, #xv do bottoms[index] = bottom end
    end
  end
  local bar_linewidths_series
  local bar_linewidth = 1
  local bar_linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then bar_linewidth_arg = opts.linewidths end
  if type(bar_linewidth_arg) == "table" then
    local nested = type(bar_linewidth_arg[1]) == "table"
    bar_linewidths_series = {}
    if nested then
      if #bar_linewidth_arg ~= series_count then
        fail("bar linewidth must have one list per series")
      end
      for series_index = 1, series_count do
        local list = bar_linewidth_arg[series_index]
        if type(list) ~= "table" or #list ~= #xv then
          fail("bar linewidth per-series lists must match the number of bars")
        end
        local list_values = {}
        for i = 1, #list do
          list_values[i] = util.check_number(list[i],
            string.format("bar linewidth[%d][%d]", series_index, i), 0)
        end
        bar_linewidths_series[series_index] = list_values
      end
    else
      if #bar_linewidth_arg ~= #xv then
        fail("bar linewidth must have one value per bar")
      end
      local list_values = {}
      for i = 1, #bar_linewidth_arg do
        list_values[i] = util.check_number(bar_linewidth_arg[i],
          "bar linewidth[" .. i .. "]", 0)
      end
      for series_index = 1, series_count do
        bar_linewidths_series[series_index] = list_values
      end
    end
    bar_linewidth = bar_linewidths_series[1][1]
  elseif bar_linewidth_arg ~= nil then
    bar_linewidth = util.check_number(bar_linewidth_arg, "bar linewidth", 0)
  end

  local function parse_per_bar(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" then
      fail(name .. " must be a table")
    end
    local nested = type(value[1]) == "table"
    local result = {}
    if nested then
      if #value ~= series_count then
        fail(name .. " must have one list per series")
      end
      for series_index = 1, series_count do
        local list = value[series_index]
        if type(list) ~= "table" or #list ~= #xv then
          fail(name .. " per-series lists must match the number of bars")
        end
        local checked = {}
        for i = 1, #list do
          checked[i] = checker(list[i],
            string.format("%s[%d][%d]", name, series_index, i))
        end
        result[series_index] = checked
      end
    else
      if #value ~= #xv then
        fail(name .. " must have one value per bar")
      end
      local checked = {}
      for i = 1, #value do
        checked[i] = checker(value[i], string.format("%s[%d]", name, i))
      end
      for series_index = 1, series_count do
        result[series_index] = checked
      end
    end
    return result
  end
  local bar_hatches_series = parse_per_bar(opts.hatches, "bar hatches",
    function(value, name)
      if value == "none" then value = false end
      if value ~= false and (type(value) ~= "string" or
          not HATCH_TYPES[value]) then
        fail(name .. " must be /, \\, |, -, +, x, ., o, none, or false")
      end
      return value
    end)
  local bar_linestyles_series = parse_per_bar(opts.linestyles,
    "bar linestyles", function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local bar_linestyle = "solid"
  if opts.linestyle ~= nil then
    bar_linestyle = opts.linestyle
    if bar_linestyle ~= "solid" and bar_linestyle ~= "dashed" and
        bar_linestyle ~= "dotted" then
      fail("bar linestyle must be solid, dashed, or dotted")
    end
  end
  local bar_linejoin = opts.linejoin or "miter"
  if bar_linejoin ~= "miter" and bar_linejoin ~= "round" and
      bar_linejoin ~= "bevel" then
    fail("bar linejoin must be miter, round, or bevel")
  end
  local bar_linejoins_series = parse_per_bar(opts.linejoins,
    "bar linejoins", function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local bar_corner = 0
  if opts.corner ~= nil then
    bar_corner = util.check_number(opts.corner, "bar corner", 0)
  end
  local bar_corners_series = parse_per_bar(opts.corners, "bar corners",
    function(value, name) return util.check_number(value, name, 0) end)
  local bar_linecap = opts.linecap or "butt"
  if bar_linecap ~= "round" and bar_linecap ~= "butt" and
      bar_linecap ~= "square" then
    fail("bar linecap must be round, butt, or square")
  end
  local bar_linecaps_series = parse_per_bar(opts.linecaps,
    "bar linecaps", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local bar_alphas_series = parse_per_bar(opts.alphas, "bar alphas",
    util.check_alpha)
  local bar_edgealphas_series = parse_per_bar(opts.edgealphas,
    "bar edgealphas", util.check_alpha)
  local bar_edgealpha
  if opts.edgealpha ~= nil then
    bar_edgealpha = util.check_alpha(opts.edgealpha, "bar edgealpha")
  end
  local bar_linealpha
  if opts.linealpha ~= nil then
    bar_linealpha = util.check_alpha(opts.linealpha, "bar linealpha")
  end
  local bar_linealphas_series = parse_per_bar(opts.linealphas,
    "bar linealphas", util.check_alpha)
  local bar_valuecolors_series = parse_per_bar(opts.valuecolors,
    "bar valuecolors", util.check_color)
  local bar_valuehalocolors_series = parse_per_bar(opts.valuehalocolors,
    "bar valuehalocolors", util.check_color)
  local bar_valuehalowidths_series = parse_per_bar(opts.valuehalowidths,
    "bar valuehalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local bar_valuehaloalphas_series = parse_per_bar(opts.valuehaloalphas,
    "bar valuehaloalphas", util.check_alpha)
  local bar_valuebackgroundedgecolors_series = parse_per_bar(
    opts.valuebackgroundedgecolors, "bar valuebackgroundedgecolors",
    util.check_color)
  local bar_valuebackgroundedgewidths_series = parse_per_bar(
    opts.valuebackgroundedgewidths, "bar valuebackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local bar_valuebackgroundcolors_series = parse_per_bar(
    opts.valuebackgroundcolors, "bar valuebackgroundcolors", util.check_color)
  local bar_valuebackgroundalphas_series = parse_per_bar(
    opts.valuebackgroundalphas, "bar valuebackgroundalphas", util.check_alpha)
  local bar_valuebackgroundpads_series = parse_per_bar(
    opts.valuebackgroundpads, "bar valuebackgroundpads",
    function(value, name) return util.check_number(value, name, 0) end)
  local bar_valuebackgroundcorners_series = parse_per_bar(
    opts.valuebackgroundcorners, "bar valuebackgroundcorners",
    function(value, name) return util.check_number(value, name, 0) end)
  local bar_valuebackgroundedgealphas_series = parse_per_bar(
    opts.valuebackgroundedgealphas, "bar valuebackgroundedgealphas",
    util.check_alpha)
  local bar_valuebackgroundlinestyles_series = parse_per_bar(
    opts.valuebackgroundlinestyles, "bar valuebackgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local bar_valuebackgroundlinejoins_series = parse_per_bar(
    opts.valuebackgroundlinejoins, "bar valuebackgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local bar_valuebackgroundlinecaps_series = parse_per_bar(
    opts.valuebackgroundlinecaps, "bar valuebackgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)

  local bar_colors_series = nil
  if opts.bar_colors ~= nil then
    if type(opts.bar_colors) ~= "table" then
      fail("bar bar_colors must be a table")
    end
    local nested = type(opts.bar_colors[1]) == "table"
    if nested then
      if #opts.bar_colors ~= series_count then
        fail(string.format(
          "bar bar_colors must have one color list per series (%d ~= %d)",
          #opts.bar_colors, series_count))
      end
      bar_colors_series = {}
      for series_index = 1, series_count do
        local list = opts.bar_colors[series_index]
        if type(list) ~= "table" or #list ~= #xv then
          fail(string.format(
            "bar bar_colors[%d] must have one color per bar (%d)",
            series_index, #xv))
        end
        local colors = {}
        for i = 1, #list do
          colors[i] = util.check_color(list[i],
            string.format("bar bar_colors[%d][%d]", series_index, i))
        end
        bar_colors_series[series_index] = colors
      end
    else
      if series_count ~= 1 then
        fail("bar bar_colors for multiple series must contain one color list per series")
      end
      if #opts.bar_colors ~= #xv then
        fail(string.format(
          "bar bar_colors must have one color per bar (%d ~= %d)",
          #opts.bar_colors, #xv))
      end
      local colors = {}
      for i = 1, #opts.bar_colors do
        colors[i] = util.check_color(opts.bar_colors[i],
          "bar bar_colors[" .. i .. "]")
      end
      bar_colors_series = { colors }
    end
  end
  local bar_edgecolors_series
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" then
      fail("bar edgecolors must be a table")
    end
    local nested = type(opts.edgecolors[1]) == "table"
    bar_edgecolors_series = {}
    if nested then
      if #opts.edgecolors ~= series_count then
        fail("bar edgecolors must have one color list per series")
      end
      for series_index = 1, series_count do
        local list = opts.edgecolors[series_index]
        if type(list) ~= "table" or #list ~= #xv then
          fail("bar edgecolors per-series lists must match the number of bars")
        end
        local colors_list = {}
        for i = 1, #list do
          colors_list[i] = util.check_color(list[i],
            string.format("bar edgecolors[%d][%d]", series_index, i))
        end
        bar_edgecolors_series[series_index] = colors_list
      end
    else
      if #opts.edgecolors ~= #xv then
        fail("bar edgecolors must have one color per bar")
      end
      local colors_list = {}
      for i = 1, #opts.edgecolors do
        colors_list[i] = util.check_color(opts.edgecolors[i],
          "bar edgecolors[" .. i .. "]")
      end
      for series_index = 1, series_count do
        bar_edgecolors_series[series_index] = colors_list
      end
    end
  end
  if opts.show_values ~= nil then
    util.check_boolean(opts.show_values, "bar show_values")
  end
  local valuecolor = opts.valuecolor and
    util.check_color(opts.valuecolor, "bar valuecolor") or "#222222"
  local valuesize = 10
  if opts.valuesize ~= nil then
    valuesize = util.check_number(opts.valuesize, "bar valuesize", 0.1)
  end
  local valueweight = "normal"
  if opts.valueweight ~= nil then
    if opts.valueweight ~= "normal" and opts.valueweight ~= "bold" then
      fail("bar valueweight must be 'normal' or 'bold'")
    end
    valueweight = opts.valueweight
  end
  local valueoffset = 4
  if opts.valueoffset ~= nil then
    valueoffset = util.check_number(opts.valueoffset, "bar valueoffset", 0)
  end
  local valueoffsets
  if opts.valueoffsets ~= nil then
    if type(opts.valueoffsets) ~= "table" or #opts.valueoffsets ~= #xv then
      fail("bar valueoffsets must match the number of bars")
    end
    valueoffsets = {}
    for i = 1, #xv do
      valueoffsets[i] = util.check_number(opts.valueoffsets[i],
        "bar valueoffsets[" .. i .. "]", 0)
    end
    valueoffset = valueoffsets[1]
  end
  local valuesizes
  if opts.valuesizes ~= nil then
    if type(opts.valuesizes) ~= "table" or #opts.valuesizes ~= #xv then
      fail("bar valuesizes must match the number of bars")
    end
    valuesizes = {}
    for index = 1, #xv do
      valuesizes[index] = util.check_number(opts.valuesizes[index],
        "bar valuesizes[" .. index .. "]", 0.1)
    end
    valuesize = valuesizes[1]
  end
  local valueweights
  if opts.valueweights ~= nil then
    if type(opts.valueweights) ~= "table" or #opts.valueweights ~= #xv then
      fail("bar valueweights must match the number of bars")
    end
    valueweights = {}
    for index = 1, #xv do
      local weight = opts.valueweights[index]
      if weight ~= "normal" and weight ~= "bold" then
        fail("bar valueweights must be 'normal' or 'bold'")
      end
      valueweights[index] = weight
    end
    valueweight = valueweights[1]
  end
  local valuealpha = 1
  if opts.valuealpha ~= nil then
    valuealpha = util.check_alpha(opts.valuealpha, "bar valuealpha")
  end
  local valuealphas
  if opts.valuealphas ~= nil then
    if type(opts.valuealphas) ~= "table" or #opts.valuealphas ~= #xv then
      fail("bar valuealphas must match the number of bars")
    end
    valuealphas = {}
    for index = 1, #xv do
      valuealphas[index] = util.check_alpha(opts.valuealphas[index],
        "bar valuealphas[" .. index .. "]")
    end
    valuealpha = valuealphas[1]
  end
  local valueformat = opts.valueformat
  if valueformat ~= nil then
    if type(valueformat) ~= "string" and type(valueformat) ~= "function" then
      fail("bar valueformat must be a format string or function")
    end
  end
  local valuerotation = 0
  if opts.valuerotation ~= nil then
    valuerotation = util.check_number(opts.valuerotation,
      "bar valuerotation")
  end
  local valuebackgroundcolor
  if opts.valuebackgroundcolor ~= nil then
    valuebackgroundcolor = util.check_color(opts.valuebackgroundcolor,
      "bar valuebackgroundcolor")
  end
  local valuebackgroundalpha = 0.85
  if opts.valuebackgroundalpha ~= nil then
    valuebackgroundalpha = util.check_alpha(opts.valuebackgroundalpha,
      "bar valuebackgroundalpha")
  end
  local valuebackgroundpad = 3
  if opts.valuebackgroundpad ~= nil then
    valuebackgroundpad = util.check_number(opts.valuebackgroundpad,
      "bar valuebackgroundpad", 0)
  end
  local valuebackgroundcorner = 3
  if opts.valuebackgroundcorner ~= nil then
    valuebackgroundcorner = util.check_number(opts.valuebackgroundcorner,
      "bar valuebackgroundcorner", 0)
  end
  local valuebackgroundedgecolor
  if opts.valuebackgroundedgecolor ~= nil then
    valuebackgroundedgecolor = util.check_color(
      opts.valuebackgroundedgecolor, "bar valuebackgroundedgecolor")
  end
  local valuebackgroundedgewidth = 1
  if opts.valuebackgroundedgewidth ~= nil then
    valuebackgroundedgewidth = util.check_number(
      opts.valuebackgroundedgewidth, "bar valuebackgroundedgewidth", 0)
  end
  local valuebackgroundedgealpha = 1
  if opts.valuebackgroundedgealpha ~= nil then
    valuebackgroundedgealpha = util.check_alpha(
      opts.valuebackgroundedgealpha, "bar valuebackgroundedgealpha")
  end
  local valuebackgroundlinestyle = opts.valuebackgroundlinestyle or "solid"
  if valuebackgroundlinestyle ~= "solid" and
      valuebackgroundlinestyle ~= "dashed" and
      valuebackgroundlinestyle ~= "dotted" then
    fail("bar valuebackgroundlinestyle must be solid, dashed, or dotted")
  end
  local valuebackgroundlinejoin = opts.valuebackgroundlinejoin or "miter"
  if valuebackgroundlinejoin ~= "miter" and
      valuebackgroundlinejoin ~= "round" and
      valuebackgroundlinejoin ~= "bevel" then
    fail("bar valuebackgroundlinejoin must be miter, round, or bevel")
  end
  local valuebackgroundlinecap = opts.valuebackgroundlinecap or "butt"
  if valuebackgroundlinecap ~= "round" and valuebackgroundlinecap ~= "butt" and
      valuebackgroundlinecap ~= "square" then
    fail("bar valuebackgroundlinecap must be round, butt, or square")
  end
  local valuehalocolor
  if opts.valuehalocolor ~= nil then
    valuehalocolor = util.check_color(opts.valuehalocolor,
      "bar valuehalocolor")
  end
  local valuehalowidth = 2.5
  if opts.valuehalowidth ~= nil then
    valuehalowidth = util.check_number(opts.valuehalowidth,
      "bar valuehalowidth", 0)
  end
  local valuehaloalpha = 1
  if opts.valuehaloalpha ~= nil then
    valuehaloalpha = util.check_alpha(opts.valuehaloalpha,
      "bar valuehaloalpha")
  end
  local hatch = opts.hatch
  if hatch ~= nil then
    if type(hatch) ~= "table" then
      error("bar hatch must be a table of per-series hatches", 2)
    end
    if #hatch ~= series_count then
      error("bar hatch must match the number of value series", 2)
    end
    for i = 1, #hatch do
      local value = hatch[i]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        error("bar hatch entries must be /, \\, |, -, +, x, ., or o", 2)
      end
    end
  end

  local positions = {}
  if kind == "categories" then
    for i = 1, #xv do
      positions[i] = i
    end
  else
    for i = 1, #xv do
      positions[i] = xv[i]
    end
  end

  local sorted = {}
  for i = 1, #positions do sorted[i] = positions[i] end
  table.sort(sorted)
  local spacing
  for i = 2, #sorted do
    local delta = sorted[i] - sorted[i - 1]
    if delta > 0 and (spacing == nil or delta < spacing) then
      spacing = delta
    end
  end

  local mode
  if opts.stacked then
    mode = "stacked"
  elseif opts.grouped or series_count > 1 then
    mode = "grouped"
  else
    mode = "single"
  end

  if width_fractions ~= nil and (series_count > 1 or mode ~= "single") then
    fail("bar width arrays require a single, non-grouped series")
  end
  local group_width = (spacing or 1) * width_fraction
  local bar_width = group_width
  if mode == "grouped" and series_count > 1 then
    bar_width = group_width / series_count
  end

  local yerr_components
  local bar_ecolor, bar_elinewidth, bar_capsize
  local bar_ecolors, bar_elinewidths, bar_capsizes
  local bar_elinestyles, bar_errorcapstyles
  local bar_erroralphas, bar_erroralpha
  local bar_errorevery = 1
  local bar_elinestyle = "solid"
  local bar_errorcapstyle = "round"
  if opts.yerr ~= nil then
    local raw_yerr
    if series_count == 1 then
      raw_yerr = { opts.yerr }
    else
      if type(opts.yerr) ~= "table" or #opts.yerr ~= series_count then
        fail("bar yerr must have one entry per value series")
      end
      raw_yerr = opts.yerr
    end
    yerr_components = {}
    for i = 1, series_count do
      local lower, upper, asymmetric = error_components(raw_yerr[i], #positions,
        "bar yerr[" .. i .. "]")
      yerr_components[i] = {
        lower = lower, upper = upper, asymmetric = asymmetric,
      }
    end
    if type(opts.ecolor) == "table" then
      if #opts.ecolor ~= #xv then
        fail("bar ecolor array must match the number of bars")
      end
      bar_ecolors = {}
      for i = 1, #opts.ecolor do
        bar_ecolors[i] = util.check_color(opts.ecolor[i],
          "bar ecolor[" .. i .. "]")
      end
      bar_ecolor = bar_ecolors[1]
    elseif opts.ecolor ~= nil then
      bar_ecolor = util.check_color(opts.ecolor, "bar ecolor")
    end
    bar_elinewidth = 1
    if type(opts.elinewidth) == "table" then
      if #opts.elinewidth ~= #xv then
        fail("bar elinewidth array must match the number of bars")
      end
      bar_elinewidths = {}
      for i = 1, #opts.elinewidth do
        bar_elinewidths[i] = util.check_number(opts.elinewidth[i],
          "bar elinewidth[" .. i .. "]", 0)
      end
      bar_elinewidth = bar_elinewidths[1]
    elseif opts.elinewidth ~= nil then
      bar_elinewidth = util.check_number(opts.elinewidth,
        "bar elinewidth", 0)
    end
    bar_capsize = 4
    if type(opts.capsize) == "table" then
      if #opts.capsize ~= #xv then
        fail("bar capsize array must match the number of bars")
      end
      bar_capsizes = {}
      for i = 1, #opts.capsize do
        bar_capsizes[i] = util.check_number(opts.capsize[i],
          "bar capsize[" .. i .. "]", 0)
      end
      bar_capsize = bar_capsizes[1]
    elseif opts.capsize ~= nil then
      bar_capsize = util.check_number(opts.capsize, "bar capsize", 0)
    end
    if type(opts.erroralpha) == "table" then
      if #opts.erroralpha ~= #xv then
        fail("bar erroralpha array must match the number of bars")
      end
      bar_erroralphas = {}
      for i = 1, #opts.erroralpha do
        bar_erroralphas[i] = util.check_alpha(opts.erroralpha[i],
          "bar erroralpha[" .. i .. "]")
      end
      bar_erroralpha = bar_erroralphas[1]
    elseif opts.erroralpha ~= nil then
      bar_erroralpha = util.check_alpha(opts.erroralpha, "bar erroralpha")
    end
    if opts.errorevery ~= nil then
      bar_errorevery = util.check_integer(opts.errorevery,
        "bar errorevery", 1)
    end
    bar_elinestyle = opts.elinestyle or "solid"
    if bar_elinestyle ~= "solid" and bar_elinestyle ~= "dashed" and
        bar_elinestyle ~= "dotted" then
      fail("bar elinestyle must be solid, dashed, or dotted")
    end
    bar_errorcapstyle = opts.errorcapstyle or "round"
    if bar_errorcapstyle ~= "round" and bar_errorcapstyle ~= "butt" and
        bar_errorcapstyle ~= "square" then
      fail("bar errorcapstyle must be round, butt, or square")
    end
    bar_elinestyles = parse_per_bar(opts.elinestyles, "bar elinestyles",
      function(value, name)
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail(name .. " must be solid, dashed, or dotted")
        end
        return value
      end)
    bar_errorcapstyles = parse_per_bar(opts.errorcapstyles,
      "bar errorcapstyles", function(value, name)
        if value ~= "round" and value ~= "butt" and value ~= "square" then
          fail(name .. " must be round, butt, or square")
        end
        return value
      end)
  elseif opts.ecolor ~= nil or opts.elinewidth ~= nil or
      opts.capsize ~= nil or opts.errorevery ~= nil or
      opts.erroralpha ~= nil or opts.elinestyle ~= nil or
      opts.errorcapstyle ~= nil or opts.elinestyles ~= nil or
      opts.errorcapstyles ~= nil then
    fail("bar error style options require yerr")
  end

  local styles = {}
  for i = 1, series_count do
    local meta = series_meta[i]
    local color = meta.color
    if color == nil and color_list ~= nil then color = color_list[i] end
    if color == nil then color = global_color end
    local label
    if label_list ~= nil then
      label = label_list[i]
    elseif meta.label ~= nil then
      label = meta.label
    elseif series_count == 1 then
      label = opts.label
    end
    local style = checked_style(self, {
      color = color,
      label = label,
      alpha = meta.alpha ~= nil and meta.alpha or opts.alpha,
      edgecolor = meta.edgecolor ~= nil and meta.edgecolor or opts.edgecolor,
    }, "bar")
    style.width_fraction = width_fraction
    style.linewidth = bar_linewidth
    if bar_linewidths_series ~= nil then
      style.linewidths = bar_linewidths_series[i]
    end
    if bar_edgecolors_series ~= nil then
      style.edgecolors = bar_edgecolors_series[i]
    end
    if bar_hatches_series ~= nil then
      style.hatches = bar_hatches_series[i]
    end
    if bar_linestyles_series ~= nil then
      style.linestyles = bar_linestyles_series[i]
    else
      style.linestyle = bar_linestyle
    end
    if bar_alphas_series ~= nil then
      style.alphas = bar_alphas_series[i]
    end
    if bar_edgealphas_series ~= nil then
      style.edgealphas = bar_edgealphas_series[i]
    end
    if bar_edgealpha ~= nil then
      style.edgealpha = bar_edgealpha
    end
    if bar_linealpha ~= nil then
      style.linealpha = bar_linealpha
    end
    if bar_linealphas_series ~= nil then
      style.linealphas = bar_linealphas_series[i]
    end
    style.linejoin = bar_linejoin
    if bar_linejoins_series ~= nil then
      style.linejoins = bar_linejoins_series[i]
    end
    style.linecap = bar_linecap
    if bar_linecaps_series ~= nil then
      style.linecaps = bar_linecaps_series[i]
    end
    style.corner = bar_corner
    if bar_corners_series ~= nil then
      style.corners = bar_corners_series[i]
    end
    if bar_valuecolors_series ~= nil then
      style.valuecolors = bar_valuecolors_series[i]
    end
    style.valuehalocolor = valuehalocolor
    style.valuehalowidth = valuehalowidth
    style.valuehaloalpha = valuehaloalpha
    style.valuehalocolors = bar_valuehalocolors_series and
      bar_valuehalocolors_series[i] or nil
    style.valuehalowidths = bar_valuehalowidths_series and
      bar_valuehalowidths_series[i] or nil
    style.valuehaloalphas = bar_valuehaloalphas_series and
      bar_valuehaloalphas_series[i] or nil
    style.valuebackgroundedgecolor = valuebackgroundedgecolor
    style.valuebackgroundedgewidth = valuebackgroundedgewidth
    style.valuebackgroundedgealpha = valuebackgroundedgealpha
    style.valuebackgroundedgecolors = bar_valuebackgroundedgecolors_series and
      bar_valuebackgroundedgecolors_series[i] or nil
    style.valuebackgroundedgewidths = bar_valuebackgroundedgewidths_series and
      bar_valuebackgroundedgewidths_series[i] or nil
    style.valuebackgroundcolors = bar_valuebackgroundcolors_series and
      bar_valuebackgroundcolors_series[i] or nil
    style.valuebackgroundalphas = bar_valuebackgroundalphas_series and
      bar_valuebackgroundalphas_series[i] or nil
    style.valuebackgroundpads = bar_valuebackgroundpads_series and
      bar_valuebackgroundpads_series[i] or nil
    style.valuebackgroundcorners = bar_valuebackgroundcorners_series and
      bar_valuebackgroundcorners_series[i] or nil
    style.valuebackgroundedgealphas = bar_valuebackgroundedgealphas_series and
      bar_valuebackgroundedgealphas_series[i] or nil
    style.valuebackgroundlinestyle = valuebackgroundlinestyle
    style.valuebackgroundlinestyles = bar_valuebackgroundlinestyles_series and
      bar_valuebackgroundlinestyles_series[i] or nil
    style.valuebackgroundlinejoin = valuebackgroundlinejoin
    style.valuebackgroundlinejoins = bar_valuebackgroundlinejoins_series and
      bar_valuebackgroundlinejoins_series[i] or nil
    style.valuebackgroundlinecap = valuebackgroundlinecap
    style.valuebackgroundlinecaps = bar_valuebackgroundlinecaps_series and
      bar_valuebackgroundlinecaps_series[i] or nil
    styles[i] = style
  end

  local stacked_bottoms
  if mode == "stacked" then
    local positive, negative = {}, {}
    for i = 1, #positions do
      positive[i] = 0
      negative[i] = 0
    end
    stacked_bottoms = {}
    for series_index = 1, series_count do
      local bottoms = {}
      local yv = series_values[series_index]
      for i = 1, #positions do
        local value = yv[i]
        if value >= 0 then
          bottoms[i] = positive[i]
          positive[i] = positive[i] + value
        else
          bottoms[i] = negative[i]
          negative[i] = negative[i] + value
        end
      end
      stacked_bottoms[series_index] = bottoms
    end
  end

  if kind == "categories" then
    self._category_ticks = {}
    self._category_axis = "x"
    for i = 1, #xv do
      self._category_ticks[i] = { position = i, label = xv[i] }
    end
  end

  for i = 1, series_count do
    if hatch then styles[i].hatch = hatch[i] end
    local entry = {
      kind = "bar",
      x = positions,
      y = series_values[i],
      width = bar_width,
      widths = width_fractions,
      bottom = bottoms,
      align = align,
      category = kind == "categories",
      style = styles[i],
      mode = mode,
      series_index = i,
      series_count = series_count,
      bar_colors = bar_colors_series and bar_colors_series[i] or nil,
      show_values = opts.show_values == true,
      valuecolor = valuecolor, valuesize = valuesize,
      valueweight = valueweight, valueoffset = valueoffset,
      valueoffsets = valueoffsets,
      valuesizes = valuesizes, valueweights = valueweights,
      valuealpha = valuealpha, valuealphas = valuealphas,
      valueformat = valueformat,
      valuerotation = valuerotation,
      valuebackgroundcolor = valuebackgroundcolor,
      valuebackgroundalpha = valuebackgroundalpha,
      valuebackgroundpad = valuebackgroundpad,
      valuebackgroundcorner = valuebackgroundcorner,
    }
    if mode == "grouped" then
      entry.offset = 0
      if series_count > 1 then
        if align == "edge" then
          entry.offset = -group_width / 2 + (i - 1) * bar_width
        else
          entry.offset = (i - (series_count + 1) / 2) * bar_width
        end
      end
    elseif mode == "stacked" then
      entry.bottom = stacked_bottoms[i]
    end
    if yerr_components ~= nil then
      local errors = yerr_components[i]
      entry.yerr_lower = errors.lower
      entry.yerr_upper = errors.upper
      entry.yerr_asymmetric = errors.asymmetric
      entry.ecolor = bar_ecolor or styles[i].color
      entry.ecolors = bar_ecolors
      entry.elinewidth = bar_elinewidth
      entry.elinewidths = bar_elinewidths
      entry.capsize = bar_capsize
      entry.capsizes = bar_capsizes
      entry.erroralpha = bar_erroralpha
      entry.erroralphas = bar_erroralphas
      entry.errorevery = bar_errorevery
      entry.elinestyle = bar_elinestyle
      entry.elinestyles = bar_elinestyles and bar_elinestyles[i] or nil
      entry.errorcapstyle = bar_errorcapstyle
      entry.errorcapstyles = bar_errorcapstyles and
        bar_errorcapstyles[i] or nil
    end
    self._series[#self._series + 1] = entry
  end
  return self
end

-- Render a rectangular scalar matrix as a heatmap.  opts.vmin/vmax override
-- the automatic range; opts.colorbar defaults to true.
local function checked_ticks(values, name)
  if type(values) ~= "table" or #values == 0 then
    fail(name .. " expects a non-empty table of tick values")
  end
  local result = {}
  for index = 1, #values do
    result[index] = util.check_number(values[index], name .. " value " .. index)
  end
  return result
end

-- Image extents use the matplotlib order {left, right, bottom, top}.  The
-- rectangle must be ordered so row/column cells have a positive width/height.
local function checked_extent(value, name)
  if value == nil then return nil end
  if type(value) ~= "table" or #value ~= 4 then
    fail(name .. " extent must be a {left, right, bottom, top} table")
  end
  local left = util.check_number(value[1], name .. " extent left")
  local right = util.check_number(value[2], name .. " extent right")
  local bottom = util.check_number(value[3], name .. " extent bottom")
  local top = util.check_number(value[4], name .. " extent top")
  if right <= left then
    fail(name .. " extent right must be greater than left")
  end
  if top <= bottom then
    fail(name .. " extent top must be greater than bottom")
  end
  return { left, right, bottom, top }
end

local function checked_origin(value, name)
  if value == nil then return "upper" end
  if value ~= "upper" and value ~= "lower" then
    fail(name .. " origin must be 'upper' or 'lower'")
  end
  return value
end

-- Format x-axis tick labels as calendar dates.  Values are Unix timestamps;
-- format uses os.date syntax (default "%Y-%m-%d").
-- Create a secondary y axis sharing the x axis.  The returned object exposes
-- the normal series methods (plot/scatter/errorbar) and its own ylim/yscale/
-- ylabel; it is rendered on the right side by the parent figure.
function Figure:twinx()
  if self._twin ~= nil then return self._twin end
  local twin = setmetatable({
    _parent = self,
    _series = {},
    _color_serial = 0,
    _yscale = "linear",
    _ylim = nil,
    _ylabel = nil,
    _ytick_format = nil,
    _legend_requested = false,
    _legend_opts = {
      loc = "upper right", frame = true, framealpha = 0.92,
      facecolor = "#ffffff", edgecolor = "#bbbbbb",
      borderpad = 8, handlelength = 20, fontsize = 11, markerfirst = true,
    },
  }, Figure)
  self._twin = twin
  return twin
end

-- Create a secondary x axis sharing the y axis.  The returned object supports
-- the normal series methods and its own xlim/xscale/xlabel; it renders on the
-- top side.
function Figure:twiny()
  if self._twiny ~= nil then return self._twiny end
  local twiny = setmetatable({
    _parent = self,
    _series = {},
    _color_serial = 0,
    _xscale = "linear",
    _xlim = nil,
    _xlabel = nil,
    _xtick_format = nil,
    _xdate_format = nil,
  }, Figure)
  self._twiny = twiny
  return twiny
end

function Figure:xdate(format)
  if format ~= nil and type(format) ~= "string" then
    fail("xdate format must be a string or nil")
  end
  self._xdate_format = format or "%Y-%m-%d"
  return self
end

function Figure:xticks(values, labels)
  self._xticks = { values = checked_ticks(values, "xticks"),
    labels = labels and checked_series_labels(labels, "xticks labels", #values) or nil }
  return self
end

function Figure:yticks(values, labels)
  self._yticks = { values = checked_ticks(values, "yticks"),
    labels = labels and checked_series_labels(labels, "yticks labels", #values) or nil }
  return self
end

function Figure:xtick_format(formatter)
  if type(formatter) ~= "function" then fail("xtick_format expects a function") end
  self._xtick_format = formatter
  return self
end

function Figure:ytick_format(formatter)
  if type(formatter) ~= "function" then fail("ytick_format expects a function") end
  self._ytick_format = formatter
  return self
end

function Figure:xtick_rotation(angle)
  if type(angle) ~= "number" or angle % 1 ~= 0 or angle < -90 or angle > 90 then
    fail("xtick_rotation must be an integer in [-90, 90]")
  end
  self._xtick_rotation = angle
  return self
end

function Figure:ytick_rotation(angle)
  if type(angle) ~= "number" or angle % 1 ~= 0 or angle < -90 or angle > 90 then
    fail("ytick_rotation must be an integer in [-90, 90]")
  end
  self._ytick_rotation = angle
  return self
end

function Figure:ticklabelsize(size)
  self._ticklabelsize = util.check_number(size, "ticklabelsize", 0.1)
  return self
end

function Figure:ticklabelcolor(color)
  self._ticklabelcolor = util.check_color(color, "ticklabelcolor")
  return self
end

function Figure:ticklabelweight(weight)
  if weight ~= "normal" and weight ~= "bold" then
    fail("ticklabelweight must be 'normal' or 'bold'")
  end
  self._ticklabelweight = weight
  return self
end

function Figure:tick_label_style(opts)
  opts = util.check_options(opts, {
    fontsize = true, color = true, fontweight = true,
    fontstyle = true, alpha = true, backgroundcolor = true,
    backgroundalpha = true, backgroundpad = true, backgroundcorner = true,
    backgroundedgecolor = true, backgroundedgewidth = true,
    backgroundedgealpha = true, backgroundlinestyle = true,
    backgroundlinejoin = true, backgroundlinecap = true,
    halocolor = true, halowidth = true, haloalpha = true,
  }, "tick_label_style")
  local fontsize = self._ticklabelsize or 11
  if opts.fontsize ~= nil then
    fontsize = util.check_number(opts.fontsize,
      "tick_label_style fontsize", 0.1)
  end
  local color = self._ticklabelcolor or "#222222"
  if opts.color ~= nil then
    color = util.check_color(opts.color, "tick_label_style color")
  end
  local fontweight = self._ticklabelweight or "normal"
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      fail("tick_label_style fontweight must be 'normal' or 'bold'")
    end
    fontweight = opts.fontweight
  end
  local fontstyle = self._ticklabel_fontstyle or "normal"
  if opts.fontstyle ~= nil then
    if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
      fail("tick_label_style fontstyle must be 'normal' or 'italic'")
    end
    fontstyle = opts.fontstyle
  end
  local alpha = self._ticklabel_alpha or 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, "tick_label_style alpha")
  end
  self._ticklabelsize = fontsize
  self._ticklabelcolor = color
  self._ticklabelweight = fontweight
  self._ticklabel_fontstyle = fontstyle
  self._ticklabel_alpha = alpha
  if opts.backgroundcolor ~= nil then
    self._ticklabel_backgroundcolor = util.check_color(opts.backgroundcolor,
      "tick_label_style backgroundcolor")
  end
  if opts.backgroundalpha ~= nil then
    self._ticklabel_backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "tick_label_style backgroundalpha")
  end
  if opts.backgroundpad ~= nil then
    self._ticklabel_backgroundpad = util.check_number(opts.backgroundpad,
      "tick_label_style backgroundpad", 0)
  end
  if opts.backgroundcorner ~= nil then
    self._ticklabel_backgroundcorner = util.check_number(opts.backgroundcorner,
      "tick_label_style backgroundcorner", 0)
  end
  if opts.backgroundedgecolor ~= nil then
    self._ticklabel_backgroundedgecolor = util.check_color(
      opts.backgroundedgecolor, "tick_label_style backgroundedgecolor")
  end
  if opts.backgroundedgewidth ~= nil then
    self._ticklabel_backgroundedgewidth = util.check_number(
      opts.backgroundedgewidth, "tick_label_style backgroundedgewidth", 0)
  end
  if opts.backgroundedgealpha ~= nil then
    self._ticklabel_backgroundedgealpha = util.check_alpha(
      opts.backgroundedgealpha, "tick_label_style backgroundedgealpha")
  end
  if opts.backgroundlinestyle ~= nil then
    if opts.backgroundlinestyle ~= "solid" and
        opts.backgroundlinestyle ~= "dashed" and
        opts.backgroundlinestyle ~= "dotted" then
      fail("tick_label_style backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._ticklabel_backgroundlinestyle = opts.backgroundlinestyle
  end
  if opts.backgroundlinejoin ~= nil then
    if opts.backgroundlinejoin ~= "miter" and
        opts.backgroundlinejoin ~= "round" and
        opts.backgroundlinejoin ~= "bevel" then
      fail("tick_label_style backgroundlinejoin must be miter, round, or bevel")
    end
    self._ticklabel_backgroundlinejoin = opts.backgroundlinejoin
  end
  if opts.backgroundlinecap ~= nil then
    if opts.backgroundlinecap ~= "round" and
        opts.backgroundlinecap ~= "butt" and
        opts.backgroundlinecap ~= "square" then
      fail("tick_label_style backgroundlinecap must be round, butt, or square")
    end
    self._ticklabel_backgroundlinecap = opts.backgroundlinecap
  end
  if opts.halocolor ~= nil then
    self._ticklabel_halocolor = util.check_color(opts.halocolor,
      "tick_label_style halocolor")
  end
  if opts.halowidth ~= nil then
    self._ticklabel_halowidth = util.check_number(opts.halowidth,
      "tick_label_style halowidth", 0)
  end
  if opts.haloalpha ~= nil then
    self._ticklabel_haloalpha = util.check_alpha(opts.haloalpha,
      "tick_label_style haloalpha")
  end
  return self
end

-- Horizontal bars for a single numeric series.  Category labels are placed on
-- the y axis; values extend horizontally from zero.
-- Pie/donut chart.  Values must be non-negative and sum to a positive total.
-- Basic 3-D projection: isometric-style x/y with a z offset.  This is a
-- projected 2-D plot, not a full 3-D axes implementation.
function Figure:plot3(x, y, z, opts)
  local xv = data.sequence(x, "plot3 x")
  local yv = data.sequence(y, "plot3 y")
  local zv = data.sequence(z, "plot3 z")
  if #xv ~= #yv or #xv ~= #zv then
    fail("plot3 x, y, and z must have the same length")
  end
  local px, py = {}, {}
  for i = 1, #xv do
    px[i] = xv[i] + 0.5 * zv[i]
    py[i] = yv[i] + 0.5 * zv[i]
  end
  self._projection3d = true
  return self:plot(px, py, opts)
end

function Figure:scatter3(x, y, z, opts)
  local xv = data.sequence(x, "scatter3 x")
  local yv = data.sequence(y, "scatter3 y")
  local zv = data.sequence(z, "scatter3 z")
  if #xv ~= #yv or #xv ~= #zv then
    fail("scatter3 x, y, and z must have the same length")
  end
  local px, py = {}, {}
  for i = 1, #xv do
    px[i] = xv[i] + 0.5 * zv[i]
    py[i] = yv[i] + 0.5 * zv[i]
  end
  self._projection3d = true
  return self:scatter(px, py, opts)
end

-- Fill masks are boolean arrays with one entry per band sample.
local function checked_where(value, count, name)
  if value == nil then return nil end
  if type(value) ~= "table" then
    fail(name .. " must be a table of booleans")
  end
  if #value ~= count then
    fail(string.format("%s must have one boolean per sample (%d ~= %d)",
      name, #value, count))
  end
  local result = {}
  for index = 1, count do
    if type(value[index]) ~= "boolean" then
      fail(string.format("%s[%d] must be a boolean", name, index))
    end
    result[index] = value[index]
  end
  return result
end

local function checked_interpolate(value, name)
  if value == nil then return false end
  util.check_boolean(value, name)
  return value
end

local function checked_fill_line(opts, context, default_width)
  local showline = true
  if opts.showline ~= nil then
    util.check_boolean(opts.showline, context .. " showline")
    showline = opts.showline
  end
  local linecolor = opts.linecolor
  if linecolor ~= nil then
    linecolor = util.check_color(linecolor, context .. " linecolor")
  end
  local linewidth = default_width
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth,
      context .. " linewidth", 0)
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail(context .. " linestyle must be solid, dashed, or dotted")
  end
  local linealpha = 1
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha,
      context .. " linealpha")
  end
  return { showline = showline, linecolor = linecolor,
    linewidth = linewidth, linestyle = linestyle, linealpha = linealpha }
end

function Figure:fill_between(x, y1, y2, opts)
  opts = util.check_options(opts, FILL_OPTIONS, "fill_between")
  local xv = data.sequence(x, "fill_between x")
  local lower = data.sequence(y1, "fill_between y1")
  local upper = data.sequence(y2 or y1, "fill_between y2")
  if #xv ~= #lower or #xv ~= #upper then
    fail("fill_between x, y1, and y2 must have the same length")
  end
  local where = checked_where(opts.where, #xv, "fill_between where")
  local interpolate = checked_interpolate(opts.interpolate,
    "fill_between interpolate")
  local line = checked_fill_line(opts, "fill_between", 0)
  local style = checked_style(self, opts, "fill_between")
  style.linewidth = line.linewidth
  if opts.edgealpha ~= nil then
    style.edgealpha = util.check_alpha(opts.edgealpha,
      "fill_between edgealpha")
  end
  style.linejoin = opts.linejoin or "miter"
  if style.linejoin ~= "miter" and style.linejoin ~= "round" and
      style.linejoin ~= "bevel" then
    fail("fill_between linejoin must be miter, round, or bevel")
  end
  style.linecap = opts.linecap or "butt"
  if style.linecap ~= "round" and style.linecap ~= "butt" and
      style.linecap ~= "square" then
    fail("fill_between linecap must be round, butt, or square")
  end
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("fill_between hatch must be /, \\, |, -, +, x, ., or o")
    end
    style.hatch = opts.hatch
  end
  self._series[#self._series + 1] = {
    kind = "fill", x = xv, y1 = lower, y2 = upper,
    where = where, interpolate = interpolate, style = style,
    showline = line.showline, linecolor = line.linecolor,
    linestyle = line.linestyle, linealpha = line.linealpha,
  }
  return self
end

function Figure:fill_betweenx(y, x1, x2, opts)
  opts = util.check_options(opts, FILL_OPTIONS, "fill_betweenx")
  local yv = data.sequence(y, "fill_betweenx y")
  local left = data.sequence(x1, "fill_betweenx x1")
  local right = data.sequence(x2 or x1, "fill_betweenx x2")
  if #yv ~= #left or #yv ~= #right then
    fail("fill_betweenx y, x1, and x2 must have the same length")
  end
  local where = checked_where(opts.where, #yv, "fill_betweenx where")
  local interpolate = checked_interpolate(opts.interpolate,
    "fill_betweenx interpolate")
  local line = checked_fill_line(opts, "fill_betweenx", 1)
  local style = checked_style(self, opts, "fill_betweenx")
  style.linewidth = line.linewidth
  if opts.edgealpha ~= nil then
    style.edgealpha = util.check_alpha(opts.edgealpha,
      "fill_betweenx edgealpha")
  end
  style.linejoin = opts.linejoin or "miter"
  if style.linejoin ~= "miter" and style.linejoin ~= "round" and
      style.linejoin ~= "bevel" then
    fail("fill_betweenx linejoin must be miter, round, or bevel")
  end
  style.linecap = opts.linecap or "butt"
  if style.linecap ~= "round" and style.linecap ~= "butt" and
      style.linecap ~= "square" then
    fail("fill_betweenx linecap must be round, butt, or square")
  end
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("fill_betweenx hatch must be /, \\, |, -, +, x, ., or o")
    end
    style.hatch = opts.hatch
  end
  self._series[#self._series + 1] = {
    kind = "fillx", y = yv, x1 = left, x2 = right,
    where = where, interpolate = interpolate, style = style,
    showline = line.showline, linecolor = line.linecolor,
    linestyle = line.linestyle, linealpha = line.linealpha,
  }
  return self
end

function Figure:pcolormesh(values, opts)
  return self:imshow(values, opts)
end

function Figure:pcolor(values, opts)
  return self:imshow(values, opts)
end

function Figure:contourf(values, opts)
  opts = opts or {}
  if type(opts) ~= "table" then fail("contourf options must be a table") end
  local image_opts = {
    vmin = opts.vmin, vmax = opts.vmax, colorbar = opts.colorbar,
    label = opts.label,
  }
  self:imshow(values, image_opts)
  if opts.contours ~= false then
    self:contour(values, { levels = opts.levels, color = opts.color,
      linewidth = opts.linewidth })
  end
  return self
end

function Figure:step(x, y, opts)
  opts = util.check_options(opts, STEP_OPTIONS, "step")
  local xv = data.sequence(x, "step x")
  local yv = data.sequence(y, "step y")
  if #xv ~= #yv then fail("step x and y must have the same length") end
  local where = opts.where or "pre"
  if where ~= "pre" and where ~= "post" and where ~= "mid" then
    fail("step where must be 'pre', 'post', or 'mid'")
  end
  local linewidth = opts.linewidth
  if linewidth == nil then linewidth = 2 end
  linewidth = util.check_number(linewidth, "step linewidth", 0)
  local linestyle = opts.linestyle or "solid"
  if not LINESTYLES[linestyle] then fail("invalid step linestyle") end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("step linejoin must be miter, round, or bevel")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("step linecap must be round, butt, or square")
  end
  local fill = opts.fill == true
  if opts.fill ~= nil then util.check_boolean(opts.fill, "step fill") end
  local fillalpha = 0.2
  if opts.fillalpha ~= nil then
    fillalpha = util.check_alpha(opts.fillalpha, "step fillalpha")
  end
  local fillcolor
  if opts.fillcolor ~= nil then
    fillcolor = util.check_color(opts.fillcolor, "step fillcolor")
  end
  local fillhatch
  if opts.fillhatch ~= nil then
    if type(opts.fillhatch) ~= "string" or not HATCH_TYPES[opts.fillhatch] then
      fail("step fillhatch must be /, \\, |, -, +, x, ., or o")
    end
    fillhatch = opts.fillhatch
  end
  local filledgecolor
  if opts.filledgecolor ~= nil then
    filledgecolor = util.check_color(opts.filledgecolor,
      "step filledgecolor")
  end
  local filledgewidth = 0
  if opts.filledgewidth ~= nil then
    filledgewidth = util.check_number(opts.filledgewidth,
      "step filledgewidth", 0)
  end
  local filllinestyle = "solid"
  if opts.filllinestyle ~= nil then
    filllinestyle = opts.filllinestyle
    if filllinestyle ~= "solid" and filllinestyle ~= "dashed" and
        filllinestyle ~= "dotted" then
      fail("step filllinestyle must be solid, dashed, or dotted")
    end
  end
  local filledgealpha = 1
  if opts.filledgealpha ~= nil then
    filledgealpha = util.check_alpha(opts.filledgealpha,
      "step filledgealpha")
  end
  local filllinejoin = opts.filllinejoin or "miter"
  if filllinejoin ~= "miter" and filllinejoin ~= "round" and
      filllinejoin ~= "bevel" then
    fail("step filllinejoin must be miter, round, or bevel")
  end
  local filllinecap = opts.filllinecap or "butt"
  if filllinecap ~= "round" and filllinecap ~= "butt" and
      filllinecap ~= "square" then
    fail("step filllinecap must be round, butt, or square")
  end
  local style = checked_style(self, opts, "step")
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.linejoin = linejoin
  style.linecap = linecap
  self._series[#self._series + 1] = {
    kind = "step", x = xv, y = yv, where = where,
    fill = fill, fillalpha = fillalpha, style = style,
    fillcolor = fillcolor or style.color, fillhatch = fillhatch,
    filledgecolor = filledgecolor, filledgewidth = filledgewidth,
    filledgealpha = filledgealpha,
    filllinestyle = filllinestyle,
    filllinejoin = filllinejoin, filllinecap = filllinecap,
  }
  return self
end

function Figure:stem(x, y, opts)
  opts = util.check_options(opts, STEM_OPTIONS, "stem")
  local xv = data.sequence(x, "stem x")
  local yv = data.sequence(y, "stem y")
  if #xv ~= #yv then fail("stem x and y must have the same length") end
  local linewidths
  local linewidth = opts.linewidth or 1.5
  if opts.linewidths ~= nil then linewidth = opts.linewidths end
  if type(linewidth) == "table" then
    if #linewidth ~= #xv then
      fail("stem linewidth array must match the number of points")
    end
    linewidths = {}
    for index = 1, #xv do
      linewidths[index] = util.check_number(linewidth[index],
        "stem linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  else
    linewidth = util.check_number(linewidth, "stem linewidth", 0)
  end
  local markersizes
  local markersize = opts.markersize or 4
  if opts.markersizes ~= nil then
    if type(opts.markersizes) ~= "table" or #opts.markersizes ~= #xv then
      fail("stem markersizes must match the number of points")
    end
    markersizes = {}
    for index = 1, #xv do
      markersizes[index] = util.check_number(opts.markersizes[index],
        "stem markersizes[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  elseif type(markersize) == "table" then
    if #markersize ~= #xv then
      fail("stem markersize array must match the number of points")
    end
    markersizes = {}
    for index = 1, #markersize do
      markersizes[index] = util.check_number(markersize[index],
        "stem markersize[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  else
    markersize = util.check_number(markersize, "stem markersize", 0.1)
  end
  local marker = "circle"
  if opts.marker ~= nil then marker = checked_marker(opts.marker, "stem") end
  local linestyle = opts.linestyle or "solid"
  if not LINESTYLES[linestyle] then
    fail("stem linestyle must be one of solid, dashed, dotted, or none")
  end
  local base = 0
  if opts.base ~= nil then
    base = util.check_number(opts.base, "stem base")
  end
  local orientation = opts.orientation or "vertical"
  if orientation ~= "vertical" and orientation ~= "horizontal" then
    fail("stem orientation must be 'vertical' or 'horizontal'")
  end
  local style_opts = opts
  local markerfacecolors
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= #xv then
      fail("stem markerfacecolors must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolors[index],
        "stem markerfacecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #xv then
      fail("stem markerfacecolor array must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #opts.markerfacecolor do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "stem markerfacecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  end
  local markeredgewidths
  if opts.markeredgewidths ~= nil then
    if type(opts.markeredgewidths) ~= "table" or
        #opts.markeredgewidths ~= #xv then
      fail("stem markeredgewidths must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #xv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidths[index],
        "stem markeredgewidths[" .. index .. "]", 0)
    end
  else
    markeredgewidths = checked_marker_widths(opts.markeredgewidth, #xv,
      "stem")
  end
  if markeredgewidths ~= nil then
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgewidth = markeredgewidths[1]
  end
  local function copy_opts()
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
  end
  local stem_colors
  if type(opts.colors) == "table" then
    if #opts.colors ~= #xv then
      fail("stem colors array must match the number of points")
    end
    stem_colors = {}
    for index = 1, #opts.colors do
      stem_colors[index] = util.check_color(opts.colors[index],
        "stem colors[" .. index .. "]")
    end
    copy_opts()
    style_opts.color = stem_colors[1]
  end
  local stem_linestyles
  if type(opts.linestyles) == "table" then
    if #opts.linestyles ~= #xv then
      fail("stem linestyles array must match the number of points")
    end
    stem_linestyles = {}
    for index = 1, #opts.linestyles do
      if not LINESTYLES[opts.linestyles[index]] then
        fail("stem linestyles must be solid, dashed, dotted, or none")
      end
      stem_linestyles[index] = opts.linestyles[index]
    end
    copy_opts()
    style_opts.linestyle = stem_linestyles[1]
  end
  local stem_markers
  if type(opts.markers) == "table" then
    if #opts.markers ~= #xv then
      fail("stem markers array must match the number of points")
    end
    stem_markers = {}
    for index = 1, #opts.markers do
      stem_markers[index] = checked_marker(opts.markers[index], "stem")
    end
    copy_opts()
    style_opts.marker = stem_markers[1]
  end
  local stem_alphas
  local stem_alpha = opts.alpha or 1
  if type(stem_alpha) == "table" then
    if #stem_alpha ~= #xv then
      fail("stem alpha array must match the number of points")
    end
    stem_alphas = {}
    for index = 1, #stem_alpha do
      stem_alphas[index] = util.check_alpha(stem_alpha[index],
        "stem alpha[" .. index .. "]")
    end
    stem_alpha = stem_alphas[1]
    copy_opts()
    style_opts.alpha = stem_alpha
  end
  local markeredgecolors
  if type(opts.markeredgecolors) == "table" then
    if #opts.markeredgecolors ~= #xv then
      fail("stem markeredgecolors array must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #opts.markeredgecolors do
      markeredgecolors[index] = util.check_color(opts.markeredgecolors[index],
        "stem markeredgecolors[" .. index .. "]")
    end
    copy_opts()
    style_opts.markeredgecolor = markeredgecolors[1]
  end
  local markeredgealpha
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "stem markeredgealpha")
  end
  local markeredgealphas
  if opts.markeredgealphas ~= nil then
    if type(opts.markeredgealphas) ~= "table" or
        #opts.markeredgealphas ~= #xv then
      fail("stem markeredgealphas must match the number of points")
    end
    markeredgealphas = {}
    for index = 1, #xv do
      markeredgealphas[index] = util.check_alpha(opts.markeredgealphas[index],
        "stem markeredgealphas[" .. index .. "]")
    end
  end
  local markeredgejoins
  if opts.markeredgejoins ~= nil then
    if type(opts.markeredgejoins) ~= "table" or
        #opts.markeredgejoins ~= #xv then
      fail("stem markeredgejoins must match the number of points")
    end
    markeredgejoins = {}
    for index = 1, #xv do
      markeredgejoins[index] = checked_marker_join(
        opts.markeredgejoins[index], "stem",
        "markeredgejoins[" .. index .. "]")
    end
  end
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "stem",
      "markeredgecap")
  end
  local markeredgecaps
  if opts.markeredgecaps ~= nil then
    if type(opts.markeredgecaps) ~= "table" or
        #opts.markeredgecaps ~= #xv then
      fail("stem markeredgecaps must match the number of points")
    end
    markeredgecaps = {}
    for index = 1, #xv do
      markeredgecaps[index] = checked_marker_cap(
        opts.markeredgecaps[index], "stem",
        "markeredgecaps[" .. index .. "]")
    end
  end
  local markeredgelinestyles
  if opts.markeredgelinestyles ~= nil then
    if type(opts.markeredgelinestyles) ~= "table" or
        #opts.markeredgelinestyles ~= #xv then
      fail("stem markeredgelinestyles must match the number of points")
    end
    markeredgelinestyles = {}
    for index = 1, #xv do
      markeredgelinestyles[index] = checked_marker_linestyle(
        opts.markeredgelinestyles[index], "stem",
        "markeredgelinestyles[" .. index .. "]")
    end
  end
  local capstyle
  if opts.capstyle ~= nil then
    if opts.capstyle ~= "round" and opts.capstyle ~= "butt" and
        opts.capstyle ~= "square" then
      fail("stem capstyle must be round, butt, or square")
    end
    capstyle = opts.capstyle
  end
  local capstyles
  if opts.capstyles ~= nil then
    if type(opts.capstyles) ~= "table" or #opts.capstyles ~= #xv then
      fail("stem capstyles must match the number of points")
    end
    capstyles = {}
    for index = 1, #xv do
      local value = opts.capstyles[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("stem capstyles must be round, butt, or square")
      end
      capstyles[index] = value
    end
  end
  local markerfillalpha
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "stem markerfillalpha")
  end
  local markerfillalphas
  if opts.markerfillalphas ~= nil then
    if type(opts.markerfillalphas) ~= "table" or
        #opts.markerfillalphas ~= #xv then
      fail("stem markerfillalphas must match the number of points")
    end
    markerfillalphas = {}
    for index = 1, #xv do
      markerfillalphas[index] = util.check_alpha(opts.markerfillalphas[index],
        "stem markerfillalphas[" .. index .. "]")
    end
  end
  local markerangle = 0
  if opts.markerangle ~= nil then
    markerangle = util.check_number(opts.markerangle, "stem markerangle")
  end
  local markerangles
  if opts.markerangles ~= nil then
    if type(opts.markerangles) ~= "table" or #opts.markerangles ~= #xv then
      fail("stem markerangles must match the number of points")
    end
    markerangles = {}
    for index = 1, #xv do
      markerangles[index] = util.check_number(opts.markerangles[index],
        "stem markerangles[" .. index .. "]")
    end
    markerangle = markerangles[1]
  end
  local showbaseline = opts.showbaseline == true
  if opts.showbaseline ~= nil then
    util.check_boolean(opts.showbaseline, "stem showbaseline")
  end
  local baselinecolor = "#555555"
  if opts.baselinecolor ~= nil then
    baselinecolor = util.check_color(opts.baselinecolor,
      "stem baselinecolor")
  end
  local baselinelinewidth = 1
  if opts.baselinelinewidth ~= nil then
    baselinelinewidth = util.check_number(opts.baselinelinewidth,
      "stem baselinelinewidth", 0)
  end
  local baselinelinestyle = "dashed"
  if opts.baselinelinestyle ~= nil then
    baselinelinestyle = opts.baselinelinestyle
    if baselinelinestyle ~= "solid" and baselinelinestyle ~= "dashed" and
        baselinelinestyle ~= "dotted" then
      fail("stem baselinelinestyle must be solid, dashed, or dotted")
    end
  end
  local baselinealpha = 1
  if opts.baselinealpha ~= nil then
    baselinealpha = util.check_alpha(opts.baselinealpha,
      "stem baselinealpha")
  end
  local style = checked_style(self, style_opts, "stem")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("stem markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= #xv then
      fail("stem markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, #xv do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("stem markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "stem linealpha")
  end
  style.linewidth = linewidth
  style.linewidths = linewidths
  style.linestyle = linestyle
  style.marker = marker
  style.markersize = markersize
  style.markersizes = markersizes
  checked_marker_style(style_opts, "stem", style)
  style.markeredgewidths = markeredgewidths
  style.markerfacecolors = markerfacecolors
  style.markeredgecolors = markeredgecolors
  style.markeredgealpha = markeredgealpha
  style.markeredgealphas = markeredgealphas
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyles = markeredgelinestyles
  style.capstyle = capstyle
  style.capstyles = capstyles
  style.markerfillalpha = markerfillalpha
  style.markerfillalphas = markerfillalphas
  style.markerangle = markerangle
  style.markerangles = markerangles
  style.colors = stem_colors
  style.linestyles = stem_linestyles
  style.markers = stem_markers
  style.alphas = stem_alphas
  self._series[#self._series + 1] = {
    kind = "stem", x = xv, y = yv, base = base,
    orientation = orientation, style = style,
    showbaseline = showbaseline, baselinecolor = baselinecolor,
    baselinelinewidth = baselinelinewidth,
    baselinelinestyle = baselinelinestyle, baselinealpha = baselinealpha,
  }
  return self
end

function Figure:stackplot(x, series, opts)
  opts = util.check_options(opts, STACK_OPTIONS, "stackplot")
  if type(series) ~= "table" or #series == 0 then
    fail("stackplot expects a non-empty table of series")
  end
  local xv = data.sequence(x, "stackplot x")
  local labels = opts.labels
  if labels ~= nil and (type(labels) ~= "table" or #labels ~= #series) then
    fail("stackplot labels must match the number of series")
  end
  local colors_list = opts.colors
  if colors_list ~= nil and (type(colors_list) ~= "table" or
      #colors_list ~= #series) then
    fail("stackplot colors must match the number of series")
  end
  local function per_series_list(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #series then
      fail(name .. " must match the number of series")
    end
    return value
  end
  local alphas = per_series_list(opts.alphas, "stackplot alphas")
  local alpha = opts.alpha or 0.8
  if type(alpha) == "table" then
    if #alpha ~= #series then
      fail("stackplot alpha must match the number of series")
    end
    if alphas ~= nil then
      fail("stackplot alphas cannot be combined with alpha arrays")
    end
    alphas = alpha
  else
    alpha = util.check_alpha(alpha, "stackplot alpha")
  end
  if alphas ~= nil then
    local checked = {}
    for index = 1, #alphas do
      checked[index] = util.check_alpha(alphas[index],
        "stackplot alphas[" .. index .. "]")
    end
    alphas = checked
  end
  local edgecolors = per_series_list(opts.edgecolors, "stackplot edgecolors")
  if edgecolors ~= nil then
    local checked = {}
    for index = 1, #edgecolors do
      checked[index] = util.check_color(edgecolors[index],
        "stackplot edgecolors[" .. index .. "]")
    end
    edgecolors = checked
  end
  local linewidths = per_series_list(opts.linewidths, "stackplot linewidths")
  if linewidths ~= nil then
    local checked = {}
    for index = 1, #linewidths do
      checked[index] = util.check_number(linewidths[index],
        "stackplot linewidths[" .. index .. "]", 0)
    end
    linewidths = checked
  end
  local linestyles = per_series_list(opts.linestyles, "stackplot linestyles")
  if linestyles ~= nil then
    local checked = {}
    for index = 1, #linestyles do
      local value = linestyles[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail("stackplot linestyles must be solid, dashed, or dotted")
      end
      checked[index] = value
    end
    linestyles = checked
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "stackplot edgealpha")
  end
  local edgealphas = per_series_list(opts.edgealphas, "stackplot edgealphas")
  if edgealphas ~= nil then
    local checked = {}
    for index = 1, #edgealphas do
      checked[index] = util.check_alpha(edgealphas[index],
        "stackplot edgealphas[" .. index .. "]")
    end
    edgealphas = checked
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("stackplot linejoin must be miter, round, or bevel")
  end
  local linejoins = per_series_list(opts.linejoins, "stackplot linejoins")
  if linejoins ~= nil then
    local checked = {}
    for index = 1, #linejoins do
      local value = linejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("stackplot linejoins must be miter, round, or bevel")
      end
      checked[index] = value
    end
    linejoins = checked
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("stackplot linecap must be round, butt, or square")
  end
  local linecaps = per_series_list(opts.linecaps, "stackplot linecaps")
  if linecaps ~= nil then
    local checked = {}
    for index = 1, #linecaps do
      local value = linecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("stackplot linecaps must be round, butt, or square")
      end
      checked[index] = value
    end
    linecaps = checked
  end
  local linealpha = 1
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha, "stackplot linealpha")
  end
  local linealphas = per_series_list(opts.linealphas, "stackplot linealphas")
  if linealphas ~= nil then
    local checked = {}
    for index = 1, #linealphas do
      checked[index] = util.check_alpha(linealphas[index],
        "stackplot linealphas[" .. index .. "]")
    end
    linealphas = checked
  end
  local linewidth = nil
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "stackplot linewidth", 0)
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("stackplot linestyle must be solid, dashed, or dotted")
  end
  local hatch = opts.hatch
  if hatch ~= nil then
    if type(hatch) ~= "string" or not HATCH_TYPES[hatch] then
      fail("stackplot hatch must be /, \\, |, -, +, x, ., or o")
    end
  end
  local hatches = per_series_list(opts.hatches, "stackplot hatches")
  if hatches ~= nil then
    local checked = {}
    for index = 1, #hatches do
      local value = hatches[index]
      if value == "none" then value = false end
      if value ~= false and (type(value) ~= "string" or
          not HATCH_TYPES[value]) then
        fail("stackplot hatches must be /, \\, |, -, +, x, ., o, none, or false")
      end
      checked[index] = value
    end
    hatches = checked
  end
  local baseline = opts.baseline or "zero"
  if baseline ~= "zero" and baseline ~= "sym" and baseline ~= "wiggle" then
    fail("stackplot baseline must be 'zero', 'sym', or 'wiggle'")
  end

  local values_list = {}
  for index, values in ipairs(series) do
    local yv = data.sequence(values, "stackplot series " .. index)
    if #yv ~= #xv then fail("stackplot series must match x length") end
    values_list[index] = yv
  end

  -- The baseline modes shift the complete stack at each x while preserving
  -- every layer's thickness.  "sym" centers the total; "wiggle" centers the
  -- average of the cumulative layer boundaries.
  local shifts = {}
  for point = 1, #xv do shifts[point] = 0 end
  if baseline ~= "zero" then
    for point = 1, #xv do
      local total = 0
      local cumulative = 0
      local cumulative_sum = 0
      for index = 1, #values_list do
        total = total + values_list[index][point]
        if index < #values_list then
          cumulative = cumulative + values_list[index][point]
          cumulative_sum = cumulative_sum + cumulative
        end
      end
      if baseline == "sym" then
        shifts[point] = -total / 2
      else
        shifts[point] = -(total + cumulative_sum) / (#values_list + 1)
      end
    end
  end

  local bottom = {}
  for i = 1, #xv do bottom[i] = shifts[i] end
  for index, yv in ipairs(values_list) do
    local top = {}
    for i = 1, #xv do top[i] = bottom[i] + yv[i] end
    local color = colors_list and util.check_color(colors_list[index],
      "stackplot colors[" .. index .. "]") or colors.next(self._color_serial)
    if colors_list == nil then self._color_serial = self._color_serial + 1 end
    local style_hatch = nil
    if hatches ~= nil then style_hatch = hatches[index] end
    local layer_hatch = hatch
    if style_hatch ~= nil then layer_hatch = style_hatch end
    self._series[#self._series + 1] = {
      kind = "fill",
      x = xv,
      y1 = { unpack(bottom) },
      y2 = top,
      stack_baseline = baseline,
      stack_index = index,
      stack_shift = shifts,
      linealpha = linealphas and linealphas[index] or linealpha,
      style = { color = color, label = labels and labels[index],
        alpha = alphas and alphas[index] or alpha,
        edgecolor = edgecolors and edgecolors[index] or
          (opts.edgecolor and util.check_color(opts.edgecolor,
            "stackplot edgecolor") or nil),
        linewidth = linewidths and linewidths[index] or linewidth,
        linestyle = linestyles and linestyles[index] or linestyle,
        linejoin = linejoins and linejoins[index] or linejoin,
        linecap = linecaps and linecaps[index] or linecap,
        hatch = layer_hatch,
        edgealpha = edgealphas and edgealphas[index] or edgealpha,
      },
    }
    bottom = top
  end
  return self
end

function Figure:pie(values, opts)
  if self._polar ~= nil then
    fail("cannot combine pie and polar plots in one figure")
  end
  opts = util.check_options(opts, PIE_OPTIONS, "pie")
  local values_v = data.sequence(values, "pie values")
  if #values_v == 0 then fail("pie values must be non-empty") end
  local total = 0
  for _, value in ipairs(values_v) do
    if value < 0 then fail("pie values must be non-negative") end
    total = total + value
  end
  if total <= 0 then fail("pie values must have a positive total") end
  local labels = nil
  if opts.labels ~= nil then
    labels = data.labels(opts.labels, "pie labels")
    if #labels ~= #values_v then
      fail("pie labels must match the number of values")
    end
  end
  local colors_list = {}
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #values_v then
      fail("pie colors must have one entry per value")
    end
    for i = 1, #opts.colors do
      colors_list[i] = util.check_color(opts.colors[i], "pie colors[" .. i .. "]")
    end
  else
    for i = 1, #values_v do colors_list[i] = colors.next(i - 1) end
  end
  local startangle = opts.startangle
  if startangle == nil then startangle = 90 end
  startangle = util.check_number(startangle, "pie startangle")
  local radius = opts.radius
  if radius == nil then radius = 0.34 end
  radius = util.check_number(radius, "pie radius", 0.05, 0.5)
  local inner = opts.inner_radius
  if inner == nil then inner = 0 end
  inner = util.check_number(inner, "pie inner_radius", 0, 0.95)
  local autopct = opts.autopct
  if autopct == nil then autopct = false end
  if autopct ~= false and autopct ~= true and type(autopct) ~= "string" then
    fail("pie autopct must be false, true, or a format string")
  end
  local legend = opts.legend
  if legend == nil then legend = true end
  util.check_boolean(legend, "pie legend")
  local explode = {}
  if opts.explode == nil then
    for index = 1, #values_v do explode[index] = 0 end
  elseif type(opts.explode) == "number" then
    local amount = util.check_number(opts.explode, "pie explode", 0, 0.5)
    for index = 1, #values_v do explode[index] = amount end
  elseif type(opts.explode) == "table" then
    if #opts.explode ~= #values_v then
      fail("pie explode must have one entry per value")
    end
    for index = 1, #values_v do
      explode[index] = util.check_number(opts.explode[index],
        "pie explode[" .. index .. "]", 0, 0.5)
    end
  else
    fail("pie explode must be a number or a table")
  end
  local shadows
  local shadow = false
  if type(opts.shadow) == "table" then
    if #opts.shadow ~= #values_v then
      fail("pie shadow array must have one entry per slice")
    end
    shadows = {}
    for index = 1, #opts.shadow do
      util.check_boolean(opts.shadow[index],
        "pie shadow[" .. index .. "]")
      shadows[index] = opts.shadow[index]
    end
    shadow = shadows[1]
  elseif opts.shadow ~= nil then
    util.check_boolean(opts.shadow, "pie shadow")
    shadow = opts.shadow == true
  end
  local shadow_color = "#000000"
  if opts.shadow_color ~= nil then
    shadow_color = util.check_color(opts.shadow_color, "pie shadow_color")
  end
  local shadow_alpha = 0.18
  if opts.shadow_alpha ~= nil then
    shadow_alpha = util.check_alpha(opts.shadow_alpha, "pie shadow_alpha")
  end
  local shadow_dx = 4
  if opts.shadow_dx ~= nil then
    shadow_dx = util.check_number(opts.shadow_dx, "pie shadow_dx")
  end
  local shadow_dy = 4
  if opts.shadow_dy ~= nil then
    shadow_dy = util.check_number(opts.shadow_dy, "pie shadow_dy")
  end
  local function shadow_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #values_v then
      fail("pie " .. name .. " must have one entry per slice")
    end
    local out = {}
    for index = 1, #values_v do
      out[index] = checker(value[index],
        "pie " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local shadow_edgecolor
  if opts.shadow_edgecolor ~= nil then
    shadow_edgecolor = util.check_color(opts.shadow_edgecolor,
      "pie shadow_edgecolor")
  end
  local shadow_edgewidth = 0
  if opts.shadow_edgewidth ~= nil then
    shadow_edgewidth = util.check_number(opts.shadow_edgewidth,
      "pie shadow_edgewidth", 0)
  end
  local shadow_edgealpha = 1
  if opts.shadow_edgealpha ~= nil then
    shadow_edgealpha = util.check_alpha(opts.shadow_edgealpha,
      "pie shadow_edgealpha")
  end
  local shadow_colors = shadow_array(opts.shadow_colors, "shadow_colors",
    util.check_color)
  local shadow_alphas = shadow_array(opts.shadow_alphas, "shadow_alphas",
    util.check_alpha)
  local shadow_hatch
  if opts.shadow_hatch ~= nil then
    if type(opts.shadow_hatch) ~= "string" or not HATCH_TYPES[opts.shadow_hatch] then
      fail("pie shadow_hatch must be /, \\, |, -, +, x, ., or o")
    end
    shadow_hatch = opts.shadow_hatch
  end
  local shadow_hatches
  if opts.shadow_hatches ~= nil then
    if type(opts.shadow_hatches) ~= "table" or #opts.shadow_hatches ~= #values_v then
      fail("pie shadow_hatches must have one entry per slice")
    end
    shadow_hatches = {}
    for index = 1, #values_v do
      local value = opts.shadow_hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("pie shadow_hatches must be /, \\, |, -, +, x, ., or o")
      end
      shadow_hatches[index] = value
    end
  end
  local shadow_offsets = shadow_array(opts.shadow_offsets, "shadow_offsets",
    function(value, name)
      if type(value) ~= "table" or #value ~= 2 then
        fail(name .. " must be a {dx, dy} table")
      end
      return { util.check_number(value[1], name .. " dx"),
        util.check_number(value[2], name .. " dy") }
    end)
  local shadow_edgecolors = shadow_array(opts.shadow_edgecolors,
    "shadow_edgecolors", util.check_color)
  local shadow_edgewidths = shadow_array(opts.shadow_edgewidths,
    "shadow_edgewidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local shadow_edgealphas = shadow_array(opts.shadow_edgealphas,
    "shadow_edgealphas", util.check_alpha)
  local edgecolor = opts.edgecolor and
    util.check_color(opts.edgecolor, "pie edgecolor") or "#ffffff"
  local edgecolors
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or
        #opts.edgecolors ~= #values_v then
      fail("pie edgecolors must have one entry per slice")
    end
    edgecolors = {}
    for index = 1, #opts.edgecolors do
      edgecolors[index] = util.check_color(opts.edgecolors[index],
        "pie edgecolors[" .. index .. "]")
    end
  end
  local linewidths
  local linewidth = 1.5
  if type(opts.linewidth) == "table" then
    if #opts.linewidth ~= #values_v then
      fail("pie linewidth array must have one entry per slice")
    end
    linewidths = {}
    for index = 1, #opts.linewidth do
      linewidths[index] = util.check_number(opts.linewidth[index],
        "pie linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "pie linewidth", 0)
  end
  local hatches
  if opts.hatch ~= nil then
    if type(opts.hatch) == "string" then
      if not HATCH_TYPES[opts.hatch] then
        fail("pie hatch must be /, \\, |, -, +, x, ., or o")
      end
      hatches = {}
      for index = 1, #values_v do hatches[index] = opts.hatch end
    elseif type(opts.hatch) == "table" then
      if #opts.hatch ~= #values_v then
        fail("pie hatch array must have one entry per slice")
      end
      hatches = {}
      for index = 1, #opts.hatch do
        if not HATCH_TYPES[opts.hatch[index]] then
          fail("pie hatch must be /, \\, |, -, +, x, ., or o")
        end
        hatches[index] = opts.hatch[index]
      end
    else
      fail("pie hatch must be a string or a table")
    end
  end
  local labelsizes
  local labelsize = 12
  if type(opts.labelsize) == "table" then
    if #opts.labelsize ~= #values_v then
      fail("pie labelsize array must have one entry per slice")
    end
    labelsizes = {}
    for index = 1, #opts.labelsize do
      labelsizes[index] = util.check_number(opts.labelsize[index],
        "pie labelsize[" .. index .. "]", 0.1)
    end
    labelsize = labelsizes[1]
  elseif opts.labelsize ~= nil then
    labelsize = util.check_number(opts.labelsize, "pie labelsize", 0.1)
  end
  local labelcolors
  local labelcolor = "#222222"
  if type(opts.labelcolor) == "table" then
    if #opts.labelcolor ~= #values_v then
      fail("pie labelcolor array must have one entry per slice")
    end
    labelcolors = {}
    for index = 1, #opts.labelcolor do
      labelcolors[index] = util.check_color(opts.labelcolor[index],
        "pie labelcolor[" .. index .. "]")
    end
    labelcolor = labelcolors[1]
  elseif opts.labelcolor ~= nil then
    labelcolor = util.check_color(opts.labelcolor, "pie labelcolor")
  end
  local labelbackgroundcolor
  if opts.labelbackgroundcolor ~= nil then
    labelbackgroundcolor = util.check_color(opts.labelbackgroundcolor,
      "pie labelbackgroundcolor")
  end
  local labelbackgroundalpha = 0.9
  if opts.labelbackgroundalpha ~= nil then
    labelbackgroundalpha = util.check_alpha(opts.labelbackgroundalpha,
      "pie labelbackgroundalpha")
  end
  local labelbackgroundpad = 2
  if opts.labelbackgroundpad ~= nil then
    labelbackgroundpad = util.check_number(opts.labelbackgroundpad,
      "pie labelbackgroundpad", 0)
  end
  local labelbackgroundcorner = 2
  if opts.labelbackgroundcorner ~= nil then
    labelbackgroundcorner = util.check_number(opts.labelbackgroundcorner,
      "pie labelbackgroundcorner", 0)
  end
  local labelbackgroundedgecolor
  if opts.labelbackgroundedgecolor ~= nil then
    labelbackgroundedgecolor = util.check_color(opts.labelbackgroundedgecolor,
      "pie labelbackgroundedgecolor")
  end
  local labelbackgroundedgewidth = 1
  if opts.labelbackgroundedgewidth ~= nil then
    labelbackgroundedgewidth = util.check_number(opts.labelbackgroundedgewidth,
      "pie labelbackgroundedgewidth", 0)
  end
  local pctbackgroundcolor
  if opts.pctbackgroundcolor ~= nil then
    pctbackgroundcolor = util.check_color(opts.pctbackgroundcolor,
      "pie pctbackgroundcolor")
  end
  local pctbackgroundalpha = 0.9
  if opts.pctbackgroundalpha ~= nil then
    pctbackgroundalpha = util.check_alpha(opts.pctbackgroundalpha,
      "pie pctbackgroundalpha")
  end
  local pctbackgroundpad = 2
  if opts.pctbackgroundpad ~= nil then
    pctbackgroundpad = util.check_number(opts.pctbackgroundpad,
      "pie pctbackgroundpad", 0)
  end
  local pctbackgroundcorner = 2
  if opts.pctbackgroundcorner ~= nil then
    pctbackgroundcorner = util.check_number(opts.pctbackgroundcorner,
      "pie pctbackgroundcorner", 0)
  end
  local pctbackgroundedgecolor
  if opts.pctbackgroundedgecolor ~= nil then
    pctbackgroundedgecolor = util.check_color(opts.pctbackgroundedgecolor,
      "pie pctbackgroundedgecolor")
  end
  local pctbackgroundedgewidth = 1
  if opts.pctbackgroundedgewidth ~= nil then
    pctbackgroundedgewidth = util.check_number(opts.pctbackgroundedgewidth,
      "pie pctbackgroundedgewidth", 0)
  end
  local pctbackgroundedgealpha = 1
  if opts.pctbackgroundedgealpha ~= nil then
    pctbackgroundedgealpha = util.check_alpha(opts.pctbackgroundedgealpha,
      "pie pctbackgroundedgealpha")
  end
  local pctbackgroundlinestyle = opts.pctbackgroundlinestyle or "solid"
  if pctbackgroundlinestyle ~= "solid" and
      pctbackgroundlinestyle ~= "dashed" and
      pctbackgroundlinestyle ~= "dotted" then
    fail("pie pctbackgroundlinestyle must be solid, dashed, or dotted")
  end
  local pctbackgroundlinejoin = opts.pctbackgroundlinejoin or "miter"
  if pctbackgroundlinejoin ~= "miter" and
      pctbackgroundlinejoin ~= "round" and
      pctbackgroundlinejoin ~= "bevel" then
    fail("pie pctbackgroundlinejoin must be miter, round, or bevel")
  end
  local pctbackgroundlinecap = opts.pctbackgroundlinecap or "butt"
  if pctbackgroundlinecap ~= "round" and pctbackgroundlinecap ~= "butt" and
      pctbackgroundlinecap ~= "square" then
    fail("pie pctbackgroundlinecap must be round, butt, or square")
  end
  local labelbackgroundedgealpha = 1
  if opts.labelbackgroundedgealpha ~= nil then
    labelbackgroundedgealpha = util.check_alpha(
      opts.labelbackgroundedgealpha, "pie labelbackgroundedgealpha")
  end
  local labelbackgroundlinestyle = opts.labelbackgroundlinestyle or "solid"
  if labelbackgroundlinestyle ~= "solid" and
      labelbackgroundlinestyle ~= "dashed" and
      labelbackgroundlinestyle ~= "dotted" then
    fail("pie labelbackgroundlinestyle must be solid, dashed, or dotted")
  end
  local labelbackgroundlinejoin = opts.labelbackgroundlinejoin or "miter"
  if labelbackgroundlinejoin ~= "miter" and
      labelbackgroundlinejoin ~= "round" and
      labelbackgroundlinejoin ~= "bevel" then
    fail("pie labelbackgroundlinejoin must be miter, round, or bevel")
  end
  local labelbackgroundlinecap = opts.labelbackgroundlinecap or "butt"
  if labelbackgroundlinecap ~= "round" and labelbackgroundlinecap ~= "butt" and
      labelbackgroundlinecap ~= "square" then
    fail("pie labelbackgroundlinecap must be round, butt, or square")
  end
  local labelhalocolor
  if opts.labelhalocolor ~= nil then
    labelhalocolor = util.check_color(opts.labelhalocolor,
      "pie labelhalocolor")
  end
  local labelhalowidth = 2.5
  if opts.labelhalowidth ~= nil then
    labelhalowidth = util.check_number(opts.labelhalowidth,
      "pie labelhalowidth", 0)
  end
  local pcthalocolor
  if opts.pcthalocolor ~= nil then
    pcthalocolor = util.check_color(opts.pcthalocolor,
      "pie pcthalocolor")
  end
  local pcthalowidth = 2.5
  if opts.pcthalowidth ~= nil then
    pcthalowidth = util.check_number(opts.pcthalowidth,
      "pie pcthalowidth", 0)
  end
  local haloalpha = 1
  if opts.haloalpha ~= nil then
    haloalpha = util.check_alpha(opts.haloalpha, "pie haloalpha")
  end
  local function pie_halo_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #values_v then
      fail("pie " .. name .. " must have one entry per slice")
    end
    local out = {}
    for index = 1, #values_v do
      out[index] = checker(value[index],
        "pie " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local pctbackgroundcolors = pie_halo_array(opts.pctbackgroundcolors,
    "pctbackgroundcolors", util.check_color)
  local pctbackgroundalphas = pie_halo_array(opts.pctbackgroundalphas,
    "pctbackgroundalphas", util.check_alpha)
  local pctbackgroundpads = pie_halo_array(opts.pctbackgroundpads,
    "pctbackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local pctbackgroundcorners = pie_halo_array(opts.pctbackgroundcorners,
    "pctbackgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local pctbackgroundedgecolors = pie_halo_array(
    opts.pctbackgroundedgecolors, "pctbackgroundedgecolors",
    util.check_color)
  local labelbackgroundcolors = pie_halo_array(opts.labelbackgroundcolors,
    "labelbackgroundcolors", util.check_color)
  local labelbackgroundhatch
  if opts.labelbackgroundhatch ~= nil then
    if type(opts.labelbackgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.labelbackgroundhatch] then
      fail("pie labelbackgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    labelbackgroundhatch = opts.labelbackgroundhatch
  end
  local labelbackgroundhatches = pie_halo_array(
    opts.labelbackgroundhatches, "labelbackgroundhatches",
    function(value, name)
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("pie " .. name .. " must be /, \\, |, -, +, x, ., or o")
      end
      return value
    end)
  local labelbackgroundalphas = pie_halo_array(opts.labelbackgroundalphas,
    "labelbackgroundalphas", util.check_alpha)
  local labelbackgroundpads = pie_halo_array(opts.labelbackgroundpads,
    "labelbackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local labelbackgroundcorners = pie_halo_array(opts.labelbackgroundcorners,
    "labelbackgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local labelbackgroundedgecolors = pie_halo_array(
    opts.labelbackgroundedgecolors, "labelbackgroundedgecolors",
    util.check_color)
  local labelbackgroundedgewidths = pie_halo_array(
    opts.labelbackgroundedgewidths, "labelbackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local pctbackgroundedgewidths = pie_halo_array(
    opts.pctbackgroundedgewidths, "pctbackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local labelhalocolors = pie_halo_array(opts.labelhalocolors,
    "labelhalocolors", util.check_color)
  local labelhalowidths = pie_halo_array(opts.labelhalowidths,
    "labelhalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local pcthalocolors = pie_halo_array(opts.pcthalocolors,
    "pcthalocolors", util.check_color)
  local pctbackgroundhatch
  if opts.pctbackgroundhatch ~= nil then
    if type(opts.pctbackgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.pctbackgroundhatch] then
      fail("pie pctbackgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    pctbackgroundhatch = opts.pctbackgroundhatch
  end
  local pctbackgroundhatches = pie_halo_array(
    opts.pctbackgroundhatches, "pctbackgroundhatches",
    function(value, name)
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("pie " .. name .. " must be /, \\, |, -, +, x, ., or o")
      end
      return value
    end)
  local pcthalowidths = pie_halo_array(opts.pcthalowidths,
    "pcthalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local haloalphas = pie_halo_array(opts.haloalphas, "haloalphas",
    util.check_alpha)
  local labelhaloalphas = pie_halo_array(opts.labelhaloalphas,
    "labelhaloalphas", util.check_alpha)
  local pcthaloalphas = pie_halo_array(opts.pcthaloalphas,
    "pcthaloalphas", util.check_alpha)
  local labelbackgroundedgealphas = pie_halo_array(
    opts.labelbackgroundedgealphas, "labelbackgroundedgealphas",
    util.check_alpha)
  local pctbackgroundedgealphas = pie_halo_array(
    opts.pctbackgroundedgealphas, "pctbackgroundedgealphas",
    util.check_alpha)
  local function pie_line_style(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local labelbackgroundlinestyles = pie_halo_array(
    opts.labelbackgroundlinestyles, "labelbackgroundlinestyles",
    pie_line_style)
  local pctbackgroundlinestyles = pie_halo_array(
    opts.pctbackgroundlinestyles, "pctbackgroundlinestyles",
    pie_line_style)
  local function pie_line_join(value, name)
    if value ~= "miter" and value ~= "round" and value ~= "bevel" then
      fail(name .. " must be miter, round, or bevel")
    end
    return value
  end
  local labelbackgroundlinejoins = pie_halo_array(
    opts.labelbackgroundlinejoins, "labelbackgroundlinejoins",
    pie_line_join)
  local pctbackgroundlinejoins = pie_halo_array(
    opts.pctbackgroundlinejoins, "pctbackgroundlinejoins",
    pie_line_join)
  local function pie_line_cap(value, name)
    if value ~= "round" and value ~= "butt" and value ~= "square" then
      fail(name .. " must be round, butt, or square")
    end
    return value
  end
  local labelbackgroundlinecaps = pie_halo_array(
    opts.labelbackgroundlinecaps, "labelbackgroundlinecaps", pie_line_cap)
  local pctbackgroundlinecaps = pie_halo_array(
    opts.pctbackgroundlinecaps, "pctbackgroundlinecaps", pie_line_cap)
  local labelweights
  local labelweight = "normal"
  if type(opts.labelweight) == "table" then
    if #opts.labelweight ~= #values_v then
      fail("pie labelweight array must have one entry per slice")
    end
    labelweights = {}
    for index = 1, #opts.labelweight do
      if opts.labelweight[index] ~= "normal" and
          opts.labelweight[index] ~= "bold" then
        fail("pie labelweight must be 'normal' or 'bold'")
      end
      labelweights[index] = opts.labelweight[index]
    end
    labelweight = labelweights[1]
  elseif opts.labelweight ~= nil then
    if opts.labelweight ~= "normal" and opts.labelweight ~= "bold" then
      fail("pie labelweight must be 'normal' or 'bold'")
    end
    labelweight = opts.labelweight
  end
  local pctsizes
  local pctsize = 12
  if type(opts.pctsize) == "table" then
    if #opts.pctsize ~= #values_v then
      fail("pie pctsize array must have one entry per slice")
    end
    pctsizes = {}
    for index = 1, #opts.pctsize do
      pctsizes[index] = util.check_number(opts.pctsize[index],
        "pie pctsize[" .. index .. "]", 0.1)
    end
    pctsize = pctsizes[1]
  elseif opts.pctsize ~= nil then
    pctsize = util.check_number(opts.pctsize, "pie pctsize", 0.1)
  end
  local pctcolors
  local pctcolor = "#ffffff"
  if type(opts.pctcolor) == "table" then
    if #opts.pctcolor ~= #values_v then
      fail("pie pctcolor array must have one entry per slice")
    end
    pctcolors = {}
    for index = 1, #opts.pctcolor do
      pctcolors[index] = util.check_color(opts.pctcolor[index],
        "pie pctcolor[" .. index .. "]")
    end
    pctcolor = pctcolors[1]
  elseif opts.pctcolor ~= nil then
    pctcolor = util.check_color(opts.pctcolor, "pie pctcolor")
  end
  local pctweight = "normal"
  if opts.pctweight ~= nil then
    if opts.pctweight ~= "normal" and opts.pctweight ~= "bold" then
      fail("pie pctweight must be 'normal' or 'bold'")
    end
    pctweight = opts.pctweight
  end
  local labelalpha = 1
  if opts.labelalpha ~= nil then
    labelalpha = util.check_alpha(opts.labelalpha, "pie labelalpha")
  end
  local pctalpha = 1
  if opts.pctalpha ~= nil then
    pctalpha = util.check_alpha(opts.pctalpha, "pie pctalpha")
  end
  local labelfontstyle = "normal"
  if opts.labelfontstyle ~= nil then
    if opts.labelfontstyle ~= "normal" and
        opts.labelfontstyle ~= "italic" then
      fail("pie labelfontstyle must be 'normal' or 'italic'")
    end
    labelfontstyle = opts.labelfontstyle
  end
  local pctfontstyle = "normal"
  if opts.pctfontstyle ~= nil then
    if opts.pctfontstyle ~= "normal" and
        opts.pctfontstyle ~= "italic" then
      fail("pie pctfontstyle must be 'normal' or 'italic'")
    end
    pctfontstyle = opts.pctfontstyle
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "pie edgealpha")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("pie linejoin must be miter, round, or bevel")
  end
  local linejoins = pie_halo_array(opts.linejoins, "linejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("pie linecap must be round, butt, or square")
  end
  local linecaps = pie_halo_array(opts.linecaps, "linecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local function pie_line_style(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local linestyle = opts.linestyle or "solid"
  linestyle = pie_line_style(linestyle, "pie linestyle")
  local linestyles = pie_halo_array(opts.linestyles, "linestyles",
    pie_line_style)
  local shadow_linejoin = opts.shadow_linejoin or "miter"
  if shadow_linejoin ~= "miter" and shadow_linejoin ~= "round" and
      shadow_linejoin ~= "bevel" then
    fail("pie shadow_linejoin must be miter, round, or bevel")
  end
  local shadow_linejoins = pie_halo_array(opts.shadow_linejoins,
    "shadow_linejoins", function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local shadow_linecap = opts.shadow_linecap or "butt"
  if shadow_linecap ~= "round" and shadow_linecap ~= "butt" and
      shadow_linecap ~= "square" then
    fail("pie shadow_linecap must be round, butt, or square")
  end
  local shadow_linecaps = pie_halo_array(opts.shadow_linecaps,
    "shadow_linecaps", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local shadow_linestyle = opts.shadow_linestyle or "solid"
  if shadow_linestyle ~= "solid" and shadow_linestyle ~= "dashed" and
      shadow_linestyle ~= "dotted" then
    fail("pie shadow_linestyle must be solid, dashed, or dotted")
  end
  local shadow_linestyles = pie_halo_array(opts.shadow_linestyles,
    "shadow_linestyles", function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local function alpha_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #values_v then
      fail("pie " .. name .. " must have one entry per slice")
    end
    local out = {}
    for index = 1, #value do
      out[index] = util.check_alpha(value[index],
        "pie " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local function style_array(value, name)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #values_v then
      fail("pie " .. name .. " must have one entry per slice")
    end
    local out = {}
    for index = 1, #value do
      local item = value[index]
      if item ~= "normal" and item ~= "italic" then
        fail("pie " .. name .. " must be normal or italic")
      end
      out[index] = item
    end
    return out
  end
  local labelalphas = alpha_array(opts.labelalphas, "labelalphas")
  local pctalphas = alpha_array(opts.pctalphas, "pctalphas")
  local edgealphas = alpha_array(opts.edgealphas, "edgealphas")
  local labelfontstyles = style_array(opts.labelfontstyles,
    "labelfontstyles")
  local pctfontstyles = style_array(opts.pctfontstyles, "pctfontstyles")
  local labeldistances
  local labeldistance = 1.08
  local labeldistance_arg = opts.labeldistance
  if opts.labeldistances ~= nil then labeldistance_arg = opts.labeldistances end
  if type(labeldistance_arg) == "table" then
    if #labeldistance_arg ~= #values_v then
      fail("pie labeldistance array must have one entry per slice")
    end
    labeldistances = {}
    for index = 1, #values_v do
      labeldistances[index] = util.check_number(labeldistance_arg[index],
        "pie labeldistance[" .. index .. "]", 0.01, 2)
    end
    labeldistance = labeldistances[1]
  elseif labeldistance_arg ~= nil then
    labeldistance = util.check_number(labeldistance_arg,
      "pie labeldistance", 0.01, 2)
  end
  local pctdistances
  local pctdistance = 0.64
  local pctdistance_arg = opts.pctdistance
  if opts.pctdistances ~= nil then pctdistance_arg = opts.pctdistances end
  if type(pctdistance_arg) == "table" then
    if #pctdistance_arg ~= #values_v then
      fail("pie pctdistance array must have one entry per slice")
    end
    pctdistances = {}
    for index = 1, #values_v do
      pctdistances[index] = util.check_number(pctdistance_arg[index],
        "pie pctdistance[" .. index .. "]", 0.01, 2)
    end
    pctdistance = pctdistances[1]
  elseif pctdistance_arg ~= nil then
    pctdistance = util.check_number(pctdistance_arg,
      "pie pctdistance", 0.01, 2)
  end
  local leader_colors
  local leader_color = "#777777"
  if opts.leader_colors ~= nil then
    if type(opts.leader_colors) ~= "table" or
        #opts.leader_colors ~= #values_v then
      fail("pie leader_colors must have one entry per slice")
    end
    leader_colors = {}
    for index = 1, #values_v do
      leader_colors[index] = util.check_color(opts.leader_colors[index],
        "pie leader_colors[" .. index .. "]")
    end
    leader_color = leader_colors[1]
  elseif type(opts.leader_color) == "table" then
    if #opts.leader_color ~= #values_v then
      fail("pie leader_color array must have one entry per slice")
    end
    leader_colors = {}
    for index = 1, #opts.leader_color do
      leader_colors[index] = util.check_color(opts.leader_color[index],
        "pie leader_color[" .. index .. "]")
    end
    leader_color = leader_colors[1]
  elseif opts.leader_color ~= nil then
    leader_color = util.check_color(opts.leader_color,
      "pie leader_color")
  end
  local leader_widths
  local leader_width = 1
  if opts.leader_widths ~= nil then
    if type(opts.leader_widths) ~= "table" or
        #opts.leader_widths ~= #values_v then
      fail("pie leader_widths must have one entry per slice")
    end
    leader_widths = {}
    for index = 1, #values_v do
      leader_widths[index] = util.check_number(opts.leader_widths[index],
        "pie leader_widths[" .. index .. "]", 0)
    end
    leader_width = leader_widths[1]
  elseif type(opts.leader_width) == "table" then
    if #opts.leader_width ~= #values_v then
      fail("pie leader_width array must have one entry per slice")
    end
    leader_widths = {}
    for index = 1, #opts.leader_width do
      leader_widths[index] = util.check_number(opts.leader_width[index],
        "pie leader_width[" .. index .. "]", 0)
    end
    leader_width = leader_widths[1]
  elseif opts.leader_width ~= nil then
    leader_width = util.check_number(opts.leader_width,
      "pie leader_width", 0)
  end
  local leader_styles
  local leader_linestyle = "solid"
  if opts.leader_linestyles ~= nil then
    if type(opts.leader_linestyles) ~= "table" or
        #opts.leader_linestyles ~= #values_v then
      fail("pie leader_linestyles must have one entry per slice")
    end
    leader_styles = {}
    for index = 1, #values_v do
      local style = opts.leader_linestyles[index]
      if style ~= "solid" and style ~= "dashed" and style ~= "dotted" then
        fail("pie leader_linestyles must be solid, dashed, or dotted")
      end
      leader_styles[index] = style
    end
    leader_linestyle = leader_styles[1]
  elseif type(opts.leader_linestyle) == "table" then
    if #opts.leader_linestyle ~= #values_v then
      fail("pie leader_linestyle array must have one entry per slice")
    end
    leader_styles = {}
    for index = 1, #opts.leader_linestyle do
      local style = opts.leader_linestyle[index]
      if style ~= "solid" and style ~= "dashed" and style ~= "dotted" then
        fail("pie leader_linestyle must be solid, dashed, or dotted")
      end
      leader_styles[index] = style
    end
    leader_linestyle = leader_styles[1]
  elseif opts.leader_linestyle ~= nil then
    leader_linestyle = opts.leader_linestyle
    if leader_linestyle ~= "solid" and leader_linestyle ~= "dashed" and
        leader_linestyle ~= "dotted" then
      fail("pie leader_linestyle must be solid, dashed, or dotted")
    end
  end
  local leader_capstyles
  local leader_capstyle = nil
  if opts.leader_capstyles ~= nil then
    if type(opts.leader_capstyles) ~= "table" or
        #opts.leader_capstyles ~= #values_v then
      fail("pie leader_capstyles must have one entry per slice")
    end
    leader_capstyles = {}
    for index = 1, #values_v do
      local style = opts.leader_capstyles[index]
      if style ~= "round" and style ~= "butt" and style ~= "square" then
        fail("pie leader_capstyles must be round, butt, or square")
      end
      leader_capstyles[index] = style
    end
    leader_capstyle = leader_capstyles[1]
  elseif type(opts.leader_capstyle) == "table" then
    if #opts.leader_capstyle ~= #values_v then
      fail("pie leader_capstyle array must have one entry per slice")
    end
    leader_capstyles = {}
    for index = 1, #opts.leader_capstyle do
      local style = opts.leader_capstyle[index]
      if style ~= "round" and style ~= "butt" and style ~= "square" then
        fail("pie leader_capstyle must be round, butt, or square")
      end
      leader_capstyles[index] = style
    end
    leader_capstyle = leader_capstyles[1]
  elseif opts.leader_capstyle ~= nil then
    leader_capstyle = opts.leader_capstyle
    if leader_capstyle ~= "round" and leader_capstyle ~= "butt" and
        leader_capstyle ~= "square" then
      fail("pie leader_capstyle must be round, butt, or square")
    end
  end
  local leader_linejoin = opts.leader_linejoin or "miter"
  if leader_linejoin ~= "miter" and leader_linejoin ~= "round" and
      leader_linejoin ~= "bevel" then
    fail("pie leader_linejoin must be miter, round, or bevel")
  end
  local leader_linejoins = pie_halo_array(opts.leader_linejoins,
    "leader_linejoins", function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local leader_alphas
  local leader_alpha = 1
  if opts.leader_alphas ~= nil then
    if type(opts.leader_alphas) ~= "table" or
        #opts.leader_alphas ~= #values_v then
      fail("pie leader_alphas must have one entry per slice")
    end
    leader_alphas = {}
    for index = 1, #values_v do
      leader_alphas[index] = util.check_alpha(opts.leader_alphas[index],
        "pie leader_alphas[" .. index .. "]")
    end
    leader_alpha = leader_alphas[1]
  elseif type(opts.leader_alpha) == "table" then
    if #opts.leader_alpha ~= #values_v then
      fail("pie leader_alpha array must have one entry per slice")
    end
    leader_alphas = {}
    for index = 1, #opts.leader_alpha do
      leader_alphas[index] = util.check_alpha(opts.leader_alpha[index],
        "pie leader_alpha[" .. index .. "]")
    end
    leader_alpha = leader_alphas[1]
  elseif opts.leader_alpha ~= nil then
    leader_alpha = util.check_alpha(opts.leader_alpha, "pie leader_alpha")
  end
  local leader_visibles
  local leader_visible = true
  local leader_visible_arg = opts.leader_visible
  if opts.leader_visibles ~= nil then
    leader_visible_arg = opts.leader_visibles
  end
  if type(leader_visible_arg) == "table" then
    if #leader_visible_arg ~= #values_v then
      fail("pie leader_visible array must have one entry per slice")
    end
    leader_visibles = {}
    for index = 1, #values_v do
      util.check_boolean(leader_visible_arg[index],
        "pie leader_visible[" .. index .. "]")
      leader_visibles[index] = leader_visible_arg[index]
    end
    leader_visible = leader_visibles[1]
  elseif leader_visible_arg ~= nil then
    util.check_boolean(leader_visible_arg, "pie leader_visible")
    leader_visible = leader_visible_arg
  end
  local rotatelabels = opts.rotatelabels == true
  if opts.rotatelabels ~= nil then
    util.check_boolean(opts.rotatelabels, "pie rotatelabels")
  end
  local counterclock = opts.counterclock == true
  if opts.counterclock ~= nil then
    util.check_boolean(opts.counterclock, "pie counterclock")
  end
  local alphas
  if type(opts.alpha) == "table" then
    if #opts.alpha ~= #values_v then
      fail("pie alpha array must have one entry per slice")
    end
    alphas = {}
    for index = 1, #opts.alpha do
      alphas[index] = util.check_alpha(opts.alpha[index],
        "pie alpha[" .. index .. "]")
    end
  elseif opts.alpha ~= nil then
    local alpha = util.check_alpha(opts.alpha, "pie alpha")
    alphas = {}
    for index = 1, #values_v do alphas[index] = alpha end
  end
  local direction = counterclock and 1 or -1
  local slices = {}
  local angle = startangle
  for index, value in ipairs(values_v) do
    local sweep = 360 * value / total
    slices[index] = {
      value = value,
      percent = 100 * value / total,
      start_angle = angle,
      end_angle = angle + direction * sweep,
      color = colors_list[index],
      label = labels and labels[index] or ("slice " .. index),
      explode = explode[index],
    }
    angle = angle + direction * sweep
  end
  self._pie = {
    slices = slices, radius = radius, inner_radius = inner,
    autopct = autopct, shadow = shadow, shadows = shadows, legend = legend,
    shadow_color = shadow_color, shadow_alpha = shadow_alpha,
    shadow_dx = shadow_dx, shadow_dy = shadow_dy,
    shadow_colors = shadow_colors, shadow_alphas = shadow_alphas,
    shadow_hatch = shadow_hatch, shadow_hatches = shadow_hatches,
    shadow_offsets = shadow_offsets,
    shadow_edgecolor = shadow_edgecolor, shadow_edgewidth = shadow_edgewidth,
    shadow_edgealpha = shadow_edgealpha,
    shadow_linejoin = shadow_linejoin,
    shadow_linejoins = shadow_linejoins,
    shadow_linecap = shadow_linecap,
    shadow_linecaps = shadow_linecaps,
    shadow_linestyle = shadow_linestyle,
    shadow_linestyles = shadow_linestyles,
    shadow_edgecolors = shadow_edgecolors,
    shadow_edgewidths = shadow_edgewidths,
    shadow_edgealphas = shadow_edgealphas,
    edgecolor = edgecolor, edgecolors = edgecolors,
    linewidth = linewidth, linewidths = linewidths, hatches = hatches,
    labelsize = labelsize, labelsizes = labelsizes,
    labelcolor = labelcolor, labelcolors = labelcolors,
    labelbackgroundcolor = labelbackgroundcolor,
    labelbackgroundalpha = labelbackgroundalpha,
    labelbackgroundpad = labelbackgroundpad,
    labelbackgroundcorner = labelbackgroundcorner,
    labelbackgroundedgecolor = labelbackgroundedgecolor,
    labelbackgroundedgewidth = labelbackgroundedgewidth,
    labelbackgroundcolors = labelbackgroundcolors,
    labelbackgroundhatch = labelbackgroundhatch, labelbackgroundhatches = labelbackgroundhatches,
    labelbackgroundalphas = labelbackgroundalphas,
    labelbackgroundpads = labelbackgroundpads,
    labelbackgroundcorners = labelbackgroundcorners,
    labelbackgroundedgecolors = labelbackgroundedgecolors,
    labelbackgroundedgewidths = labelbackgroundedgewidths,
    labelbackgroundedgealpha = labelbackgroundedgealpha,
    labelbackgroundedgealphas = labelbackgroundedgealphas,
    labelbackgroundlinestyle = labelbackgroundlinestyle,
    labelbackgroundlinestyles = labelbackgroundlinestyles,
    labelbackgroundlinejoin = labelbackgroundlinejoin,
    labelbackgroundlinejoins = labelbackgroundlinejoins,
    labelbackgroundlinecap = labelbackgroundlinecap,
    labelbackgroundlinecaps = labelbackgroundlinecaps,
    pctbackgroundcolor = pctbackgroundcolor,
    pctbackgroundalpha = pctbackgroundalpha,
    pctbackgroundpad = pctbackgroundpad,
    pctbackgroundcorner = pctbackgroundcorner,
    pctbackgroundedgecolor = pctbackgroundedgecolor,
    pctbackgroundedgewidth = pctbackgroundedgewidth,
    pctbackgroundedgealpha = pctbackgroundedgealpha,
    pctbackgroundedgealphas = pctbackgroundedgealphas,
    pctbackgroundlinestyle = pctbackgroundlinestyle,
    pctbackgroundlinestyles = pctbackgroundlinestyles,
    pctbackgroundlinejoin = pctbackgroundlinejoin,
    pctbackgroundlinejoins = pctbackgroundlinejoins,
    pctbackgroundlinecap = pctbackgroundlinecap,
    pctbackgroundlinecaps = pctbackgroundlinecaps,
    pctbackgroundcolors = pctbackgroundcolors,
    pctbackgroundhatch = pctbackgroundhatch, pctbackgroundhatches = pctbackgroundhatches,
    pctbackgroundalphas = pctbackgroundalphas,
    pctbackgroundpads = pctbackgroundpads,
    pctbackgroundcorners = pctbackgroundcorners,
    pctbackgroundedgecolors = pctbackgroundedgecolors,
    pctbackgroundedgewidths = pctbackgroundedgewidths,
    labelhalocolor = labelhalocolor,
    labelhalowidth = labelhalowidth,
    pcthalocolor = pcthalocolor,
    pcthalowidth = pcthalowidth,
    haloalpha = haloalpha,
    labelhaloalphas = labelhaloalphas,
    pcthaloalphas = pcthaloalphas,
    labelhalocolors = labelhalocolors,
    labelhalowidths = labelhalowidths,
    pcthalocolors = pcthalocolors,
    pcthalowidths = pcthalowidths,
    haloalphas = haloalphas,
    labelweight = labelweight, labelweights = labelweights,
    labelalpha = labelalpha, labelfontstyle = labelfontstyle,
    labelalphas = labelalphas, labelfontstyles = labelfontstyles,
    pctsize = pctsize, pctsizes = pctsizes,
    pctcolor = pctcolor, pctcolors = pctcolors, pctweight = pctweight,
    pctalpha = pctalpha, pctfontstyle = pctfontstyle,
    pctalphas = pctalphas, pctfontstyles = pctfontstyles,
    edgealpha = edgealpha, edgealphas = edgealphas,
    linejoin = linejoin, linejoins = linejoins,
    linecap = linecap, linecaps = linecaps,
    linestyle = linestyle, linestyles = linestyles,
    labeldistance = labeldistance, labeldistances = labeldistances,
    pctdistance = pctdistance, pctdistances = pctdistances,
    leader_color = leader_color, leader_colors = leader_colors,
    leader_width = leader_width, leader_widths = leader_widths,
    leader_linestyle = leader_linestyle, leader_styles = leader_styles,
    leader_capstyle = leader_capstyle, leader_capstyles = leader_capstyles,
    leader_linejoin = leader_linejoin, leader_linejoins = leader_linejoins,
    leader_alpha = leader_alpha, leader_alphas = leader_alphas,
    leader_visible = leader_visible, leader_visibles = leader_visibles,
    rotatelabels = rotatelabels, counterclock = counterclock,
    alphas = alphas,
  }
  return self
end

function Figure:donut(values, opts)
  opts = opts or {}
  if type(opts) ~= "table" then fail("donut options must be a table") end
  local copy = {}
  for key, value in pairs(opts) do copy[key] = value end
  if copy.inner_radius == nil then copy.inner_radius = 0.55 end
  return self:pie(values, copy)
end

function Figure:barh(labels_or_y, values, opts)
  opts = util.check_options(opts, BARH_OPTIONS, "barh")
  local values_v = data.sequence(values, "barh values")
  if #values_v == 0 then fail("barh values must be non-empty") end
  local kind, labels_or_positions
  if type(labels_or_y) == "table" and #labels_or_y > 0 and
      type(labels_or_y[1]) ~= "number" then
    kind = "categories"
    labels_or_positions = data.labels(labels_or_y, "barh labels")
  else
    kind = "numeric"
    labels_or_positions = data.sequence(labels_or_y, "barh y")
  end
  if #labels_or_positions ~= #values_v then
    fail(string.format(
      "barh labels/y and values must have the same length (%d ~= %d)",
      #labels_or_positions, #values_v))
  end
  local heights
  local height = 0.7
  local height_arg = opts.height
  if opts.heights ~= nil then height_arg = opts.heights end
  if type(height_arg) == "table" then
    if #height_arg ~= #values_v then
      fail("barh height array must have one entry per bar")
    end
    heights = {}
    for i = 1, #values_v do
      heights[i] = util.check_number(height_arg[i],
        "barh height[" .. i .. "]", 0.01, 1)
    end
    height = heights[1]
  elseif height_arg ~= nil then
    height = util.check_number(height_arg, "barh height", 0.01, 1)
  end
  local linewidths
  local linewidth = 1
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= #values_v then
      fail("barh linewidth must have one value per bar")
    end
    linewidths = {}
    for i = 1, #linewidth_arg do
      linewidths[i] = util.check_number(linewidth_arg[i],
        "barh linewidth[" .. i .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg, "barh linewidth", 0)
  end
  local hatch = opts.hatch
  if hatch ~= nil then
    if type(hatch) ~= "string" or not HATCH_TYPES[hatch] then
      fail("barh hatch must be /, \\, |, -, +, x, ., or o")
    end
  end
  local color = opts.color and util.check_color(opts.color, "barh color") or
    colors.next(self._color_serial)
  if opts.color == nil then self._color_serial = self._color_serial + 1 end
  if opts.label ~= nil then util.check_string(opts.label, "barh label", true) end
  local edgecolor = opts.edgecolor and
    util.check_color(opts.edgecolor, "barh edgecolor") or nil
  local alpha = 1
  if opts.alpha ~= nil then alpha = util.check_alpha(opts.alpha, "barh alpha") end
  local positions = {}
  local labels = {}
  if kind == "categories" then
    for i = 1, #labels_or_positions do
      positions[i] = i
      labels[i] = labels_or_positions[i]
    end
    self._yticks = {
      values = positions,
      labels = labels,
    }
  else
    for i = 1, #labels_or_positions do positions[i] = labels_or_positions[i] end
  end
  local bar_colors = nil
  local barh_color_arg = opts.bar_colors
  if opts.colors ~= nil then barh_color_arg = opts.colors end
  if barh_color_arg ~= nil then
    if type(barh_color_arg) ~= "table" or #barh_color_arg ~= #values_v then
      fail("barh bar_colors must have one color per bar")
    end
    bar_colors = {}
    for i = 1, #values_v do
      bar_colors[i] = util.check_color(barh_color_arg[i],
        "barh bar_colors[" .. i .. "]")
    end
  end
  local edgecolors = nil
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or
        #opts.edgecolors ~= #values_v then
      fail("barh edgecolors must have one color per bar")
    end
    edgecolors = {}
    for i = 1, #opts.edgecolors do
      edgecolors[i] = util.check_color(opts.edgecolors[i],
        "barh edgecolors[" .. i .. "]")
    end
  end
  if opts.show_values ~= nil then
    util.check_boolean(opts.show_values, "barh show_values")
  end
  local valuecolor = opts.valuecolor and
    util.check_color(opts.valuecolor, "barh valuecolor") or "#222222"
  local valuesize = 10
  if opts.valuesize ~= nil then
    valuesize = util.check_number(opts.valuesize, "barh valuesize", 0.1)
  end
  local valueweight = "normal"
  if opts.valueweight ~= nil then
    if opts.valueweight ~= "normal" and opts.valueweight ~= "bold" then
      fail("barh valueweight must be 'normal' or 'bold'")
    end
    valueweight = opts.valueweight
  end
  local valueoffset = 4
  if opts.valueoffset ~= nil then
    valueoffset = util.check_number(opts.valueoffset, "barh valueoffset", 0)
  end
  local valueoffsets
  if opts.valueoffsets ~= nil then
    if type(opts.valueoffsets) ~= "table" or #opts.valueoffsets ~= #values_v then
      fail("barh valueoffsets must match the number of bars")
    end
    valueoffsets = {}
    for i = 1, #values_v do
      valueoffsets[i] = util.check_number(opts.valueoffsets[i],
        "barh valueoffsets[" .. i .. "]", 0)
    end
    valueoffset = valueoffsets[1]
  end
  local valuesizes
  if opts.valuesizes ~= nil then
    if type(opts.valuesizes) ~= "table" or #opts.valuesizes ~= #values_v then
      fail("barh valuesizes must match the number of bars")
    end
    valuesizes = {}
    for index = 1, #values_v do
      valuesizes[index] = util.check_number(opts.valuesizes[index],
        "barh valuesizes[" .. index .. "]", 0.1)
    end
    valuesize = valuesizes[1]
  end
  local valueweights
  if opts.valueweights ~= nil then
    if type(opts.valueweights) ~= "table" or #opts.valueweights ~= #values_v then
      fail("barh valueweights must match the number of bars")
    end
    valueweights = {}
    for index = 1, #values_v do
      local weight = opts.valueweights[index]
      if weight ~= "normal" and weight ~= "bold" then
        fail("barh valueweights must be 'normal' or 'bold'")
      end
      valueweights[index] = weight
    end
    valueweight = valueweights[1]
  end
  local valuealpha = 1
  if opts.valuealpha ~= nil then
    valuealpha = util.check_alpha(opts.valuealpha, "barh valuealpha")
  end
  local valuealphas
  if opts.valuealphas ~= nil then
    if type(opts.valuealphas) ~= "table" or #opts.valuealphas ~= #values_v then
      fail("barh valuealphas must match the number of bars")
    end
    valuealphas = {}
    for index = 1, #values_v do
      valuealphas[index] = util.check_alpha(opts.valuealphas[index],
        "barh valuealphas[" .. index .. "]")
    end
    valuealpha = valuealphas[1]
  end
  local valueformat = opts.valueformat
  if valueformat ~= nil then
    if type(valueformat) ~= "string" and type(valueformat) ~= "function" then
      fail("barh valueformat must be a format string or function")
    end
  end
  local valuerotation = 0
  if opts.valuerotation ~= nil then
    valuerotation = util.check_number(opts.valuerotation,
      "barh valuerotation")
  end
  local valuebackgroundcolor
  if opts.valuebackgroundcolor ~= nil then
    valuebackgroundcolor = util.check_color(opts.valuebackgroundcolor,
      "barh valuebackgroundcolor")
  end
  local valuebackgroundalpha = 0.85
  if opts.valuebackgroundalpha ~= nil then
    valuebackgroundalpha = util.check_alpha(opts.valuebackgroundalpha,
      "barh valuebackgroundalpha")
  end
  local valuebackgroundpad = 3
  if opts.valuebackgroundpad ~= nil then
    valuebackgroundpad = util.check_number(opts.valuebackgroundpad,
      "barh valuebackgroundpad", 0)
  end
  local valuebackgroundcorner = 3
  if opts.valuebackgroundcorner ~= nil then
    valuebackgroundcorner = util.check_number(opts.valuebackgroundcorner,
      "barh valuebackgroundcorner", 0)
  end
  local valuebackgroundedgecolor
  if opts.valuebackgroundedgecolor ~= nil then
    valuebackgroundedgecolor = util.check_color(
      opts.valuebackgroundedgecolor, "barh valuebackgroundedgecolor")
  end
  local valuebackgroundedgewidth = 1
  if opts.valuebackgroundedgewidth ~= nil then
    valuebackgroundedgewidth = util.check_number(
      opts.valuebackgroundedgewidth, "barh valuebackgroundedgewidth", 0)
  end
  local valuebackgroundedgealpha = 1
  if opts.valuebackgroundedgealpha ~= nil then
    valuebackgroundedgealpha = util.check_alpha(
      opts.valuebackgroundedgealpha, "barh valuebackgroundedgealpha")
  end
  local valuebackgroundlinestyle = opts.valuebackgroundlinestyle or "solid"
  if valuebackgroundlinestyle ~= "solid" and
      valuebackgroundlinestyle ~= "dashed" and
      valuebackgroundlinestyle ~= "dotted" then
    fail("barh valuebackgroundlinestyle must be solid, dashed, or dotted")
  end
  local valuebackgroundlinejoin = opts.valuebackgroundlinejoin or "miter"
  if valuebackgroundlinejoin ~= "miter" and
      valuebackgroundlinejoin ~= "round" and
      valuebackgroundlinejoin ~= "bevel" then
    fail("barh valuebackgroundlinejoin must be miter, round, or bevel")
  end
  local valuebackgroundlinecap = opts.valuebackgroundlinecap or "butt"
  if valuebackgroundlinecap ~= "round" and valuebackgroundlinecap ~= "butt" and
      valuebackgroundlinecap ~= "square" then
    fail("barh valuebackgroundlinecap must be round, butt, or square")
  end
  local valuehalocolor
  if opts.valuehalocolor ~= nil then
    valuehalocolor = util.check_color(opts.valuehalocolor,
      "barh valuehalocolor")
  end
  local valuehalowidth = 2.5
  if opts.valuehalowidth ~= nil then
    valuehalowidth = util.check_number(opts.valuehalowidth,
      "barh valuehalowidth", 0)
  end
  local valuehaloalpha = 1
  if opts.valuehaloalpha ~= nil then
    valuehaloalpha = util.check_alpha(opts.valuehaloalpha,
      "barh valuehaloalpha")
  end
  local xerr_lower, xerr_upper, xerr_asymmetric
  if opts.xerr ~= nil then
    xerr_lower, xerr_upper, xerr_asymmetric =
      error_components(opts.xerr, #values_v, "barh xerr")
  end
  local barh_ecolors
  local barh_ecolor
  if opts.ecolor ~= nil then
    if type(opts.ecolor) == "table" then
      if #opts.ecolor ~= #values_v then
        fail("barh ecolor array must match the number of bars")
      end
      barh_ecolors = {}
      for i = 1, #opts.ecolor do
        barh_ecolors[i] = util.check_color(opts.ecolor[i],
          "barh ecolor[" .. i .. "]")
      end
      barh_ecolor = barh_ecolors[1]
    else
      barh_ecolor = util.check_color(opts.ecolor, "barh ecolor")
    end
  end
  local barh_elinewidths
  local barh_elinewidth = 1
  if type(opts.elinewidth) == "table" then
    if #opts.elinewidth ~= #values_v then
      fail("barh elinewidth array must match the number of bars")
    end
    barh_elinewidths = {}
    for i = 1, #opts.elinewidth do
      barh_elinewidths[i] = util.check_number(opts.elinewidth[i],
        "barh elinewidth[" .. i .. "]", 0)
    end
    barh_elinewidth = barh_elinewidths[1]
  elseif opts.elinewidth ~= nil then
    barh_elinewidth = util.check_number(opts.elinewidth,
      "barh elinewidth", 0)
  end
  local barh_capsizes
  local barh_capsize = 4
  if type(opts.capsize) == "table" then
    if #opts.capsize ~= #values_v then
      fail("barh capsize array must match the number of bars")
    end
    barh_capsizes = {}
    for i = 1, #opts.capsize do
      barh_capsizes[i] = util.check_number(opts.capsize[i],
        "barh capsize[" .. i .. "]", 0)
    end
    barh_capsize = barh_capsizes[1]
  elseif opts.capsize ~= nil then
    barh_capsize = util.check_number(opts.capsize, "barh capsize", 0)
  end
  local barh_errorevery = 1
  if opts.errorevery ~= nil then
    barh_errorevery = util.check_integer(opts.errorevery,
      "barh errorevery", 1)
  end
  local barh_erroralphas
  local barh_erroralpha = 1
  if type(opts.erroralpha) == "table" then
    if #opts.erroralpha ~= #values_v then
      fail("barh erroralpha array must match the number of bars")
    end
    barh_erroralphas = {}
    for i = 1, #opts.erroralpha do
      barh_erroralphas[i] = util.check_alpha(opts.erroralpha[i],
        "barh erroralpha[" .. i .. "]")
    end
    barh_erroralpha = barh_erroralphas[1]
  elseif opts.erroralpha ~= nil then
    barh_erroralpha = util.check_alpha(opts.erroralpha, "barh erroralpha")
  end
  local barh_elinestyle = opts.elinestyle or "solid"
  if barh_elinestyle ~= "solid" and barh_elinestyle ~= "dashed" and
      barh_elinestyle ~= "dotted" then
    fail("barh elinestyle must be solid, dashed, or dotted")
  end
  local barh_errorcapstyle = opts.errorcapstyle or "round"
  if barh_errorcapstyle ~= "round" and barh_errorcapstyle ~= "butt" and
      barh_errorcapstyle ~= "square" then
    fail("barh errorcapstyle must be round, butt, or square")
  end
  if opts.xerr == nil and (opts.ecolor ~= nil or opts.elinewidth ~= nil or
      opts.capsize ~= nil or opts.errorevery ~= nil or
      opts.erroralpha ~= nil or opts.elinestyle ~= nil or
      opts.errorcapstyle ~= nil or opts.elinestyles ~= nil or
      opts.errorcapstyles ~= nil) then
    fail("barh error style options require xerr")
  end
  local lefts
  local left_arg = opts.left
  if opts.lefts ~= nil then left_arg = opts.lefts end
  if left_arg ~= nil then
    if type(left_arg) == "table" then
      if #left_arg ~= #values_v then
        fail("barh left array must match the number of bars")
      end
      lefts = {}
      for i = 1, #values_v do
        lefts[i] = util.check_number(left_arg[i], "barh left[" .. i .. "]")
      end
    else
      local left = util.check_number(left_arg, "barh left")
      lefts = {}
      for i = 1, #values_v do lefts[i] = left end
    end
  end
  local align = opts.align or "center"
  if align ~= "center" and align ~= "edge" then
    fail("barh align must be 'center' or 'edge'")
  end
  local function per_bar(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #values_v then
      fail(name .. " must have one value per bar")
    end
    local checked = {}
    for i = 1, #value do
      checked[i] = checker(value[i], name .. "[" .. i .. "]")
    end
    return checked
  end
  local barh_elinestyles = per_bar(opts.elinestyles, "barh elinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local barh_errorcapstyles = per_bar(opts.errorcapstyles,
    "barh errorcapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local barh_hatches = per_bar(opts.hatches, "barh hatches",
    function(value, name)
      if value == "none" then value = false end
      if value ~= false and (type(value) ~= "string" or
          not HATCH_TYPES[value]) then
        fail(name .. " must be /, \\, |, -, +, x, ., o, none, or false")
      end
      return value
    end)
  local barh_linestyles = per_bar(opts.linestyles, "barh linestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local barh_linestyle = "solid"
  if opts.linestyle ~= nil then
    barh_linestyle = opts.linestyle
    if barh_linestyle ~= "solid" and barh_linestyle ~= "dashed" and
        barh_linestyle ~= "dotted" then
      fail("barh linestyle must be solid, dashed, or dotted")
    end
  end
  local barh_linejoin = opts.linejoin or "miter"
  if barh_linejoin ~= "miter" and barh_linejoin ~= "round" and
      barh_linejoin ~= "bevel" then
    fail("barh linejoin must be miter, round, or bevel")
  end
  local barh_linejoins = per_bar(opts.linejoins, "barh linejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local barh_corner = 0
  if opts.corner ~= nil then
    barh_corner = util.check_number(opts.corner, "barh corner", 0)
  end
  local barh_corners = per_bar(opts.corners, "barh corners",
    function(value, name) return util.check_number(value, name, 0) end)
  local barh_linecap = opts.linecap or "butt"
  if barh_linecap ~= "round" and barh_linecap ~= "butt" and
      barh_linecap ~= "square" then
    fail("barh linecap must be round, butt, or square")
  end
  local barh_linecaps = per_bar(opts.linecaps, "barh linecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local barh_alphas = per_bar(opts.alphas, "barh alphas", util.check_alpha)
  local barh_edgealphas = per_bar(opts.edgealphas, "barh edgealphas",
    util.check_alpha)
  local barh_edgealpha
  if opts.edgealpha ~= nil then
    barh_edgealpha = util.check_alpha(opts.edgealpha, "barh edgealpha")
  end
  local barh_linealpha
  if opts.linealpha ~= nil then
    barh_linealpha = util.check_alpha(opts.linealpha, "barh linealpha")
  end
  local barh_linealphas = per_bar(opts.linealphas, "barh linealphas",
    util.check_alpha)
  local barh_valuecolors = per_bar(opts.valuecolors, "barh valuecolors",
    util.check_color)
  local barh_valuehalocolors = per_bar(opts.valuehalocolors,
    "barh valuehalocolors", util.check_color)
  local barh_valuehalowidths = per_bar(opts.valuehalowidths,
    "barh valuehalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local barh_valuehaloalphas = per_bar(opts.valuehaloalphas,
    "barh valuehaloalphas", util.check_alpha)
  local barh_valuebackgroundedgecolors = per_bar(
    opts.valuebackgroundedgecolors, "barh valuebackgroundedgecolors",
    util.check_color)
  local barh_valuebackgroundedgewidths = per_bar(
    opts.valuebackgroundedgewidths, "barh valuebackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local barh_valuebackgroundcolors = per_bar(opts.valuebackgroundcolors,
    "barh valuebackgroundcolors", util.check_color)
  local barh_valuebackgroundalphas = per_bar(opts.valuebackgroundalphas,
    "barh valuebackgroundalphas", util.check_alpha)
  local barh_valuebackgroundpads = per_bar(opts.valuebackgroundpads,
    "barh valuebackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local barh_valuebackgroundcorners = per_bar(opts.valuebackgroundcorners,
    "barh valuebackgroundcorners", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local barh_valuebackgroundedgealphas = per_bar(
    opts.valuebackgroundedgealphas, "barh valuebackgroundedgealphas",
    util.check_alpha)
  local barh_valuebackgroundlinestyles = per_bar(
    opts.valuebackgroundlinestyles, "barh valuebackgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local barh_valuebackgroundlinejoins = per_bar(
    opts.valuebackgroundlinejoins, "barh valuebackgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local barh_valuebackgroundlinecaps = per_bar(
    opts.valuebackgroundlinecaps, "barh valuebackgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)

  self._series[#self._series + 1] = {
    kind = "barh", x = values_v, y = positions, height = height,
    heights = heights, lefts = lefts, align = align,
    xerr_lower = xerr_lower, xerr_upper = xerr_upper,
    xerr_asymmetric = xerr_asymmetric,
    ecolor = barh_ecolor, ecolors = barh_ecolors,
    elinewidth = barh_elinewidth, elinewidths = barh_elinewidths,
    capsize = barh_capsize, capsizes = barh_capsizes,
    errorevery = barh_errorevery,
    erroralpha = barh_erroralpha, erroralphas = barh_erroralphas,
    elinestyle = barh_elinestyle, elinestyles = barh_elinestyles,
    errorcapstyle = barh_errorcapstyle, errorcapstyles = barh_errorcapstyles,
    bar_colors = bar_colors, show_values = opts.show_values == true,
    valuecolor = valuecolor, valuesize = valuesize,
    valueweight = valueweight, valueoffset = valueoffset,
      valueoffsets = valueoffsets,
    valuesizes = valuesizes, valueweights = valueweights,
    valuealpha = valuealpha, valuealphas = valuealphas,
    valueformat = valueformat,
    valuerotation = valuerotation,
    valuebackgroundcolor = valuebackgroundcolor,
    valuebackgroundalpha = valuebackgroundalpha,
    valuebackgroundpad = valuebackgroundpad,
    valuebackgroundcorner = valuebackgroundcorner,
    style = { color = color, label = opts.label, alpha = alpha,
      edgecolor = edgecolor, edgecolors = edgecolors,
      linewidth = linewidth, linewidths = linewidths, hatch = hatch,
      hatches = barh_hatches, linestyle = barh_linestyle,
      linestyles = barh_linestyles, alphas = barh_alphas,
      linejoin = barh_linejoin, linejoins = barh_linejoins,
      linecap = barh_linecap, linecaps = barh_linecaps,
      corner = barh_corner, corners = barh_corners,
      edgealpha = barh_edgealpha,
      edgealphas = barh_edgealphas,
      linealpha = barh_linealpha,
      linealphas = barh_linealphas,
      valuecolors = barh_valuecolors,
      valuehalocolor = valuehalocolor,
      valuehalowidth = valuehalowidth,
      valuehaloalpha = valuehaloalpha,
      valuehalocolors = barh_valuehalocolors,
      valuehalowidths = barh_valuehalowidths,
      valuehaloalphas = barh_valuehaloalphas,
      valuebackgroundedgecolor = valuebackgroundedgecolor,
      valuebackgroundedgewidth = valuebackgroundedgewidth,
      valuebackgroundedgealpha = valuebackgroundedgealpha,
      valuebackgroundedgecolors = barh_valuebackgroundedgecolors,
      valuebackgroundedgewidths = barh_valuebackgroundedgewidths,
      valuebackgroundcolors = barh_valuebackgroundcolors,
      valuebackgroundalphas = barh_valuebackgroundalphas,
      valuebackgroundpads = barh_valuebackgroundpads,
      valuebackgroundcorners = barh_valuebackgroundcorners,
      valuebackgroundedgealphas = barh_valuebackgroundedgealphas,
      valuebackgroundlinestyle = valuebackgroundlinestyle,
      valuebackgroundlinestyles = barh_valuebackgroundlinestyles,
      valuebackgroundlinejoin = valuebackgroundlinejoin,
      valuebackgroundlinejoins = barh_valuebackgroundlinejoins,
      valuebackgroundlinecap = valuebackgroundlinecap,
      valuebackgroundlinecaps = barh_valuebackgroundlinecaps },
  }
  return self
end

-- Draw a horizontal broken bar (Gantt-style) made of one or more x ranges at
-- a fixed y interval. Ranges are {start, width} pairs; yrange is {y, height}.
function Figure:broken_barh(xranges, yrange, opts)
  opts = util.check_options(opts, BROKEN_BARH_OPTIONS, "broken_barh")
  if type(xranges) ~= "table" or #xranges == 0 then
    fail("broken_barh xranges must be a non-empty table")
  end
  local ranges = {}
  for index = 1, #xranges do
    local range = xranges[index]
    if type(range) ~= "table" or #range ~= 2 then
      fail(string.format(
        "broken_barh xranges[%d] must be a {start, width} table", index))
    end
    local start = util.check_number(range[1],
      string.format("broken_barh xranges[%d] start", index))
    local width = util.check_number(range[2],
      string.format("broken_barh xranges[%d] width", index), 0.000001)
    ranges[index] = { start, width }
  end
  if type(yrange) ~= "table" or #yrange ~= 2 then
    fail("broken_barh yrange must be a {y, height} table")
  end
  local y = util.check_number(yrange[1], "broken_barh yrange y")
  local height = util.check_number(yrange[2],
    "broken_barh yrange height", 0.000001)
  local linewidth = 1
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth,
      "broken_barh linewidth", 0)
  end
  local linewidths = nil
  if opts.linewidths ~= nil then
    if type(opts.linewidths) ~= "table" or #opts.linewidths ~= #ranges then
      fail("broken_barh linewidths must have one entry per range")
    end
    linewidths = {}
    for index = 1, #ranges do
      linewidths[index] = util.check_number(opts.linewidths[index],
        "broken_barh linewidths[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  end
  local function per_range(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #ranges then
      fail(name .. " must have one entry per range")
    end
    local checked = {}
    for index = 1, #value do
      checked[index] = checker(value[index], name .. "[" .. index .. "]")
    end
    return checked
  end
  local colors_list = per_range(opts.colors, "broken_barh colors",
    util.check_color)
  local edgecolors_list = per_range(opts.edgecolors,
    "broken_barh edgecolors", util.check_color)
  local hatches = per_range(opts.hatches, "broken_barh hatches",
    function(value, name)
      if value == "none" then value = false end
      if value ~= false and (type(value) ~= "string" or
          not HATCH_TYPES[value]) then
        fail(name .. " must be /, \\, |, -, +, x, ., o, none, or false")
      end
      return value
    end)
  local linestyles = per_range(opts.linestyles, "broken_barh linestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and linestyle ~= "dotted" then
    fail("broken_barh linestyle must be solid, dashed, or dotted")
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "broken_barh edgealpha")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("broken_barh linejoin must be miter, round, or bevel")
  end
  local linejoins = per_range(opts.linejoins, "broken_barh linejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("broken_barh linecap must be round, butt, or square")
  end
  local linecaps = per_range(opts.linecaps, "broken_barh linecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha,
      "broken_barh linealpha")
  end
  local linealphas = per_range(opts.linealphas, "broken_barh linealphas",
    util.check_alpha)
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "broken_barh corner", 0)
  end
  local corners = per_range(opts.corners, "broken_barh corners",
    function(value, name)
      return util.check_number(value, name, 0)
    end)
  local alphas = per_range(opts.alphas, "broken_barh alphas", util.check_alpha)
  local edgealphas = per_range(opts.edgealphas, "broken_barh edgealphas",
    util.check_alpha)
  local style = checked_style(self, opts, "broken_barh")
  style.linewidth = linewidth
  style.linewidths = linewidths
  style.colors = colors_list
  style.edgecolors = edgecolors_list
  style.edgealpha = edgealpha
  style.linestyle = linestyle
  style.linejoin = linejoin
  style.linejoins = linejoins
  style.linecap = linecap
  style.linecaps = linecaps
  style.linealpha = linealpha
  style.linealphas = linealphas
  style.corner = corner
  style.corners = corners
  style.hatches = hatches
  style.linestyles = linestyles
  style.alphas = alphas
  style.edgealphas = edgealphas
  self._series[#self._series + 1] = {
    kind = "broken_barh", ranges = ranges, y = y, height = height,
    style = style,
  }
  return self
end

function Figure:imshow(values, opts)
  opts = util.check_options(opts, IMAGE_OPTIONS, "imshow")
  local rows, cols, matrix = data.matrix(values, "imshow values")
  local minimum, maximum = math.huge, -math.huge
  for r = 1, rows do
    for c = 1, cols do
      local value = matrix[r][c]
      if value < minimum then minimum = value end
      if value > maximum then maximum = value end
    end
  end
  if opts.vmin ~= nil then
    minimum = util.check_number(opts.vmin, "imshow vmin")
  end
  if opts.vmax ~= nil then
    maximum = util.check_number(opts.vmax, "imshow vmax")
  end
  if maximum <= minimum then
    maximum = minimum + 1
  end
  local colorbar, colorbar_label, colorbar_ticks, colorbar_tick_values =
    checked_colorbar_options(opts, "imshow", true)
  if colorbar_tick_values ~= nil then
    for index = 1, #colorbar_tick_values do
      local value = colorbar_tick_values[index]
      if value < minimum or value > maximum then
        fail(string.format(
          "imshow colorbar_tick_values[%d] must be within vmin and vmax",
          index))
      end
      if index > 1 and value <= colorbar_tick_values[index - 1] then
        fail(string.format(
          "imshow colorbar_tick_values[%d] must be strictly increasing",
          index))
      end
    end
  end
  local extent = checked_extent(opts.extent, "imshow")
  local origin = checked_origin(opts.origin, "imshow")
  local alpha = 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, "imshow alpha")
  end
  local alphas
  if opts.alphas ~= nil then
    local alpha_rows, alpha_cols, alpha_matrix = data.matrix(opts.alphas,
      "imshow alphas")
    if alpha_rows ~= rows or alpha_cols ~= cols then
      fail("imshow alphas must match the value matrix shape")
    end
    alphas = {}
    for r = 1, rows do
      alphas[r] = {}
      for c = 1, cols do
        alphas[r][c] = util.check_alpha(alpha_matrix[r][c],
          string.format("imshow alphas[%d][%d]", r, c))
      end
    end
  end
  local edgecolor
  if opts.edgecolor ~= nil then
    edgecolor = util.check_color(opts.edgecolor, "imshow edgecolor")
  end
  local linewidth = 1
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "imshow linewidth", 0)
  end
  local linewidths_grid
  if opts.linewidths ~= nil then
    local width_rows, width_cols, width_matrix = data.matrix(opts.linewidths,
      "imshow linewidths")
    if width_rows ~= rows or width_cols ~= cols then
      fail("imshow linewidths must match the value matrix shape")
    end
    linewidths_grid = {}
    for r = 1, rows do
      linewidths_grid[r] = {}
      for c = 1, cols do
        linewidths_grid[r][c] = util.check_number(width_matrix[r][c],
          string.format("imshow linewidths[%d][%d]", r, c), 0)
      end
    end
  end
  local edgecolors_grid
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= rows then
      fail("imshow edgecolors must match the value matrix shape")
    end
    edgecolors_grid = {}
    for r = 1, rows do
      local row = opts.edgecolors[r]
      if type(row) ~= "table" or #row ~= cols then
        fail("imshow edgecolors must match the value matrix shape")
      end
      edgecolors_grid[r] = {}
      for c = 1, cols do
        edgecolors_grid[r][c] = util.check_color(row[c],
          string.format("imshow edgecolors[%d][%d]", r, c))
      end
    end
  end
  local edgealphas_grid
  if opts.edgealphas ~= nil then
    local ea_rows, ea_cols, ea_matrix = data.matrix(opts.edgealphas,
      "imshow edgealphas")
    if ea_rows ~= rows or ea_cols ~= cols then
      fail("imshow edgealphas must match the value matrix shape")
    end
    edgealphas_grid = {}
    for r = 1, rows do
      edgealphas_grid[r] = {}
      for c = 1, cols do
        edgealphas_grid[r][c] = util.check_alpha(ea_matrix[r][c],
          string.format("imshow edgealphas[%d][%d]", r, c))
      end
    end
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "imshow edgealpha")
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and
      linestyle ~= "dotted" then
    fail("imshow linestyle must be solid, dashed, or dotted")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and
      linejoin ~= "bevel" then
    fail("imshow linejoin must be miter, round, or bevel")
  end
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "imshow corner", 0)
  end
  local corners_grid
  if opts.corners ~= nil then
    local corner_rows, corner_cols, corner_matrix = data.matrix(opts.corners,
      "imshow corners")
    if corner_rows ~= rows or corner_cols ~= cols then
      fail("imshow corners must match the value matrix shape")
    end
    corners_grid = {}
    for r = 1, rows do
      corners_grid[r] = {}
      for c = 1, cols do
        corners_grid[r][c] = util.check_number(corner_matrix[r][c],
          string.format("imshow corners[%d][%d]", r, c), 0)
      end
    end
  end
  local linestyles_grid
  if opts.linestyles ~= nil then
    if type(opts.linestyles) ~= "table" or #opts.linestyles ~= rows then
      fail("imshow linestyles must match the value matrix shape")
    end
    linestyles_grid = {}
    for r = 1, rows do
      local style_row = opts.linestyles[r]
      if type(style_row) ~= "table" or #style_row ~= cols then
        fail("imshow linestyles must match the value matrix shape")
      end
      linestyles_grid[r] = {}
      for c = 1, cols do
        local value = style_row[c]
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("imshow linestyles must be solid, dashed, or dotted")
        end
        linestyles_grid[r][c] = value
      end
    end
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("imshow hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches_grid
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= rows then
      fail("imshow hatches must match the value matrix shape")
    end
    hatches_grid = {}
    for r = 1, rows do
      local hatch_row = opts.hatches[r]
      if type(hatch_row) ~= "table" or #hatch_row ~= cols then
        fail("imshow hatches must match the value matrix shape")
      end
      hatches_grid[r] = {}
      for c = 1, cols do
        local value = hatch_row[c]
        if type(value) ~= "string" or not HATCH_TYPES[value] then
          fail("imshow hatches must be /, \\, |, -, +, x, ., or o")
        end
        hatches_grid[r][c] = value
      end
    end
  end
  self._colorbar = colorbar
  self._series[#self._series + 1] = {
    kind = "image", values = matrix, rows = rows, cols = cols, alphas = alphas,
    linewidths = linewidths_grid,
    edgecolors = edgecolors_grid, edgealphas = edgealphas_grid,
    corner = corner, corners = corners_grid, linestyles = linestyles_grid,
    hatch = hatch, hatches = hatches_grid,
    vmin = minimum, vmax = maximum, extent = extent, origin = origin,
    colorbar_label = colorbar_label,
    colorbar_ticks = colorbar_ticks,
    colorbar_tick_values = colorbar_tick_values,
    style = { color = "#000000", label = opts.label, alpha = alpha,
      edgecolor = edgecolor,
      linewidth = linewidth, edgealpha = edgealpha,
      linestyle = linestyle, linejoin = linejoin },
  }
  return self
end

-- Box-and-whisker plot for one or more numeric samples.
-- Contour lines computed with marching squares.  opts.levels is a count or an
-- explicit level table; each level becomes a separate line series.
function Figure:contour(values, opts)
  opts = util.check_options(opts, CONTOUR_OPTIONS, "contour")
  local rows, cols, matrix = data.matrix(values, "contour values")
  local minimum, maximum = math.huge, -math.huge
  for r = 1, rows do
    for c = 1, cols do
      local value = matrix[r][c]
      if value < minimum then minimum = value end
      if value > maximum then maximum = value end
    end
  end
  local levels = opts.levels
  if levels == nil then levels = 5 end
  if type(levels) == "number" then
    levels = util.check_integer(levels, "contour levels", 1, 50)
    local list = {}
    for i = 1, levels do
      list[i] = minimum + (maximum - minimum) * i / (levels + 1)
    end
    levels = list
  elseif type(levels) ~= "table" or #levels == 0 then
    fail("contour levels must be a positive count or a non-empty table")
  end
  local color = opts.color and util.check_color(opts.color, "contour color") or
    colors.next(self._color_serial)
  if opts.color == nil then self._color_serial = self._color_serial + 1 end
  local level_colors
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #levels then
      fail("contour colors must have one entry per level")
    end
    level_colors = {}
    for index = 1, #opts.colors do
      level_colors[index] = util.check_color(opts.colors[index],
        "contour colors[" .. index .. "]")
    end
    color = level_colors[1]
  end
  local level_alphas
  local alpha = 1
  if opts.alphas ~= nil then
    if type(opts.alphas) ~= "table" or #opts.alphas ~= #levels then
      fail("contour alphas must have one entry per level")
    end
    level_alphas = {}
    for index = 1, #opts.alphas do
      level_alphas[index] = util.check_alpha(opts.alphas[index],
        "contour alphas[" .. index .. "]")
    end
    alpha = level_alphas[1]
  end
  local linewidths
  local linewidth = opts.linewidth
  if type(linewidth) == "table" then
    if #linewidth ~= #levels then
      fail("contour linewidth array must match the number of levels")
    end
    linewidths = {}
    for index = 1, #linewidth do
      linewidths[index] = util.check_number(linewidth[index],
        "contour linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  else
    if linewidth == nil then linewidth = 1.5 end
    linewidth = util.check_number(linewidth, "contour linewidth", 0)
  end
  local linestyles
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) == "table" then
    if #linestyle ~= #levels then
      fail("contour linestyle array must match the number of levels")
    end
    linestyles = {}
    for index = 1, #linestyle do
      if not LINESTYLES[linestyle[index]] then
        fail("invalid contour linestyle")
      end
      linestyles[index] = linestyle[index]
    end
    linestyle = linestyles[1]
  elseif not LINESTYLES[linestyle] then fail("invalid contour linestyle") end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("contour linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("contour linejoin must be miter, round, or bevel")
  end
  local linecaps
  if opts.linecaps ~= nil then
    if type(opts.linecaps) ~= "table" or #opts.linecaps ~= #levels then
      fail("contour linecaps must have one entry per level")
    end
    linecaps = {}
    for index = 1, #opts.linecaps do
      local value = opts.linecaps[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("contour linecaps[" .. index .. "] must be round, butt, or square")
      end
      linecaps[index] = value
    end
    linecap = linecaps[1]
  end
  local linejoins
  if opts.linejoins ~= nil then
    if type(opts.linejoins) ~= "table" or #opts.linejoins ~= #levels then
      fail("contour linejoins must have one entry per level")
    end
    linejoins = {}
    for index = 1, #opts.linejoins do
      local value = opts.linejoins[index]
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail("contour linejoins[" .. index .. "] must be miter, round, or bevel")
      end
      linejoins[index] = value
    end
    linejoin = linejoins[1]
  end
  if opts.labels ~= nil then util.check_boolean(opts.labels, "contour labels") end
  local label_fontsize = 10
  if opts.label_fontsize ~= nil then
    label_fontsize = util.check_number(opts.label_fontsize,
      "contour label_fontsize", 0.1)
  end
  local label_color = opts.label_color and
    util.check_color(opts.label_color, "contour label_color") or nil
  local label_rotation = 0
  if opts.label_rotation ~= nil then
    label_rotation = util.check_number(opts.label_rotation,
      "contour label_rotation")
  end
  local label_weight = opts.label_weight or "normal"
  if label_weight ~= "normal" and label_weight ~= "bold" then
    fail("contour label_weight must be 'normal' or 'bold'")
  end
  local label_fontstyle = opts.label_fontstyle or "normal"
  if label_fontstyle ~= "normal" and label_fontstyle ~= "italic" then
    fail("contour label_fontstyle must be 'normal' or 'italic'")
  end
  local label_backgroundcolor
  if opts.label_backgroundcolor ~= nil then
    label_backgroundcolor = util.check_color(opts.label_backgroundcolor,
      "contour label_backgroundcolor")
  end
  local label_backgroundalpha = 1
  if opts.label_backgroundalpha ~= nil then
    label_backgroundalpha = util.check_alpha(opts.label_backgroundalpha,
      "contour label_backgroundalpha")
  end
  local label_backgroundpad = 2
  if opts.label_backgroundpad ~= nil then
    label_backgroundpad = util.check_number(opts.label_backgroundpad,
      "contour label_backgroundpad", 0)
  end
  local label_backgroundedgecolor
  if opts.label_backgroundedgecolor ~= nil then
    label_backgroundedgecolor = util.check_color(
      opts.label_backgroundedgecolor, "contour label_backgroundedgecolor")
  end
  local label_backgroundedgewidth = 0
  if opts.label_backgroundedgewidth ~= nil then
    label_backgroundedgewidth = util.check_number(
      opts.label_backgroundedgewidth,
      "contour label_backgroundedgewidth", 0)
  end
  local label_backgroundcorner = 2
  if opts.label_backgroundcorner ~= nil then
    label_backgroundcorner = util.check_number(opts.label_backgroundcorner,
      "contour label_backgroundcorner", 0)
  end
  local label_backgroundedgealpha = 1
  if opts.label_backgroundedgealpha ~= nil then
    label_backgroundedgealpha = util.check_alpha(
      opts.label_backgroundedgealpha, "contour label_backgroundedgealpha")
  end
  local label_backgroundlinestyle = opts.label_backgroundlinestyle or "solid"
  if label_backgroundlinestyle ~= "solid" and
      label_backgroundlinestyle ~= "dashed" and
      label_backgroundlinestyle ~= "dotted" then
    fail("contour label_backgroundlinestyle must be solid, dashed, or dotted")
  end
  local label_backgroundlinejoin = opts.label_backgroundlinejoin or "miter"
  if label_backgroundlinejoin ~= "miter" and
      label_backgroundlinejoin ~= "round" and
      label_backgroundlinejoin ~= "bevel" then
    fail("contour label_backgroundlinejoin must be miter, round, or bevel")
  end
  local label_backgroundlinecap = opts.label_backgroundlinecap or "butt"
  if label_backgroundlinecap ~= "round" and
      label_backgroundlinecap ~= "butt" and
      label_backgroundlinecap ~= "square" then
    fail("contour label_backgroundlinecap must be round, butt, or square")
  end
  local labelalpha = 1
  if opts.labelalpha ~= nil then
    labelalpha = util.check_alpha(opts.labelalpha, "contour labelalpha")
  end
  local label_halo_color = "#ffffff"
  if opts.label_halo_color ~= nil then
    label_halo_color = util.check_color(opts.label_halo_color,
      "contour label_halo_color")
  end
  local label_halo_width = 0
  if opts.label_halo_width ~= nil then
    label_halo_width = util.check_number(opts.label_halo_width,
      "contour label_halo_width", 0)
  end
  local label_halo_alpha = 1
  if opts.label_halo_alpha ~= nil then
    label_halo_alpha = util.check_alpha(opts.label_halo_alpha,
      "contour label_halo_alpha")
  end
  local function level_label_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #levels then
      fail("contour " .. name .. " must have one entry per level")
    end
    local out = {}
    for index = 1, #levels do
      out[index] = checker(value[index],
        "contour " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local label_colors = level_label_array(opts.label_colors,
    "label_colors", util.check_color)
  local labelalphas = level_label_array(opts.labelalphas,
    "labelalphas", util.check_alpha)
  local label_halo_colors = level_label_array(opts.label_halo_colors,
    "label_halo_colors", util.check_color)
  local label_halo_widths = level_label_array(opts.label_halo_widths,
    "label_halo_widths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local label_halo_alphas = level_label_array(opts.label_halo_alphas,
    "label_halo_alphas", util.check_alpha)
  local label_backgroundcolors = level_label_array(opts.label_backgroundcolors,
    "label_backgroundcolors", util.check_color)
  local label_backgroundalphas = level_label_array(opts.label_backgroundalphas,
    "label_backgroundalphas", util.check_alpha)
  local label_backgroundpads = level_label_array(opts.label_backgroundpads,
    "label_backgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  local label_backgroundedgecolors = level_label_array(
    opts.label_backgroundedgecolors, "label_backgroundedgecolors",
    util.check_color)
  local label_backgroundedgewidths = level_label_array(
    opts.label_backgroundedgewidths, "label_backgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  local label_backgroundcorners = level_label_array(
    opts.label_backgroundcorners, "label_backgroundcorners",
    function(value, name) return util.check_number(value, name, 0) end)
  local label_backgroundedgealphas = level_label_array(
    opts.label_backgroundedgealphas, "label_backgroundedgealphas",
    util.check_alpha)
  local label_backgroundlinestyles = level_label_array(
    opts.label_backgroundlinestyles, "label_backgroundlinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local label_backgroundlinejoins = level_label_array(
    opts.label_backgroundlinejoins, "label_backgroundlinejoins",
    function(value, name)
      if value ~= "miter" and value ~= "round" and value ~= "bevel" then
        fail(name .. " must be miter, round, or bevel")
      end
      return value
    end)
  local label_backgroundlinecaps = level_label_array(
    opts.label_backgroundlinecaps, "label_backgroundlinecaps",
    function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local label_format = opts.label_format
  if label_format ~= nil then
    util.check_string(label_format, "contour label_format", false)
  end

  local x_coords, y_coords = {}, {}
  for column = 1, cols do x_coords[column] = column - 1 end
  for row = 1, rows do y_coords[row] = rows - row + 1 end
  local explicit_coords = opts.x ~= nil or opts.y ~= nil
  if opts.x ~= nil then
    if type(opts.x) ~= "table" or #opts.x ~= cols then
      fail(string.format(
        "contour x must have one coordinate per column (%d)", cols))
    end
    for column = 1, cols do
      x_coords[column] = util.check_number(opts.x[column],
        "contour x[" .. column .. "]")
    end
  end
  if opts.y ~= nil then
    if type(opts.y) ~= "table" or #opts.y ~= rows then
      fail(string.format(
        "contour y must have one coordinate per row (%d)", rows))
    end
    for row = 1, rows do
      y_coords[row] = util.check_number(opts.y[row],
        "contour y[" .. row .. "]")
    end
  end

  for level_index, level in ipairs(levels) do
    if type(level) ~= "number" then fail("contour levels must be numeric") end
    local segments = {}
    local function crossing(a, b, x0, y0, x1, y1)
      local da, db = a - level, b - level
      if da == 0 or db == 0 or da * db > 0 then return nil end
      local t = da / (da - db)
      return { x0 + (x1 - x0) * t, y0 + (y1 - y0) * t }
    end
    for r = 1, rows - 1 do
      for c = 1, cols - 1 do
        local x0, x1 = x_coords[c], x_coords[c + 1]
        local y0, y1 = y_coords[r], y_coords[r + 1]
        local v0, v1 = matrix[r][c], matrix[r][c + 1]
        local v2, v3 = matrix[r + 1][c + 1], matrix[r + 1][c]
        local intersections = {}
        local function add(point)
          if point ~= nil then intersections[#intersections + 1] = point end
        end
        add(crossing(v0, v1, x0, y0, x1, y0))
        add(crossing(v1, v2, x1, y0, x1, y1))
        add(crossing(v2, v3, x1, y1, x0, y1))
        add(crossing(v3, v0, x0, y1, x0, y0))
        if #intersections == 2 then
          segments[#segments + 1] = {
            intersections[1][1], intersections[1][2],
            intersections[2][1], intersections[2][2],
          }
        elseif #intersections == 4 then
          segments[#segments + 1] = {
            intersections[1][1], intersections[1][2],
            intersections[2][1], intersections[2][2],
          }
          segments[#segments + 1] = {
            intersections[3][1], intersections[3][2],
            intersections[4][1], intersections[4][2],
          }
        end
      end
    end
    self._series[#self._series + 1] = {
      kind = "contour", segments = segments, level = level, rows = rows,
      cols = cols, level_label = opts.labels and level or nil,
      label_fontsize = label_fontsize, label_color = label_color,
      label_format = label_format,
      label_rotation = label_rotation,
      label_weight = label_weight,
      label_fontstyle = label_fontstyle,
      label_backgroundcolor = label_backgroundcolors and
        label_backgroundcolors[level_index] or label_backgroundcolor,
      label_backgroundalpha = label_backgroundalphas and
        label_backgroundalphas[level_index] or label_backgroundalpha,
      label_backgroundpad = label_backgroundpads and
        label_backgroundpads[level_index] or label_backgroundpad,
      label_backgroundedgecolor = label_backgroundedgecolors and
        label_backgroundedgecolors[level_index] or label_backgroundedgecolor,
      label_backgroundedgewidth = label_backgroundedgewidths and
        label_backgroundedgewidths[level_index] or label_backgroundedgewidth,
      label_backgroundcorner = label_backgroundcorners and
        label_backgroundcorners[level_index] or label_backgroundcorner,
      label_backgroundedgealpha = label_backgroundedgealphas and
        label_backgroundedgealphas[level_index] or label_backgroundedgealpha,
      label_backgroundlinestyle = label_backgroundlinestyles and
        label_backgroundlinestyles[level_index] or label_backgroundlinestyle,
      label_backgroundlinejoin = label_backgroundlinejoins and
        label_backgroundlinejoins[level_index] or label_backgroundlinejoin,
      label_backgroundlinecap = label_backgroundlinecaps and
        label_backgroundlinecaps[level_index] or label_backgroundlinecap,
      x_coords = explicit_coords and x_coords or nil,
      y_coords = explicit_coords and y_coords or nil,
      label_color = label_colors and label_colors[level_index] or label_color,
      labelalpha = labelalphas and labelalphas[level_index] or labelalpha,
      label_halo_color = label_halo_colors and
        label_halo_colors[level_index] or label_halo_color,
      label_halo_width = label_halo_widths and
        label_halo_widths[level_index] or label_halo_width,
      label_halo_alpha = label_halo_alphas and
        label_halo_alphas[level_index] or label_halo_alpha,
      style = { color = level_colors and level_colors[level_index] or color,
        label = opts.label,
        linewidth = linewidths and linewidths[level_index] or linewidth,
        linestyle = linestyles and linestyles[level_index] or linestyle,
        linecap = linecaps and linecaps[level_index] or linecap,
        linejoin = linejoins and linejoins[level_index] or linejoin,
        alpha = level_alphas and level_alphas[level_index] or alpha },
    }
  end
  return self
end

function Figure:boxplot(values, opts)
  opts = util.check_options(opts, BOX_OPTIONS, "boxplot")
  if type(values) ~= "table" or #values == 0 then
    fail("boxplot expects a non-empty table of samples")
  end
  local samples = values
  if type(values[1]) == "number" then samples = { values } end
  local widths
  local width = 0.6
  local width_arg = opts.width
  if opts.widths ~= nil then width_arg = opts.widths end
  if type(width_arg) == "table" then
    if #width_arg ~= #samples then
      fail("boxplot width array must match the number of samples")
    end
    widths = {}
    for index = 1, #samples do
      widths[index] = util.check_number(width_arg[index],
        "boxplot width[" .. index .. "]", 0.01, 1)
    end
    width = widths[1]
  elseif width_arg ~= nil then
    width = util.check_number(width_arg, "boxplot width", 0.01, 1)
  end
  local orientation = opts.orientation or "vertical"
  if orientation ~= "vertical" and orientation ~= "horizontal" then
    fail("boxplot orientation must be 'vertical' or 'horizontal'")
  end
  local showmeans = opts.showmeans == true
  if opts.showmeans ~= nil then
    util.check_boolean(opts.showmeans, "boxplot showmeans")
  end
  local meanline = opts.meanline == true
  if opts.meanline ~= nil then
    util.check_boolean(opts.meanline, "boxplot meanline")
  end
  local notch = opts.notch == true
  if opts.notch ~= nil then
    util.check_boolean(opts.notch, "boxplot notch")
  end
  local showmedians = opts.showmedians
  if showmedians == nil then showmedians = true end
  util.check_boolean(showmedians, "boxplot showmedians")
  local whis = 1.5
  if opts.whis ~= nil then
    whis = util.check_number(opts.whis, "boxplot whis", 0)
  end
  local showfliers = opts.showfliers
  if showfliers == nil then showfliers = true end
  util.check_boolean(showfliers, "boxplot showfliers")
  local function optional_boolean(value, default, name)
    if value == nil then return default end
    util.check_boolean(value, name)
    return value
  end
  local showbox = optional_boolean(opts.showbox, true, "boxplot showbox")
  local showwhiskers = optional_boolean(opts.showwhiskers, true,
    "boxplot showwhiskers")
  local showcaps = optional_boolean(opts.showcaps, true, "boxplot showcaps")
  local labels = opts.labels
  if labels ~= nil then
    if type(labels) ~= "table" or #labels ~= #samples then
      fail("boxplot labels must have one entry per sample")
    end
  end
  local color_list
  if opts.colors ~= nil then
    if type(opts.colors) ~= "table" or #opts.colors ~= #samples then
      fail("boxplot colors must have one entry per sample")
    end
    color_list = {}
    for index = 1, #opts.colors do
      color_list[index] = util.check_color(opts.colors[index],
        "boxplot colors[" .. index .. "]")
    end
  end
  local edge_list
  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or #opts.edgecolors ~= #samples then
      fail("boxplot edgecolors must have one entry per sample")
    end
    edge_list = {}
    for index = 1, #opts.edgecolors do
      edge_list[index] = util.check_color(opts.edgecolors[index],
        "boxplot edgecolors[" .. index .. "]")
    end
  end
  local alpha_list
  local alpha_value = 1
  if type(opts.alpha) == "table" then
    if #opts.alpha ~= #samples then
      fail("boxplot alpha array must have one entry per sample")
    end
    alpha_list = {}
    for index = 1, #opts.alpha do
      alpha_list[index] = util.check_alpha(opts.alpha[index],
        "boxplot alpha[" .. index .. "]")
    end
    alpha_value = alpha_list[1]
  elseif opts.alpha ~= nil then
    alpha_value = util.check_alpha(opts.alpha, "boxplot alpha")
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("boxplot hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= #samples then
      fail("boxplot hatches must match the number of samples")
    end
    hatches = {}
    for index = 1, #samples do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("boxplot hatches must be /, \\, |, -, +, x, ., or o")
      end
      hatches[index] = value
    end
  end
  local linewidths
  local linewidth = 1.5
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= #samples then
      fail("boxplot linewidth array must have one entry per sample")
    end
    linewidths = {}
    for index = 1, #samples do
      linewidths[index] = util.check_number(linewidth_arg[index],
        "boxplot linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg, "boxplot linewidth", 0)
  end
  local linestyles
  local linestyle = "solid"
  local linestyle_arg = opts.linestyle
  if opts.linestyles ~= nil then linestyle_arg = opts.linestyles end
  if type(linestyle_arg) == "table" then
    if #linestyle_arg ~= #samples then
      fail("boxplot linestyle array must have one entry per sample")
    end
    linestyles = {}
    for index = 1, #samples do
      local value = linestyle_arg[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail("boxplot linestyle must be solid, dashed, or dotted")
      end
      linestyles[index] = value
    end
    linestyle = linestyles[1]
  elseif linestyle_arg ~= nil then
    linestyle = linestyle_arg
    if linestyle ~= "solid" and linestyle ~= "dashed" and
        linestyle ~= "dotted" then
      fail("boxplot linestyle must be solid, dashed, or dotted")
    end
  end
  local function optional_line_style(value, name)
    if value == nil then return nil end
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local boxlinestyle = optional_line_style(opts.boxlinestyle,
    "boxplot boxlinestyle")
  local whiskerlinestyle = optional_line_style(opts.whiskerlinestyle,
    "boxplot whiskerlinestyle")
  local caplinestyle = optional_line_style(opts.caplinestyle,
    "boxplot caplinestyle")
  local medianlinestyle = optional_line_style(opts.medianlinestyle,
    "boxplot medianlinestyle")
  local boxalpha
  if opts.boxalpha ~= nil then
    boxalpha = util.check_alpha(opts.boxalpha, "boxplot boxalpha")
  end
  local mediancolors
  if opts.mediancolors ~= nil then
    if type(opts.mediancolors) ~= "table" or #opts.mediancolors ~= #samples then
      fail("boxplot mediancolors must have one entry per sample")
    end
    mediancolors = {}
    for index = 1, #samples do
      mediancolors[index] = util.check_color(opts.mediancolors[index],
        "boxplot mediancolors[" .. index .. "]")
    end
  elseif type(opts.mediancolor) == "table" then
    if #opts.mediancolor ~= #samples then
      fail("boxplot mediancolor array must have one entry per sample")
    end
    mediancolors = {}
    for index = 1, #opts.mediancolor do
      mediancolors[index] = util.check_color(opts.mediancolor[index],
        "boxplot mediancolor[" .. index .. "]")
    end
  elseif opts.mediancolor ~= nil then
    util.check_color(opts.mediancolor, "boxplot mediancolor")
  end
  local meanlinecolors
  if opts.meanlinecolors ~= nil then
    if type(opts.meanlinecolors) ~= "table" or #opts.meanlinecolors ~= #samples then
      fail("boxplot meanlinecolors must have one entry per sample")
    end
    meanlinecolors = {}
    for index = 1, #samples do
      meanlinecolors[index] = util.check_color(opts.meanlinecolors[index],
        "boxplot meanlinecolors[" .. index .. "]")
    end
  elseif type(opts.meanlinecolor) == "table" then
    if #opts.meanlinecolor ~= #samples then
      fail("boxplot meanlinecolor array must have one entry per sample")
    end
    meanlinecolors = {}
    for index = 1, #opts.meanlinecolor do
      meanlinecolors[index] = util.check_color(opts.meanlinecolor[index],
        "boxplot meanlinecolor[" .. index .. "]")
    end
  elseif opts.meanlinecolor ~= nil then
    util.check_color(opts.meanlinecolor, "boxplot meanlinecolor")
  end
  local meancolors
  if opts.meancolors ~= nil then
    if type(opts.meancolors) ~= "table" or #opts.meancolors ~= #samples then
      fail("boxplot meancolors must have one entry per sample")
    end
    meancolors = {}
    for index = 1, #samples do
      meancolors[index] = util.check_color(opts.meancolors[index],
        "boxplot meancolors[" .. index .. "]")
    end
  elseif type(opts.meancolor) == "table" then
    if #opts.meancolor ~= #samples then
      fail("boxplot meancolor array must have one entry per sample")
    end
    meancolors = {}
    for index = 1, #samples do
      meancolors[index] = util.check_color(opts.meancolor[index],
        "boxplot meancolor[" .. index .. "]")
    end
  elseif opts.meancolor ~= nil then
    util.check_color(opts.meancolor, "boxplot meancolor")
  end
  local function box_meanline_array(value, name, default, checker)
    local list
    local scalar = default
    if type(value) == "table" then
      if #value ~= #samples then
        fail(name .. " must have one entry per sample")
      end
      list = {}
      for index = 1, #value do
        list[index] = checker(value[index], name .. "[" .. index .. "]")
      end
      scalar = list[1]
    elseif value ~= nil then
      scalar = checker(value, name)
    end
    return list, scalar
  end
  local function meanline_style_checker(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local meanline_styles, meanlinestyle = box_meanline_array(
    opts.meanlinestyles, "boxplot meanlinestyles", "dashed",
    meanline_style_checker)
  if opts.meanlinestyle ~= nil then
    meanlinestyle = meanline_style_checker(opts.meanlinestyle,
      "boxplot meanlinestyle")
  end
  local meanline_widths, meanlinewidth = box_meanline_array(
    opts.meanlinewidths, "boxplot meanlinewidths", 1.5,
    function(value, name) return util.check_number(value, name, 0) end)
  if opts.meanlinewidth ~= nil then
    meanlinewidth = util.check_number(opts.meanlinewidth,
      "boxplot meanlinewidth", 0)
  end
  local meanline_alphas, meanlinealpha = box_meanline_array(
    opts.meanlinealphas, "boxplot meanlinealphas", 1, util.check_alpha)
  if opts.meanlinealpha ~= nil then
    meanlinealpha = util.check_alpha(opts.meanlinealpha,
      "boxplot meanlinealpha")
  end
  local function box_join_checker(value, name)
    if value ~= "miter" and value ~= "round" and value ~= "bevel" then
      fail(name .. " must be miter, round, or bevel")
    end
    return value
  end
  local function box_cap_checker(value, name)
    if value ~= "round" and value ~= "butt" and value ~= "square" then
      fail(name .. " must be round, butt, or square")
    end
    return value
  end
  local box_linejoins, box_linejoin = box_meanline_array(opts.boxlinejoins,
    "boxplot boxlinejoins", "miter", box_join_checker)
  if opts.boxlinejoin ~= nil then
    box_linejoin = box_join_checker(opts.boxlinejoin, "boxplot boxlinejoin")
  end
  local whisker_linecaps, whisker_linecap = box_meanline_array(
    opts.whiskerlinecaps, "boxplot whiskerlinecaps", "butt", box_cap_checker)
  if opts.whiskerlinecap ~= nil then
    whisker_linecap = box_cap_checker(opts.whiskerlinecap,
      "boxplot whiskerlinecap")
  end
  local meanlinecaps, meanlinecap = box_meanline_array(opts.meanlinecaps,
    "boxplot meanlinecaps", "butt", box_cap_checker)
  if opts.meanlinecap ~= nil then
    meanlinecap = box_cap_checker(opts.meanlinecap, "boxplot meanlinecap")
  end
  local medianlinecaps, medianlinecap = box_meanline_array(
    opts.medianlinecaps, "boxplot medianlinecaps", "butt", box_cap_checker)
  if opts.medianlinecap ~= nil then
    medianlinecap = box_cap_checker(opts.medianlinecap,
      "boxplot medianlinecap")
  end
  local capstyles
  local capstyle
  if type(opts.capstyle) == "table" then
    if #opts.capstyle ~= #samples then
      fail("boxplot capstyle array must have one entry per sample")
    end
    capstyles = {}
    for index = 1, #opts.capstyle do
      local value = opts.capstyle[index]
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail("boxplot capstyle must be round, butt, or square")
      end
      capstyles[index] = value
    end
    capstyle = capstyles[1]
  elseif opts.capstyle ~= nil then
    capstyle = opts.capstyle
    if capstyle ~= "round" and capstyle ~= "butt" and
        capstyle ~= "square" then
      fail("boxplot capstyle must be round, butt, or square")
    end
  end
  local function optional_per_sample(value, name, default, checker)
    local list
    local scalar = default
    if type(value) == "table" then
      if #value ~= #samples then
        fail(name .. " must have one entry per sample")
      end
      list = {}
      for index = 1, #value do
        list[index] = checker(value[index], name .. "[" .. index .. "]")
      end
      scalar = list[1]
    elseif value ~= nil then
      scalar = checker(value, name)
    end
    return list, scalar
  end
  local function width_checker(value, name)
    return util.check_number(value, name, 0)
  end
  local function box_style_checker(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local boxlinestyles = optional_per_sample(opts.boxlinestyles,
    "boxplot boxlinestyles", nil, box_style_checker)
  local medianlinestyles = optional_per_sample(opts.medianlinestyles,
    "boxplot medianlinestyles", nil, box_style_checker)
  local whiskerlinestyles = optional_per_sample(opts.whiskerlinestyles,
    "boxplot whiskerlinestyles", nil, box_style_checker)
  local caplinestyles = optional_per_sample(opts.caplinestyles,
    "boxplot caplinestyles", nil, box_style_checker)
  local boxalphas = optional_per_sample(opts.boxalphas,
    "boxplot boxalphas", nil, util.check_alpha)
  local medianwidths, medianwidth
  if opts.medianwidths ~= nil then
    medianwidths, medianwidth = optional_per_sample(opts.medianwidths,
      "boxplot medianwidths", 2, width_checker)
  else
    medianwidths, medianwidth = optional_per_sample(opts.medianwidth,
      "boxplot medianwidth", 2, width_checker)
  end
  local whiskerwidths, whiskerwidth
  if opts.whiskerwidths ~= nil then
    whiskerwidths, whiskerwidth = optional_per_sample(opts.whiskerwidths,
      "boxplot whiskerwidths", nil, width_checker)
  else
    whiskerwidths, whiskerwidth = optional_per_sample(opts.whiskerwidth,
      "boxplot whiskerwidth", nil, width_checker)
  end
  local capwidths, capwidth
  if opts.capwidths ~= nil then
    capwidths, capwidth = optional_per_sample(opts.capwidths,
      "boxplot capwidths", nil, width_checker)
  else
    capwidths, capwidth = optional_per_sample(opts.capwidth,
      "boxplot capwidth", nil, width_checker)
  end
  local meanmarkers, meanmarker
  if opts.meanmarkers ~= nil then
    meanmarkers, meanmarker = optional_per_sample(opts.meanmarkers,
      "boxplot meanmarkers", "circle", checked_marker)
  else
    meanmarkers, meanmarker = optional_per_sample(opts.meanmarker,
      "boxplot meanmarker", "circle", checked_marker)
  end
  local meansizes, meansize
  if opts.meansizes ~= nil then
    meansizes, meansize = optional_per_sample(opts.meansizes,
      "boxplot meansizes", 3, function(value, name)
        return util.check_number(value, name, 0.1)
      end)
  else
    meansizes, meansize = optional_per_sample(opts.meansize,
      "boxplot meansize", 3, function(value, name)
        return util.check_number(value, name, 0.1)
      end)
  end
  local meanmarkeredgecolor
  if opts.meanmarkeredgecolor ~= nil then
    meanmarkeredgecolor = util.check_color(opts.meanmarkeredgecolor,
      "boxplot meanmarkeredgecolor")
  end
  local meanmarkeredgecolors = optional_per_sample(opts.meanmarkeredgecolors,
    "boxplot meanmarkeredgecolors", nil, util.check_color)
  local meanmarkeredgewidth = 1
  if opts.meanmarkeredgewidth ~= nil then
    meanmarkeredgewidth = util.check_number(opts.meanmarkeredgewidth,
      "boxplot meanmarkeredgewidth", 0)
  end
  local meanmarkeredgewidths = optional_per_sample(opts.meanmarkeredgewidths,
    "boxplot meanmarkeredgewidths", meanmarkeredgewidth,
    function(value, name)
      return util.check_number(value, name, 0)
    end)
  local meanmarkeredgejoins, meanmarkeredgejoin = optional_per_sample(
    opts.meanmarkeredgejoins, "boxplot meanmarkeredgejoins", nil,
    function(value, name)
      return checked_marker_join(value, "boxplot", name)
    end)
  if opts.meanmarkeredgejoin ~= nil then
    meanmarkeredgejoin = checked_marker_join(opts.meanmarkeredgejoin,
      "boxplot", "meanmarkeredgejoin")
  end
  local meanmarkeredgecaps, meanmarkeredgecap = optional_per_sample(
    opts.meanmarkeredgecaps, "boxplot meanmarkeredgecaps", nil,
    function(value, name)
      return checked_marker_cap(value, "boxplot", name)
    end)
  if opts.meanmarkeredgecap ~= nil then
    meanmarkeredgecap = checked_marker_cap(opts.meanmarkeredgecap,
      "boxplot", "meanmarkeredgecap")
  end
  local meanmarkeralpha = 1
  if opts.meanmarkeralpha ~= nil then
    meanmarkeralpha = util.check_alpha(opts.meanmarkeralpha,
      "boxplot meanmarkeralpha")
  end
  local meanmarkeralphas = optional_per_sample(
    opts.meanmarkeralphas, "boxplot meanmarkeralphas", meanmarkeralpha,
    util.check_alpha)
  local meanmarkeredgealphas, meanmarkeredgealpha = optional_per_sample(
    opts.meanmarkeredgealphas, "boxplot meanmarkeredgealphas", nil,
    util.check_alpha)
  if opts.meanmarkeredgealpha ~= nil then
    meanmarkeredgealpha = util.check_alpha(opts.meanmarkeredgealpha,
      "boxplot meanmarkeredgealpha")
  end
  local meanmarkerangles, meanmarkerangle = optional_per_sample(
    opts.meanmarkerangles, "boxplot meanmarkerangles", 0,
    function(value, name) return util.check_number(value, name) end)
  if opts.meanmarkerangle ~= nil then
    meanmarkerangle = util.check_number(opts.meanmarkerangle,
      "boxplot meanmarkerangle")
    if meanmarkerangles == nil then
      meanmarkerangles = {}
      for index = 1, #samples do
        meanmarkerangles[index] = meanmarkerangle
      end
    end
  end
  local flier_markers, flier_sizes, flier_colors
  local flier_marker = "circle"
  local flier_marker_arg = opts.flier_marker
  if opts.flier_markers ~= nil then flier_marker_arg = opts.flier_markers end
  if type(flier_marker_arg) == "table" then
    if #flier_marker_arg ~= #samples then
      fail("boxplot flier_marker array must match the number of samples")
    end
    flier_markers = {}
    for index = 1, #samples do
      flier_markers[index] = checked_marker(flier_marker_arg[index],
        "boxplot flier_marker")
    end
    flier_marker = flier_markers[1]
  elseif flier_marker_arg ~= nil then
    flier_marker = checked_marker(flier_marker_arg, "boxplot flier_marker")
  end
  local flier_size = 3
  local flier_size_arg = opts.flier_markersize
  if opts.flier_markersizes ~= nil then
    flier_size_arg = opts.flier_markersizes
  end
  if type(flier_size_arg) == "table" then
    if #flier_size_arg ~= #samples then
      fail("boxplot flier_markersize array must match the number of samples")
    end
    flier_sizes = {}
    for index = 1, #samples do
      flier_sizes[index] = util.check_number(flier_size_arg[index],
        "boxplot flier_markersize[" .. index .. "]", 0.1)
    end
    flier_size = flier_sizes[1]
  elseif flier_size_arg ~= nil then
    flier_size = util.check_number(flier_size_arg,
      "boxplot flier_markersize", 0.1)
  end
  local flier_color_arg = opts.flier_color
  if opts.flier_colors ~= nil then flier_color_arg = opts.flier_colors end
  if type(flier_color_arg) == "table" then
    if #flier_color_arg ~= #samples then
      fail("boxplot flier_color array must match the number of samples")
    end
    flier_colors = {}
    for index = 1, #samples do
      flier_colors[index] = util.check_color(flier_color_arg[index],
        "boxplot flier_color[" .. index .. "]")
    end
  elseif flier_color_arg ~= nil then
    local color = util.check_color(flier_color_arg, "boxplot flier_color")
    flier_colors = {}
    for index = 1, #samples do flier_colors[index] = color end
  end
  local function flier_option_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #samples then
      fail("boxplot " .. name .. " must match the number of samples")
    end
    local out = {}
    for index = 1, #samples do
      out[index] = checker(value[index],
        "boxplot " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local flier_edgecolors = flier_option_array(opts.flier_edgecolors,
    "flier_edgecolors", util.check_color)
  local flier_edgecolor
  if opts.flier_edgecolor ~= nil then
    flier_edgecolor = util.check_color(opts.flier_edgecolor,
      "boxplot flier_edgecolor")
  end
  local flier_edgewidths
  if opts.flier_edgewidths ~= nil then
    flier_edgewidths = flier_option_array(opts.flier_edgewidths,
      "flier_edgewidths", function(value, name)
        return util.check_number(value, name, 0)
      end)
  elseif type(opts.flier_edgewidth) == "table" then
    flier_edgewidths = flier_option_array(opts.flier_edgewidth,
      "flier_edgewidth", function(value, name)
        return util.check_number(value, name, 0)
      end)
  end
  local flier_edgewidth
  if flier_edgewidths ~= nil then
    flier_edgewidth = flier_edgewidths[1]
  elseif opts.flier_edgewidth ~= nil then
    flier_edgewidth = util.check_number(opts.flier_edgewidth,
      "boxplot flier_edgewidth", 0)
  end
  local flier_edgejoin
  if opts.flier_edgejoin ~= nil then
    flier_edgejoin = checked_marker_join(opts.flier_edgejoin, "boxplot",
      "flier_edgejoin")
  end
  local flier_edgejoins = flier_option_array(opts.flier_edgejoins,
    "flier_edgejoins", function(value, name)
      return checked_marker_join(value, "boxplot", name)
    end)
  local flier_edgecap
  if opts.flier_edgecap ~= nil then
    flier_edgecap = checked_marker_cap(opts.flier_edgecap, "boxplot",
      "flier_edgecap")
  end
  local flier_edgecaps = flier_option_array(opts.flier_edgecaps,
    "flier_edgecaps", function(value, name)
      return checked_marker_cap(value, "boxplot", name)
    end)
  local flier_edgelinestyle
  if opts.flier_edgelinestyle ~= nil then
    flier_edgelinestyle = checked_marker_linestyle(
      opts.flier_edgelinestyle, "boxplot", "flier_edgelinestyle")
  end
  local flier_edgelinestyles = flier_option_array(opts.flier_edgelinestyles,
    "flier_edgelinestyles", function(value, name)
      return checked_marker_linestyle(value, "boxplot", name)
    end)
  local flier_alpha = 1
  if opts.flier_alpha ~= nil then
    flier_alpha = util.check_alpha(opts.flier_alpha, "boxplot flier_alpha")
  end
  local flier_alphas = flier_option_array(opts.flier_alphas,
    "flier_alphas", util.check_alpha)
  local flier_markerangles
  if type(opts.flier_markerangles) == "table" then
    flier_markerangles = flier_option_array(opts.flier_markerangles,
      "flier_markerangles", function(value, name)
        return util.check_number(value, name)
      end)
  end
  local flier_markerangle = 0
  if flier_markerangles ~= nil then
    flier_markerangle = flier_markerangles[1]
  elseif opts.flier_markerangle ~= nil then
    flier_markerangle = util.check_number(opts.flier_markerangle,
      "boxplot flier_markerangle")
  end
  local color = opts.color and util.check_color(opts.color, "boxplot color") or
    colors.next(self._color_serial)
  if opts.color == nil then self._color_serial = self._color_serial + 1 end
  if opts.label ~= nil then util.check_string(opts.label, "boxplot label", true) end
  local ticks = {}
  for index, sample in ipairs(samples) do
    local values_v = data.sequence(sample, "boxplot sample " .. index)
    if #values_v == 0 then fail("boxplot samples must be non-empty") end
    local sorted = {}
    for i = 1, #values_v do sorted[i] = values_v[i] end
    table.sort(sorted)
    local function quantile(p)
      if #sorted == 1 then return sorted[1] end
      local position = ( #sorted - 1) * p
      local lower = math.floor(position) + 1
      local upper = math.min(#sorted, lower + 1)
      local fraction = position - math.floor(position)
      return sorted[lower] + (sorted[upper] - sorted[lower]) * fraction
    end
    local mean = 0
    for _, value in ipairs(sorted) do mean = mean + value end
    mean = mean / #sorted
    local q1, median, q3 = quantile(0.25), quantile(0.5), quantile(0.75)
    local iqr = q3 - q1
    local low_limit, high_limit = q1 - whis * iqr, q3 + whis * iqr
    local whisker_low, whisker_high = q1, q3
    for _, value in ipairs(sorted) do
      if value >= low_limit then
        whisker_low = value
        break
      end
    end
    for index = #sorted, 1, -1 do
      local value = sorted[index]
      if value <= high_limit then
        whisker_high = value
        break
      end
    end
    local outliers = {}
    for _, value in ipairs(sorted) do
      if value < whisker_low or value > whisker_high then
        outliers[#outliers + 1] = value
      end
    end
    local notch_low, notch_high
    if notch then
      local delta = 1.57 * iqr / math.sqrt(#sorted)
      notch_low = math.max(q1, median - delta)
      notch_high = math.min(q3, median + delta)
      if notch_low > notch_high then
        notch_low, notch_high = q1, q3
      end
    end
    self._series[#self._series + 1] = {
      kind = "box", position = index,
      width = widths and widths[index] or width,
      flier_marker = flier_markers and flier_markers[index] or flier_marker,
      flier_size = flier_sizes and flier_sizes[index] or flier_size,
      flier_color = flier_colors and flier_colors[index] or nil,
      flier_edgecolor = flier_edgecolors and flier_edgecolors[index] or
        flier_edgecolor,
      flier_edgewidth = flier_edgewidths and flier_edgewidths[index] or
        flier_edgewidth,
      flier_edgejoin = flier_edgejoins and flier_edgejoins[index] or
        flier_edgejoin,
      flier_edgecap = flier_edgecaps and flier_edgecaps[index] or
        flier_edgecap,
      flier_edgelinestyle = flier_edgelinestyles and
        flier_edgelinestyles[index] or flier_edgelinestyle,
      flier_alpha = flier_alphas and flier_alphas[index] or flier_alpha,
      flier_markerangle = flier_markerangles and
        flier_markerangles[index] or flier_markerangle,
      orientation = orientation, mean = mean,
      showmeans = showmeans, meanline = meanline,
      notch = notch, notch_low = notch_low, notch_high = notch_high,
      showmedians = showmedians,
      whis = whis, showfliers = showfliers,
      showbox = showbox, showwhiskers = showwhiskers, showcaps = showcaps,
      q1 = q1, median = median, q3 = q3,
      low = whisker_low, high = whisker_high, outliers = outliers,
      style = { hatch = hatches and hatches[index] or hatch, color = color_list and color_list[index] or color,
        edgecolor = edge_list and edge_list[index] or nil,
        label = opts.label,
        alpha = alpha_list and alpha_list[index] or alpha_value,
        linewidth = linewidths and linewidths[index] or
          (opts.linewidth ~= nil and linewidth) or nil,
        linestyle = linestyles and linestyles[index] or linestyle,
        mediancolor = mediancolors and mediancolors[index] or
          opts.mediancolor,
        meanlinecolor = meanlinecolors and meanlinecolors[index] or
          opts.meanlinecolor,
        meancolor = meancolors and meancolors[index] or opts.meancolor,
        meanlinestyle = meanline_styles and meanline_styles[index] or
          meanlinestyle,
        meanlinewidth = meanline_widths and meanline_widths[index] or
          meanlinewidth,
        meanlinealpha = meanline_alphas and meanline_alphas[index] or
          meanlinealpha,
        meanlinecap = meanlinecaps and meanlinecaps[index] or meanlinecap,
        medianlinecap = medianlinecaps and medianlinecaps[index] or
          medianlinecap,
        boxlinejoin = box_linejoins and box_linejoins[index] or
          box_linejoin,
        whiskerlinecap = whisker_linecaps and whisker_linecaps[index] or
          whisker_linecap,
        capstyle = capstyles and capstyles[index] or capstyle,
        medianwidth = medianwidths and medianwidths[index] or
          (opts.medianwidth ~= nil and medianwidth) or nil,
        whiskerwidth = whiskerwidths and whiskerwidths[index] or
          (opts.whiskerwidth ~= nil and whiskerwidth) or nil,
        capwidth = capwidths and capwidths[index] or
          (opts.capwidth ~= nil and capwidth) or nil,
        meanmarker = meanmarkers and meanmarkers[index] or meanmarker,
        meansize = meansizes and meansizes[index] or meansize,
        meanmarkeredgecolor = meanmarkeredgecolors and
          meanmarkeredgecolors[index] or meanmarkeredgecolor,
        meanmarkeredgewidth = meanmarkeredgewidths and
          meanmarkeredgewidths[index] or meanmarkeredgewidth,
        meanmarkeredgejoin = meanmarkeredgejoins and
          meanmarkeredgejoins[index] or meanmarkeredgejoin,
        meanmarkeredgecap = meanmarkeredgecaps and
          meanmarkeredgecaps[index] or meanmarkeredgecap,
        meanmarkeralpha = meanmarkeralphas and meanmarkeralphas[index] or
          meanmarkeralpha,
        meanmarkeredgealpha = meanmarkeredgealphas and
          meanmarkeredgealphas[index] or meanmarkeredgealpha,
        meanmarkerangle = meanmarkerangles and
          meanmarkerangles[index] or meanmarkerangle,
        boxlinestyle = boxlinestyles and boxlinestyles[index] or
          boxlinestyle,
        whiskerlinestyle = whiskerlinestyles and
          whiskerlinestyles[index] or whiskerlinestyle,
        caplinestyle = caplinestyles and caplinestyles[index] or
          caplinestyle,
        medianlinestyle = medianlinestyles and
          medianlinestyles[index] or medianlinestyle,
        boxalpha = boxalphas and boxalphas[index] or boxalpha },
    }
    ticks[#ticks + 1] = {
      position = index,
      label = labels and tostring(labels[index]) or ("sample " .. index),
    }
  end
  self._category_ticks = ticks
  self._category_axis = orientation == "horizontal" and "y" or "x"
  return self
end

-- Kernel-density violins for one or more numeric samples.  Each body is a
-- normalized Gaussian KDE evaluated between the sample extrema; quartile,
-- median, center, and extrema marks are exposed as separate SVG elements.
function Figure:violinplot(values, opts)
  opts = util.check_options(opts, VIOLIN_OPTIONS, "violinplot")
  if type(values) ~= "table" or #values == 0 then
    fail("violinplot expects a non-empty table of samples")
  end
  local samples
  if data.is_tensor_like(values) or type(values[1]) == "number" then
    samples = { values }
  else
    samples = values
  end
  local sample_count = #samples

  local width_fractions
  local width_fraction = 0.5
  local width_arg = opts.width
  if opts.widths ~= nil then width_arg = opts.widths end
  if type(width_arg) == "table" then
    if #width_arg ~= sample_count then
      fail("violinplot width array must match the number of samples")
    end
    width_fractions = {}
    for index = 1, sample_count do
      width_fractions[index] = util.check_number(width_arg[index],
        "violinplot width[" .. index .. "]", 0.01, 1)
    end
    width_fraction = width_fractions[1]
  elseif width_arg ~= nil then
    width_fraction = util.check_number(width_arg,
      "violinplot width", 0.01, 1)
  end
  local points = 50
  if opts.points ~= nil then
    points = util.check_integer(opts.points, "violinplot points", 10, 500)
  end
  local bandwidths
  local explicit_bandwidth
  local bandwidth_arg = opts.bandwidth
  if opts.bandwidths ~= nil then bandwidth_arg = opts.bandwidths end
  if type(bandwidth_arg) == "table" then
    if #bandwidth_arg ~= sample_count then
      fail("violinplot bandwidth array must match the number of samples")
    end
    bandwidths = {}
    for index = 1, sample_count do
      bandwidths[index] = util.check_number(bandwidth_arg[index],
        "violinplot bandwidth[" .. index .. "]", 0.000001)
    end
    explicit_bandwidth = bandwidths[1]
  elseif bandwidth_arg ~= nil then
    explicit_bandwidth = util.check_number(bandwidth_arg,
      "violinplot bandwidth", 0.000001)
  end
  local showextrema = opts.showextrema
  if showextrema == nil then showextrema = true end
  util.check_boolean(showextrema, "violinplot showextrema")
  local showmedians = opts.showmedians
  if showmedians == nil then showmedians = true end
  util.check_boolean(showmedians, "violinplot showmedians")
  local showquartiles = opts.showquartiles
  if showquartiles == nil then showquartiles = true end
  util.check_boolean(showquartiles, "violinplot showquartiles")
  local showmeans = opts.showmeans == true
  if opts.showmeans ~= nil then
    util.check_boolean(opts.showmeans, "violinplot showmeans")
  end
  local meanline = opts.meanline == true
  if opts.meanline ~= nil then
    util.check_boolean(opts.meanline, "violinplot meanline")
  end
  local orientation = opts.orientation or "vertical"
  if orientation ~= "vertical" and orientation ~= "horizontal" then
    fail("violinplot orientation must be 'vertical' or 'horizontal'")
  end

  local positions = {}
  if opts.positions ~= nil then
    if type(opts.positions) ~= "table" or #opts.positions ~= sample_count then
      fail("violinplot positions must match the number of samples")
    end
    for index = 1, sample_count do
      positions[index] = util.check_number(opts.positions[index],
        "violinplot positions[" .. index .. "]")
    end
  else
    for index = 1, sample_count do positions[index] = index end
  end
  local sorted_positions = {}
  for index = 1, sample_count do sorted_positions[index] = positions[index] end
  table.sort(sorted_positions)
  local spacing
  for index = 2, #sorted_positions do
    local delta = sorted_positions[index] - sorted_positions[index - 1]
    if delta > 0 and (spacing == nil or delta < spacing) then spacing = delta end
  end
  spacing = spacing or 1
  local base_width = spacing * width_fraction

  local labels = opts.labels
  if labels ~= nil then
    if type(labels) ~= "table" or #labels ~= sample_count then
      fail("violinplot labels must have one entry per sample")
    end
  end
  local color_list
  if opts.colors ~= nil then
    if opts.color ~= nil then
      fail("violinplot colors and color cannot both be set")
    end
    if type(opts.colors) ~= "table" or #opts.colors ~= sample_count then
      fail("violinplot colors must have one entry per sample")
    end
    color_list = {}
    for index = 1, sample_count do
      color_list[index] = util.check_color(opts.colors[index],
        "violinplot colors[" .. index .. "]")
    end
  elseif opts.color ~= nil then
    color_list = {}
    for index = 1, sample_count do
      color_list[index] = util.check_color(opts.color, "violinplot color")
    end
  end

  if opts.edgecolors ~= nil then
    if type(opts.edgecolors) ~= "table" or
        #opts.edgecolors ~= sample_count then
      fail("violinplot edgecolors must have one entry per sample")
    end
    for index = 1, #opts.edgecolors do
      util.check_color(opts.edgecolors[index],
        "violinplot edgecolors[" .. index .. "]")
    end
  end
  local alpha_list
  local alpha = opts.alpha
  if type(alpha) == "table" then
    if #alpha ~= sample_count then
      fail("violinplot alpha array must have one entry per sample")
    end
    alpha_list = {}
    for index = 1, #alpha do
      alpha_list[index] = util.check_alpha(alpha[index],
        "violinplot alpha[" .. index .. "]")
    end
    alpha = alpha_list[1]
  elseif alpha == nil then
    alpha = 0.65
  else
    alpha = util.check_alpha(alpha, "violinplot alpha")
  end
  local function optional_line_style(value, name)
    if value == nil then return nil end
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local medianlinestyle = optional_line_style(opts.medianlinestyle,
    "violinplot medianlinestyle")
  local quartilelinestyle = optional_line_style(opts.quartilelinestyle,
    "violinplot quartilelinestyle")
  local centerlinestyle = optional_line_style(opts.centerlinestyle,
    "violinplot centerlinestyle")
  local meanlinestyle = optional_line_style(opts.meanlinestyle,
    "violinplot meanlinestyle")
  local bodyalpha
  if opts.bodyalpha ~= nil then
    bodyalpha = util.check_alpha(opts.bodyalpha, "violinplot bodyalpha")
  end
  local hatch
  if opts.hatch ~= nil then
    if type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch] then
      fail("violinplot hatch must be /, \\, |, -, +, x, ., or o")
    end
    hatch = opts.hatch
  end
  local hatches
  if opts.hatches ~= nil then
    if type(opts.hatches) ~= "table" or #opts.hatches ~= sample_count then
      fail("violinplot hatches must match the number of samples")
    end
    hatches = {}
    for index = 1, sample_count do
      local value = opts.hatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("violinplot hatches must be /, \\, |, -, +, x, ., or o")
      end
      hatches[index] = value
    end
  end
  local linewidths
  local linewidth = 1
  local linewidth_arg = opts.linewidth
  if opts.linewidths ~= nil then linewidth_arg = opts.linewidths end
  if type(linewidth_arg) == "table" then
    if #linewidth_arg ~= sample_count then
      fail("violinplot linewidth array must match the number of samples")
    end
    linewidths = {}
    for index = 1, sample_count do
      linewidths[index] = util.check_number(linewidth_arg[index],
        "violinplot linewidth[" .. index .. "]", 0)
    end
    linewidth = linewidths[1]
  elseif linewidth_arg ~= nil then
    linewidth = util.check_number(linewidth_arg,
      "violinplot linewidth", 0)
  end
  local linestyles
  local linestyle = "solid"
  local linestyle_arg = opts.linestyle
  if opts.linestyles ~= nil then linestyle_arg = opts.linestyles end
  if type(linestyle_arg) == "table" then
    if #linestyle_arg ~= sample_count then
      fail("violinplot linestyle array must match the number of samples")
    end
    linestyles = {}
    for index = 1, sample_count do
      local value = linestyle_arg[index]
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail("violinplot linestyle must be solid, dashed, or dotted")
      end
      linestyles[index] = value
    end
    linestyle = linestyles[1]
  elseif linestyle_arg ~= nil then
    linestyle = linestyle_arg
    if linestyle ~= "solid" and linestyle ~= "dashed" and
        linestyle ~= "dotted" then
      fail("violinplot linestyle must be solid, dashed, or dotted")
    end
  end
  local mediancolors
  if opts.mediancolors ~= nil then
    if type(opts.mediancolors) ~= "table" or #opts.mediancolors ~= sample_count then
      fail("violinplot mediancolors must match the number of samples")
    end
    mediancolors = {}
    for index = 1, sample_count do
      mediancolors[index] = util.check_color(opts.mediancolors[index],
        "violinplot mediancolors[" .. index .. "]")
    end
  elseif type(opts.mediancolor) == "table" then
    if #opts.mediancolor ~= sample_count then
      fail("violinplot mediancolor array must match the number of samples")
    end
    mediancolors = {}
    for index = 1, sample_count do
      mediancolors[index] = util.check_color(opts.mediancolor[index],
        "violinplot mediancolor[" .. index .. "]")
    end
  elseif opts.mediancolor ~= nil then
    util.check_color(opts.mediancolor, "violinplot mediancolor")
  end
  local meanlinecolors
  if opts.meanlinecolors ~= nil then
    if type(opts.meanlinecolors) ~= "table" or #opts.meanlinecolors ~= sample_count then
      fail("violinplot meanlinecolors must match the number of samples")
    end
    meanlinecolors = {}
    for index = 1, sample_count do
      meanlinecolors[index] = util.check_color(opts.meanlinecolors[index],
        "violinplot meanlinecolors[" .. index .. "]")
    end
  elseif type(opts.meanlinecolor) == "table" then
    if #opts.meanlinecolor ~= sample_count then
      fail("violinplot meanlinecolor array must match the number of samples")
    end
    meanlinecolors = {}
    for index = 1, sample_count do
      meanlinecolors[index] = util.check_color(opts.meanlinecolor[index],
        "violinplot meanlinecolor[" .. index .. "]")
    end
  elseif opts.meanlinecolor ~= nil then
    util.check_color(opts.meanlinecolor, "violinplot meanlinecolor")
  end
  local quartilecolors
  if opts.quartilecolors ~= nil then
    if type(opts.quartilecolors) ~= "table" or #opts.quartilecolors ~= sample_count then
      fail("violinplot quartilecolors must match the number of samples")
    end
    quartilecolors = {}
    for index = 1, sample_count do
      quartilecolors[index] = util.check_color(opts.quartilecolors[index],
        "violinplot quartilecolors[" .. index .. "]")
    end
  elseif type(opts.quartilecolor) == "table" then
    if #opts.quartilecolor ~= sample_count then
      fail("violinplot quartilecolor array must match the number of samples")
    end
    quartilecolors = {}
    for index = 1, sample_count do
      quartilecolors[index] = util.check_color(opts.quartilecolor[index],
        "violinplot quartilecolor[" .. index .. "]")
    end
  elseif opts.quartilecolor ~= nil then
    util.check_color(opts.quartilecolor, "violinplot quartilecolor")
  end

  local centercolors
  if opts.centercolors ~= nil then
    if type(opts.centercolors) ~= "table" or #opts.centercolors ~= sample_count then
      fail("violinplot centercolors must match the number of samples")
    end
    centercolors = {}
    for index = 1, sample_count do
      centercolors[index] = util.check_color(opts.centercolors[index],
        "violinplot centercolors[" .. index .. "]")
    end
  elseif type(opts.centercolor) == "table" then
    if #opts.centercolor ~= sample_count then
      fail("violinplot centercolor array must match the number of samples")
    end
    centercolors = {}
    for index = 1, sample_count do
      centercolors[index] = util.check_color(opts.centercolor[index],
        "violinplot centercolor[" .. index .. "]")
    end
  elseif opts.centercolor ~= nil then
    util.check_color(opts.centercolor, "violinplot centercolor")
  end
  local centerwidths
  local centerwidth = 1
  local centerwidth_arg = opts.centerwidth
  if opts.centerwidths ~= nil then centerwidth_arg = opts.centerwidths end
  if type(centerwidth_arg) == "table" then
    if #centerwidth_arg ~= sample_count then
      fail("violinplot centerwidth array must match the number of samples")
    end
    centerwidths = {}
    for index = 1, sample_count do
      centerwidths[index] = util.check_number(centerwidth_arg[index],
        "violinplot centerwidth[" .. index .. "]", 0)
    end
    centerwidth = centerwidths[1]
  elseif centerwidth_arg ~= nil then
    centerwidth = util.check_number(centerwidth_arg,
      "violinplot centerwidth", 0)
  end
  local extremacolors
  if opts.extremacolors ~= nil then
    if type(opts.extremacolors) ~= "table" or #opts.extremacolors ~= sample_count then
      fail("violinplot extremacolors must match the number of samples")
    end
    extremacolors = {}
    for index = 1, sample_count do
      extremacolors[index] = util.check_color(opts.extremacolors[index],
        "violinplot extremacolors[" .. index .. "]")
    end
  elseif type(opts.extremacolor) == "table" then
    if #opts.extremacolor ~= sample_count then
      fail("violinplot extremacolor array must match the number of samples")
    end
    extremacolors = {}
    for index = 1, sample_count do
      extremacolors[index] = util.check_color(opts.extremacolor[index],
        "violinplot extremacolor[" .. index .. "]")
    end
  elseif opts.extremacolor ~= nil then
    util.check_color(opts.extremacolor, "violinplot extremacolor")
  end
  local extremasizes
  local extremasize = 2.5
  local extremasize_arg = opts.extremasize
  if opts.extremasizes ~= nil then extremasize_arg = opts.extremasizes end
  if type(extremasize_arg) == "table" then
    if #extremasize_arg ~= sample_count then
      fail("violinplot extremasize array must match the number of samples")
    end
    extremasizes = {}
    for index = 1, sample_count do
      extremasizes[index] = util.check_number(extremasize_arg[index],
        "violinplot extremasize[" .. index .. "]", 0)
    end
    extremasize = extremasizes[1]
  elseif extremasize_arg ~= nil then
    extremasize = util.check_number(extremasize_arg,
      "violinplot extremasize", 0)
  end
  local meancolors
  if opts.meancolors ~= nil then
    if type(opts.meancolors) ~= "table" or #opts.meancolors ~= sample_count then
      fail("violinplot meancolors must have one entry per sample")
    end
    meancolors = {}
    for index = 1, sample_count do
      meancolors[index] = util.check_color(opts.meancolors[index],
        "violinplot meancolors[" .. index .. "]")
    end
  elseif type(opts.meancolor) == "table" then
    if #opts.meancolor ~= sample_count then
      fail("violinplot meancolor array must match the number of samples")
    end
    meancolors = {}
    for index = 1, sample_count do
      meancolors[index] = util.check_color(opts.meancolor[index],
        "violinplot meancolor[" .. index .. "]")
    end
  elseif opts.meancolor ~= nil then
    util.check_color(opts.meancolor, "violinplot meancolor")
  end

  local function optional_per_sample(value, name, default, checker)
    local list
    local scalar = default
    if type(value) == "table" then
      if #value ~= sample_count then
        fail(name .. " must have one entry per sample")
      end
      list = {}
      for index = 1, #value do
        list[index] = checker(value[index], name .. "[" .. index .. "]")
      end
      scalar = list[1]
    elseif value ~= nil then
      scalar = checker(value, name)
    end
    return list, scalar
  end
  local function width_checker(value, name)
    return util.check_number(value, name, 0)
  end
  local function violin_style_checker(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail(name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  local medianlinestyles = optional_per_sample(opts.medianlinestyles,
    "violinplot medianlinestyles", nil, violin_style_checker)
  local quartilelinestyles = optional_per_sample(opts.quartilelinestyles,
    "violinplot quartilelinestyles", nil, violin_style_checker)
  local centerlinestyles = optional_per_sample(opts.centerlinestyles,
    "violinplot centerlinestyles", nil, violin_style_checker)
  local meanlinestyles = optional_per_sample(opts.meanlinestyles,
    "violinplot meanlinestyles", nil, violin_style_checker)
  local meanlinewidths, meanlinewidth = optional_per_sample(
    opts.meanlinewidths, "violinplot meanlinewidths", 1.5, width_checker)
  if opts.meanlinewidth ~= nil then
    meanlinewidth = width_checker(opts.meanlinewidth,
      "violinplot meanlinewidth")
  end
  local meanlinealphas, meanlinealpha = optional_per_sample(
    opts.meanlinealphas, "violinplot meanlinealphas", 1, util.check_alpha)
  if opts.meanlinealpha ~= nil then
    meanlinealpha = util.check_alpha(opts.meanlinealpha,
      "violinplot meanlinealpha")
  end
  local function body_join_checker(value, name)
    if value ~= "miter" and value ~= "round" and value ~= "bevel" then
      fail(name .. " must be miter, round, or bevel")
    end
    return value
  end
  local function body_cap_checker(value, name)
    if value ~= "round" and value ~= "butt" and value ~= "square" then
      fail(name .. " must be round, butt, or square")
    end
    return value
  end
  local meanlinecaps, meanlinecap = optional_per_sample(opts.meanlinecaps,
    "violinplot meanlinecaps", "butt", body_cap_checker)
  if opts.meanlinecap ~= nil then
    meanlinecap = body_cap_checker(opts.meanlinecap,
      "violinplot meanlinecap")
  end
  local bodylinejoins, bodylinejoin = optional_per_sample(opts.bodylinejoins,
    "violinplot bodylinejoins", "miter", body_join_checker)
  if opts.bodylinejoin ~= nil then
    bodylinejoin = body_join_checker(opts.bodylinejoin,
      "violinplot bodylinejoin")
  end
  local medianlinecaps, medianlinecap = optional_per_sample(
    opts.medianlinecaps, "violinplot medianlinecaps", "butt",
    body_cap_checker)
  if opts.medianlinecap ~= nil then
    medianlinecap = body_cap_checker(opts.medianlinecap,
      "violinplot medianlinecap")
  end
  local quartilelinecaps, quartilelinecap = optional_per_sample(
    opts.quartilelinecaps, "violinplot quartilelinecaps", "butt",
    body_cap_checker)
  if opts.quartilelinecap ~= nil then
    quartilelinecap = body_cap_checker(opts.quartilelinecap,
      "violinplot quartilelinecap")
  end
  local centerlinecaps, centerlinecap = optional_per_sample(
    opts.centerlinecaps, "violinplot centerlinecaps", "butt",
    body_cap_checker)
  if opts.centerlinecap ~= nil then
    centerlinecap = body_cap_checker(opts.centerlinecap,
      "violinplot centerlinecap")
  end
  local bodyalphas = optional_per_sample(opts.bodyalphas,
    "violinplot bodyalphas", nil, util.check_alpha)
  local medianwidths, medianwidth
  if opts.medianwidths ~= nil then
    medianwidths, medianwidth = optional_per_sample(opts.medianwidths,
      "violinplot medianwidths", 2, width_checker)
  else
    medianwidths, medianwidth = optional_per_sample(opts.medianwidth,
      "violinplot medianwidth", 2, width_checker)
  end
  local quartilewidths, quartilewidth
  if opts.quartilewidths ~= nil then
    quartilewidths, quartilewidth = optional_per_sample(opts.quartilewidths,
      "violinplot quartilewidths", 1, width_checker)
  else
    quartilewidths, quartilewidth = optional_per_sample(opts.quartilewidth,
      "violinplot quartilewidth", 1, width_checker)
  end
  local extremaedgewidths, extremaedgewidth
  if opts.extremaedgewidths ~= nil then
    extremaedgewidths, extremaedgewidth = optional_per_sample(
      opts.extremaedgewidths, "violinplot extremaedgewidths", nil,
      width_checker)
  else
    extremaedgewidths, extremaedgewidth = optional_per_sample(
      opts.extremaedgewidth, "violinplot extremaedgewidth", nil,
      width_checker)
  end
  local meanmarkers, meanmarker
  if opts.meanmarkers ~= nil then
    meanmarkers, meanmarker = optional_per_sample(opts.meanmarkers,
      "violinplot meanmarkers", "circle", checked_marker)
  else
    meanmarkers, meanmarker = optional_per_sample(opts.meanmarker,
      "violinplot meanmarker", "circle", checked_marker)
  end
  local meansizes, meansize
  if opts.meansizes ~= nil then
    meansizes, meansize = optional_per_sample(opts.meansizes,
      "violinplot meansizes", 3, function(value, name)
        return util.check_number(value, name, 0.1)
      end)
  else
    meansizes, meansize = optional_per_sample(opts.meansize,
      "violinplot meansize", 3, function(value, name)
        return util.check_number(value, name, 0.1)
      end)
  end
  local extremamarkers, extremamarker
  if opts.extremamarkers ~= nil then
    extremamarkers, extremamarker = optional_per_sample(
      opts.extremamarkers, "violinplot extremamarkers", "circle",
      checked_marker)
  else
    extremamarkers, extremamarker = optional_per_sample(
      opts.extremamarker, "violinplot extremamarker", "circle",
      checked_marker)
  end
  local extremaedgecolor
  if opts.extremaedgecolor ~= nil and
      type(opts.extremaedgecolor) ~= "table" then
    extremaedgecolor = util.check_color(opts.extremaedgecolor,
      "violinplot extremaedgecolor")
  end
  local extremaedgecolors
  if opts.extremaedgecolors ~= nil then
    extremaedgecolors = optional_per_sample(opts.extremaedgecolors,
      "violinplot extremaedgecolors", nil, util.check_color)
  elseif type(opts.extremaedgecolor) == "table" then
    extremaedgecolors = optional_per_sample(opts.extremaedgecolor,
      "violinplot extremaedgecolor", nil, util.check_color)
    extremaedgecolor = extremaedgecolors and extremaedgecolors[1] or
      extremaedgecolor
  end
  local extremaalpha = 1
  if opts.extremaalpha ~= nil then
    extremaalpha = util.check_alpha(opts.extremaalpha,
      "violinplot extremaalpha")
  end
  local extremaalphas = optional_per_sample(opts.extremaalphas,
    "violinplot extremaalphas", extremaalpha, util.check_alpha)
  local meanmarkeredgecolor
  if opts.meanmarkeredgecolor ~= nil then
    meanmarkeredgecolor = util.check_color(opts.meanmarkeredgecolor,
      "violinplot meanmarkeredgecolor")
  end
  local meanmarkeredgecolors = optional_per_sample(opts.meanmarkeredgecolors,
    "violinplot meanmarkeredgecolors", nil, util.check_color)
  local meanmarkeredgewidth = 1
  if opts.meanmarkeredgewidth ~= nil then
    meanmarkeredgewidth = util.check_number(opts.meanmarkeredgewidth,
      "violinplot meanmarkeredgewidth", 0)
  end
  local meanmarkeredgewidths = optional_per_sample(opts.meanmarkeredgewidths,
    "violinplot meanmarkeredgewidths", meanmarkeredgewidth,
    function(value, name)
      return util.check_number(value, name, 0)
    end)
  local extremaedgejoins, extremaedgejoin = optional_per_sample(
    opts.extremaedgejoins, "violinplot extremaedgejoins", nil,
    function(value, name)
      return checked_marker_join(value, "violinplot", name)
    end)
  if opts.extremaedgejoin ~= nil then
    extremaedgejoin = checked_marker_join(opts.extremaedgejoin, "violinplot",
      "extremaedgejoin")
  end
  local extremaedgecaps, extremaedgecap = optional_per_sample(
    opts.extremaedgecaps, "violinplot extremaedgecaps", nil,
    function(value, name)
      return checked_marker_cap(value, "violinplot", name)
    end)
  if opts.extremaedgecap ~= nil then
    extremaedgecap = checked_marker_cap(opts.extremaedgecap, "violinplot",
      "extremaedgecap")
  end
  local extremaedgealphas, extremaedgealpha = optional_per_sample(
    opts.extremaedgealphas, "violinplot extremaedgealphas", nil,
    util.check_alpha)
  if opts.extremaedgealpha ~= nil then
    extremaedgealpha = util.check_alpha(opts.extremaedgealpha,
      "violinplot extremaedgealpha")
  end
  local extremaedgelinestyles, extremaedgelinestyle = optional_per_sample(
    opts.extremaedgelinestyles, "violinplot extremaedgelinestyles", nil,
    function(value, name)
      return checked_marker_linestyle(value, "violinplot", name)
    end)
  if opts.extremaedgelinestyle ~= nil then
    extremaedgelinestyle = checked_marker_linestyle(
      opts.extremaedgelinestyle, "violinplot", "extremaedgelinestyle")
  end
  local meanmarkeredgejoins, meanmarkeredgejoin = optional_per_sample(
    opts.meanmarkeredgejoins, "violinplot meanmarkeredgejoins", nil,
    function(value, name)
      return checked_marker_join(value, "violinplot", name)
    end)
  if opts.meanmarkeredgejoin ~= nil then
    meanmarkeredgejoin = checked_marker_join(opts.meanmarkeredgejoin,
      "violinplot", "meanmarkeredgejoin")
  end
  local meanmarkeredgecaps, meanmarkeredgecap = optional_per_sample(
    opts.meanmarkeredgecaps, "violinplot meanmarkeredgecaps", nil,
    function(value, name)
      return checked_marker_cap(value, "violinplot", name)
    end)
  if opts.meanmarkeredgecap ~= nil then
    meanmarkeredgecap = checked_marker_cap(opts.meanmarkeredgecap,
      "violinplot", "meanmarkeredgecap")
  end
  local meanmarkeralphas, meanmarkeralpha = optional_per_sample(
    opts.meanmarkeralphas, "violinplot meanmarkeralphas", 1, util.check_alpha)
  if opts.meanmarkeralpha ~= nil then
    meanmarkeralpha = util.check_alpha(opts.meanmarkeralpha,
      "violinplot meanmarkeralpha")
  end
  local meanmarkeredgealphas, meanmarkeredgealpha = optional_per_sample(
    opts.meanmarkeredgealphas, "violinplot meanmarkeredgealphas", nil,
    util.check_alpha)
  if opts.meanmarkeredgealpha ~= nil then
    meanmarkeredgealpha = util.check_alpha(opts.meanmarkeredgealpha,
      "violinplot meanmarkeredgealpha")
  end
  local meanmarkerangles, meanmarkerangle = optional_per_sample(
    opts.meanmarkerangles, "violinplot meanmarkerangles", 0,
    function(value, name) return util.check_number(value, name) end)

  local ticks = {}
  for index = 1, sample_count do
    local series_width = spacing *
      (width_fractions and width_fractions[index] or width_fraction)
    local values_v = data.sequence(samples[index],
      "violinplot sample " .. index)
    if #values_v == 0 then fail("violinplot samples must be non-empty") end
    local sorted = {}
    for i = 1, #values_v do sorted[i] = values_v[i] end
    table.sort(sorted)
    local function quantile(p)
      if #sorted == 1 then return sorted[1] end
      local position = ( #sorted - 1) * p
      local lower = math.floor(position) + 1
      local upper = math.min(#sorted, lower + 1)
      local fraction = position - math.floor(position)
      return sorted[lower] + (sorted[upper] - sorted[lower]) * fraction
    end
    local minimum, maximum = sorted[1], sorted[#sorted]
    if minimum == maximum then
      local pad = math.abs(minimum) * 0.5
      if pad == 0 then pad = 0.5 end
      minimum, maximum = minimum - pad, maximum + pad
    end
    local span = maximum - minimum
    local mean = 0
    for _, value in ipairs(sorted) do mean = mean + value end
    mean = mean / #sorted
    local bandwidth = bandwidths and bandwidths[index] or explicit_bandwidth
    if bandwidth == nil then
      local variance = 0
      if #sorted > 1 then
        for _, value in ipairs(sorted) do
          local delta = value - mean
          variance = variance + delta * delta
        end
        variance = variance / (#sorted - 1)
      end
      bandwidth = 1.06 * math.sqrt(variance) * ((#sorted) ^ (-0.2))
      if bandwidth <= 0 then bandwidth = span / 4 end
      if bandwidth <= 0 then bandwidth = 0.5 end
    end

    local densities = {}
    local maximum_density = 0
    local normalizer = 1 / (bandwidth * math.sqrt(2 * math.pi) * #sorted)
    for point = 1, points do
      local y = minimum + span * (point - 1) / (points - 1)
      local total = 0
      for _, value in ipairs(sorted) do
        local z = (y - value) / bandwidth
        total = total + math.exp(-0.5 * z * z)
      end
      local density = total * normalizer
      densities[point] = density
      if density > maximum_density then maximum_density = density end
    end
    if maximum_density <= 0 then maximum_density = 1 end
    for point = 1, points do
      densities[point] = densities[point] / maximum_density
    end
    -- Taper the tips so every violin closes cleanly at the data extrema.
    densities[1] = 0
    densities[points] = 0

    local body_x, body_y = {}, {}
    for point = 1, points do
      local value = minimum + span * (point - 1) / (points - 1)
      local offset = series_width * 0.5 * densities[point]
      if orientation == "horizontal" then
        body_x[#body_x + 1] = value
        body_y[#body_y + 1] = positions[index] + offset
      else
        body_x[#body_x + 1] = positions[index] + offset
        body_y[#body_y + 1] = value
      end
    end
    for point = points - 1, 2, -1 do
      local value = minimum + span * (point - 1) / (points - 1)
      local offset = series_width * 0.5 * densities[point]
      if orientation == "horizontal" then
        body_x[#body_x + 1] = value
        body_y[#body_y + 1] = positions[index] - offset
      else
        body_x[#body_x + 1] = positions[index] - offset
        body_y[#body_y + 1] = value
      end
    end

    local color = color_list and color_list[index] or
      colors.next(self._color_serial)
    if color_list == nil then self._color_serial = self._color_serial + 1 end
    local edgecolor
    if opts.edgecolors ~= nil then
      edgecolor = opts.edgecolors[index]
    elseif opts.edgecolor ~= nil then
      edgecolor = util.check_color(opts.edgecolor, "violinplot edgecolor")
    else
      edgecolor = color
    end
    local style = checked_style(self, {
      color = color,
      label = labels and labels[index] or opts.label,
      alpha = alpha_list and alpha_list[index] or alpha,
      edgecolor = edgecolor,
    }, "violinplot")
    style.linewidth = linewidths and linewidths[index] or linewidth
    style.linestyle = linestyles and linestyles[index] or linestyle
    style.mediancolor = mediancolors and mediancolors[index] or
      opts.mediancolor
    style.meanlinecolor = meanlinecolors and meanlinecolors[index] or
      opts.meanlinecolor
    style.quartilecolor = quartilecolors and quartilecolors[index] or
      opts.quartilecolor
    style.centercolor = centercolors and centercolors[index] or
      opts.centercolor
    style.centerwidth = centerwidths and centerwidths[index] or
      (opts.centerwidth ~= nil and centerwidth) or nil
    style.extremacolor = extremacolors and extremacolors[index] or
      opts.extremacolor
    style.extremasize = extremasizes and extremasizes[index] or
      (opts.extremasize ~= nil and extremasize) or nil
    style.meancolor = meancolors and meancolors[index] or opts.meancolor
    style.medianwidth = medianwidths and medianwidths[index] or
      (opts.medianwidth ~= nil and medianwidth) or nil
    style.quartilewidth = quartilewidths and quartilewidths[index] or
      (opts.quartilewidth ~= nil and quartilewidth) or nil
    style.extremaedgewidth = extremaedgewidths and
      extremaedgewidths[index] or
      (opts.extremaedgewidth ~= nil and extremaedgewidth) or nil
    style.meanmarker = meanmarkers and meanmarkers[index] or meanmarker
    style.meansize = meansizes and meansizes[index] or meansize
    style.extremamarker = extremamarkers and extremamarkers[index] or
      extremamarker
    style.extremaedgecolor = extremaedgecolors and
      extremaedgecolors[index] or extremaedgecolor
    style.extremaalpha = extremaalphas and extremaalphas[index] or
      extremaalpha
    style.meanmarkeredgecolor = meanmarkeredgecolors and
      meanmarkeredgecolors[index] or meanmarkeredgecolor
    style.meanmarkeredgewidth = meanmarkeredgewidths and
      meanmarkeredgewidths[index] or meanmarkeredgewidth
    style.meanmarkeredgejoin = meanmarkeredgejoins and
      meanmarkeredgejoins[index] or meanmarkeredgejoin
    style.meanmarkeredgecap = meanmarkeredgecaps and
      meanmarkeredgecaps[index] or meanmarkeredgecap
    style.meanmarkeralpha = meanmarkeralphas and
      meanmarkeralphas[index] or meanmarkeralpha
    style.meanmarkeredgealpha = meanmarkeredgealphas and
      meanmarkeredgealphas[index] or meanmarkeredgealpha
    style.extremaedgejoin = extremaedgejoins and
      extremaedgejoins[index] or extremaedgejoin
    style.extremaedgecap = extremaedgecaps and
      extremaedgecaps[index] or extremaedgecap
    style.extremaedgealpha = extremaedgealphas and
      extremaedgealphas[index] or extremaedgealpha
    style.extremaedgelinestyle = extremaedgelinestyles and
      extremaedgelinestyles[index] or extremaedgelinestyle
    style.meanmarkerangle = meanmarkerangles and
      meanmarkerangles[index] or meanmarkerangle
    style.medianlinestyle = medianlinestyles and
      medianlinestyles[index] or medianlinestyle
    style.quartilelinestyle = quartilelinestyles and
      quartilelinestyles[index] or quartilelinestyle
    style.centerlinestyle = centerlinestyles and
      centerlinestyles[index] or centerlinestyle
    style.meanlinestyle = meanlinestyles and
      meanlinestyles[index] or meanlinestyle
    style.meanlinewidth = meanlinewidths and meanlinewidths[index] or
      meanlinewidth
    style.meanlinealpha = meanlinealphas and meanlinealphas[index] or
      meanlinealpha
    style.meanlinecap = meanlinecaps and meanlinecaps[index] or meanlinecap
    style.bodyalpha = bodyalphas and bodyalphas[index] or bodyalpha
    style.bodylinejoin = bodylinejoins and bodylinejoins[index] or
      bodylinejoin
    style.medianlinecap = medianlinecaps and
      medianlinecaps[index] or medianlinecap
    style.quartilelinecap = quartilelinecaps and
      quartilelinecaps[index] or quartilelinecap
    style.centerlinecap = centerlinecaps and
      centerlinecaps[index] or centerlinecap
    style.edgecolor = edgecolor
    style.hatch = hatches and hatches[index] or hatch

    self._series[#self._series + 1] = {
      kind = "violin",
      position = positions[index],
      width = series_width,
      points = points,
      bandwidth = bandwidth,
      values = sorted,
      densities = densities,
      body_x = body_x,
      body_y = body_y,
      minimum = minimum,
      maximum = maximum,
      mean = mean,
      q1 = quantile(0.25),
      median = quantile(0.5),
      q3 = quantile(0.75),
      showextrema = showextrema,
      showmedians = showmedians,
      showquartiles = showquartiles,
      showmeans = showmeans,
      meanline = meanline,
      orientation = orientation,
      style = style,
    }
    ticks[#ticks + 1] = {
      position = positions[index],
      label = labels and tostring(labels[index]) or ("sample " .. index),
    }
  end
  self._category_ticks = ticks
  self._category_axis = orientation == "horizontal" and "y" or "x"
  return self
end

function Figure:errorbar(x, y, yerr, xerr, opts)
  -- Allow the common four-argument form: errorbar(x, y, yerr, opts).  An
  -- asymmetric xerr table is recognized before the options form so that
  -- { lower = ..., upper = ... } can be passed as the fourth argument.
  if opts == nil and type(xerr) == "table" then
    local asymmetric_xerr = xerr.lower ~= nil or xerr.upper ~= nil or
      type(xerr[1]) == "table" or type(xerr[2]) == "table"
    if not asymmetric_xerr then
      local has_string_key = false
      for key in pairs(xerr) do
        if type(key) == "string" then has_string_key = true; break end
      end
      if has_string_key then
        opts, xerr = xerr, nil
      end
    end
  end
  opts = util.check_options(opts, ERRORBAR_OPTIONS, "errorbar")
  local xv = data.sequence(x, "errorbar x")
  local yv = data.sequence(y, "errorbar y")
  if #xv ~= #yv then
    fail(string.format("errorbar x and y must have the same length (%d ~= %d)",
      #xv, #yv))
  end
  if yerr == nil then fail("errorbar requires yerr") end

  local yerr_lower, yerr_upper, yerr_asymmetric =
    error_components(yerr, #xv, "errorbar yerr")
  local xerr_lower, xerr_upper, xerr_asymmetric
  if xerr ~= nil then
    xerr_lower, xerr_upper, xerr_asymmetric =
      error_components(xerr, #xv, "errorbar xerr")
  end

  local linewidth = 1.5
  if opts.linewidth ~= nil then
    linewidth = util.check_number(opts.linewidth, "errorbar linewidth", 0)
  end
  local linestyle = opts.linestyle or "solid"
  if type(linestyle) ~= "string" or not LINESTYLES[linestyle] then
    fail("errorbar linestyle must be one of solid, dashed, dotted, or none")
  end
  local linecap = opts.linecap or "round"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("errorbar linecap must be round, butt, or square")
  end
  local linejoin = opts.linejoin or "round"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("errorbar linejoin must be miter, round, or bevel")
  end
  local marker = checked_marker(opts.marker == nil and "circle" or opts.marker,
    "errorbar")
  local markers
  if opts.markers ~= nil then
    markers, marker = checked_markers(opts.markers, #xv, "errorbar")
  end
  local markersizes
  local markersize = 4
  if opts.markersizes ~= nil then
    if type(opts.markersizes) ~= "table" or #opts.markersizes ~= #xv then
      fail("errorbar markersizes must match the number of points")
    end
    markersizes = {}
    for index = 1, #xv do
      markersizes[index] = util.check_number(opts.markersizes[index],
        "errorbar markersizes[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  elseif type(opts.markersize) == "table" then
    if #opts.markersize ~= #xv then
      fail("errorbar markersize array must match the number of points")
    end
    markersizes = {}
    for index = 1, #opts.markersize do
      markersizes[index] = util.check_number(opts.markersize[index],
        "errorbar markersize[" .. index .. "]", 0.1)
    end
    markersize = markersizes[1]
  elseif opts.markersize ~= nil then
    markersize = util.check_number(opts.markersize, "errorbar markersize", 0.1)
  end
  local capsizes
  local capsize = 4
  local capsize_arg = opts.capsize
  if opts.capsizes ~= nil then capsize_arg = opts.capsizes end
  if type(capsize_arg) == "table" then
    if #capsize_arg ~= #xv then
      fail("errorbar capsize array must match the number of points")
    end
    capsizes = {}
    for index = 1, #xv do
      capsizes[index] = util.check_number(capsize_arg[index],
        "errorbar capsize[" .. index .. "]", 0)
    end
    capsize = capsizes[1]
  elseif capsize_arg ~= nil then
    capsize = util.check_number(capsize_arg, "errorbar capsize", 0)
  end
  local elinewidths
  local elinewidth = 1
  local elinewidth_arg = opts.elinewidth
  if opts.elinewidths ~= nil then elinewidth_arg = opts.elinewidths end
  if type(elinewidth_arg) == "table" then
    if #elinewidth_arg ~= #xv then
      fail("errorbar elinewidth array must match the number of points")
    end
    elinewidths = {}
    for index = 1, #xv do
      elinewidths[index] = util.check_number(elinewidth_arg[index],
        "errorbar elinewidth[" .. index .. "]", 0)
    end
    elinewidth = elinewidths[1]
  elseif elinewidth_arg ~= nil then
    elinewidth = util.check_number(elinewidth_arg, "errorbar elinewidth", 0)
  end
  local function per_point_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value ~= #xv then
      fail("errorbar " .. name .. " must match the number of points")
    end
    local out = {}
    for index = 1, #xv do
      out[index] = checker(value[index],
        "errorbar " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local markeredgealpha
  if opts.markeredgealpha ~= nil then
    markeredgealpha = util.check_alpha(opts.markeredgealpha,
      "errorbar markeredgealpha")
  end
  local markeredgealphas = per_point_array(opts.markeredgealphas,
    "markeredgealphas", util.check_alpha)
  local markeredgejoins = per_point_array(opts.markeredgejoins,
    "markeredgejoins", function(value, name)
      return checked_marker_join(value, "errorbar", name)
    end)
  local markeredgecap
  if opts.markeredgecap ~= nil then
    markeredgecap = checked_marker_cap(opts.markeredgecap, "errorbar",
      "markeredgecap")
  end
  local markeredgecaps = per_point_array(opts.markeredgecaps,
    "markeredgecaps", function(value, name)
      return checked_marker_cap(value, "errorbar", name)
    end)
  local markeredgelinestyles = per_point_array(opts.markeredgelinestyles,
    "markeredgelinestyles", function(value, name)
      return checked_marker_linestyle(value, "errorbar", name)
    end)
  local markerfillalpha
  if opts.markerfillalpha ~= nil then
    markerfillalpha = util.check_alpha(opts.markerfillalpha,
      "errorbar markerfillalpha")
  end
  local markerfillalphas = per_point_array(opts.markerfillalphas,
    "markerfillalphas", util.check_alpha)
  local markerangles = per_point_array(opts.markerangles, "markerangles",
    function(value, name) return util.check_number(value, name) end)
  local elinestyles = per_point_array(opts.elinestyles, "elinestyles",
    function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local errorcapstyles = per_point_array(opts.errorcapstyles,
    "errorcapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local erroralphas = per_point_array(opts.erroralphas, "erroralphas",
    util.check_alpha)
  local caplinecolors
  if type(opts.caplinecolor) == "table" then
    caplinecolors = per_point_array(opts.caplinecolor, "caplinecolor",
      util.check_color)
  end
  local caplinewidths
  if type(opts.caplinewidth) == "table" then
    caplinewidths = per_point_array(opts.caplinewidth, "caplinewidth",
      function(value, name) return util.check_number(value, name, 0) end)
  end
  local caplinecolor
  if caplinecolors ~= nil then
    caplinecolor = caplinecolors[1]
  elseif opts.caplinecolor ~= nil then
    caplinecolor = util.check_color(opts.caplinecolor, "errorbar caplinecolor")
  end
  local caplinewidth
  if caplinewidths ~= nil then
    caplinewidth = caplinewidths[1]
  elseif opts.caplinewidth ~= nil then
    caplinewidth = util.check_number(opts.caplinewidth,
      "errorbar caplinewidth", 0)
  end
  local caplinealpha
  if opts.caplinealpha ~= nil then
    caplinealpha = util.check_alpha(opts.caplinealpha,
      "errorbar caplinealpha")
  end
  local caplinealphas = per_point_array(opts.caplinealphas, "caplinealphas",
    util.check_alpha)
  local caplinecapstyle
  if opts.caplinecapstyle ~= nil then
    if opts.caplinecapstyle ~= "round" and opts.caplinecapstyle ~= "butt" and
        opts.caplinecapstyle ~= "square" then
      fail("errorbar caplinecapstyle must be round, butt, or square")
    end
    caplinecapstyle = opts.caplinecapstyle
  end
  local caplinecapstyles = per_point_array(opts.caplinecapstyles,
    "caplinecapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  local caplinelestyle
  if opts.caplinelestyle ~= nil then
    if opts.caplinelestyle ~= "solid" and opts.caplinelestyle ~= "dashed" and
        opts.caplinelestyle ~= "dotted" then
      fail("errorbar caplinelestyle must be solid, dashed, or dotted")
    end
    caplinelestyle = opts.caplinelestyle
  end
  local caplinelestyles = per_point_array(opts.caplinelestyles,
    "caplinelestyles", function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  local errorevery = 1
  if opts.errorevery ~= nil then
    errorevery = util.check_integer(opts.errorevery,
      "errorbar errorevery", 1)
  end
  local elinestyle = opts.elinestyle or "solid"
  if elinestyle ~= "solid" and elinestyle ~= "dashed" and
      elinestyle ~= "dotted" then
    fail("errorbar elinestyle must be solid, dashed, or dotted")
  end
  local errorcapstyle = opts.errorcapstyle or "round"
  if errorcapstyle ~= "round" and errorcapstyle ~= "butt" and
      errorcapstyle ~= "square" then
    fail("errorbar errorcapstyle must be round, butt, or square")
  end
  local erroralpha = 1
  if opts.erroralpha ~= nil then
    erroralpha = util.check_alpha(opts.erroralpha, "errorbar erroralpha")
  end
  local lolims = checked_limit_flags(opts.lolims, #xv, "errorbar lolims")
  local uplims = checked_limit_flags(opts.uplims, #xv, "errorbar uplims")
  local xlolims = checked_limit_flags(opts.xlolims, #xv,
    "errorbar xlolims")
  local xuplims = checked_limit_flags(opts.xuplims, #xv,
    "errorbar xuplims")

  local style_opts = opts
  local point_ecolors
  if opts.ecolors ~= nil then
    if type(opts.ecolors) ~= "table" or #opts.ecolors ~= #xv then
      fail("errorbar ecolors must match the number of points")
    end
    point_ecolors = {}
    for index = 1, #xv do
      point_ecolors[index] = util.check_color(opts.ecolors[index],
        "errorbar ecolors[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.ecolor = point_ecolors[1]
  elseif type(opts.ecolor) == "table" then
    if #opts.ecolor ~= #xv then
      fail("errorbar ecolor array must match the number of points")
    end
    point_ecolors = {}
    for index = 1, #opts.ecolor do
      point_ecolors[index] = util.check_color(opts.ecolor[index],
        "errorbar ecolor[" .. index .. "]")
    end
    style_opts = {}
    for key, value in pairs(opts) do style_opts[key] = value end
    style_opts.ecolor = point_ecolors[1]
  end
  local markeredgewidths
  if opts.markeredgewidths ~= nil then
    if type(opts.markeredgewidths) ~= "table" or
        #opts.markeredgewidths ~= #xv then
      fail("errorbar markeredgewidths must match the number of points")
    end
    markeredgewidths = {}
    for index = 1, #xv do
      markeredgewidths[index] = util.check_number(opts.markeredgewidths[index],
        "errorbar markeredgewidths[" .. index .. "]", 0)
    end
  else
    markeredgewidths = checked_marker_widths(opts.markeredgewidth, #xv,
      "errorbar")
  end
  if markeredgewidths ~= nil then
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgewidth = markeredgewidths[1]
  end
  local markerfacecolors
  if opts.markerfacecolors ~= nil then
    if type(opts.markerfacecolors) ~= "table" or
        #opts.markerfacecolors ~= #xv then
      fail("errorbar markerfacecolors must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #xv do
      markerfacecolors[index] = util.check_color(opts.markerfacecolors[index],
        "errorbar markerfacecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  elseif type(opts.markerfacecolor) == "table" then
    if #opts.markerfacecolor ~= #xv then
      fail("errorbar markerfacecolor array must match the number of points")
    end
    markerfacecolors = {}
    for index = 1, #opts.markerfacecolor do
      markerfacecolors[index] = util.check_color(opts.markerfacecolor[index],
        "errorbar markerfacecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markerfacecolor = markerfacecolors[1]
  end
  local markeredgecolors
  if opts.markeredgecolors ~= nil then
    if type(opts.markeredgecolors) ~= "table" or
        #opts.markeredgecolors ~= #xv then
      fail("errorbar markeredgecolors must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #xv do
      markeredgecolors[index] = util.check_color(opts.markeredgecolors[index],
        "errorbar markeredgecolors[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgecolor = markeredgecolors[1]
  elseif type(opts.markeredgecolor) == "table" then
    if #opts.markeredgecolor ~= #xv then
      fail("errorbar markeredgecolor array must match the number of points")
    end
    markeredgecolors = {}
    for index = 1, #opts.markeredgecolor do
      markeredgecolors[index] = util.check_color(opts.markeredgecolor[index],
        "errorbar markeredgecolor[" .. index .. "]")
    end
    if style_opts == opts then
      style_opts = {}
      for key, value in pairs(opts) do style_opts[key] = value end
    end
    style_opts.markeredgecolor = markeredgecolors[1]
  end
  local style = checked_style(self, style_opts, "errorbar")
  if opts.markerhatch ~= nil then
    if type(opts.markerhatch) ~= "string" or not HATCH_TYPES[opts.markerhatch] then
      fail("errorbar markerhatch must be /, \\, |, -, +, x, ., or o")
    end
    style.markerhatch = opts.markerhatch
  end
  if opts.markerhatches ~= nil then
    if type(opts.markerhatches) ~= "table" or #opts.markerhatches ~= #xv then
      fail("errorbar markerhatches must match the number of points")
    end
    style.markerhatches = {}
    for index = 1, #xv do
      local value = opts.markerhatches[index]
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("errorbar markerhatches must be /, \\, |, -, +, x, ., or o")
      end
      style.markerhatches[index] = value
    end
  end
  if opts.linealpha ~= nil then
    style.linealpha = util.check_alpha(opts.linealpha, "errorbar linealpha")
  end
  style.linewidth = linewidth
  style.linestyle = linestyle
  style.linecap = linecap
  style.linejoin = linejoin
  style.marker = marker
  style.markers = markers
  style.markersize = markersize
  style.markersizes = markersizes
  checked_marker_style(style_opts, "errorbar", style)
  style.markeredgewidths = markeredgewidths
  style.markerfacecolors = markerfacecolors
  style.markeredgecolors = markeredgecolors
  style.elinestyle = elinestyle
  style.errorcapstyle = errorcapstyle
  style.erroralpha = erroralpha
  style.elinestyles = elinestyles
  style.errorcapstyles = errorcapstyles
  style.erroralphas = erroralphas
  style.caplinecolor = caplinecolor
  style.caplinecolors = caplinecolors
  style.caplinewidth = caplinewidth
  style.caplinewidths = caplinewidths
  style.caplinealpha = caplinealpha
  style.caplinealphas = caplinealphas
  style.caplinecapstyle = caplinecapstyle
  style.caplinecapstyles = caplinecapstyles
  style.caplinelestyle = caplinelestyle
  style.caplinelestyles = caplinelestyles
  style.capsize = capsize
  style.capsizes = capsizes
  style.elinewidth = elinewidth
  style.elinewidths = elinewidths
  if style_opts.ecolor ~= nil then
    style.ecolor = util.check_color(style_opts.ecolor, "errorbar ecolor")
  else
    style.ecolor = style.color
  end
  style.ecolors = point_ecolors
  style.markeredgealpha = markeredgealpha
  style.markeredgealphas = markeredgealphas
  style.markeredgejoins = markeredgejoins
  style.markeredgecap = markeredgecap
  style.markeredgecaps = markeredgecaps
  style.markeredgelinestyles = markeredgelinestyles
  style.markerfillalpha = markerfillalpha
  style.markerfillalphas = markerfillalphas
  style.markerangles = markerangles

  self._series[#self._series + 1] = {
    kind = "errorbar",
    x = xv,
    y = yv,
    yerr = yerr_upper,
    yerr_lower = yerr_lower,
    yerr_upper = yerr_upper,
    yerr_asymmetric = yerr_asymmetric,
    xerr = xerr_upper,
    xerr_lower = xerr_lower,
    xerr_upper = xerr_upper,
    xerr_asymmetric = xerr_asymmetric,
    errorevery = errorevery,
    lolims = lolims,
    uplims = uplims,
    xlolims = xlolims,
    xuplims = xuplims,
    style = style,
  }
  return self
end

-- Add a text annotation anchored at data coordinates (x, y). If xytext is
-- supplied, the text is drawn there and an optional arrow points from the text
-- to (x, y). Options are validated eagerly; axis-scale checks happen at render
-- time, when the axes are known.
function Figure:annotate(text, x, y, opts)
  -- In polar mode the same call annotates a (theta, r) position, which keeps
  -- the familiar annotate API usable for both coordinate systems.
  if self._polar ~= nil then
    return self:polar_annotate(text, x, y, opts)
  end
  util.check_string(text, "annotate text", true)
  if y == nil then
    fail("annotate requires text, x, and y")
  end
  x = util.check_number(x, "annotate x")
  y = util.check_number(y, "annotate y")

  opts = util.check_options(opts, ANNOTATE_OPTIONS, "annotate")
  local xytext = checked_xytext(opts.xytext)

  local color = DEFAULT_ANNOTATION_COLOR
  if opts.color ~= nil then
    color = util.check_color(opts.color, "annotate color")
  end

  local fontsize = DEFAULT_ANNOTATION_FONTSIZE
  if opts.fontsize ~= nil then
    fontsize = util.check_number(opts.fontsize, "annotate fontsize", 0.1)
  end
  local fontweight = "normal"
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      fail("annotate fontweight must be 'normal' or 'bold'")
    end
    fontweight = opts.fontweight
  end
  local fontstyle = opts.fontstyle or "normal"
  if fontstyle ~= "normal" and fontstyle ~= "italic" then
    fail("annotate fontstyle must be 'normal' or 'italic'")
  end
  local textalpha = 1
  if opts.textalpha ~= nil then
    textalpha = util.check_alpha(opts.textalpha, "annotate textalpha")
  end
  local halocolor
  if opts.halocolor ~= nil then
    halocolor = util.check_color(opts.halocolor, "annotate halocolor")
  end
  local halowidth = 2.5
  if opts.halowidth ~= nil then
    halowidth = util.check_number(opts.halowidth, "annotate halowidth", 0)
  end
  local haloalpha = 1
  if opts.haloalpha ~= nil then
    haloalpha = util.check_alpha(opts.haloalpha, "annotate haloalpha")
  end

  local align = opts.align or "left"
  if type(align) ~= "string" or not ANNOTATION_ALIGNS[align] then
    fail("annotate align must be one of left, center, or right")
  end

  self._annotations[#self._annotations + 1] = {
    text = text,
    x = x,
    y = y,
    xytext = xytext,
    color = color,
    fontsize = fontsize,
    fontweight = fontweight,
    align = align,
    rotation = checked_annotation_rotation(opts, "annotate"),
    fontstyle = fontstyle,
    textalpha = textalpha,
    halocolor = halocolor,
    halowidth = halowidth,
    haloalpha = haloalpha,
    arrow = checked_arrow(opts.arrow, color),
    background = checked_annotation_background(opts, "annotate"),
  }
  return self
end

function Figure:polar_axes_style(opts)
  opts = util.check_options(opts, {
    frame_color = true, frame_width = true, frame_linestyle = true,
    frame_alpha = true, frame_capstyle = true,
    grid_color = true, grid_width = true, grid_linestyle = true,
    grid_alpha = true, theta_grid_color = true, r_grid_color = true,
    theta_grid_alpha = true, r_grid_alpha = true, grid_capstyle = true,
    theta_grid_capstyle = true, r_grid_capstyle = true,
    theta_grid_width = true, r_grid_width = true,
    theta_grid_linestyle = true, r_grid_linestyle = true,
    tick_color = true, tick_fontsize = true,
    tick_weight = true, tick_backgroundcolor = true,
    tick_backgroundhatch = true,
    tick_backgroundalpha = true, tick_backgroundpad = true,
    tick_backgroundcorner = true, tick_backgroundedgecolor = true,
    tick_backgroundedgewidth = true, tick_backgroundedgealpha = true,
    tick_backgroundlinestyle = true, tick_backgroundlinejoin = true,
    tick_backgroundlinecap = true,
    theta_tick_backgroundedgealpha = true,
    r_tick_backgroundedgealpha = true,
    theta_tick_backgroundcolor = true,
    theta_tick_backgroundhatch = true,
    r_tick_backgroundcolor = true,
    r_tick_backgroundhatch = true,
    theta_tick_backgroundalpha = true,
    r_tick_backgroundalpha = true,
    theta_tick_backgroundlinestyle = true,
    r_tick_backgroundlinestyle = true,
    theta_tick_backgroundlinejoin = true,
    r_tick_backgroundlinejoin = true,
    theta_tick_backgroundlinecap = true,
    r_tick_backgroundlinecap = true,
    theta_tick_backgroundpad = true, r_tick_backgroundpad = true,
    theta_tick_backgroundcorner = true, r_tick_backgroundcorner = true,
    theta_tick_backgroundedgewidth = true,
    r_tick_backgroundedgewidth = true,
    theta_tick_backgroundedgecolor = true,
    r_tick_backgroundedgecolor = true,
    theta_tick_fontsize = true, r_tick_fontsize = true,
    theta_tick_weight = true, r_tick_weight = true,
    tick_fontstyle = true, theta_tick_color = true, r_tick_color = true,
    tick_alpha = true, theta_tick_alpha = true, r_tick_alpha = true,
    tick_halocolor = true,
    tick_halowidth = true, tick_haloalpha = true,
    theta_tick_halocolor = true, r_tick_halocolor = true,
    theta_tick_halowidth = true, r_tick_halowidth = true,
    theta_tick_haloalpha = true, r_tick_haloalpha = true,
  }, "polar_axes_style")
  if opts.frame_color ~= nil then
    self._polar_axes_style.frame_color = util.check_color(opts.frame_color,
      "polar frame_color")
  end
  if opts.frame_width ~= nil then
    self._polar_axes_style.frame_width = util.check_number(opts.frame_width,
      "polar frame_width", 0)
  end
  if opts.grid_color ~= nil then
    self._polar_axes_style.grid_color = util.check_color(opts.grid_color,
      "polar grid_color")
  end
  if opts.grid_width ~= nil then
    self._polar_axes_style.grid_width = util.check_number(opts.grid_width,
      "polar grid_width", 0)
  end
  if opts.tick_color ~= nil then
    self._polar_axes_style.tick_color = util.check_color(opts.tick_color,
      "polar tick_color")
  end
  if opts.frame_linestyle ~= nil then
    if opts.frame_linestyle ~= "solid" and
        opts.frame_linestyle ~= "dashed" and
        opts.frame_linestyle ~= "dotted" then
      fail("polar frame_linestyle must be solid, dashed, or dotted")
    end
    self._polar_axes_style.frame_linestyle = opts.frame_linestyle
  end
  if opts.frame_alpha ~= nil then
    self._polar_axes_style.frame_alpha = util.check_alpha(opts.frame_alpha,
      "polar frame_alpha")
  end
  if opts.frame_capstyle ~= nil then
    if opts.frame_capstyle ~= "round" and opts.frame_capstyle ~= "butt" and
        opts.frame_capstyle ~= "square" then
      fail("polar frame_capstyle must be round, butt, or square")
    end
    self._polar_axes_style.frame_capstyle = opts.frame_capstyle
  end
  if opts.grid_linestyle ~= nil then
    if opts.grid_linestyle ~= "solid" and
        opts.grid_linestyle ~= "dashed" and
        opts.grid_linestyle ~= "dotted" then
      fail("polar grid_linestyle must be solid, dashed, or dotted")
    end
    self._polar_axes_style.grid_linestyle = opts.grid_linestyle
  end
  if opts.grid_alpha ~= nil then
    self._polar_axes_style.grid_alpha = util.check_alpha(opts.grid_alpha,
      "polar grid_alpha")
  end
  if opts.theta_grid_color ~= nil then
    self._polar_axes_style.theta_grid_color = util.check_color(
      opts.theta_grid_color, "polar theta_grid_color")
  end
  if opts.r_grid_color ~= nil then
    self._polar_axes_style.r_grid_color = util.check_color(
      opts.r_grid_color, "polar r_grid_color")
  end
  if opts.theta_grid_alpha ~= nil then
    self._polar_axes_style.theta_grid_alpha = util.check_alpha(
      opts.theta_grid_alpha, "polar theta_grid_alpha")
  end
  if opts.r_grid_alpha ~= nil then
    self._polar_axes_style.r_grid_alpha = util.check_alpha(
      opts.r_grid_alpha, "polar r_grid_alpha")
  end
  if opts.grid_capstyle ~= nil then
    if opts.grid_capstyle ~= "round" and opts.grid_capstyle ~= "butt" and
        opts.grid_capstyle ~= "square" then
      fail("polar grid_capstyle must be round, butt, or square")
    end
    self._polar_axes_style.grid_capstyle = opts.grid_capstyle
  end
  local function check_grid_cap(value, name)
    if value ~= "round" and value ~= "butt" and value ~= "square" then
      fail("polar " .. name .. " must be round, butt, or square")
    end
    return value
  end
  if opts.theta_grid_capstyle ~= nil then
    self._polar_axes_style.theta_grid_capstyle =
      check_grid_cap(opts.theta_grid_capstyle, "theta_grid_capstyle")
  end
  if opts.r_grid_capstyle ~= nil then
    self._polar_axes_style.r_grid_capstyle =
      check_grid_cap(opts.r_grid_capstyle, "r_grid_capstyle")
  end
  if opts.theta_grid_width ~= nil then
    self._polar_axes_style.theta_grid_width = util.check_number(
      opts.theta_grid_width, "polar theta_grid_width", 0)
  end
  if opts.r_grid_width ~= nil then
    self._polar_axes_style.r_grid_width = util.check_number(
      opts.r_grid_width, "polar r_grid_width", 0)
  end
  local function check_grid_linestyle(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail("polar " .. name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  if opts.theta_grid_linestyle ~= nil then
    self._polar_axes_style.theta_grid_linestyle = check_grid_linestyle(
      opts.theta_grid_linestyle, "theta_grid_linestyle")
  end
  if opts.r_grid_linestyle ~= nil then
    self._polar_axes_style.r_grid_linestyle = check_grid_linestyle(
      opts.r_grid_linestyle, "r_grid_linestyle")
  end
  if opts.tick_fontsize ~= nil then
    self._polar_axes_style.tick_fontsize = util.check_number(
      opts.tick_fontsize, "polar tick_fontsize", 0.1)
  end
  if opts.tick_weight ~= nil then
    if opts.tick_weight ~= "normal" and opts.tick_weight ~= "bold" then
      fail("polar tick_weight must be normal or bold")
    end
    self._polar_axes_style.tick_weight = opts.tick_weight
  end
  if opts.theta_tick_fontsize ~= nil then
    self._polar_axes_style.theta_tick_fontsize = util.check_number(
      opts.theta_tick_fontsize, "polar theta_tick_fontsize", 0.1)
  end
  if opts.r_tick_fontsize ~= nil then
    self._polar_axes_style.r_tick_fontsize = util.check_number(
      opts.r_tick_fontsize, "polar r_tick_fontsize", 0.1)
  end
  if opts.theta_tick_weight ~= nil then
    if opts.theta_tick_weight ~= "normal" and
        opts.theta_tick_weight ~= "bold" then
      fail("polar theta_tick_weight must be normal or bold")
    end
    self._polar_axes_style.theta_tick_weight = opts.theta_tick_weight
  end
  if opts.r_tick_weight ~= nil then
    if opts.r_tick_weight ~= "normal" and opts.r_tick_weight ~= "bold" then
      fail("polar r_tick_weight must be normal or bold")
    end
    self._polar_axes_style.r_tick_weight = opts.r_tick_weight
  end
  if opts.tick_fontstyle ~= nil then
    if opts.tick_fontstyle ~= "normal" and opts.tick_fontstyle ~= "italic" then
      fail("polar tick_fontstyle must be normal or italic")
    end
    self._polar_axes_style.tick_fontstyle = opts.tick_fontstyle
  end
  if opts.theta_tick_color ~= nil then
    self._polar_axes_style.theta_tick_color = util.check_color(
      opts.theta_tick_color, "polar theta_tick_color")
  end
  if opts.r_tick_color ~= nil then
    self._polar_axes_style.r_tick_color = util.check_color(
      opts.r_tick_color, "polar r_tick_color")
  end
  if opts.tick_alpha ~= nil then
    self._polar_axes_style.tick_alpha = util.check_alpha(opts.tick_alpha,
      "polar tick_alpha")
  end
  if opts.theta_tick_alpha ~= nil then
    self._polar_axes_style.theta_tick_alpha = util.check_alpha(
      opts.theta_tick_alpha, "polar theta_tick_alpha")
  end
  if opts.r_tick_alpha ~= nil then
    self._polar_axes_style.r_tick_alpha = util.check_alpha(
      opts.r_tick_alpha, "polar r_tick_alpha")
  end
  if opts.tick_backgroundcolor ~= nil then
    self._polar_axes_style.tick_backgroundcolor = util.check_color(
      opts.tick_backgroundcolor, "polar tick_backgroundcolor")
  end
  if opts.tick_backgroundhatch ~= nil then
    if type(opts.tick_backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.tick_backgroundhatch] then
      fail("polar tick_backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._polar_axes_style.tick_backgroundhatch = opts.tick_backgroundhatch
  end
  if opts.tick_backgroundalpha ~= nil then
    self._polar_axes_style.tick_backgroundalpha = util.check_alpha(
      opts.tick_backgroundalpha, "polar tick_backgroundalpha")
  end
  if opts.tick_backgroundpad ~= nil then
    self._polar_axes_style.tick_backgroundpad = util.check_number(
      opts.tick_backgroundpad, "polar tick_backgroundpad", 0)
  end
  if opts.tick_backgroundcorner ~= nil then
    self._polar_axes_style.tick_backgroundcorner = util.check_number(
      opts.tick_backgroundcorner, "polar tick_backgroundcorner", 0)
  end
  if opts.tick_backgroundedgecolor ~= nil then
    self._polar_axes_style.tick_backgroundedgecolor = util.check_color(
      opts.tick_backgroundedgecolor, "polar tick_backgroundedgecolor")
  end
  if opts.tick_backgroundedgewidth ~= nil then
    self._polar_axes_style.tick_backgroundedgewidth = util.check_number(
      opts.tick_backgroundedgewidth, "polar tick_backgroundedgewidth", 0)
  end
  if opts.tick_backgroundedgealpha ~= nil then
    self._polar_axes_style.tick_backgroundedgealpha = util.check_alpha(
      opts.tick_backgroundedgealpha, "polar tick_backgroundedgealpha")
  end
  if opts.tick_backgroundlinestyle ~= nil then
    if opts.tick_backgroundlinestyle ~= "solid" and
        opts.tick_backgroundlinestyle ~= "dashed" and
        opts.tick_backgroundlinestyle ~= "dotted" then
      fail("polar tick_backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._polar_axes_style.tick_backgroundlinestyle =
      opts.tick_backgroundlinestyle
  end
  if opts.tick_backgroundlinejoin ~= nil then
    if opts.tick_backgroundlinejoin ~= "miter" and
        opts.tick_backgroundlinejoin ~= "round" and
        opts.tick_backgroundlinejoin ~= "bevel" then
      fail("polar tick_backgroundlinejoin must be miter, round, or bevel")
    end
    self._polar_axes_style.tick_backgroundlinejoin =
      opts.tick_backgroundlinejoin
  end
  if opts.tick_backgroundlinecap ~= nil then
    if opts.tick_backgroundlinecap ~= "round" and
        opts.tick_backgroundlinecap ~= "butt" and
        opts.tick_backgroundlinecap ~= "square" then
      fail("polar tick_backgroundlinecap must be round, butt, or square")
    end
    self._polar_axes_style.tick_backgroundlinecap =
      opts.tick_backgroundlinecap
  end
  if opts.theta_tick_backgroundedgealpha ~= nil then
    self._polar_axes_style.theta_tick_backgroundedgealpha = util.check_alpha(
      opts.theta_tick_backgroundedgealpha,
      "polar theta_tick_backgroundedgealpha")
  end
  if opts.r_tick_backgroundedgealpha ~= nil then
    self._polar_axes_style.r_tick_backgroundedgealpha = util.check_alpha(
      opts.r_tick_backgroundedgealpha,
      "polar r_tick_backgroundedgealpha")
  end
  if opts.theta_tick_backgroundcolor ~= nil then
    self._polar_axes_style.theta_tick_backgroundcolor = util.check_color(
      opts.theta_tick_backgroundcolor, "polar theta_tick_backgroundcolor")
  end
  if opts.theta_tick_backgroundhatch ~= nil then
    if type(opts.theta_tick_backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.theta_tick_backgroundhatch] then
      fail("polar theta_tick_backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._polar_axes_style.theta_tick_backgroundhatch =
      opts.theta_tick_backgroundhatch
  end
  if opts.r_tick_backgroundcolor ~= nil then
    self._polar_axes_style.r_tick_backgroundcolor = util.check_color(
      opts.r_tick_backgroundcolor, "polar r_tick_backgroundcolor")
  end
  if opts.r_tick_backgroundhatch ~= nil then
    if type(opts.r_tick_backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.r_tick_backgroundhatch] then
      fail("polar r_tick_backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._polar_axes_style.r_tick_backgroundhatch =
      opts.r_tick_backgroundhatch
  end
  if opts.theta_tick_backgroundalpha ~= nil then
    self._polar_axes_style.theta_tick_backgroundalpha = util.check_alpha(
      opts.theta_tick_backgroundalpha, "polar theta_tick_backgroundalpha")
  end
  if opts.r_tick_backgroundalpha ~= nil then
    self._polar_axes_style.r_tick_backgroundalpha = util.check_alpha(
      opts.r_tick_backgroundalpha, "polar r_tick_backgroundalpha")
  end
  local function check_tick_bg_style(value, name)
    if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
      fail("polar " .. name .. " must be solid, dashed, or dotted")
    end
    return value
  end
  if opts.theta_tick_backgroundlinestyle ~= nil then
    self._polar_axes_style.theta_tick_backgroundlinestyle =
      check_tick_bg_style(opts.theta_tick_backgroundlinestyle,
        "theta_tick_backgroundlinestyle")
  end
  if opts.r_tick_backgroundlinestyle ~= nil then
    self._polar_axes_style.r_tick_backgroundlinestyle =
      check_tick_bg_style(opts.r_tick_backgroundlinestyle,
        "r_tick_backgroundlinestyle")
  end
  local function check_tick_bg_join(value, name)
    if value ~= "miter" and value ~= "round" and value ~= "bevel" then
      fail("polar " .. name .. " must be miter, round, or bevel")
    end
    return value
  end
  if opts.theta_tick_backgroundlinejoin ~= nil then
    self._polar_axes_style.theta_tick_backgroundlinejoin =
      check_tick_bg_join(opts.theta_tick_backgroundlinejoin,
        "theta_tick_backgroundlinejoin")
  end
  if opts.r_tick_backgroundlinejoin ~= nil then
    self._polar_axes_style.r_tick_backgroundlinejoin =
      check_tick_bg_join(opts.r_tick_backgroundlinejoin,
        "r_tick_backgroundlinejoin")
  end
  local function check_tick_bg_cap(value, name)
    if value ~= "round" and value ~= "butt" and value ~= "square" then
      fail("polar " .. name .. " must be round, butt, or square")
    end
    return value
  end
  if opts.theta_tick_backgroundlinecap ~= nil then
    self._polar_axes_style.theta_tick_backgroundlinecap =
      check_tick_bg_cap(opts.theta_tick_backgroundlinecap,
        "theta_tick_backgroundlinecap")
  end
  if opts.r_tick_backgroundlinecap ~= nil then
    self._polar_axes_style.r_tick_backgroundlinecap =
      check_tick_bg_cap(opts.r_tick_backgroundlinecap,
        "r_tick_backgroundlinecap")
  end
  if opts.theta_tick_backgroundpad ~= nil then
    self._polar_axes_style.theta_tick_backgroundpad = util.check_number(
      opts.theta_tick_backgroundpad, "polar theta_tick_backgroundpad", 0)
  end
  if opts.r_tick_backgroundpad ~= nil then
    self._polar_axes_style.r_tick_backgroundpad = util.check_number(
      opts.r_tick_backgroundpad, "polar r_tick_backgroundpad", 0)
  end
  if opts.theta_tick_backgroundcorner ~= nil then
    self._polar_axes_style.theta_tick_backgroundcorner = util.check_number(
      opts.theta_tick_backgroundcorner, "polar theta_tick_backgroundcorner", 0)
  end
  if opts.r_tick_backgroundcorner ~= nil then
    self._polar_axes_style.r_tick_backgroundcorner = util.check_number(
      opts.r_tick_backgroundcorner, "polar r_tick_backgroundcorner", 0)
  end
  if opts.theta_tick_backgroundedgewidth ~= nil then
    self._polar_axes_style.theta_tick_backgroundedgewidth =
      util.check_number(opts.theta_tick_backgroundedgewidth,
        "polar theta_tick_backgroundedgewidth", 0)
  end
  if opts.r_tick_backgroundedgewidth ~= nil then
    self._polar_axes_style.r_tick_backgroundedgewidth = util.check_number(
      opts.r_tick_backgroundedgewidth,
      "polar r_tick_backgroundedgewidth", 0)
  end
  if opts.theta_tick_backgroundedgecolor ~= nil then
    self._polar_axes_style.theta_tick_backgroundedgecolor = util.check_color(
      opts.theta_tick_backgroundedgecolor,
      "polar theta_tick_backgroundedgecolor")
  end
  if opts.r_tick_backgroundedgecolor ~= nil then
    self._polar_axes_style.r_tick_backgroundedgecolor = util.check_color(
      opts.r_tick_backgroundedgecolor, "polar r_tick_backgroundedgecolor")
  end
  if opts.tick_halocolor ~= nil then
    self._polar_axes_style.tick_halocolor = util.check_color(
      opts.tick_halocolor, "polar tick_halocolor")
  end
  if opts.tick_halowidth ~= nil then
    self._polar_axes_style.tick_halowidth = util.check_number(
      opts.tick_halowidth, "polar tick_halowidth", 0)
  end
  if opts.tick_haloalpha ~= nil then
    self._polar_axes_style.tick_haloalpha = util.check_alpha(
      opts.tick_haloalpha, "polar tick_haloalpha")
  end
  if opts.theta_tick_halocolor ~= nil then
    self._polar_axes_style.theta_tick_halocolor = util.check_color(
      opts.theta_tick_halocolor, "polar theta_tick_halocolor")
  end
  if opts.r_tick_halocolor ~= nil then
    self._polar_axes_style.r_tick_halocolor = util.check_color(
      opts.r_tick_halocolor, "polar r_tick_halocolor")
  end
  if opts.theta_tick_halowidth ~= nil then
    self._polar_axes_style.theta_tick_halowidth = util.check_number(
      opts.theta_tick_halowidth, "polar theta_tick_halowidth", 0)
  end
  if opts.r_tick_halowidth ~= nil then
    self._polar_axes_style.r_tick_halowidth = util.check_number(
      opts.r_tick_halowidth, "polar r_tick_halowidth", 0)
  end
  if opts.theta_tick_haloalpha ~= nil then
    self._polar_axes_style.theta_tick_haloalpha = util.check_alpha(
      opts.theta_tick_haloalpha, "polar theta_tick_haloalpha")
  end
  if opts.r_tick_haloalpha ~= nil then
    self._polar_axes_style.r_tick_haloalpha = util.check_alpha(
      opts.r_tick_haloalpha, "polar r_tick_haloalpha")
  end
  return self
end

function Figure:axes_style(opts)
  opts = util.check_options(opts, {
    spinecolor = true, spinelinewidth = true, spinelinstyles = true,
    tickcolor = true, tickwidth = true, ticklength = true,
    minortickcolor = true, minortickwidth = true, minorticklength = true,
    ticklabelpad = true, spinealpha = true, tickalpha = true,
    minortickalpha = true, tickcapstyle = true, minortickcapstyle = true,
    spinecapstyle = true, spinejoinstyle = true,
  }, "axes_style")
  if opts.spinecolor ~= nil then
    self._axes_style.spinecolor = util.check_color(opts.spinecolor,
      "axes spinecolor")
  end
  if opts.spinelinewidth ~= nil then
    self._axes_style.spinelinewidth = util.check_number(opts.spinelinewidth,
      "axes spinelinewidth", 0)
  end
  if opts.tickcolor ~= nil then
    self._axes_style.tickcolor = util.check_color(opts.tickcolor,
      "axes tickcolor")
  end
  if opts.tickwidth ~= nil then
    self._axes_style.tickwidth = util.check_number(opts.tickwidth,
      "axes tickwidth", 0)
  end
  if opts.ticklength ~= nil then
    self._axes_style.ticklength = util.check_number(opts.ticklength,
      "axes ticklength", 0)
  end
  if opts.spinelinstyles ~= nil then
    if opts.spinelinstyles ~= "solid" and
        opts.spinelinstyles ~= "dashed" and
        opts.spinelinstyles ~= "dotted" then
      fail("axes spinelinstyles must be solid, dashed, or dotted")
    end
    self._axes_style.spinelinstyles = opts.spinelinstyles
  end
  if opts.minortickcolor ~= nil then
    self._axes_style.minortickcolor = util.check_color(opts.minortickcolor,
      "axes minortickcolor")
  end
  if opts.minortickwidth ~= nil then
    self._axes_style.minortickwidth = util.check_number(opts.minortickwidth,
      "axes minortickwidth", 0)
  end
  if opts.minorticklength ~= nil then
    self._axes_style.minorticklength = util.check_number(
      opts.minorticklength, "axes minorticklength", 0)
  end
  if opts.ticklabelpad ~= nil then
    self._axes_style.ticklabelpad = util.check_number(opts.ticklabelpad,
      "axes ticklabelpad", 0)
  end
  if opts.spinealpha ~= nil then
    self._axes_style.spinealpha = util.check_alpha(opts.spinealpha,
      "axes spinealpha")
  end
  if opts.tickalpha ~= nil then
    self._axes_style.tickalpha = util.check_alpha(opts.tickalpha,
      "axes tickalpha")
  end
  if opts.minortickalpha ~= nil then
    self._axes_style.minortickalpha = util.check_alpha(opts.minortickalpha,
      "axes minortickalpha")
  end
  if opts.tickcapstyle ~= nil then
    if opts.tickcapstyle ~= "round" and opts.tickcapstyle ~= "butt" and
        opts.tickcapstyle ~= "square" then
      fail("axes tickcapstyle must be round, butt, or square")
    end
    self._axes_style.tickcapstyle = opts.tickcapstyle
  end
  if opts.minortickcapstyle ~= nil then
    if opts.minortickcapstyle ~= "round" and
        opts.minortickcapstyle ~= "butt" and
        opts.minortickcapstyle ~= "square" then
      fail("axes minortickcapstyle must be round, butt, or square")
    end
    self._axes_style.minortickcapstyle = opts.minortickcapstyle
  end
  if opts.spinecapstyle ~= nil then
    if opts.spinecapstyle ~= "round" and opts.spinecapstyle ~= "butt" and
        opts.spinecapstyle ~= "square" then
      fail("axes spinecapstyle must be round, butt, or square")
    end
    self._axes_style.spinecapstyle = opts.spinecapstyle
  end
  if opts.spinejoinstyle ~= nil then
    if opts.spinejoinstyle ~= "miter" and opts.spinejoinstyle ~= "round" and
        opts.spinejoinstyle ~= "bevel" then
      fail("axes spinejoinstyle must be miter, round, or bevel")
    end
    self._axes_style.spinejoinstyle = opts.spinejoinstyle
  end
  return self
end

function Figure:colorbar_style(opts)
  opts = util.check_options(opts, {
    width = true, ticksize = true, tickcolor = true,
    labelsize = true, labelcolor = true,
    framecolor = true, framelinewidth = true, framealpha = true,
    ticklength = true, labelpad = true, titlepad = true,
    tickformat = true, tickweight = true, titleweight = true,
    tickfontstyle = true, tickalpha = true,
    titlefontstyle = true, titlealpha = true, framelinestyle = true,
    framelinejoin = true, framelinecap = true, framecorner = true,
    titlebackgroundcolor = true, titlebackgroundalpha = true,
    titlebackgroundhatch = true,
    titlebackgroundpad = true, titlebackgroundcorner = true,
    titlebackgroundedgecolor = true, titlebackgroundedgewidth = true,
    titlebackgroundedgealpha = true, titlebackgroundlinestyle = true,
    titlebackgroundlinejoin = true,
    titlebackgroundlinecap = true,
    tickbackgroundcolor = true, tickbackgroundalpha = true,
    tickbackgroundhatch = true, tickbackgroundhatches = true,
    tickbackgroundpad = true, tickbackgroundcorner = true,
    tickbackgroundedgecolor = true, tickbackgroundedgewidth = true,
    tickbackgroundcolors = true, tickbackgroundalphas = true,
    tickbackgroundpads = true, tickbackgroundcorners = true,
    tickbackgroundedgecolors = true, tickbackgroundedgewidths = true,
    tickbackgroundedgealphas = true, tickbackgroundedgealpha = true,
    tickbackgroundlinestyle = true, tickbackgroundlinestyles = true,
    tickbackgroundlinejoin = true, tickbackgroundlinejoins = true,
    tickbackgroundlinecap = true,
    titlehalocolor = true, titlehalowidth = true, titlehaloalpha = true,
    tickhalocolor = true, tickhalowidth = true, tickhaloalpha = true,
    haloalpha = true,
    tickhalocolors = true, tickhalowidths = true, tickhaloalphas = true,
    tickcolors = true, tickalphas = true, ticklengths = true,
    ticklinewidth = true, ticklinewidths = true,
    tickcapstyle = true, tickcapstyles = true,
    ticklinestyle = true, ticklinestyles = true,
    ticklinealpha = true, ticklinealphas = true,
    ticklabelalpha = true, ticklabelalphas = true,
    tickrotations = true, labelpads = true,
    tickfontstyles = true, tickweights = true, ticksizes = true,
    tickformats = true,
    tickrotation = true,
  }, "colorbar_style")
  if opts.width ~= nil then
    self._colorbar_style.width = util.check_number(opts.width,
      "colorbar width", 4)
  end
  if opts.ticksize ~= nil then
    self._colorbar_style.ticksize = util.check_number(opts.ticksize,
      "colorbar ticksize", 0.1)
  end
  if opts.tickcolor ~= nil then
    self._colorbar_style.tickcolor = util.check_color(opts.tickcolor,
      "colorbar tickcolor")
  end
  if opts.labelsize ~= nil then
    self._colorbar_style.labelsize = util.check_number(opts.labelsize,
      "colorbar labelsize", 0.1)
  end
  if opts.labelcolor ~= nil then
    self._colorbar_style.labelcolor = util.check_color(opts.labelcolor,
      "colorbar labelcolor")
  end
  if opts.framecolor ~= nil then
    self._colorbar_style.framecolor = util.check_color(opts.framecolor,
      "colorbar framecolor")
  end
  if opts.framelinewidth ~= nil then
    self._colorbar_style.framelinewidth = util.check_number(
      opts.framelinewidth, "colorbar framelinewidth", 0)
  end
  if opts.ticklength ~= nil then
    self._colorbar_style.ticklength = util.check_number(opts.ticklength,
      "colorbar ticklength", 0)
  end
  if opts.ticklinewidth ~= nil then
    self._colorbar_style.ticklinewidth = util.check_number(
      opts.ticklinewidth, "colorbar ticklinewidth", 0)
  end
  if opts.tickcapstyle ~= nil then
    if opts.tickcapstyle ~= "round" and opts.tickcapstyle ~= "butt" and
        opts.tickcapstyle ~= "square" then
      fail("colorbar tickcapstyle must be round, butt, or square")
    end
    self._colorbar_style.tickcapstyle = opts.tickcapstyle
  end
  if opts.ticklinestyle ~= nil then
    if opts.ticklinestyle ~= "solid" and opts.ticklinestyle ~= "dashed" and
        opts.ticklinestyle ~= "dotted" then
      fail("colorbar ticklinestyle must be solid, dashed, or dotted")
    end
    self._colorbar_style.ticklinestyle = opts.ticklinestyle
  end
  if opts.ticklinealpha ~= nil then
    self._colorbar_style.ticklinealpha = util.check_alpha(
      opts.ticklinealpha, "colorbar ticklinealpha")
  end
  if opts.ticklabelalpha ~= nil then
    self._colorbar_style.ticklabelalpha = util.check_alpha(
      opts.ticklabelalpha, "colorbar ticklabelalpha")
  end
  if opts.labelpad ~= nil then
    self._colorbar_style.labelpad = util.check_number(opts.labelpad,
      "colorbar labelpad", 0)
  end
  if opts.titlepad ~= nil then
    self._colorbar_style.titlepad = util.check_number(opts.titlepad,
      "colorbar titlepad", 0)
  end
  if opts.framealpha ~= nil then
    self._colorbar_style.framealpha = util.check_alpha(opts.framealpha,
      "colorbar framealpha")
  end
  if opts.tickformat ~= nil then
    if type(opts.tickformat) ~= "string" and
        type(opts.tickformat) ~= "function" then
      fail("colorbar tickformat must be a format string or function")
    end
    self._colorbar_style.tickformat = opts.tickformat
  end
  if opts.tickweight ~= nil then
    if opts.tickweight ~= "normal" and opts.tickweight ~= "bold" then
      fail("colorbar tickweight must be 'normal' or 'bold'")
    end
    self._colorbar_style.tickweight = opts.tickweight
  end
  if opts.titleweight ~= nil then
    if opts.titleweight ~= "normal" and opts.titleweight ~= "bold" then
      fail("colorbar titleweight must be 'normal' or 'bold'")
    end
    self._colorbar_style.titleweight = opts.titleweight
  end
  if opts.tickfontstyle ~= nil then
    if opts.tickfontstyle ~= "normal" and opts.tickfontstyle ~= "italic" then
      fail("colorbar tickfontstyle must be 'normal' or 'italic'")
    end
    self._colorbar_style.tickfontstyle = opts.tickfontstyle
  end
  if opts.tickalpha ~= nil then
    self._colorbar_style.tickalpha = util.check_alpha(opts.tickalpha,
      "colorbar tickalpha")
  end
  if opts.titlefontstyle ~= nil then
    if opts.titlefontstyle ~= "normal" and opts.titlefontstyle ~= "italic" then
      fail("colorbar titlefontstyle must be 'normal' or 'italic'")
    end
    self._colorbar_style.titlefontstyle = opts.titlefontstyle
  end
  if opts.titlealpha ~= nil then
    self._colorbar_style.titlealpha = util.check_alpha(opts.titlealpha,
      "colorbar titlealpha")
  end
  if opts.titlebackgroundcolor ~= nil then
    self._colorbar_style.titlebackgroundcolor = util.check_color(
      opts.titlebackgroundcolor, "colorbar titlebackgroundcolor")
  end
  if opts.titlebackgroundhatch ~= nil then
    if type(opts.titlebackgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.titlebackgroundhatch] then
      fail("colorbar titlebackgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._colorbar_style.titlebackgroundhatch = opts.titlebackgroundhatch
  end
  if opts.titlebackgroundalpha ~= nil then
    self._colorbar_style.titlebackgroundalpha = util.check_alpha(
      opts.titlebackgroundalpha, "colorbar titlebackgroundalpha")
  end
  if opts.titlebackgroundpad ~= nil then
    self._colorbar_style.titlebackgroundpad = util.check_number(
      opts.titlebackgroundpad, "colorbar titlebackgroundpad", 0)
  end
  if opts.titlebackgroundcorner ~= nil then
    self._colorbar_style.titlebackgroundcorner = util.check_number(
      opts.titlebackgroundcorner, "colorbar titlebackgroundcorner", 0)
  end
  if opts.titlebackgroundedgecolor ~= nil then
    self._colorbar_style.titlebackgroundedgecolor = util.check_color(
      opts.titlebackgroundedgecolor, "colorbar titlebackgroundedgecolor")
  end
  if opts.titlebackgroundedgewidth ~= nil then
    self._colorbar_style.titlebackgroundedgewidth = util.check_number(
      opts.titlebackgroundedgewidth, "colorbar titlebackgroundedgewidth", 0)
  end
  if opts.titlebackgroundedgealpha ~= nil then
    self._colorbar_style.titlebackgroundedgealpha = util.check_alpha(
      opts.titlebackgroundedgealpha, "colorbar titlebackgroundedgealpha")
  end
  if opts.titlebackgroundlinestyle ~= nil then
    if opts.titlebackgroundlinestyle ~= "solid" and
        opts.titlebackgroundlinestyle ~= "dashed" and
        opts.titlebackgroundlinestyle ~= "dotted" then
      fail("colorbar titlebackgroundlinestyle must be solid, dashed, or dotted")
    end
    self._colorbar_style.titlebackgroundlinestyle =
      opts.titlebackgroundlinestyle
  end
  if opts.titlebackgroundlinejoin ~= nil then
    if opts.titlebackgroundlinejoin ~= "miter" and
        opts.titlebackgroundlinejoin ~= "round" and
        opts.titlebackgroundlinejoin ~= "bevel" then
      fail("colorbar titlebackgroundlinejoin must be miter, round, or bevel")
    end
    self._colorbar_style.titlebackgroundlinejoin =
      opts.titlebackgroundlinejoin
  end
  if opts.titlebackgroundlinecap ~= nil then
    if opts.titlebackgroundlinecap ~= "round" and
        opts.titlebackgroundlinecap ~= "butt" and
        opts.titlebackgroundlinecap ~= "square" then
      fail("colorbar titlebackgroundlinecap must be round, butt, or square")
    end
    self._colorbar_style.titlebackgroundlinecap =
      opts.titlebackgroundlinecap
  end
  if opts.tickbackgroundcolor ~= nil then
    self._colorbar_style.tickbackgroundcolor = util.check_color(
      opts.tickbackgroundcolor, "colorbar tickbackgroundcolor")
  end
  if opts.tickbackgroundhatch ~= nil then
    if type(opts.tickbackgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.tickbackgroundhatch] then
      fail("colorbar tickbackgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._colorbar_style.tickbackgroundhatch = opts.tickbackgroundhatch
  end
  if opts.tickbackgroundalpha ~= nil then
    self._colorbar_style.tickbackgroundalpha = util.check_alpha(
      opts.tickbackgroundalpha, "colorbar tickbackgroundalpha")
  end
  if opts.tickbackgroundpad ~= nil then
    self._colorbar_style.tickbackgroundpad = util.check_number(
      opts.tickbackgroundpad, "colorbar tickbackgroundpad", 0)
  end
  if opts.tickbackgroundcorner ~= nil then
    self._colorbar_style.tickbackgroundcorner = util.check_number(
      opts.tickbackgroundcorner, "colorbar tickbackgroundcorner", 0)
  end
  if opts.tickbackgroundedgecolor ~= nil then
    self._colorbar_style.tickbackgroundedgecolor = util.check_color(
      opts.tickbackgroundedgecolor, "colorbar tickbackgroundedgecolor")
  end
  if opts.tickbackgroundedgewidth ~= nil then
    self._colorbar_style.tickbackgroundedgewidth = util.check_number(
      opts.tickbackgroundedgewidth, "colorbar tickbackgroundedgewidth", 0)
  end
  local function colorbar_tick_array(value, name, checker)
    if value == nil then return nil end
    if type(value) ~= "table" or #value == 0 then
      fail("colorbar " .. name .. " must be a non-empty array")
    end
    local out = {}
    for index = 1, #value do
      out[index] = checker(value[index],
        "colorbar " .. name .. "[" .. index .. "]")
    end
    return out
  end
  local tickbackgroundcolors = colorbar_tick_array(
    opts.tickbackgroundcolors, "tickbackgroundcolors", util.check_color)
  if tickbackgroundcolors ~= nil then
    self._colorbar_style.tickbackgroundcolors = tickbackgroundcolors
  end
  local tickbackgroundhatches = colorbar_tick_array(
    opts.tickbackgroundhatches, "tickbackgroundhatches",
    function(value, name)
      if type(value) ~= "string" or not HATCH_TYPES[value] then
        fail("colorbar " .. name .. " must be /, \\, |, -, +, x, ., or o")
      end
      return value
    end)
  if tickbackgroundhatches ~= nil then
    self._colorbar_style.tickbackgroundhatches = tickbackgroundhatches
  end
  local tickbackgroundalphas = colorbar_tick_array(
    opts.tickbackgroundalphas, "tickbackgroundalphas", util.check_alpha)
  if tickbackgroundalphas ~= nil then
    self._colorbar_style.tickbackgroundalphas = tickbackgroundalphas
  end
  local tickbackgroundpads = colorbar_tick_array(opts.tickbackgroundpads,
    "tickbackgroundpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  if tickbackgroundpads ~= nil then
    self._colorbar_style.tickbackgroundpads = tickbackgroundpads
  end
  local tickbackgroundcorners = colorbar_tick_array(
    opts.tickbackgroundcorners, "tickbackgroundcorners",
    function(value, name) return util.check_number(value, name, 0) end)
  if tickbackgroundcorners ~= nil then
    self._colorbar_style.tickbackgroundcorners = tickbackgroundcorners
  end
  local tickbackgroundedgecolors = colorbar_tick_array(
    opts.tickbackgroundedgecolors, "tickbackgroundedgecolors",
    util.check_color)
  if tickbackgroundedgecolors ~= nil then
    self._colorbar_style.tickbackgroundedgecolors = tickbackgroundedgecolors
  end
  local tickbackgroundedgewidths = colorbar_tick_array(
    opts.tickbackgroundedgewidths, "tickbackgroundedgewidths",
    function(value, name) return util.check_number(value, name, 0) end)
  if tickbackgroundedgewidths ~= nil then
    self._colorbar_style.tickbackgroundedgewidths =
      tickbackgroundedgewidths
  end
  local tickbackgroundedgealphas = colorbar_tick_array(
    opts.tickbackgroundedgealphas, "tickbackgroundedgealphas",
    util.check_alpha)
  if tickbackgroundedgealphas ~= nil then
    self._colorbar_style.tickbackgroundedgealphas =
      tickbackgroundedgealphas
  end
  if opts.tickbackgroundedgealpha ~= nil then
    self._colorbar_style.tickbackgroundedgealpha = util.check_alpha(
      opts.tickbackgroundedgealpha, "colorbar tickbackgroundedgealpha")
  end
  if opts.tickbackgroundlinestyle ~= nil then
    if opts.tickbackgroundlinestyle ~= "solid" and
        opts.tickbackgroundlinestyle ~= "dashed" and
        opts.tickbackgroundlinestyle ~= "dotted" then
      fail("colorbar tickbackgroundlinestyle must be solid, dashed, or dotted")
    end
    self._colorbar_style.tickbackgroundlinestyle =
      opts.tickbackgroundlinestyle
  end
  if opts.tickbackgroundlinestyles ~= nil then
    self._colorbar_style.tickbackgroundlinestyles = colorbar_tick_array(
      opts.tickbackgroundlinestyles, "tickbackgroundlinestyles",
      function(value, name)
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail(name .. " must be solid, dashed, or dotted")
        end
        return value
      end)
  end
  if opts.tickbackgroundlinejoin ~= nil then
    if opts.tickbackgroundlinejoin ~= "miter" and
        opts.tickbackgroundlinejoin ~= "round" and
        opts.tickbackgroundlinejoin ~= "bevel" then
      fail("colorbar tickbackgroundlinejoin must be miter, round, or bevel")
    end
    self._colorbar_style.tickbackgroundlinejoin =
      opts.tickbackgroundlinejoin
  end
  if opts.tickbackgroundlinecap ~= nil then
    if opts.tickbackgroundlinecap ~= "round" and
        opts.tickbackgroundlinecap ~= "butt" and
        opts.tickbackgroundlinecap ~= "square" then
      fail("colorbar tickbackgroundlinecap must be round, butt, or square")
    end
    self._colorbar_style.tickbackgroundlinecap =
      opts.tickbackgroundlinecap
  end
  if opts.tickbackgroundlinejoins ~= nil then
    self._colorbar_style.tickbackgroundlinejoins = colorbar_tick_array(
      opts.tickbackgroundlinejoins, "tickbackgroundlinejoins",
      function(value, name)
        if value ~= "miter" and value ~= "round" and value ~= "bevel" then
          fail(name .. " must be miter, round, or bevel")
        end
        return value
      end)
  end
  local tickhalocolors = colorbar_tick_array(opts.tickhalocolors,
    "tickhalocolors", util.check_color)
  if tickhalocolors ~= nil then
    self._colorbar_style.tickhalocolors = tickhalocolors
  end
  local tickhalowidths = colorbar_tick_array(opts.tickhalowidths,
    "tickhalowidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  if tickhalowidths ~= nil then
    self._colorbar_style.tickhalowidths = tickhalowidths
  end
  local tickhaloalphas = colorbar_tick_array(opts.tickhaloalphas,
    "tickhaloalphas", util.check_alpha)
  if tickhaloalphas ~= nil then
    self._colorbar_style.tickhaloalphas = tickhaloalphas
  end
  local tickcolors = colorbar_tick_array(opts.tickcolors,
    "tickcolors", util.check_color)
  if tickcolors ~= nil then
    self._colorbar_style.tickcolors = tickcolors
  end
  local tickalphas = colorbar_tick_array(opts.tickalphas,
    "tickalphas", util.check_alpha)
  if tickalphas ~= nil then
    self._colorbar_style.tickalphas = tickalphas
  end
  local ticklengths = colorbar_tick_array(opts.ticklengths,
    "ticklengths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  if ticklengths ~= nil then
    self._colorbar_style.ticklengths = ticklengths
  end
  local ticklinewidths = colorbar_tick_array(opts.ticklinewidths,
    "ticklinewidths", function(value, name)
      return util.check_number(value, name, 0)
    end)
  if ticklinewidths ~= nil then
    self._colorbar_style.ticklinewidths = ticklinewidths
  end
  local tickcapstyles = colorbar_tick_array(opts.tickcapstyles,
    "tickcapstyles", function(value, name)
      if value ~= "round" and value ~= "butt" and value ~= "square" then
        fail(name .. " must be round, butt, or square")
      end
      return value
    end)
  if tickcapstyles ~= nil then
    self._colorbar_style.tickcapstyles = tickcapstyles
  end
  local ticklinestyles = colorbar_tick_array(opts.ticklinestyles,
    "ticklinestyles", function(value, name)
      if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
        fail(name .. " must be solid, dashed, or dotted")
      end
      return value
    end)
  if ticklinestyles ~= nil then
    self._colorbar_style.ticklinestyles = ticklinestyles
  end
  local ticklinealphas = colorbar_tick_array(opts.ticklinealphas,
    "ticklinealphas", util.check_alpha)
  if ticklinealphas ~= nil then
    self._colorbar_style.ticklinealphas = ticklinealphas
  end
  local ticklabelalphas = colorbar_tick_array(opts.ticklabelalphas,
    "ticklabelalphas", util.check_alpha)
  if ticklabelalphas ~= nil then
    self._colorbar_style.ticklabelalphas = ticklabelalphas
  end
  local tickrotations = colorbar_tick_array(opts.tickrotations,
    "tickrotations", function(value, name)
      return util.check_number(value, name)
    end)
  if tickrotations ~= nil then
    self._colorbar_style.tickrotations = tickrotations
  end
  local labelpads = colorbar_tick_array(opts.labelpads,
    "labelpads", function(value, name)
      return util.check_number(value, name, 0)
    end)
  if labelpads ~= nil then
    self._colorbar_style.labelpads = labelpads
  end
  local tickfontstyles = colorbar_tick_array(opts.tickfontstyles,
    "tickfontstyles", function(value, name)
      if value ~= "normal" and value ~= "italic" then
        fail("colorbar " .. name .. " must be normal or italic")
      end
      return value
    end)
  if tickfontstyles ~= nil then
    self._colorbar_style.tickfontstyles = tickfontstyles
  end
  local tickweights = colorbar_tick_array(opts.tickweights,
    "tickweights", function(value, name)
      if value ~= "normal" and value ~= "bold" then
        fail("colorbar " .. name .. " must be normal or bold")
      end
      return value
    end)
  if tickweights ~= nil then
    self._colorbar_style.tickweights = tickweights
  end
  local ticksizes = colorbar_tick_array(opts.ticksizes,
    "ticksizes", function(value, name)
      return util.check_number(value, name, 0.1)
    end)
  if ticksizes ~= nil then
    self._colorbar_style.ticksizes = ticksizes
  end
  local tickformats = colorbar_tick_array(opts.tickformats,
    "tickformats", function(value, name)
      if type(value) ~= "string" and type(value) ~= "function" then
        fail("colorbar " .. name .. " must be a format string or function")
      end
      return value
    end)
  if tickformats ~= nil then
    self._colorbar_style.tickformats = tickformats
  end
  if opts.titlehalocolor ~= nil then
    self._colorbar_style.titlehalocolor = util.check_color(
      opts.titlehalocolor, "colorbar titlehalocolor")
  end
  if opts.titlehalowidth ~= nil then
    self._colorbar_style.titlehalowidth = util.check_number(
      opts.titlehalowidth, "colorbar titlehalowidth", 0)
  end
  if opts.titlehaloalpha ~= nil then
    self._colorbar_style.titlehaloalpha = util.check_alpha(opts.titlehaloalpha,
      "colorbar titlehaloalpha")
  end
  if opts.tickhalocolor ~= nil then
    self._colorbar_style.tickhalocolor = util.check_color(
      opts.tickhalocolor, "colorbar tickhalocolor")
  end
  if opts.tickhalowidth ~= nil then
    self._colorbar_style.tickhalowidth = util.check_number(
      opts.tickhalowidth, "colorbar tickhalowidth", 0)
  end
  if opts.tickhaloalpha ~= nil then
    self._colorbar_style.tickhaloalpha = util.check_alpha(opts.tickhaloalpha,
      "colorbar tickhaloalpha")
  end
  if opts.haloalpha ~= nil then
    self._colorbar_style.haloalpha = util.check_alpha(opts.haloalpha,
      "colorbar haloalpha")
  end
  if opts.framelinestyle ~= nil then
    if opts.framelinestyle ~= "solid" and opts.framelinestyle ~= "dashed" and
        opts.framelinestyle ~= "dotted" then
      fail("colorbar framelinestyle must be solid, dashed, or dotted")
    end
    self._colorbar_style.framelinestyle = opts.framelinestyle
  end
  if opts.framelinejoin ~= nil then
    if opts.framelinejoin ~= "miter" and opts.framelinejoin ~= "round" and
        opts.framelinejoin ~= "bevel" then
      fail("colorbar framelinejoin must be miter, round, or bevel")
    end
    self._colorbar_style.framelinejoin = opts.framelinejoin
  end
  if opts.framelinecap ~= nil then
    if opts.framelinecap ~= "round" and opts.framelinecap ~= "butt" and
        opts.framelinecap ~= "square" then
      fail("colorbar framelinecap must be round, butt, or square")
    end
    self._colorbar_style.framelinecap = opts.framelinecap
  end
  if opts.framecorner ~= nil then
    self._colorbar_style.framecorner = util.check_number(opts.framecorner,
      "colorbar framecorner", 0)
  end
  if opts.tickrotation ~= nil then
    self._colorbar_style.tickrotation = util.check_number(opts.tickrotation,
      "colorbar tickrotation")
  end
  return self
end

function Figure:title(text, opts)
  util.check_string(text, "title", true)
  local loc = self._title_loc or "center"
  local fontsize = self._title_fontsize or 18
  local color = self._title_color or "#222222"
  local fontweight = self._title_fontweight or "normal"
  local fontstyle = self._title_fontstyle or "normal"
  local alpha = self._title_alpha or 1
  if opts ~= nil then
    opts = util.check_options(opts,
      { loc = true, fontsize = true, color = true, fontweight = true,
        fontstyle = true, alpha = true, backgroundcolor = true,
        backgroundalpha = true, backgroundpad = true, backgroundcorner = true,
        backgroundhatch = true,
        backgroundedgecolor = true, backgroundedgewidth = true,
        backgroundedgealpha = true, backgroundlinestyle = true,
        backgroundlinejoin = true, backgroundlinecap = true,
        halocolor = true, halowidth = true, haloalpha = true },
      "title")
    if opts.loc ~= nil then
      if type(opts.loc) ~= "string" or not TITLE_LOCATIONS[opts.loc] then
        fail("title loc must be left, center, or right")
      end
      loc = opts.loc
    end
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize, "title fontsize", 0.1)
    end
    if opts.color ~= nil then
      color = util.check_color(opts.color, "title color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        fail("title fontweight must be 'normal' or 'bold'")
      end
      fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        fail("title fontstyle must be 'normal' or 'italic'")
      end
      fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      alpha = util.check_alpha(opts.alpha, "title alpha")
    end
  end
  local backgroundcolor
  if opts ~= nil and opts.backgroundcolor ~= nil then
    backgroundcolor = util.check_color(opts.backgroundcolor,
      "title backgroundcolor")
  end
  local backgroundhatch = self._title_backgroundhatch
  if opts ~= nil and opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.backgroundhatch] then
      fail("title backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    backgroundhatch = opts.backgroundhatch
  end
  local backgroundalpha = self._title_backgroundalpha or 0.9
  if opts ~= nil and opts.backgroundalpha ~= nil then
    backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "title backgroundalpha")
  end
  local backgroundpad = self._title_backgroundpad or 3
  if opts ~= nil and opts.backgroundpad ~= nil then
    backgroundpad = util.check_number(opts.backgroundpad,
      "title backgroundpad", 0)
  end
  local backgroundcorner = self._title_backgroundcorner or 3
  if opts ~= nil and opts.backgroundcorner ~= nil then
    backgroundcorner = util.check_number(opts.backgroundcorner,
      "title backgroundcorner", 0)
  end
  local backgroundedgecolor = self._title_backgroundedgecolor
  if opts ~= nil and opts.backgroundedgecolor ~= nil then
    backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "title backgroundedgecolor")
  end
  local backgroundedgewidth = self._title_backgroundedgewidth or 1
  if opts ~= nil and opts.backgroundedgewidth ~= nil then
    backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "title backgroundedgewidth", 0)
  end
  local backgroundedgealpha = self._title_backgroundedgealpha or 1
  if opts ~= nil and opts.backgroundedgealpha ~= nil then
    backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "title backgroundedgealpha")
  end
  local backgroundlinestyle = self._title_backgroundlinestyle or "solid"
  if opts ~= nil and opts.backgroundlinestyle ~= nil then
    backgroundlinestyle = opts.backgroundlinestyle
    if backgroundlinestyle ~= "solid" and backgroundlinestyle ~= "dashed" and
        backgroundlinestyle ~= "dotted" then
      fail("title backgroundlinestyle must be solid, dashed, or dotted")
    end
  end
  local backgroundlinejoin = self._title_backgroundlinejoin or "miter"
  if opts ~= nil and opts.backgroundlinejoin ~= nil then
    backgroundlinejoin = opts.backgroundlinejoin
    if backgroundlinejoin ~= "miter" and backgroundlinejoin ~= "round" and
        backgroundlinejoin ~= "bevel" then
      fail("title backgroundlinejoin must be miter, round, or bevel")
    end
  end
  local backgroundlinecap = self._title_backgroundlinecap or "butt"
  if opts ~= nil and opts.backgroundlinecap ~= nil then
    backgroundlinecap = opts.backgroundlinecap
    if backgroundlinecap ~= "round" and backgroundlinecap ~= "butt" and
        backgroundlinecap ~= "square" then
      fail("title backgroundlinecap must be round, butt, or square")
    end
  end
  local halocolor = self._title_halocolor
  if opts ~= nil and opts.halocolor ~= nil then
    halocolor = util.check_color(opts.halocolor, "title halocolor")
  end
  local halowidth = self._title_halowidth or 2.5
  if opts ~= nil and opts.halowidth ~= nil then
    halowidth = util.check_number(opts.halowidth, "title halowidth", 0)
  end
  local haloalpha = self._title_haloalpha or 1
  if opts ~= nil and opts.haloalpha ~= nil then
    haloalpha = util.check_alpha(opts.haloalpha, "title haloalpha")
  end
  self._title = text
  self._title_loc = loc
  self._title_fontsize = fontsize
  self._title_color = color
  self._title_fontweight = fontweight
  self._title_fontstyle = fontstyle
  self._title_alpha = alpha
  self._title_backgroundcolor = backgroundcolor
  self._title_backgroundhatch = backgroundhatch
  self._title_backgroundalpha = backgroundalpha
  self._title_backgroundpad = backgroundpad
  self._title_backgroundcorner = backgroundcorner
  self._title_backgroundedgecolor = backgroundedgecolor
  self._title_backgroundedgewidth = backgroundedgewidth
  self._title_backgroundedgealpha = backgroundedgealpha
  self._title_backgroundlinestyle = backgroundlinestyle
  self._title_backgroundlinejoin = backgroundlinejoin
  self._title_backgroundlinecap = backgroundlinecap
  self._title_halocolor = halocolor
  self._title_halowidth = halowidth
  self._title_haloalpha = haloalpha
  return self
end

function Figure:xlabel(text, opts)
  util.check_string(text, "xlabel", true)
  local pad = self._xlabel_pad or 0
  local fontsize = self._xlabel_fontsize or 13
  local color = self._xlabel_color or "#222222"
  local fontweight = self._xlabel_fontweight or "normal"
  local fontstyle = self._xlabel_fontstyle or "normal"
  local alpha = self._xlabel_alpha or 1
  if opts ~= nil then
    opts = util.check_options(opts,
      { labelpad = true, fontsize = true, color = true,
        fontweight = true, fontstyle = true, alpha = true,
        backgroundcolor = true, backgroundalpha = true, backgroundpad = true,
        backgroundcorner = true, backgroundhatch = true,
        backgroundedgecolor = true,
        backgroundedgewidth = true, backgroundedgealpha = true,
        backgroundlinestyle = true, backgroundlinejoin = true,
        backgroundlinecap = true,
        halocolor = true, halowidth = true,
        haloalpha = true }, "xlabel")
    if opts.labelpad ~= nil then
      pad = util.check_number(opts.labelpad, "xlabel labelpad", 0)
    end
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize, "xlabel fontsize", 0.1)
    end
    if opts.color ~= nil then
      color = util.check_color(opts.color, "xlabel color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        fail("xlabel fontweight must be 'normal' or 'bold'")
      end
      fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        fail("xlabel fontstyle must be 'normal' or 'italic'")
      end
      fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      alpha = util.check_alpha(opts.alpha, "xlabel alpha")
    end
  end
  local backgroundcolor = self._xlabel_backgroundcolor
  if opts ~= nil and opts.backgroundcolor ~= nil then
    backgroundcolor = util.check_color(opts.backgroundcolor,
      "xlabel backgroundcolor")
  end
  local backgroundhatch = self._xlabel_backgroundhatch
  if opts ~= nil and opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.backgroundhatch] then
      fail("xlabel backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    backgroundhatch = opts.backgroundhatch
  end
  local backgroundalpha = self._xlabel_backgroundalpha or 0.9
  if opts ~= nil and opts.backgroundalpha ~= nil then
    backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "xlabel backgroundalpha")
  end
  local backgroundpad = self._xlabel_backgroundpad or 2
  if opts ~= nil and opts.backgroundpad ~= nil then
    backgroundpad = util.check_number(opts.backgroundpad,
      "xlabel backgroundpad", 0)
  end
  local backgroundcorner = self._xlabel_backgroundcorner or 2
  if opts ~= nil and opts.backgroundcorner ~= nil then
    backgroundcorner = util.check_number(opts.backgroundcorner,
      "xlabel backgroundcorner", 0)
  end
  local backgroundedgecolor = self._xlabel_backgroundedgecolor
  if opts ~= nil and opts.backgroundedgecolor ~= nil then
    backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "xlabel backgroundedgecolor")
  end
  local backgroundedgewidth = self._xlabel_backgroundedgewidth or 1
  if opts ~= nil and opts.backgroundedgewidth ~= nil then
    backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "xlabel backgroundedgewidth", 0)
  end
  local backgroundedgealpha = self._xlabel_backgroundedgealpha or 1
  if opts ~= nil and opts.backgroundedgealpha ~= nil then
    backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "xlabel backgroundedgealpha")
  end
  local backgroundlinestyle = self._xlabel_backgroundlinestyle or "solid"
  if opts ~= nil and opts.backgroundlinestyle ~= nil then
    backgroundlinestyle = opts.backgroundlinestyle
    if backgroundlinestyle ~= "solid" and backgroundlinestyle ~= "dashed" and
        backgroundlinestyle ~= "dotted" then
      fail("xlabel backgroundlinestyle must be solid, dashed, or dotted")
    end
  end
  local backgroundlinejoin = self._xlabel_backgroundlinejoin or "miter"
  if opts ~= nil and opts.backgroundlinejoin ~= nil then
    backgroundlinejoin = opts.backgroundlinejoin
    if backgroundlinejoin ~= "miter" and backgroundlinejoin ~= "round" and
        backgroundlinejoin ~= "bevel" then
      fail("xlabel backgroundlinejoin must be miter, round, or bevel")
    end
  end
  local backgroundlinecap = self._xlabel_backgroundlinecap or "butt"
  if opts ~= nil and opts.backgroundlinecap ~= nil then
    backgroundlinecap = opts.backgroundlinecap
    if backgroundlinecap ~= "round" and backgroundlinecap ~= "butt" and
        backgroundlinecap ~= "square" then
      fail("xlabel backgroundlinecap must be round, butt, or square")
    end
  end
  local halocolor = self._xlabel_halocolor
  if opts ~= nil and opts.halocolor ~= nil then
    halocolor = util.check_color(opts.halocolor, "xlabel halocolor")
  end
  local halowidth = self._xlabel_halowidth or 2.5
  if opts ~= nil and opts.halowidth ~= nil then
    halowidth = util.check_number(opts.halowidth, "xlabel halowidth", 0)
  end
  local haloalpha = self._xlabel_haloalpha or 1
  if opts ~= nil and opts.haloalpha ~= nil then
    haloalpha = util.check_alpha(opts.haloalpha, "xlabel haloalpha")
  end
  self._xlabel = text
  self._xlabel_pad = pad
  self._xlabel_fontsize = fontsize
  self._xlabel_color = color
  self._xlabel_fontweight = fontweight
  self._xlabel_fontstyle = fontstyle
  self._xlabel_alpha = alpha
  self._xlabel_backgroundcolor = backgroundcolor
  self._xlabel_backgroundhatch = backgroundhatch
  self._xlabel_backgroundalpha = backgroundalpha
  self._xlabel_backgroundpad = backgroundpad
  self._xlabel_backgroundcorner = backgroundcorner
  self._xlabel_backgroundedgecolor = backgroundedgecolor
  self._xlabel_backgroundedgewidth = backgroundedgewidth
  self._xlabel_backgroundedgealpha = backgroundedgealpha
  self._xlabel_backgroundlinestyle = backgroundlinestyle
  self._xlabel_backgroundlinejoin = backgroundlinejoin
  self._xlabel_backgroundlinecap = backgroundlinecap
  self._xlabel_halocolor = halocolor
  self._xlabel_halowidth = halowidth
  self._xlabel_haloalpha = haloalpha
  return self
end

function Figure:ylabel(text, opts)
  util.check_string(text, "ylabel", true)
  local pad = self._ylabel_pad or 0
  local fontsize = self._ylabel_fontsize or 13
  local color = self._ylabel_color or "#222222"
  local fontweight = self._ylabel_fontweight or "normal"
  local fontstyle = self._ylabel_fontstyle or "normal"
  local alpha = self._ylabel_alpha or 1
  if opts ~= nil then
    opts = util.check_options(opts,
      { labelpad = true, fontsize = true, color = true,
        fontweight = true, fontstyle = true, alpha = true,
        backgroundcolor = true, backgroundalpha = true, backgroundpad = true,
        backgroundcorner = true, backgroundhatch = true,
        backgroundedgecolor = true,
        backgroundedgewidth = true, backgroundedgealpha = true,
        backgroundlinestyle = true, backgroundlinejoin = true,
        backgroundlinecap = true,
        halocolor = true, halowidth = true,
        haloalpha = true }, "ylabel")
    if opts.labelpad ~= nil then
      pad = util.check_number(opts.labelpad, "ylabel labelpad", 0)
    end
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize, "ylabel fontsize", 0.1)
    end
    if opts.color ~= nil then
      color = util.check_color(opts.color, "ylabel color")
    end
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        fail("ylabel fontweight must be 'normal' or 'bold'")
      end
      fontweight = opts.fontweight
    end
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        fail("ylabel fontstyle must be 'normal' or 'italic'")
      end
      fontstyle = opts.fontstyle
    end
    if opts.alpha ~= nil then
      alpha = util.check_alpha(opts.alpha, "ylabel alpha")
    end
  end
  local backgroundcolor = self._ylabel_backgroundcolor
  if opts ~= nil and opts.backgroundcolor ~= nil then
    backgroundcolor = util.check_color(opts.backgroundcolor,
      "ylabel backgroundcolor")
  end
  local backgroundhatch = self._ylabel_backgroundhatch
  if opts ~= nil and opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.backgroundhatch] then
      fail("ylabel backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    backgroundhatch = opts.backgroundhatch
  end
  local backgroundalpha = self._ylabel_backgroundalpha or 0.9
  if opts ~= nil and opts.backgroundalpha ~= nil then
    backgroundalpha = util.check_alpha(opts.backgroundalpha,
      "ylabel backgroundalpha")
  end
  local backgroundpad = self._ylabel_backgroundpad or 2
  if opts ~= nil and opts.backgroundpad ~= nil then
    backgroundpad = util.check_number(opts.backgroundpad,
      "ylabel backgroundpad", 0)
  end
  local backgroundcorner = self._ylabel_backgroundcorner or 2
  if opts ~= nil and opts.backgroundcorner ~= nil then
    backgroundcorner = util.check_number(opts.backgroundcorner,
      "ylabel backgroundcorner", 0)
  end
  local backgroundedgecolor = self._ylabel_backgroundedgecolor
  if opts ~= nil and opts.backgroundedgecolor ~= nil then
    backgroundedgecolor = util.check_color(opts.backgroundedgecolor,
      "ylabel backgroundedgecolor")
  end
  local backgroundedgewidth = self._ylabel_backgroundedgewidth or 1
  if opts ~= nil and opts.backgroundedgewidth ~= nil then
    backgroundedgewidth = util.check_number(opts.backgroundedgewidth,
      "ylabel backgroundedgewidth", 0)
  end
  local backgroundedgealpha = self._ylabel_backgroundedgealpha or 1
  if opts ~= nil and opts.backgroundedgealpha ~= nil then
    backgroundedgealpha = util.check_alpha(opts.backgroundedgealpha,
      "ylabel backgroundedgealpha")
  end
  local backgroundlinestyle = self._ylabel_backgroundlinestyle or "solid"
  if opts ~= nil and opts.backgroundlinestyle ~= nil then
    backgroundlinestyle = opts.backgroundlinestyle
    if backgroundlinestyle ~= "solid" and backgroundlinestyle ~= "dashed" and
        backgroundlinestyle ~= "dotted" then
      fail("ylabel backgroundlinestyle must be solid, dashed, or dotted")
    end
  end
  local backgroundlinejoin = self._ylabel_backgroundlinejoin or "miter"
  if opts ~= nil and opts.backgroundlinejoin ~= nil then
    backgroundlinejoin = opts.backgroundlinejoin
    if backgroundlinejoin ~= "miter" and backgroundlinejoin ~= "round" and
        backgroundlinejoin ~= "bevel" then
      fail("ylabel backgroundlinejoin must be miter, round, or bevel")
    end
  end
  local backgroundlinecap = self._ylabel_backgroundlinecap or "butt"
  if opts ~= nil and opts.backgroundlinecap ~= nil then
    backgroundlinecap = opts.backgroundlinecap
    if backgroundlinecap ~= "round" and backgroundlinecap ~= "butt" and
        backgroundlinecap ~= "square" then
      fail("ylabel backgroundlinecap must be round, butt, or square")
    end
  end
  local halocolor = self._ylabel_halocolor
  if opts ~= nil and opts.halocolor ~= nil then
    halocolor = util.check_color(opts.halocolor, "ylabel halocolor")
  end
  local halowidth = self._ylabel_halowidth or 2.5
  if opts ~= nil and opts.halowidth ~= nil then
    halowidth = util.check_number(opts.halowidth, "ylabel halowidth", 0)
  end
  local haloalpha = self._ylabel_haloalpha or 1
  if opts ~= nil and opts.haloalpha ~= nil then
    haloalpha = util.check_alpha(opts.haloalpha, "ylabel haloalpha")
  end
  self._ylabel = text
  self._ylabel_pad = pad
  self._ylabel_fontsize = fontsize
  self._ylabel_color = color
  self._ylabel_fontweight = fontweight
  self._ylabel_fontstyle = fontstyle
  self._ylabel_alpha = alpha
  self._ylabel_backgroundcolor = backgroundcolor
  self._ylabel_backgroundhatch = backgroundhatch
  self._ylabel_backgroundalpha = backgroundalpha
  self._ylabel_backgroundpad = backgroundpad
  self._ylabel_backgroundcorner = backgroundcorner
  self._ylabel_backgroundedgecolor = backgroundedgecolor
  self._ylabel_backgroundedgewidth = backgroundedgewidth
  self._ylabel_backgroundedgealpha = backgroundedgealpha
  self._ylabel_backgroundlinestyle = backgroundlinestyle
  self._ylabel_backgroundlinejoin = backgroundlinejoin
  self._ylabel_backgroundlinecap = backgroundlinecap
  self._ylabel_halocolor = halocolor
  self._ylabel_halowidth = halowidth
  self._ylabel_haloalpha = haloalpha
  return self
end

function Figure:axis_label_style(opts)
  opts = util.check_options(opts, {
    fontsize = true, color = true, fontweight = true,
    fontstyle = true, alpha = true,
    backgroundcolor = true, backgroundalpha = true,
    backgroundpad = true, backgroundcorner = true, backgroundhatch = true,
    backgroundedgecolor = true, backgroundedgewidth = true,
    backgroundedgealpha = true, backgroundlinestyle = true,
    backgroundlinejoin = true, backgroundlinecap = true,
  }, "axis_label_style")
  local fontsize = self._xlabel_fontsize or 13
  if opts.fontsize ~= nil then
    fontsize = util.check_number(opts.fontsize,
      "axis_label_style fontsize", 0.1)
  end
  local color = self._xlabel_color or "#222222"
  if opts.color ~= nil then
    color = util.check_color(opts.color, "axis_label_style color")
  end
  local fontweight = self._xlabel_fontweight or "normal"
  if opts.fontweight ~= nil then
    if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
      fail("axis_label_style fontweight must be 'normal' or 'bold'")
    end
    fontweight = opts.fontweight
  end
  local fontstyle = self._xlabel_fontstyle or "normal"
  if opts.fontstyle ~= nil then
    if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
      fail("axis_label_style fontstyle must be 'normal' or 'italic'")
    end
    fontstyle = opts.fontstyle
  end
  local alpha = self._xlabel_alpha or 1
  if opts.alpha ~= nil then
    alpha = util.check_alpha(opts.alpha, "axis_label_style alpha")
  end
  self._xlabel_fontsize = fontsize
  self._ylabel_fontsize = fontsize
  self._xlabel_color = color
  self._ylabel_color = color
  self._xlabel_fontweight = fontweight
  self._ylabel_fontweight = fontweight
  self._xlabel_fontstyle = fontstyle
  self._ylabel_fontstyle = fontstyle
  self._xlabel_alpha = alpha
  self._ylabel_alpha = alpha
  if opts.backgroundcolor ~= nil then
    local bg = util.check_color(opts.backgroundcolor,
      "axis_label_style backgroundcolor")
    self._xlabel_backgroundcolor = bg
    self._ylabel_backgroundcolor = bg
  end
  if opts.backgroundalpha ~= nil then
    local bg_alpha = util.check_alpha(opts.backgroundalpha,
      "axis_label_style backgroundalpha")
    self._xlabel_backgroundalpha = bg_alpha
    self._ylabel_backgroundalpha = bg_alpha
  end
  if opts.backgroundpad ~= nil then
    local bg_pad = util.check_number(opts.backgroundpad,
      "axis_label_style backgroundpad", 0)
    self._xlabel_backgroundpad = bg_pad
    self._ylabel_backgroundpad = bg_pad
  end
  if opts.backgroundcorner ~= nil then
    local bg_corner = util.check_number(opts.backgroundcorner,
      "axis_label_style backgroundcorner", 0)
    self._xlabel_backgroundcorner = bg_corner
    self._ylabel_backgroundcorner = bg_corner
  end
  if opts.backgroundhatch ~= nil then
    if type(opts.backgroundhatch) ~= "string" or
        not HATCH_TYPES[opts.backgroundhatch] then
      fail("axis_label_style backgroundhatch must be /, \\, |, -, +, x, ., or o")
    end
    self._xlabel_backgroundhatch = opts.backgroundhatch
    self._ylabel_backgroundhatch = opts.backgroundhatch
  end
  if opts.backgroundedgecolor ~= nil then
    local bg_edge = util.check_color(opts.backgroundedgecolor,
      "axis_label_style backgroundedgecolor")
    self._xlabel_backgroundedgecolor = bg_edge
    self._ylabel_backgroundedgecolor = bg_edge
  end
  if opts.backgroundedgewidth ~= nil then
    local bg_width = util.check_number(opts.backgroundedgewidth,
      "axis_label_style backgroundedgewidth", 0)
    self._xlabel_backgroundedgewidth = bg_width
    self._ylabel_backgroundedgewidth = bg_width
  end
  if opts.backgroundedgealpha ~= nil then
    local bg_edge_alpha = util.check_alpha(opts.backgroundedgealpha,
      "axis_label_style backgroundedgealpha")
    self._xlabel_backgroundedgealpha = bg_edge_alpha
    self._ylabel_backgroundedgealpha = bg_edge_alpha
  end
  if opts.backgroundlinestyle ~= nil then
    if opts.backgroundlinestyle ~= "solid" and
        opts.backgroundlinestyle ~= "dashed" and
        opts.backgroundlinestyle ~= "dotted" then
      fail("axis_label_style backgroundlinestyle must be solid, dashed, or dotted")
    end
    self._xlabel_backgroundlinestyle = opts.backgroundlinestyle
    self._ylabel_backgroundlinestyle = opts.backgroundlinestyle
  end
  if opts.backgroundlinejoin ~= nil then
    if opts.backgroundlinejoin ~= "miter" and
        opts.backgroundlinejoin ~= "round" and
        opts.backgroundlinejoin ~= "bevel" then
      fail("axis_label_style backgroundlinejoin must be miter, round, or bevel")
    end
    self._xlabel_backgroundlinejoin = opts.backgroundlinejoin
    self._ylabel_backgroundlinejoin = opts.backgroundlinejoin
  end
  if opts.backgroundlinecap ~= nil then
    if opts.backgroundlinecap ~= "round" and
        opts.backgroundlinecap ~= "butt" and
        opts.backgroundlinecap ~= "square" then
      fail("axis_label_style backgroundlinecap must be round, butt, or square")
    end
    self._xlabel_backgroundlinecap = opts.backgroundlinecap
    self._ylabel_backgroundlinecap = opts.backgroundlinecap
  end
  return self
end

function Figure:xlim(minimum, maximum)
  if maximum == nil then
    fail("xlim requires minimum and maximum")
  end
  minimum = util.check_number(minimum, "xlim minimum")
  maximum = util.check_number(maximum, "xlim maximum")
  if minimum >= maximum then
    fail("xlim minimum must be less than maximum")
  end
  self._xlim = { minimum, maximum }
  return self
end

function Figure:ylim(minimum, maximum)
  if maximum == nil then
    fail("ylim requires minimum and maximum")
  end
  minimum = util.check_number(minimum, "ylim minimum")
  maximum = util.check_number(maximum, "ylim maximum")
  if minimum >= maximum then
    fail("ylim minimum must be less than maximum")
  end
  self._ylim = { minimum, maximum }
  return self
end

-- Select the x-axis scale. Valid values are "linear" (the default) and "log".
-- Log scales require strictly positive data, which is checked when rendering.
function Figure:xscale(scale)
  self._xscale = checked_scale(scale, "xscale")
  return self
end

-- Select the y-axis scale. Valid values are "linear" (the default) and "log".
-- Log scales require strictly positive data, which is checked when rendering.
function Figure:yscale(scale)
  self._yscale = checked_scale(scale, "yscale")
  return self
end

-- Constrain the plot box so one y unit is `value` times one x unit on screen.
-- "equal" is shorthand for 1 and "auto" restores the adaptive box.  The box is
-- centered inside the normal layout margins, so labels and legends continue to
-- use the same outside area.
function Figure:aspect(value)
  if value == nil or value == "auto" then
    self._aspect = nil
    return self
  end
  if value == "equal" then
    self._aspect = 1
    return self
  end
  if type(value) == "number" then
    value = util.check_number(value, "aspect")
    if value <= 0 then
      fail("aspect must be positive")
    end
    self._aspect = value
    return self
  end
  fail("aspect must be 'auto', 'equal', or a positive number")
end

local REFERENCE_OPTIONS = {
  color = true, linewidth = true, linestyle = true, alpha = true, label = true,
  capstyle = true, linecap = true, linejoin = true,
}

local function reference_style(figure, opts, name, extra_options)
  local allowed = REFERENCE_OPTIONS
  if extra_options ~= nil then
    allowed = {}
    for key in pairs(REFERENCE_OPTIONS) do allowed[key] = true end
    for key in pairs(extra_options) do allowed[key] = true end
  end
  opts = util.check_options(opts, allowed, name)
  local style = checked_style(figure, opts, name)
  style.linewidth = 1.5
  if opts.linewidth ~= nil then
    style.linewidth = util.check_number(opts.linewidth, name .. " linewidth", 0)
  end
  style.linestyle = opts.linestyle or "dashed"
  if not LINESTYLES[style.linestyle] then
    fail(name .. " linestyle must be one of solid, dashed, dotted, or none")
  end
  local cap = opts.capstyle
  if opts.linecap ~= nil then cap = opts.linecap end
  if cap ~= nil then
    if cap ~= "round" and cap ~= "butt" and cap ~= "square" then
      fail(name .. " capstyle must be round, butt, or square")
    end
    style.capstyle = cap
  end
  if opts.linejoin ~= nil then
    if opts.linejoin ~= "miter" and opts.linejoin ~= "round" and
        opts.linejoin ~= "bevel" then
      fail(name .. " linejoin must be miter, round, or bevel")
    end
    style.linejoin = opts.linejoin
  end
  return style
end

-- Resolve the axes-fraction endpoints used by axhline/axvline. The defaults
-- span the whole axes; explicit spans must be ordered and inside [0, 1].
local function checked_fraction_span(opts, name, minimum_key, maximum_key)
  if opts ~= nil and type(opts) ~= "table" then
    fail(name .. " options must be a table")
  end
  opts = opts or {}
  local minimum = 0
  local maximum = 1
  if opts[minimum_key] ~= nil then
    minimum = util.check_number(opts[minimum_key],
      name .. " " .. minimum_key, 0, 1)
  end
  if opts[maximum_key] ~= nil then
    maximum = util.check_number(opts[maximum_key],
      name .. " " .. maximum_key, 0, 1)
  end
  if minimum >= maximum then
    fail(name .. " " .. minimum_key .. " must be less than " .. maximum_key)
  end
  return minimum, maximum
end

local SPAN_OPTIONS = {
  color = true, alpha = true, label = true, hatch = true,
  edgecolor = true, edgewidth = true, linewidth = true, edgealpha = true,
  linealpha = true, linestyle = true, linejoin = true, linecap = true,
  corner = true,
}

function Figure:axhspan(y1, y2, opts)
  if type(y1) ~= "number" or type(y2) ~= "number" then
    fail("axhspan bounds must be numbers")
  end
  if y1 > y2 then y1, y2 = y2, y1 end
  opts = util.check_options(opts, SPAN_OPTIONS, "axhspan")
  if opts.hatch ~= nil and
      (type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch]) then
    fail("axhspan hatch must be /, \\, |, -, +, x, ., or o")
  end
  local edgecolor
  if opts.edgecolor ~= nil then
    edgecolor = util.check_color(opts.edgecolor, "axhspan edgecolor")
  end
  local edgewidth = 1
  if opts.edgewidth ~= nil then
    edgewidth = util.check_number(opts.edgewidth, "axhspan edgewidth", 0)
  end
  if opts.linewidth ~= nil then
    edgewidth = util.check_number(opts.linewidth, "axhspan linewidth", 0)
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "axhspan edgealpha")
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and linestyle ~= "dotted" then
    fail("axhspan linestyle must be solid, dashed, or dotted")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("axhspan linejoin must be miter, round, or bevel")
  end
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha,
      "axhspan linealpha")
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("axhspan linecap must be round, butt, or square")
  end
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "axhspan corner", 0)
  end
  self._series[#self._series + 1] = {
    kind = "axhspan", y1 = y1, y2 = y2,
    style = {
      color = util.check_color(opts.color or "#cccccc", "axhspan color"),
      alpha = opts.alpha and util.check_alpha(opts.alpha, "axhspan alpha") or 0.3,
      label = opts.label,
      hatch = opts.hatch,
      edgecolor = edgecolor, edgewidth = edgewidth,
      edgealpha = edgealpha, linealpha = linealpha,
      linestyle = linestyle, linejoin = linejoin, linecap = linecap,
      corner = corner,
    },
  }
  return self
end

function Figure:axvspan(x1, x2, opts)
  if type(x1) ~= "number" or type(x2) ~= "number" then
    fail("axvspan bounds must be numbers")
  end
  if x1 > x2 then x1, x2 = x2, x1 end
  opts = util.check_options(opts, SPAN_OPTIONS, "axvspan")
  if opts.hatch ~= nil and
      (type(opts.hatch) ~= "string" or not HATCH_TYPES[opts.hatch]) then
    fail("axvspan hatch must be /, \\, |, -, +, x, ., or o")
  end
  local edgecolor
  if opts.edgecolor ~= nil then
    edgecolor = util.check_color(opts.edgecolor, "axvspan edgecolor")
  end
  local edgewidth = 1
  if opts.edgewidth ~= nil then
    edgewidth = util.check_number(opts.edgewidth, "axvspan edgewidth", 0)
  end
  if opts.linewidth ~= nil then
    edgewidth = util.check_number(opts.linewidth, "axvspan linewidth", 0)
  end
  local edgealpha = 1
  if opts.edgealpha ~= nil then
    edgealpha = util.check_alpha(opts.edgealpha, "axvspan edgealpha")
  end
  local linestyle = opts.linestyle or "solid"
  if linestyle ~= "solid" and linestyle ~= "dashed" and linestyle ~= "dotted" then
    fail("axvspan linestyle must be solid, dashed, or dotted")
  end
  local linejoin = opts.linejoin or "miter"
  if linejoin ~= "miter" and linejoin ~= "round" and linejoin ~= "bevel" then
    fail("axvspan linejoin must be miter, round, or bevel")
  end
  local linealpha
  if opts.linealpha ~= nil then
    linealpha = util.check_alpha(opts.linealpha,
      "axvspan linealpha")
  end
  local linecap = opts.linecap or "butt"
  if linecap ~= "round" and linecap ~= "butt" and linecap ~= "square" then
    fail("axvspan linecap must be round, butt, or square")
  end
  local corner = 0
  if opts.corner ~= nil then
    corner = util.check_number(opts.corner, "axvspan corner", 0)
  end
  self._series[#self._series + 1] = {
    kind = "axvspan", x1 = x1, x2 = x2,
    style = {
      color = util.check_color(opts.color or "#cccccc", "axvspan color"),
      alpha = opts.alpha and util.check_alpha(opts.alpha, "axvspan alpha") or 0.3,
      label = opts.label,
      hatch = opts.hatch,
      edgecolor = edgecolor, edgewidth = edgewidth,
      edgealpha = edgealpha, linealpha = linealpha,
      linestyle = linestyle, linejoin = linejoin, linecap = linecap,
      corner = corner,
    },
  }
  return self
end

function Figure:loglog(x, y, opts)
  self:xscale("log"); self:yscale("log"); self:plot(x, y, opts); return self
end

function Figure:semilogx(x, y, opts)
  self:xscale("log"); self:yscale("linear"); self:plot(x, y, opts); return self
end

function Figure:semilogy(x, y, opts)
  self:xscale("linear"); self:yscale("log"); self:plot(x, y, opts); return self
end

function Figure:axhline(y, opts)
  if type(y) ~= "number" or y ~= y or y == math.huge or y == -math.huge then
    fail("axhline y must be a finite number")
  end
  local xmin, xmax = checked_fraction_span(opts, "axhline", "xmin", "xmax")
  local style = reference_style(self, opts, "axhline",
    { xmin = true, xmax = true })
  self._series[#self._series + 1] = {
    kind = "axhline", y = y, xmin = xmin, xmax = xmax, style = style,
  }
  return self
end

function Figure:axvline(x, opts)
  if type(x) ~= "number" or x ~= x or x == math.huge or x == -math.huge then
    fail("axvline x must be a finite number")
  end
  local ymin, ymax = checked_fraction_span(opts, "axvline", "ymin", "ymax")
  local style = reference_style(self, opts, "axvline",
    { ymin = true, ymax = true })
  self._series[#self._series + 1] = {
    kind = "axvline", x = x, ymin = ymin, ymax = ymax, style = style,
  }
  return self
end

-- Draw an infinite line through two finite data points, clipped to the axes
-- rectangle. The two defining points participate in automatic ranging; the
-- clipped extensions do not.
function Figure:axline(x1, y1, x2, y2, opts)
  if y2 == nil then
    fail("axline requires x1, y1, x2, and y2")
  end
  x1 = util.check_number(x1, "axline x1")
  y1 = util.check_number(y1, "axline y1")
  x2 = util.check_number(x2, "axline x2")
  y2 = util.check_number(y2, "axline y2")
  if x1 == x2 and y1 == y2 then
    fail("axline requires two distinct points")
  end
  local style = reference_style(self, opts, "axline")
  self._series[#self._series + 1] = {
    kind = "axline", x1 = x1, y1 = y1, x2 = x2, y2 = y2, style = style,
  }
  return self
end

function Figure:grid(enabled, opts)
  if type(enabled) == "table" and opts == nil then
    opts, enabled = enabled, true
  end
  if enabled == nil then enabled = true end
  util.check_boolean(enabled, "grid")
  if opts ~= nil then
    opts = util.check_options(opts, { color = true, linewidth = true,
      linestyle = true, alpha = true, axis = true, minor = true,
      zorder = true, minor_color = true, minor_linewidth = true,
      minor_linestyle = true, minor_alpha = true,
      xcolor = true, ycolor = true, xalpha = true, yalpha = true,
      capstyle = true, minor_xcolor = true, minor_ycolor = true,
      minor_xalpha = true, minor_yalpha = true,
      minor_capstyle = true }, "grid")
    if opts.axis ~= nil then
      if opts.axis ~= "x" and opts.axis ~= "y" and opts.axis ~= "both" then
        fail("grid axis must be x, y, or both")
      end
      self._grid_opts.axis = opts.axis
    end
    if opts.zorder ~= nil then
      if opts.zorder ~= "back" and opts.zorder ~= "front" then
        fail("grid zorder must be 'back' or 'front'")
      end
      self._grid_opts.zorder = opts.zorder
    end
    if opts.minor ~= nil then
      util.check_boolean(opts.minor, "grid minor")
      self._grid_opts.minor = opts.minor
    end
    if opts.color ~= nil then
      self._grid_opts.color = util.check_color(opts.color, "grid color")
    end
    if opts.linewidth ~= nil then
      self._grid_opts.linewidth = util.check_number(opts.linewidth,
        "grid linewidth", 0)
    end
    if opts.linestyle ~= nil then
      if opts.linestyle ~= "solid" and opts.linestyle ~= "dashed" and
          opts.linestyle ~= "dotted" then
        fail("grid linestyle must be solid, dashed, or dotted")
      end
      self._grid_opts.linestyle = opts.linestyle
    end
    if opts.alpha ~= nil then
      self._grid_opts.alpha = util.check_alpha(opts.alpha, "grid alpha")
    end
    if opts.minor_color ~= nil then
      self._grid_opts.minor_color = util.check_color(opts.minor_color,
        "grid minor_color")
    end
    if opts.minor_linewidth ~= nil then
      self._grid_opts.minor_linewidth = util.check_number(opts.minor_linewidth,
        "grid minor_linewidth", 0)
    end
    if opts.minor_linestyle ~= nil then
      if opts.minor_linestyle ~= "solid" and
          opts.minor_linestyle ~= "dashed" and
          opts.minor_linestyle ~= "dotted" then
        fail("grid minor_linestyle must be solid, dashed, or dotted")
      end
      self._grid_opts.minor_linestyle = opts.minor_linestyle
    end
    if opts.minor_alpha ~= nil then
      self._grid_opts.minor_alpha = util.check_alpha(opts.minor_alpha,
        "grid minor_alpha")
    end
    if opts.xcolor ~= nil then
      self._grid_opts.xcolor = util.check_color(opts.xcolor, "grid xcolor")
    end
    if opts.ycolor ~= nil then
      self._grid_opts.ycolor = util.check_color(opts.ycolor, "grid ycolor")
    end
    if opts.xalpha ~= nil then
      self._grid_opts.xalpha = util.check_alpha(opts.xalpha, "grid xalpha")
    end
    if opts.yalpha ~= nil then
      self._grid_opts.yalpha = util.check_alpha(opts.yalpha, "grid yalpha")
    end
    if opts.capstyle ~= nil then
      if opts.capstyle ~= "round" and opts.capstyle ~= "butt" and
          opts.capstyle ~= "square" then
        fail("grid capstyle must be round, butt, or square")
      end
      self._grid_opts.capstyle = opts.capstyle
    end
    if opts.minor_xcolor ~= nil then
      self._grid_opts.minor_xcolor = util.check_color(opts.minor_xcolor,
        "grid minor_xcolor")
    end
    if opts.minor_ycolor ~= nil then
      self._grid_opts.minor_ycolor = util.check_color(opts.minor_ycolor,
        "grid minor_ycolor")
    end
    if opts.minor_xalpha ~= nil then
      self._grid_opts.minor_xalpha = util.check_alpha(opts.minor_xalpha,
        "grid minor_xalpha")
    end
    if opts.minor_yalpha ~= nil then
      self._grid_opts.minor_yalpha = util.check_alpha(opts.minor_yalpha,
        "grid minor_yalpha")
    end
    if opts.minor_capstyle ~= nil then
      if opts.minor_capstyle ~= "round" and
          opts.minor_capstyle ~= "butt" and
          opts.minor_capstyle ~= "square" then
        fail("grid minor_capstyle must be round, butt, or square")
      end
      self._grid_opts.minor_capstyle = opts.minor_capstyle
    end
  end
  self._grid = enabled
  return self
end

-- Toggle minor tick marks independently from minor grid lines. opts.axis
-- restricts the marks to "x", "y", or "both"; opts.subdivisions controls how
-- many equal parts each linear major interval is split into (2..10, default 5).
function Figure:minorticks(enabled, opts)
  if type(enabled) == "table" and opts == nil then
    opts, enabled = enabled, true
  end
  if enabled == nil then enabled = true end
  util.check_boolean(enabled, "minorticks")
  local axis = self._minorticks.axis
  local subdivisions = self._minorticks.subdivisions or 5
  if opts ~= nil then
    opts = util.check_options(opts,
      { axis = true, subdivisions = true }, "minorticks")
    if opts.axis ~= nil then
      if opts.axis ~= "x" and opts.axis ~= "y" and opts.axis ~= "both" then
        fail("minorticks axis must be x, y, or both")
      end
      axis = opts.axis
    end
    if opts.subdivisions ~= nil then
      subdivisions = util.check_integer(opts.subdivisions,
        "minorticks subdivisions", 2, 10)
    end
  end
  self._minorticks = {
    enabled = enabled, axis = axis, subdivisions = subdivisions,
  }
  return self
end

function Figure:facecolor(color)
  self._facecolor = util.check_color(color, "facecolor")
  return self
end

function Figure:aria_label(text)
  if text ~= nil then util.check_string(text, "aria_label", false) end
  self._aria_label = text
  return self
end

function Figure:legend(opts)
  if opts ~= nil then
    opts = util.check_options(opts, {
      loc = true,
      frame = true,
      framealpha = true,
      frameedgealpha = true,
      facecolor = true,
      framehatch = true,
      edgecolor = true,
      borderpad = true,
      handlelength = true,
      handleheight = true,
      handlelinewidth = true,
      handlemarkersize = true,
      handlealpha = true,
      handleedgecolor = true,
      handleedgealpha = true,
      handleedgewidth = true,
      labelspacing = true,
      columnspacing = true,
      handletextpad = true,
      borderaxespad = true,
      titlepad = true,
      fontsize = true,
      fontweight = true,
      fontstyle = true,
      labelcolor = true,
      labelcolors = true,
      labelalpha = true,
      labelalphas = true,
      handlealphas = true,
      handlecolors = true,
      handleedgecolors = true,
      handlemarkersizes = true,
      handlemarkers = true, handlemarkerangles = true,
      handlelinestyles = true, handlemarkerfillalphas = true,
      handleedgelinestyles = true,
      handlelinewidths = true,
      handlelinecap = true, handlelinecaps = true,
      handlelinejoin = true, handlelinejoins = true,
      handleedgejoin = true, handleedgejoins = true,
      handleedgecap = true, handleedgecaps = true,
      handleheights = true,
      handleedgealphas = true,
      handleedgewidths = true,
      labelbackgroundcolor = true,
      labelbackgroundhatch = true,
      labelbackgroundalpha = true,
      labelbackgroundpad = true,
      labelbackgroundcorner = true,
      labelbackgroundedgecolor = true,
      labelbackgroundedgewidth = true,
      labelbackgroundedgealpha = true,
      labelbackgroundedgealphas = true,
      labelbackgroundlinestyle = true,
      labelbackgroundlinestyles = true,
      labelbackgroundlinejoin = true,
      labelbackgroundlinejoins = true,
      labelbackgroundlinecap = true,
      labelbackgroundlinecaps = true,
      labelbackgroundcolors = true,
      labelbackgroundalphas = true,
      labelbackgroundpads = true,
      labelbackgroundcorners = true,
      labelbackgroundedgecolors = true,
      labelbackgroundedgewidths = true,
      labelhalocolor = true,
      labelhalocolors = true,
      labelhalowidth = true,
      labelhalowidths = true,
      labelhaloalphas = true,
      titlehalocolor = true,
      titlehalowidth = true,
      titlehaloalpha = true,
      haloalpha = true,
      framelinewidth = true,
      framelinestyle = true,
      framelinejoin = true, framelinecap = true,
      framecorner = true,
      title_fontsize = true,
      title_fontweight = true,
      title_fontstyle = true,
      title_backgroundcolor = true,
      title_backgroundhatch = true,
      title_backgroundalpha = true,
      title_backgroundpad = true,
      title_backgroundcorner = true,
      title_backgroundedgecolor = true,
      title_backgroundedgewidth = true,
      title_backgroundedgealpha = true,
      title_backgroundlinestyle = true,
      title_backgroundlinejoin = true,
      title_backgroundlinecap = true,
      titlecolor = true,
      titlealpha = true,
      title_align = true,
      markerfirst = true,
      ncol = true,
      title = true,
    }, "legend")
    if opts.loc ~= nil then
      util.check_string(opts.loc, "legend loc")
      if not LEGEND_LOCATIONS[opts.loc] then
        fail("legend loc must be one of 'upper right', 'upper left', 'lower right', 'lower left', 'upper center', 'lower center', 'center left', 'center right', 'center', or 'best'")
      end
    end
    if opts.frame ~= nil then
      util.check_boolean(opts.frame, "legend frame")
    end
    local ncol = self._legend_opts.ncol or 1
    if opts.ncol ~= nil then
      ncol = util.check_integer(opts.ncol, "legend ncol", 1, 6)
    end
    if opts.title ~= nil then
      util.check_string(opts.title, "legend title", true)
    end
    local framealpha = self._legend_opts.framealpha or 0.92
    if opts.framealpha ~= nil then
      framealpha = util.check_alpha(opts.framealpha, "legend framealpha")
    end
    local frameedgealpha = self._legend_opts.frameedgealpha or 1
    if opts.frameedgealpha ~= nil then
      frameedgealpha = util.check_alpha(opts.frameedgealpha,
        "legend frameedgealpha")
    end
    local facecolor = self._legend_opts.facecolor or "#ffffff"
    if opts.facecolor ~= nil then
      facecolor = util.check_color(opts.facecolor, "legend facecolor")
    end
    local framehatch = self._legend_opts.framehatch
    if opts.framehatch ~= nil then
      if type(opts.framehatch) ~= "string" or
          not HATCH_TYPES[opts.framehatch] then
        fail("legend framehatch must be /, \\, |, -, +, x, ., or o")
      end
      framehatch = opts.framehatch
    end
    local edgecolor = self._legend_opts.edgecolor or "#bbbbbb"
    if opts.edgecolor ~= nil then
      edgecolor = util.check_color(opts.edgecolor, "legend edgecolor")
    end
    local borderpad = self._legend_opts.borderpad or 8
    if opts.borderpad ~= nil then
      borderpad = util.check_number(opts.borderpad, "legend borderpad", 0)
    end
    local handlelength = self._legend_opts.handlelength or 20
    if opts.handlelength ~= nil then
      handlelength = util.check_number(opts.handlelength,
        "legend handlelength", 0)
    end
    local handleheight = self._legend_opts.handleheight or 9
    if opts.handleheight ~= nil then
      handleheight = util.check_number(opts.handleheight,
        "legend handleheight", 0.1)
    end
    local handlelinewidth = self._legend_opts.handlelinewidth
    if opts.handlelinewidth ~= nil then
      handlelinewidth = util.check_number(opts.handlelinewidth,
        "legend handlelinewidth", 0)
    end
    local handlelinecap = self._legend_opts.handlelinecap or "round"
    if opts.handlelinecap ~= nil then
      handlelinecap = opts.handlelinecap
      if handlelinecap ~= "round" and handlelinecap ~= "butt" and
          handlelinecap ~= "square" then
        fail("legend handlelinecap must be round, butt, or square")
      end
    end
    local handlelinejoin = self._legend_opts.handlelinejoin or "miter"
    if opts.handlelinejoin ~= nil then
      handlelinejoin = opts.handlelinejoin
      if handlelinejoin ~= "miter" and handlelinejoin ~= "round" and
          handlelinejoin ~= "bevel" then
        fail("legend handlelinejoin must be miter, round, or bevel")
      end
    end
    local handleedgejoin = self._legend_opts.handleedgejoin or "miter"
    if opts.handleedgejoin ~= nil then
      handleedgejoin = opts.handleedgejoin
      if handleedgejoin ~= "miter" and handleedgejoin ~= "round" and
          handleedgejoin ~= "bevel" then
        fail("legend handleedgejoin must be miter, round, or bevel")
      end
    end
    local handleedgecap = self._legend_opts.handleedgecap or "butt"
    if opts.handleedgecap ~= nil then
      handleedgecap = opts.handleedgecap
      if handleedgecap ~= "round" and handleedgecap ~= "butt" and
          handleedgecap ~= "square" then
        fail("legend handleedgecap must be round, butt, or square")
      end
    end
    local handlemarkersize = self._legend_opts.handlemarkersize or 4
    if opts.handlemarkersize ~= nil then
      handlemarkersize = util.check_number(opts.handlemarkersize,
        "legend handlemarkersize", 0.1)
    end
    local handlealpha = self._legend_opts.handlealpha or 1
    if opts.handlealpha ~= nil then
      handlealpha = util.check_alpha(opts.handlealpha, "legend handlealpha")
    end
    local handleedgecolor = self._legend_opts.handleedgecolor
    if opts.handleedgecolor ~= nil then
      handleedgecolor = util.check_color(opts.handleedgecolor,
        "legend handleedgecolor")
    end
    local handleedgealpha = self._legend_opts.handleedgealpha or handlealpha
    if opts.handleedgealpha ~= nil then
      handleedgealpha = util.check_alpha(opts.handleedgealpha,
        "legend handleedgealpha")
    end
    local handleedgewidth = self._legend_opts.handleedgewidth or 1
    if opts.handleedgewidth ~= nil then
      handleedgewidth = util.check_number(opts.handleedgewidth,
        "legend handleedgewidth", 0)
    end
    local labelspacing = self._legend_opts.labelspacing or 9
    if opts.labelspacing ~= nil then
      labelspacing = util.check_number(opts.labelspacing,
        "legend labelspacing", 0)
    end
    local columnspacing = self._legend_opts.columnspacing
    if opts.columnspacing ~= nil then
      columnspacing = util.check_number(opts.columnspacing,
        "legend columnspacing", 0)
    end
    local handletextpad = self._legend_opts.handletextpad or 8
    if opts.handletextpad ~= nil then
      handletextpad = util.check_number(opts.handletextpad,
        "legend handletextpad", 0)
    end
    local borderaxespad = self._legend_opts.borderaxespad
    if opts.borderaxespad ~= nil then
      borderaxespad = util.check_number(opts.borderaxespad,
        "legend borderaxespad", 0)
    end
    local titlepad = self._legend_opts.titlepad or 0
    if opts.titlepad ~= nil then
      titlepad = util.check_number(opts.titlepad, "legend titlepad", 0)
    end
    local fontsize = self._legend_opts.fontsize or 11
    if opts.fontsize ~= nil then
      fontsize = util.check_number(opts.fontsize, "legend fontsize", 0.1)
    end
    local labelcolor = self._legend_opts.labelcolor or "#222222"
    if opts.labelcolor ~= nil then
      labelcolor = util.check_color(opts.labelcolor, "legend labelcolor")
    end
    local labelalpha = self._legend_opts.labelalpha or 1
    if opts.labelalpha ~= nil then
      labelalpha = util.check_alpha(opts.labelalpha, "legend labelalpha")
    end
    local labelbackgroundcolor = self._legend_opts.labelbackgroundcolor
    if opts.labelbackgroundcolor ~= nil then
      labelbackgroundcolor = util.check_color(opts.labelbackgroundcolor,
        "legend labelbackgroundcolor")
    end
    local labelbackgroundhatch = self._legend_opts.labelbackgroundhatch
    if opts.labelbackgroundhatch ~= nil then
      if type(opts.labelbackgroundhatch) ~= "string" or
          not HATCH_TYPES[opts.labelbackgroundhatch] then
        fail("legend labelbackgroundhatch must be /, \\, |, -, +, x, ., or o")
      end
      labelbackgroundhatch = opts.labelbackgroundhatch
    end
    local labelbackgroundalpha = self._legend_opts.labelbackgroundalpha or 0.9
    if opts.labelbackgroundalpha ~= nil then
      labelbackgroundalpha = util.check_alpha(opts.labelbackgroundalpha,
        "legend labelbackgroundalpha")
    end
    local labelbackgroundpad = self._legend_opts.labelbackgroundpad or 2
    if opts.labelbackgroundpad ~= nil then
      labelbackgroundpad = util.check_number(opts.labelbackgroundpad,
        "legend labelbackgroundpad", 0)
    end
    local labelbackgroundcorner = self._legend_opts.labelbackgroundcorner or 2
    if opts.labelbackgroundcorner ~= nil then
      labelbackgroundcorner = util.check_number(opts.labelbackgroundcorner,
        "legend labelbackgroundcorner", 0)
    end
    local labelbackgroundedgecolor = self._legend_opts.labelbackgroundedgecolor
    if opts.labelbackgroundedgecolor ~= nil then
      labelbackgroundedgecolor = util.check_color(
        opts.labelbackgroundedgecolor, "legend labelbackgroundedgecolor")
    end
    local labelbackgroundedgewidth = self._legend_opts.labelbackgroundedgewidth or 1
    if opts.labelbackgroundedgewidth ~= nil then
      labelbackgroundedgewidth = util.check_number(
        opts.labelbackgroundedgewidth, "legend labelbackgroundedgewidth", 0)
    end
    local labelbackgroundedgealpha =
      self._legend_opts.labelbackgroundedgealpha or 1
    if opts.labelbackgroundedgealpha ~= nil then
      labelbackgroundedgealpha = util.check_alpha(
        opts.labelbackgroundedgealpha, "legend labelbackgroundedgealpha")
    end
    local labelbackgroundlinestyle =
      self._legend_opts.labelbackgroundlinestyle or "solid"
    if opts.labelbackgroundlinestyle ~= nil then
      labelbackgroundlinestyle = opts.labelbackgroundlinestyle
      if labelbackgroundlinestyle ~= "solid" and
          labelbackgroundlinestyle ~= "dashed" and
          labelbackgroundlinestyle ~= "dotted" then
        fail("legend labelbackgroundlinestyle must be solid, dashed, or dotted")
      end
    end
    local labelbackgroundlinejoin =
      self._legend_opts.labelbackgroundlinejoin or "miter"
    if opts.labelbackgroundlinejoin ~= nil then
      labelbackgroundlinejoin = opts.labelbackgroundlinejoin
      if labelbackgroundlinejoin ~= "miter" and
          labelbackgroundlinejoin ~= "round" and
          labelbackgroundlinejoin ~= "bevel" then
        fail("legend labelbackgroundlinejoin must be miter, round, or bevel")
      end
    end
    local labelbackgroundlinecap =
      self._legend_opts.labelbackgroundlinecap or "butt"
    if opts.labelbackgroundlinecap ~= nil then
      labelbackgroundlinecap = opts.labelbackgroundlinecap
      if labelbackgroundlinecap ~= "round" and
          labelbackgroundlinecap ~= "butt" and
          labelbackgroundlinecap ~= "square" then
        fail("legend labelbackgroundlinecap must be round, butt, or square")
      end
    end
    local legend_entries = 0
    local function count_legend_entries(series_list)
      if series_list == nil then return end
      for _, series in ipairs(series_list) do
        if series.style ~= nil and series.style.label ~= nil and
            series.style.label ~= "" then
          legend_entries = legend_entries + 1
        end
      end
    end
    count_legend_entries(self._series)
    if self._polar ~= nil then count_legend_entries(self._polar.series) end
    local function legend_label_array(value, name, checker)
      if value == nil then return nil end
      if type(value) ~= "table" or #value ~= legend_entries then
        fail("legend " .. name .. " must have one entry per label")
      end
      local out = {}
      for index = 1, legend_entries do
        out[index] = checker(value[index],
          "legend " .. name .. "[" .. index .. "]")
      end
      return out
    end
    local labelbackgroundcolors = legend_label_array(
      opts.labelbackgroundcolors, "labelbackgroundcolors", util.check_color)
    local labelbackgroundalphas = legend_label_array(
      opts.labelbackgroundalphas, "labelbackgroundalphas", util.check_alpha)
    local labelbackgroundpads = legend_label_array(opts.labelbackgroundpads,
      "labelbackgroundpads", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local labelbackgroundcorners = legend_label_array(
      opts.labelbackgroundcorners, "labelbackgroundcorners",
      function(value, name) return util.check_number(value, name, 0) end)
    local labelbackgroundedgecolors = legend_label_array(
      opts.labelbackgroundedgecolors, "labelbackgroundedgecolors",
      util.check_color)
    local labelbackgroundedgewidths = legend_label_array(
      opts.labelbackgroundedgewidths, "labelbackgroundedgewidths",
      function(value, name) return util.check_number(value, name, 0) end)
    local labelbackgroundedgealphas = legend_label_array(
      opts.labelbackgroundedgealphas, "labelbackgroundedgealphas",
      util.check_alpha)
    local labelbackgroundlinestyles = legend_label_array(
      opts.labelbackgroundlinestyles, "labelbackgroundlinestyles",
      function(value, name)
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("legend " .. name .. " must be solid, dashed, or dotted")
        end
        return value
      end)
    local labelbackgroundlinejoins = legend_label_array(
      opts.labelbackgroundlinejoins, "labelbackgroundlinejoins",
      function(value, name)
        if value ~= "miter" and value ~= "round" and value ~= "bevel" then
          fail("legend " .. name .. " must be miter, round, or bevel")
        end
        return value
      end)
    local labelbackgroundlinecaps = legend_label_array(
      opts.labelbackgroundlinecaps, "labelbackgroundlinecaps",
      function(value, name)
        if value ~= "round" and value ~= "butt" and value ~= "square" then
          fail("legend " .. name .. " must be round, butt, or square")
        end
        return value
      end)
    local labelcolors = legend_label_array(opts.labelcolors,
      "labelcolors", util.check_color)
    local labelalphas = legend_label_array(opts.labelalphas,
      "labelalphas", util.check_alpha)
    local handlealphas = legend_label_array(opts.handlealphas,
      "handlealphas", util.check_alpha)
    local handleedgealphas = legend_label_array(opts.handleedgealphas,
      "handleedgealphas", util.check_alpha)
    local handleedgewidths = legend_label_array(opts.handleedgewidths,
      "handleedgewidths", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local handlecolors = legend_label_array(opts.handlecolors,
      "handlecolors", util.check_color)
    local handleedgecolors = legend_label_array(opts.handleedgecolors,
      "handleedgecolors", util.check_color)
    local handlemarkersizes = legend_label_array(opts.handlemarkersizes,
      "handlemarkersizes", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local handlelinewidths = legend_label_array(opts.handlelinewidths,
      "handlelinewidths", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local handlelinecaps = legend_label_array(opts.handlelinecaps,
      "handlelinecaps", function(value, name)
        if value ~= "round" and value ~= "butt" and value ~= "square" then
          fail(name .. " must be round, butt, or square")
        end
        return value
      end)
    local handlelinejoins = legend_label_array(opts.handlelinejoins,
      "handlelinejoins", function(value, name)
        if value ~= "miter" and value ~= "round" and value ~= "bevel" then
          fail(name .. " must be miter, round, or bevel")
        end
        return value
      end)
    local handleedgejoins = legend_label_array(opts.handleedgejoins,
      "handleedgejoins", function(value, name)
        if value ~= "miter" and value ~= "round" and value ~= "bevel" then
          fail(name .. " must be miter, round, or bevel")
        end
        return value
      end)
    local handleedgecaps = legend_label_array(opts.handleedgecaps,
      "handleedgecaps", function(value, name)
        if value ~= "round" and value ~= "butt" and value ~= "square" then
          fail(name .. " must be round, butt, or square")
        end
        return value
      end)
    local handleheights = legend_label_array(opts.handleheights,
      "handleheights", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local handlemarkers = legend_label_array(opts.handlemarkers,
      "handlemarkers", function(value, name)
        return checked_marker(value, "legend " .. name)
      end)
    local handlemarkerangles = legend_label_array(opts.handlemarkerangles,
      "handlemarkerangles", function(value, name)
        return util.check_number(value, name)
      end)
    local handlelinestyles = legend_label_array(opts.handlelinestyles,
      "handlelinestyles", function(value, name)
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("legend " .. name .. " must be solid, dashed, or dotted")
        end
        return value
      end)
    local handlemarkerfillalphas = legend_label_array(
      opts.handlemarkerfillalphas, "handlemarkerfillalphas", util.check_alpha)
    local handleedgelinestyles = legend_label_array(opts.handleedgelinestyles,
      "handleedgelinestyles", function(value, name)
        if value ~= "solid" and value ~= "dashed" and value ~= "dotted" then
          fail("legend " .. name .. " must be solid, dashed, or dotted")
        end
        return value
      end)
    local labelhalocolors = legend_label_array(opts.labelhalocolors,
      "labelhalocolors", util.check_color)
    local labelhalowidths = legend_label_array(opts.labelhalowidths,
      "labelhalowidths", function(value, name)
        return util.check_number(value, name, 0)
      end)
    local labelhalocolor = self._legend_opts.labelhalocolor
    if opts.labelhalocolor ~= nil then
      labelhalocolor = util.check_color(opts.labelhalocolor,
        "legend labelhalocolor")
    end
    local labelhalowidth = self._legend_opts.labelhalowidth or 2.5
    if opts.labelhalowidth ~= nil then
      labelhalowidth = util.check_number(opts.labelhalowidth,
        "legend labelhalowidth", 0)
    end
    local labelhaloalphas = legend_label_array(opts.labelhaloalphas,
      "labelhaloalphas", util.check_alpha)
    local titlehalocolor = self._legend_opts.titlehalocolor
    if opts.titlehalocolor ~= nil then
      titlehalocolor = util.check_color(opts.titlehalocolor,
        "legend titlehalocolor")
    end
    local titlehalowidth = self._legend_opts.titlehalowidth or 2.5
    if opts.titlehalowidth ~= nil then
      titlehalowidth = util.check_number(opts.titlehalowidth,
        "legend titlehalowidth", 0)
    end
    local titlehaloalpha = self._legend_opts.titlehaloalpha
    if opts.titlehaloalpha ~= nil then
      titlehaloalpha = util.check_alpha(opts.titlehaloalpha,
        "legend titlehaloalpha")
    end
    local haloalpha = self._legend_opts.haloalpha or 1
    if opts.haloalpha ~= nil then
      haloalpha = util.check_alpha(opts.haloalpha, "legend haloalpha")
    end
    local framelinewidth = self._legend_opts.framelinewidth or 1
    if opts.framelinewidth ~= nil then
      framelinewidth = util.check_number(opts.framelinewidth,
        "legend framelinewidth", 0)
    end
    local framelinestyle = self._legend_opts.framelinestyle or "solid"
    if opts.framelinestyle ~= nil then
      framelinestyle = opts.framelinestyle
      if framelinestyle ~= "solid" and framelinestyle ~= "dashed" and
          framelinestyle ~= "dotted" then
        fail("legend framelinestyle must be solid, dashed, or dotted")
      end
    end
    local framelinejoin = self._legend_opts.framelinejoin or "miter"
    if opts.framelinejoin ~= nil then
      framelinejoin = opts.framelinejoin
      if framelinejoin ~= "miter" and framelinejoin ~= "round" and
          framelinejoin ~= "bevel" then
        fail("legend framelinejoin must be miter, round, or bevel")
      end
    end
    local framelinecap = self._legend_opts.framelinecap or "butt"
    if opts.framelinecap ~= nil then
      framelinecap = opts.framelinecap
      if framelinecap ~= "round" and framelinecap ~= "butt" and
          framelinecap ~= "square" then
        fail("legend framelinecap must be round, butt, or square")
      end
    end
    local framecorner = self._legend_opts.framecorner or 3
    if opts.framecorner ~= nil then
      framecorner = util.check_number(opts.framecorner,
        "legend framecorner", 0)
    end
    local titlecolor = self._legend_opts.titlecolor or "#222222"
    if opts.titlecolor ~= nil then
      titlecolor = util.check_color(opts.titlecolor, "legend titlecolor")
    end
    local titlealpha = self._legend_opts.titlealpha or 1
    if opts.titlealpha ~= nil then
      titlealpha = util.check_alpha(opts.titlealpha, "legend titlealpha")
    end
    local title_fontsize = self._legend_opts.title_fontsize
    if opts.title_fontsize ~= nil then
      title_fontsize = util.check_number(opts.title_fontsize,
        "legend title_fontsize", 0.1)
    end
    local fontstyle = self._legend_opts.fontstyle or "normal"
    if opts.fontstyle ~= nil then
      if opts.fontstyle ~= "normal" and opts.fontstyle ~= "italic" then
        fail("legend fontstyle must be 'normal' or 'italic'")
      end
      fontstyle = opts.fontstyle
    end
    local fontweight = self._legend_opts.fontweight or "normal"
    if opts.fontweight ~= nil then
      if opts.fontweight ~= "normal" and opts.fontweight ~= "bold" then
        fail("legend fontweight must be 'normal' or 'bold'")
      end
      fontweight = opts.fontweight
    end
    local title_fontweight = self._legend_opts.title_fontweight or "bold"
    if opts.title_fontweight ~= nil then
      if opts.title_fontweight ~= "normal" and
          opts.title_fontweight ~= "bold" then
        fail("legend title_fontweight must be 'normal' or 'bold'")
      end
      title_fontweight = opts.title_fontweight
    end
    local title_fontstyle = self._legend_opts.title_fontstyle or "normal"
    if opts.title_fontstyle ~= nil then
      if opts.title_fontstyle ~= "normal" and
          opts.title_fontstyle ~= "italic" then
        fail("legend title_fontstyle must be 'normal' or 'italic'")
      end
      title_fontstyle = opts.title_fontstyle
    end
    local title_backgroundcolor
    if opts.title_backgroundcolor ~= nil then
      title_backgroundcolor = util.check_color(opts.title_backgroundcolor,
        "legend title_backgroundcolor")
    end
    local title_backgroundhatch = self._legend_opts.title_backgroundhatch
    if opts.title_backgroundhatch ~= nil then
      if type(opts.title_backgroundhatch) ~= "string" or
          not HATCH_TYPES[opts.title_backgroundhatch] then
        fail("legend title_backgroundhatch must be /, \\, |, -, +, x, ., or o")
      end
      title_backgroundhatch = opts.title_backgroundhatch
    end
    local title_backgroundalpha = self._legend_opts.title_backgroundalpha or
      0.9
    if opts.title_backgroundalpha ~= nil then
      title_backgroundalpha = util.check_alpha(opts.title_backgroundalpha,
        "legend title_backgroundalpha")
    end
    local title_backgroundpad = self._legend_opts.title_backgroundpad or 2
    if opts.title_backgroundpad ~= nil then
      title_backgroundpad = util.check_number(opts.title_backgroundpad,
        "legend title_backgroundpad", 0)
    end
    local title_backgroundcorner = self._legend_opts.title_backgroundcorner or 2
    if opts.title_backgroundcorner ~= nil then
      title_backgroundcorner = util.check_number(opts.title_backgroundcorner,
        "legend title_backgroundcorner", 0)
    end
    local title_backgroundedgecolor = self._legend_opts.title_backgroundedgecolor
    if opts.title_backgroundedgecolor ~= nil then
      title_backgroundedgecolor = util.check_color(
        opts.title_backgroundedgecolor, "legend title_backgroundedgecolor")
    end
    local title_backgroundedgewidth = self._legend_opts.title_backgroundedgewidth or 1
    if opts.title_backgroundedgewidth ~= nil then
      title_backgroundedgewidth = util.check_number(
        opts.title_backgroundedgewidth, "legend title_backgroundedgewidth", 0)
    end
    local title_backgroundedgealpha =
      self._legend_opts.title_backgroundedgealpha or 1
    if opts.title_backgroundedgealpha ~= nil then
      title_backgroundedgealpha = util.check_alpha(
        opts.title_backgroundedgealpha, "legend title_backgroundedgealpha")
    end
    local title_backgroundlinestyle =
      self._legend_opts.title_backgroundlinestyle or "solid"
    if opts.title_backgroundlinestyle ~= nil then
      title_backgroundlinestyle = opts.title_backgroundlinestyle
      if title_backgroundlinestyle ~= "solid" and
          title_backgroundlinestyle ~= "dashed" and
          title_backgroundlinestyle ~= "dotted" then
        fail("legend title_backgroundlinestyle must be solid, dashed, or dotted")
      end
    end
    local title_backgroundlinejoin =
      self._legend_opts.title_backgroundlinejoin or "miter"
    if opts.title_backgroundlinejoin ~= nil then
      title_backgroundlinejoin = opts.title_backgroundlinejoin
      if title_backgroundlinejoin ~= "miter" and
          title_backgroundlinejoin ~= "round" and
          title_backgroundlinejoin ~= "bevel" then
        fail("legend title_backgroundlinejoin must be miter, round, or bevel")
      end
    end
    local title_backgroundlinecap =
      self._legend_opts.title_backgroundlinecap or "butt"
    if opts.title_backgroundlinecap ~= nil then
      title_backgroundlinecap = opts.title_backgroundlinecap
      if title_backgroundlinecap ~= "round" and
          title_backgroundlinecap ~= "butt" and
          title_backgroundlinecap ~= "square" then
        fail("legend title_backgroundlinecap must be round, butt, or square")
      end
    end
    local title_align = self._legend_opts.title_align or "left"
    if opts.title_align ~= nil then
      if opts.title_align ~= "left" and opts.title_align ~= "center" and
          opts.title_align ~= "right" then
        fail("legend title_align must be left, center, or right")
      end
      title_align = opts.title_align
    end
    local markerfirst = self._legend_opts.markerfirst
    if markerfirst == nil then markerfirst = true end
    if opts.markerfirst ~= nil then
      util.check_boolean(opts.markerfirst, "legend markerfirst")
      markerfirst = opts.markerfirst
    end
    self._legend_opts = {
      loc = opts.loc or self._legend_opts.loc,
      frame = opts.frame == nil and self._legend_opts.frame or opts.frame,
      framealpha = framealpha,
      frameedgealpha = frameedgealpha,
      facecolor = facecolor,
      framehatch = framehatch,
      edgecolor = edgecolor,
      borderpad = borderpad,
      handlelength = handlelength,
      handleheight = handleheight,
      handlelinewidth = handlelinewidth,
      handlemarkersize = handlemarkersize,
      handlealpha = handlealpha,
      handleedgecolor = handleedgecolor,
      handleedgealpha = handleedgealpha,
      handleedgewidth = handleedgewidth,
      labelspacing = labelspacing,
      columnspacing = columnspacing,
      handletextpad = handletextpad,
      borderaxespad = borderaxespad,
      titlepad = titlepad,
      fontsize = fontsize,
      labelcolor = labelcolor,
      labelcolors = labelcolors,
      labelalpha = labelalpha,
      labelalphas = labelalphas,
      handlealphas = handlealphas,
      handlecolors = handlecolors,
      handleedgecolors = handleedgecolors,
      handlemarkersizes = handlemarkersizes,
      handlemarkers = handlemarkers,
      handlemarkerangles = handlemarkerangles,
      handlelinestyles = handlelinestyles,
      handlelinecap = handlelinecap,
      handlelinecaps = handlelinecaps,
      handlelinejoin = handlelinejoin,
      handlelinejoins = handlelinejoins,
      handleedgejoin = handleedgejoin,
      handleedgejoins = handleedgejoins,
      handleedgecap = handleedgecap,
      handleedgecaps = handleedgecaps,
      handlemarkerfillalphas = handlemarkerfillalphas,
      handleedgelinestyles = handleedgelinestyles,
      handlelinewidths = handlelinewidths,
      handleheights = handleheights,
      handleedgealphas = handleedgealphas,
      handleedgewidths = handleedgewidths,
      labelbackgroundcolor = labelbackgroundcolor,
      labelbackgroundhatch = labelbackgroundhatch,
      labelbackgroundalpha = labelbackgroundalpha,
      labelbackgroundpad = labelbackgroundpad,
      labelbackgroundcorner = labelbackgroundcorner,
      labelbackgroundedgecolor = labelbackgroundedgecolor,
      labelbackgroundedgewidth = labelbackgroundedgewidth,
      labelbackgroundcolors = labelbackgroundcolors,
      labelbackgroundalphas = labelbackgroundalphas,
      labelbackgroundpads = labelbackgroundpads,
      labelbackgroundcorners = labelbackgroundcorners,
      labelbackgroundedgecolors = labelbackgroundedgecolors,
      labelbackgroundedgewidths = labelbackgroundedgewidths,
      labelbackgroundedgealpha = labelbackgroundedgealpha,
      labelbackgroundedgealphas = labelbackgroundedgealphas,
      labelbackgroundlinestyle = labelbackgroundlinestyle,
      labelbackgroundlinestyles = labelbackgroundlinestyles,
      labelbackgroundlinejoin = labelbackgroundlinejoin,
      labelbackgroundlinejoins = labelbackgroundlinejoins,
      labelbackgroundlinecap = labelbackgroundlinecap,
      labelbackgroundlinecaps = labelbackgroundlinecaps,
      labelhalocolor = labelhalocolor,
      labelhalocolors = labelhalocolors,
      labelhalowidth = labelhalowidth,
      labelhalowidths = labelhalowidths,
      labelhaloalphas = labelhaloalphas,
      titlehalocolor = titlehalocolor,
      titlehalowidth = titlehalowidth,
      titlehaloalpha = titlehaloalpha,
      haloalpha = haloalpha,
      framelinewidth = framelinewidth,
      framelinestyle = framelinestyle,
      framelinejoin = framelinejoin,
      framelinecap = framelinecap,
      framecorner = framecorner,
      titlecolor = titlecolor,
      titlealpha = titlealpha,
      title_fontsize = title_fontsize,
      title_fontweight = title_fontweight,
      title_fontstyle = title_fontstyle,
      title_backgroundcolor = title_backgroundcolor,
      title_backgroundhatch = title_backgroundhatch,
      title_backgroundalpha = title_backgroundalpha,
      title_backgroundpad = title_backgroundpad,
      title_backgroundcorner = title_backgroundcorner,
      title_backgroundedgecolor = title_backgroundedgecolor,
      title_backgroundedgewidth = title_backgroundedgewidth,
      title_backgroundedgealpha = title_backgroundedgealpha,
      title_backgroundlinestyle = title_backgroundlinestyle,
      title_backgroundlinejoin = title_backgroundlinejoin,
      title_backgroundlinecap = title_backgroundlinecap,
      fontweight = fontweight,
      fontstyle = fontstyle,
      title_align = title_align,
      markerfirst = markerfirst,
      ncol = ncol,
      title = opts.title == nil and self._legend_opts.title or opts.title,
    }
  end
  self._legend_requested = true
  return self
end

function Figure:to_scene()
  return require("luaplotlib.scene").from_figure(self)
end

function Figure:to_svg()
  -- Required lazily so that the renderer can evolve without a require cycle.
  if self._polar ~= nil then
    return require("luaplotlib.polar").to_svg(self)
  end
  local render = require("luaplotlib.render")
  return render.to_svg(self)
end

function Figure:to_html(title)
  local svg = self:to_svg()
  local heading = title and util.escape_xml(tostring(title)) or "luaplotlib figure"
  return table.concat({
    "<!doctype html>",
    '<html lang="en"><head><meta charset="utf-8">',
    "<title>" .. heading .. "</title>",
    "<style>body{margin:0;padding:24px;background:#f5f5f5;font-family:Helvetica,Arial,sans-serif}figure{margin:0 auto;background:#fff;padding:12px;max-width:100%;box-shadow:0 1px 4px #0002}svg{max-width:100%;height:auto}</style>",
    "</head><body><figure>",
    svg,
    "</figure></body></html>",
  }, "\n") .. "\n"
end

function Figure:save_html(path, title)
  util.check_string(path, "save_html path", false)
  local contents = self:to_html(title)
  local handle, err = io.open(path, "wb")
  if handle == nil then
    fail("could not open " .. string.format("%q", path) .. ": " .. tostring(err))
  end
  local wrote, write_error = handle:write(contents)
  local closed, close_error = handle:close()
  if not wrote then fail("could not write HTML: " .. tostring(write_error)) end
  if not closed then fail("could not close HTML: " .. tostring(close_error)) end
  return path
end

function Figure:save_png(path)
  util.check_string(path, "save_png path", false)
  return require("luaplotlib.export").png(self:to_svg(), path)
end

function Figure:save_pdf(path)
  util.check_string(path, "save_pdf path", false)
  return require("luaplotlib.export").pdf(self:to_svg(), path)
end

function Figure:savefig(path)
  util.check_string(path, "savefig path", false)
  local lower = path:lower()
  if lower:sub(-4) == ".png" then return self:save_png(path) end
  if lower:sub(-4) == ".pdf" then return self:save_pdf(path) end
  if lower:sub(-4) ~= ".svg" then
    fail("savefig supports .svg, .png, and .pdf paths", 3)
  end
  local svg = self:to_svg()
  local handle, open_error = io.open(path, "wb")
  if not handle then
    fail("could not open " .. string.format("%q", path) .. " for writing: " ..
      tostring(open_error))
  end
  local wrote, write_error = handle:write(svg)
  if not wrote then
    handle:close()
    fail("could not write " .. string.format("%q", path) .. ": " ..
      tostring(write_error))
  end
  local closed, close_error = handle:close()
  if not closed then
    fail("could not close " .. string.format("%q", path) .. ": " ..
      tostring(close_error))
  end
  return path
end

return Figure
