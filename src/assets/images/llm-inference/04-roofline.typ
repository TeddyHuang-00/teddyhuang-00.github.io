#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let px(i) = 2.2 * (calc.log(i, base: 10) + 1)
  let py(p) = 1.9 * calc.log(p, base: 10)

  // axes
  line((0, 0), (12.6, 0), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 2pt))
  line((0, 0), (0, 7.0), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 2pt))

  content((5.8, -1.9), anchor: "north", text(size: 17pt, fill: palette.subtext0, [FLOP / Byte]))
  content((-0.7, 3.2), anchor: "center", angle: 90deg, text(size: 17pt, fill: palette.subtext0, [TFLOPS]))

  // roofline: slope up to the ridge, then flat
  let rx = px(295)
  let ry = py(989)
  line((px(0.2985), 0), (rx, ry), stroke: (paint: palette.blue, thickness: 2.8pt))
  line((rx, ry), (12.6, ry), stroke: (paint: palette.blue, thickness: 2.8pt))

  // which side of the ridge you are on
  content((4.7, 0.7), anchor: "center", text(size: 17pt, fill: palette.blue, [memory bound]))
  content((10.6, 3.4), anchor: "center", text(size: 17pt, fill: palette.blue, [compute bound]))
  content((rx + 0.3, ry + 0.2), anchor: "south-west", text(size: 17pt, fill: palette.blue, [989 TFLOPS]))

  // decode sits at the foot of the slope
  let dx = px(1)
  let dy = py(3.35)
  circle((dx, dy), radius: 0.17cm, fill: palette.red, stroke: none)
  line((dx, 0), (dx, -0.12), stroke: (paint: palette.subtext0, thickness: 2pt))
  content((dx, -0.22), anchor: "north", text(size: 16pt, fill: palette.red, [1]))
  content((dx + 0.3, dy + 0.1), anchor: "south-west", text(size: 16pt, fill: palette.red, [decode]))

  // ridge marker
  line((rx, 0), (rx, -0.12), stroke: (paint: palette.subtext0, thickness: 2pt))
  content((rx, -0.22), anchor: "north", text(size: 16pt, fill: palette.blue, [295]))
})
