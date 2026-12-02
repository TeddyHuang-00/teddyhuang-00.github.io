#import "common.typ": *
#import "hardware-bars.typ": (
  bar-h, bar-w, bar-width, fig-w, fixed, fmt, group-gap, label-gap, plot-bar,
)
#show: typst-image
#show: fig
// Match hardware-grid's 640pt content width so all three figures scale alike.
#set page(width: fig-w + 20pt)
#let p = get-theme-palette()

// Time for each card to read its own full HBM once: capacity / bandwidth.
// In small-batch decode a full card sweeps most of its memory every step,
// so this is a rough floor on the time per step.
#context cetz.canvas({
  import cetz.draw: *
  let devices = (
    ([NVIDIA Rubin], 288, 19.2, rgb("#76b900")),
    ([AMD MI455X], 432, 23.3, rgb("#ed402d")),
    ([Google TPU 8i], 288, 8.601, rgb("#4285f4")),
    ([Huawei Atlas 350], 112, 1.4, rgb("#cb1755")),
  )
  let max-ms = 100
  // The axis runs out to 110 ms (ticks still stop at 100) so the longest bar
  // and its value keep clear space instead of crowding the axis end.
  let axis-max = 110
  let label-w = calc.max(
    ..devices.map(d => tw(d.first(), size: fs.label)),
    ..devices.map(d => tw([#d.at(1) GB · #fmt(d.at(2)) TB/s], size: fs.note)),
  )
  let left = -(label-w + label-gap.cm())
  let row = (bar-h + group-gap).cm()
  for (i, (name, cap, bw, color)) in devices.enumerate() {
    let y = -row * i
    let ms = cap / bw
    content((left, y + 0.225), anchor: "west", t(name, size: fs.label))
    content(
      (left, y - 0.225),
      anchor: "west",
      t([#cap GB · #fmt(bw) TB/s], size: fs.note, fill: p.subtext0),
    )
    let end = bar-width(ms, max-ms)
    content((0, y), anchor: "west", plot-bar(end, color))
    content(
      (end.cm() + 0.19, y),
      anchor: "west",
      t([#fixed(ms, 1) ms], size: fs.label),
    )
  }
  let axis = -row * 3 - 0.9
  let span = bar-w.cm() * axis-max / max-ms
  line((0, axis), (span, axis), stroke: 0.7pt + p.overlay0)
  for value in (0, 20, 40, 60, 80, 100) {
    let x = value / axis-max * span
    line((x, axis), (x, axis - 0.10), stroke: 0.7pt + p.overlay0)
    content((x, axis - 0.36), t([#value], size: fs.tick, fill: p.subtext0))
  }
  content(
    (span / 2, axis - 0.95),
    t(
      tr[读完整张卡的显存一遍 · 毫秒][One full read of the card’s memory · ms],
      size: fs.tick,
      fill: p.subtext0,
    ),
  )
})
