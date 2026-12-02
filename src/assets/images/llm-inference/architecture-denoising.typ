#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let fields = (0, 1, 2).map(step => context cetz.canvas({
  import cetz.draw: *
  let n = 10
  let strength = (1, 0.52, 0.16).at(step)
  for row in range(n) {
    for col in range(n) {
      let edge = (
        row in (2, 7) and col >= 2 and col <= 7
          or col in (2, 7) and row >= 2 and row <= 7
      )
      let center = (row, col) in ((4, 4), (5, 4), (5, 5))
      let ink = if edge or center { 0.84 } else { 0.10 }
      let random = (
        calc.rem(
          row * 23 + col * 19 + row * col * 13 + (row + col) * (row + col) * 7,
          101,
        )
          / 100
      )
      let level = (ink * (1 - strength) + random * strength) * 100%
      let (x, y) = (col * 0.24, (n - row - 1) * 0.24)
      rect(
        (x, y),
        (x + 0.24, y + 0.24),
        fill: color.mix(
          (p.peach, level),
          (p.background, 100% - level),
          space: rgb,
        ),
        stroke: none,
      )
    }
  }
  rect((0, 0), (n * 0.24, n * 0.24), stroke: 0.7pt + p.overlay0)
}))

#let stamp = context cetz.canvas({
  import cetz.draw: *
  rect((0, 0), (2.4, 2.4), stroke: 0.7pt + p.overlay0)
  rect((0.56, 0.56), (1.84, 1.84), radius: 0.05cm, stroke: 2pt + p.peach)
  line((1.01, 1.23), (1.14, 1.06), (1.43, 1.39), stroke: 2pt + p.peach)
})

#grid(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  gutter: 4pt,
  align: center + horizon,
  t(tr[噪声][Noise], size: fs.label),
  [],
  t(tr[去噪中][Denoising], size: fs.label),
  [],
  t(tr[潜在表示][Latent], size: fs.label),
  [],
  t(tr[像素][Pixels], size: fs.label),

  fields.at(0), t[→], fields.at(1), t[…], fields.at(2), t[→], stamp,
)
