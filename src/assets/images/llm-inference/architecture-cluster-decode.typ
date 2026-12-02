#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let (w, h) = (11.3, 5.9)
  let sx(n) = n * w / 375
  let sy(n) = n * h / 30
  for x in range(0, 351, step: 50) {
    line(
      (sx(x), 0),
      (sx(x), h),
      stroke: 0.65pt + p.overlay0.transparentize(32%),
    )
    content((sx(x), -0.32), t([$#x$], size: 14pt))
  }
  for y in range(0, 31, step: 5) {
    line(
      (0, sy(y)),
      (w, sy(y)),
      stroke: 0.65pt + p.overlay0.transparentize(32%),
    )
    content((-0.22, sy(y)), t([$#y$], size: 14pt), anchor: "east")
  }
  line((0, h), (0, 0), (w, 0), stroke: 1.15pt + p.text)
  let model = (
    (
      [SM100],
      rgb("#76b900"),
      (
        (108, 27.6),
        (187, 23.8),
        (282, 18.0),
        (327, 10.4),
        (339, 5.4),
        (352, 2.8),
      ),
    ),
    (
      [Ascend 950DT],
      rgb("#ce2660"),
      (
        (39, 9.95),
        (71, 9.14),
        (131, 8.38),
        (213, 6.78),
        (295, 4.73),
        (332, 2.65),
      ),
    ),
  )
  let keys = model.map(x => x.first())
  let legend = legend-xs(keys, size: 14pt, swatch: 0.56, gap: 0.55, start: 4.7)
  for (i, (name, color, series)) in model.enumerate() {
    let coords = series.map(((x, y)) => (sx(x), sy(y)))
    line(..coords, stroke: 2.0pt + color)
    for point in coords {
      circle(point, radius: 0.06, fill: color, stroke: none)
    }
    let x = legend.at(i)
    line((x, 5.62), (x + 0.43, 5.62), stroke: 2pt + color)
    content((x + 0.56, 5.62), t(name, size: 14pt), anchor: "west")
  }
  // The 32-requests-per-rank points quoted in the text.
  for ((x, y), color, dy) in (
    ((327, 10.4), rgb("#76b900"), 0.3),
    ((213, 6.78), rgb("#ce2660"), -0.6),
  ) {
    circle((sx(x), sy(y)), radius: 0.17, fill: none, stroke: 1.6pt + color)
    content(
      (sx(x) - 0.3, sy(y) + dy),
      t([#x · #{ y }k], size: 13pt, fill: color),
      anchor: "east",
    )
  }
  content((w / 2, -0.95), t(
    tr[单用户输出速度 · 词元/秒][Per-user speed · tokens/s],
    size: 16pt,
  ))
  content(
    (0, 6.46),
    t(
      tr[每卡输出吞吐 · 千词元/秒][Output per accelerator · 1,000 tokens/s],
      size: 15pt,
    ),
    anchor: "west",
  )
})
