#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *

  let devices = (
    ([NVIDIA Rubin], 19.2, true),
    ([AMD MI455X], 23.3, true),
    ([Google TPU 8i], 8.601, true),
    ([Atlas 350], 1.4, false),
  )
  for (i, (label, bw, fits)) in devices.enumerate() {
    let y = -0.72 * i
    let ms = 140 / bw
    let end = ms / 10
    content((-0.2, y), anchor: "east", t(label, size: 15pt))
    rect(
      (0, y - 0.19),
      (end, y + 0.19),
      stroke: (
        paint: if fits { p.blue } else { p.overlay1 },
        dash: if fits { "solid" } else { "dashed" },
      ),
      fill: if fits { p.blue.transparentize(65%) } else { none },
    )
    content((end + 0.15, y), anchor: "west", t(
      [$#(calc.round(ms, digits: 2))$],
      size: 15pt,
    ))
  }
  let axis = -2.61
  line((0, axis), (10, axis), stroke: 0.7pt + p.overlay0)
  for value in (0, 25, 50, 75, 100) {
    let x = value / 10
    line((x, axis), (x, axis - 0.10), stroke: 0.7pt + p.overlay0)
    content((x, axis - 0.33), t([$#value$], size: 15pt))
  }
  content((10.42, axis - 0.33), t([ms], size: 13pt), anchor: "west")
})
