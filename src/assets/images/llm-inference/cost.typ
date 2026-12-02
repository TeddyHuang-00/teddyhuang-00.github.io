#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Left: one hour of an 8×H100 group, $49.28 rent + $1.18 electricity.
// Right: $ per million output tokens against group throughput, using the
// four rows of the table in the text (500/1000/2000/4000 tok/s).
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  // ---------- left: the hourly bill ----------
  let bx = 0
  let bw = 1.6
  let bh = 6.0
  let total = 50.46
  let hr = 49.28 / total * bh
  let he = 1.18 / total * bh
  content((bx, bh + 0.55), anchor: "south-west", t(
    tr[8 卡一组\ 每小时 50.46 美元][8 GPUs:\ \$50.46 per hour],
    size: 14pt,
  ))
  rect(
    (bx, 0),
    (bx + bw, hr),
    fill: palette.blue.transparentize(30%),
    stroke: none,
  )
  rect(
    (bx, hr),
    (bx + bw, hr + calc.max(he, 0.1)),
    fill: palette.red,
    stroke: none,
  )
  content((bx + bw + 0.3, hr / 2), anchor: "west", t(
    tr[GPU 租金\ 49.28 美元\ 97.7%][GPU rent\ \$49.28\ 97.7%],
    size: 13pt,
    fill: palette.blue,
  ))
  line((bx + bw + 0.05, hr + 0.07), (bx + bw + 0.3, hr - 0.45), stroke: (
    paint: palette.red,
    thickness: 1.2pt,
  ))
  content((bx + bw + 0.35, hr - 0.45), anchor: "west", t(
    tr[电费 1.18 美元，2.3%][Power \$1.18, 2.3%],
    size: 13pt,
    fill: palette.red,
  ))

  // ---------- right: cost against throughput ----------
  // the chart starts after the bill's widest label
  let bill-labels = (
    (tr[8 卡一组\ 每小时 50.46 美元][8 GPUs:\ \$50.46 per hour], 14pt, 0),
    (
      tr[GPU 租金\ 49.28 美元\ 97.7%][GPU rent\ \$49.28\ 97.7%],
      13pt,
      bx + bw + 0.3,
    ),
    (tr[电费 1.18 美元，2.3%][Power \$1.18, 2.3%], 13pt, bx + bw + 0.35),
  )
  let x0 = (
    calc.max(..bill-labels.map(((b, sz, x)) => x + tw(b, size: sz))) + 2.2
  )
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
    size: 13pt,
    fill: palette.subtext0,
  ))
  content((x0 + gw / 2, -0.85), anchor: "north", t(
    tr[整组输出吞吐（token/s）][Group output throughput (token/s)],
    size: 13pt,
    fill: palette.subtext0,
  ))

  // the hyperbola, then the four table points
  let curve = range(0, 41).map(i => {
    let tp = 480 + i * (4300 - 480) / 40
    (px(tp), py(14000 / tp))
  })
  line(..curve, stroke: (paint: palette.blue, thickness: 2.4pt))
  for (tp, c) in ((500, 28.0), (1000, 14.0), (2000, 7.0), (4000, 3.5)) {
    circle((px(tp), py(c)), radius: 0.12, fill: palette.blue, stroke: none)
    content((px(tp) + 0.2, py(c) + 0.15), anchor: "south-west", t(
      str(c),
      size: 13pt,
    ))
    line((px(tp), 0), (px(tp), -0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.4pt,
    ))
    content((px(tp), -0.25), anchor: "north", t(
      str(tp),
      size: 12pt,
      fill: palette.subtext0,
    ))
  }
  content((px(2600), py(16)), anchor: "west", t(
    tr[吞吐翻倍，\ 成本减半][Double the throughput,\ halve the cost],
    size: 13pt,
    fill: palette.blue,
  ))
})
