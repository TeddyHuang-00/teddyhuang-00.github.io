#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let titles = (
    tr[各层独立][Independent layers],
    tr[循环共享][Recurrent sharing],
  )
  let w = calc.max(5.45, ..titles.map(n => tw(n, size: 17pt) + 0.7))
  let centers = (w / 2, w * 1.5 + 1.05)
  let paint = (p.blue, p.mauve, p.peach, p.green)
  let node(x, y, name, tint) = {
    rect(
      (x - 0.70, y - 0.38),
      (x + 0.70, y + 0.38),
      radius: 0.12cm,
      stroke: 1.2pt + tint,
      fill: tint.transparentize(84%),
    )
    content((x, y), t(name, size: 19pt))
  }
  let down(x, y1, y2) = line(
    (x, y1),
    (x, y2),
    stroke: 1.25pt + p.overlay1,
    mark: (end: "stealth"),
  )
  for (i, x) in centers.enumerate() {
    content((x, 0.90), t(titles.at(i), size: 17pt))
  }
  let x = centers.first()
  for (i, name) in ([$A$], [$B$], [$C$], [$D$]).enumerate() {
    let y = -1.43 * i
    node(x, y, name, paint.at(i))
    if i < 3 { down(x, y - 0.45, y - 1.00) }
  }
  let x = centers.last()
  node(x, 0, [$A$], p.blue)
  node(x, -2.15, [$B$], p.mauve)
  node(x, -4.29, [$D$], p.green)
  down(x, -0.43, -1.71)
  down(x, -2.56, -3.87)
  line(
    (x, -3.00),
    (x + 1.62, -3.00),
    (x + 1.62, -1.23),
    (x, -1.23),
    stroke: 1.45pt + p.mauve,
    mark: (end: "stealth"),
  )
  circle((x, -3.00), radius: 0.05, fill: p.mauve, stroke: none)
  content(
    (x + 1.66, -2.12),
    t([$times 2$], size: 16pt, fill: p.mauve),
    anchor: "west",
  )
  content((centers.first(), -4.99), t(
    tr[存 $4$ 套，算 $4$ 次][4 sets · 4 passes],
    size: 14pt,
  ))
  content((centers.last(), -4.99), t(
    tr[存 $3$ 套，算 $4$ 次][3 sets · 4 passes],
    size: 14pt,
  ))
})
