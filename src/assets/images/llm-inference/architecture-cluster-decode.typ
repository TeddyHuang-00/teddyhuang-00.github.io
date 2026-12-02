#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// DeepInfer's published decode curves for DeepSeek-V4.1-Flash, read off the
// plot: per-user speed (tokens/s) against output per accelerator (1,000
// tokens/s). 131,072-token context, 3 draft tokens, 75% acceptance.
// Circles: 32 requests per parallel replica, the points quoted in the text.
#context cetz.canvas({
  import cetz.draw: *

  let x1 = 11.0
  let ylabel = tr[每卡合计出字（千词元/秒）][Per-card output (1,000 tokens/s)]
  // tall enough for the rotated axis label
  let yh = calc.max(6.4, tw(ylabel, size: fs.note) - 0.4)
  let xmax = 375.0
  let ymax = 30.0
  let px(v) = v / xmax * x1
  let py(v) = v / ymax * yh
  let axis = (paint: palette.subtext0, thickness: 1.8pt)

  line((0, 0), (x1 + 0.3, 0), mark: (end: "stealth"), stroke: axis)
  line((0, 0), (0, yh + 0.4), mark: (end: "stealth"), stroke: axis)
  content((x1 / 2, -0.95), anchor: "north", t(
    tr[单用户出字速度（词元/秒）][Per-user speed (tokens/s)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((-1.2, yh / 2), anchor: "south", angle: 90deg, t(
    ylabel,
    size: fs.note,
    fill: palette.subtext0,
  ))
  for v in range(0, 351, step: 50) {
    line((px(v), 0), (px(v), -0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.6pt,
    ))
    content((px(v), -0.25), anchor: "north", t(
      str(v),
      size: fs.tick,
      fill: palette.subtext0,
    ))
  }
  for v in range(0, 31, step: 10) {
    line((0, py(v)), (-0.15, py(v)), stroke: (
      paint: palette.subtext0,
      thickness: 1.6pt,
    ))
    content((-0.25, py(v)), anchor: "east", t(
      str(v),
      size: fs.tick,
      fill: palette.subtext0,
    ))
    if v > 0 {
      line((0, py(v)), (x1, py(v)), stroke: (
        paint: palette.surface1,
        thickness: 0.8pt,
      ))
    }
  }

  let series = (
    (
      [SM100],
      palette.blue,
      (
        (108, 27.6),
        (187, 23.8),
        (282, 18.0),
        (327, 10.4),
        (339, 5.4),
        (352, 2.8),
      ),
      (327, 10.4),
    ),
    (
      [Ascend 950DT],
      palette.peach,
      (
        (39, 9.95),
        (71, 9.14),
        (131, 8.38),
        (213, 6.78),
        (295, 4.73),
        (332, 2.65),
      ),
      (213, 6.78),
    ),
  )
  for (name, col, pts, mark) in series {
    let coords = pts.map(((x, y)) => (px(x), py(y)))
    line(..coords, stroke: (
      paint: col,
      thickness: 3pt,
      join: "round",
      cap: "round",
    ))
    for c in coords { circle(c, radius: 0.08, fill: col, stroke: none) }
    // series name above its first point
    content(
      (coords.first().at(0), coords.first().at(1) + 0.3),
      anchor: "south-west",
      t(
        name,
        size: fs.note,
        fill: col,
        weight: "bold",
      ),
    )
    // the quoted operating point
    let (mx, my) = mark
    circle((px(mx), py(my)), radius: 0.2, fill: none, stroke: (
      paint: palette.red,
      thickness: 1.8pt,
    ))
    content((px(mx) - 0.35, py(my) - 0.1), anchor: "north-east", t(
      [#mx · #str(my)k],
      size: fs.tick,
      fill: col,
    ))
  }
})
