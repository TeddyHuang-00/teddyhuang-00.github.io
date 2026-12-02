#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  let x0 = 0
  let gw = 10.0
  let gh = 6.0
  let px(tp) = x0 + tp / 4400 * gw
  let py(c) = c / 30 * gh
  line(
    (x0, 0),
    (x0 + gw + 0.3, 0),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  line(
    (x0, 0),
    (x0, gh + 0.4),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  content((x0 - 0.2, gh + 0.55), anchor: "south-west", t(
    tr[每百万词元成本（美元）][\$ per million tokens],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((x0 + gw / 2, -0.85), anchor: "north", t(
    tr[整组输出吞吐（token/s）][Group output throughput (token/s)],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // the hyperbola, then the four table points
  let curve = range(0, 41).map(i => {
    let tp = 480 + i * (4300 - 480) / 40
    (px(tp), py(49.28 * 1000000 / (3600 * tp)))
  })
  line(..curve, stroke: (paint: palette.blue, thickness: 2.4pt))
  for (tp, c) in ((500, 27.38), (1000, 13.69), (2000, 6.84), (4000, 3.42)) {
    circle((px(tp), py(c)), radius: 0.12, fill: palette.blue, stroke: none)
    content((px(tp) + 0.2, py(c) + 0.15), anchor: "south-west", t(
      str(c),
      size: fs.note,
    ))
    line((px(tp), 0), (px(tp), -0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.4pt,
    ))
    content((px(tp), -0.25), anchor: "north", t(
      str(tp),
      size: fs.tick,
      fill: palette.subtext0,
    ))
  }
  content((px(2600), py(16)), anchor: "west", t(
    tr[吞吐翻倍，\ 成本减半][Double the throughput,\ halve the cost],
    size: fs.note,
    fill: palette.blue,
  ))
})
