#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let label(body, size: fs.note) = t(body, size: size)
#let tensor(by-feature) = context cetz.canvas({
  import cetz.draw: *
  let n = 3
  let edge = 0.64
  let coord(d, b, s) = (
    edge * calc.cos(30deg) * (d - b),
    edge * (s + calc.sin(30deg) * (d + b)),
  )
  let sides = (
    p.mauve.transparentize(70%),
    p.mauve.transparentize(54%),
    p.mauve.transparentize(82%),
  )
  let face(vertices, lit, side) = line(
    ..vertices.map(a => coord(..a)),
    close: true,
    stroke: 0.85pt + if lit { p.mauve } else { p.overlay0.transparentize(22%) },
    fill: if lit { sides.at(side) } else { p.overlay0.transparentize(94%) },
  )
  for i in range(n) {
    for j in range(n) {
      face(
        ((0, i, j), (0, i + 1, j), (0, i + 1, j + 1), (0, i, j + 1)),
        by-feature or (i == 0 and j == n - 1),
        0,
      )
      face(
        ((i, 0, j), (i + 1, 0, j), (i + 1, 0, j + 1), (i, 0, j + 1)),
        if by-feature { i == 0 } else { j == n - 1 },
        1,
      )
      face(
        ((i, j, n), (i + 1, j, n), (i + 1, j + 1, n), (i, j + 1, n)),
        if by-feature { i == 0 } else { j == 0 },
        2,
      )
    }
  }
  content((-1.12, 0.25), label([$B$], size: fs.note))
  content((1.12, 0.25), label([$D$], size: fs.note))
  content((1.95, 1.92), label([$T$], size: fs.note))
})

#let norm-panel(name, data, formula) = stack(
  dir: ttb,
  align(center + horizon, box(height: 21pt, label(name, size: fs.label))),
  v(3pt),
  align(center, data),
  v(4pt),
  align(center + horizon, box(height: 33pt, label(formula, size: fs.label))),
)
#grid(
  columns: (auto,) * 3,
  gutter: 9pt,
  align: center + top,
  norm-panel(
    tr[批归一化][BatchNorm],
    tensor(true),
    [$(x - mu_(B,T)) / sqrt(sigma_(B,T)^2 + epsilon)$],
  ),
  norm-panel(
    tr[层归一化][LayerNorm],
    tensor(false),
    [$(x - mu_D) / sqrt(sigma_D^2 + epsilon)$],
  ),
  norm-panel(
    [RMSNorm],
    tensor(false),
    [$x / sqrt(sigma_D^2 |_(mu_D = 0) + epsilon)$],
  ),
)
#v(13pt)

#let plot(points, reference, limits, ticks) = context cetz.canvas({
  import cetz.draw: *
  let at(v) = (v - limits.first()) / (limits.last() - limits.first()) * 3.1
  line((0, 0), (3.1, 0), stroke: 0.8pt + p.overlay0)
  for (v, tick) in ticks {
    line((at(v), -0.06), (at(v), 0.06), stroke: 0.7pt + p.overlay0)
    content((at(v), -0.23), label(tick, size: fs.tick))
  }
  line((at(reference), -0.05), (at(reference), 0.27), stroke: (
    paint: p.mauve,
    dash: "dotted",
  ))
  for (v, color) in points.zip((p.blue, p.peach)) {
    circle((at(v), 0), radius: 0.067, fill: color, stroke: none)
  }
})
#let input-ticks = ((0, [0]), (2, [2]), (4, [4]), (6, [6]))
#let output-ticks = ((-1, [−1]), (0, [0]), (1, [1]))
#let inputs = ((1, 3), (2, 6), (3, 5))
#let input-row = inputs.map(a => plot(
  a,
  (a.first() + a.last()) / 2,
  (-0.2, 6.2),
  input-ticks,
))
#let layer-row = inputs.map(_ => plot((-1, 1), 0, (-1.25, 1.50), output-ticks))
#let rms-row = inputs.map(a => {
  let rms = calc.sqrt((a.first() * a.first() + a.last() * a.last()) / 2)
  plot(a.map(v => v / rms), 0, (-1.25, 1.50), output-ticks)
})
#grid(
  columns: (auto,) * 4,
  column-gutter: 8pt,
  row-gutter: 8pt,
  align: center + horizon,
  label(tr[输入][Input]),
  label([$x = (1, 3)$]),
  label([$2x = (2, 6)$]),
  label([$x + 2 = (3, 5)$]),
  [], ..input-row,
  label([LayerNorm]), ..layer-row,
  label([RMSNorm]), ..rms-row,
)
