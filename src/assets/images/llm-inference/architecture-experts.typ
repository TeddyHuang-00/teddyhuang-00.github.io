#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let models = (
    ([Mixtral 8×7B], 13, 47),
    ([DeepSeek-V3], 37, 671),
    ([DeepSeek-V4-Pro], 49, 1600),
    ([LongCat-Flash], 27, 560),
    ([Kimi K3], 104.2, 2780),
  )
  content((0, 0.55), anchor: "west", t(
    tr[激活占比][Active share],
    size: fs.note,
  ))
  for (i, (label, active, total)) in models.enumerate() {
    let y = -0.83 * i
    let fraction = active / total
    content((-0.2, y), anchor: "east", t(label, size: fs.label))
    rect(
      (0, y - 0.18),
      (4.5, y + 0.18),
      stroke: 0.8pt + p.overlay0,
      fill: p.overlay0.transparentize(92%),
    )
    rect((0, y - 0.18), (4.5 * fraction, y + 0.18), stroke: none, fill: p.blue)
    content((4.7, y), anchor: "west", t(
      [#active/#total B],
      size: fs.note,
    ))
  }
})
