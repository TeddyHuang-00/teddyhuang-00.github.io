#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// An 800G DR8 link, two mirror-image halves. Electrical lanes leave the switch
// chip, a pluggable module converts them to light (DSP + laser/modulator),
// fiber carries it, the far module converts back (detector + DSP). Power and
// added latency sit in the two modules; the fiber itself adds almost nothing.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let h = 2.2
  let box(x, w, col, body, fill: 82%) = {
    rect((x, -h / 2), (x + w, h / 2), radius: 0.1, fill: col.transparentize(fill), stroke: (paint: col, thickness: 2pt))
    content((x + w / 2, 0), t(body, size: 14pt))
  }

  // left chip, left module
  box(0, 2.2, palette.blue, [交换\ 芯片])
  // electrical lanes
  for k in range(4) {
    let y = -0.6 + k * 0.4
    line((2.25, y), (3.35, y), stroke: (paint: palette.blue, thickness: 1.4pt))
  }
  content((2.8, h / 2 + 0.1), anchor: "south", t([电], size: 12pt, fill: palette.blue))

  // module = DSP + optics
  let m1 = 3.4
  rect((m1 - 0.15, -h / 2 - 0.35), (m1 + 4.35, h / 2 + 0.35), radius: 0.14, fill: none, stroke: (paint: palette.peach, thickness: 1.6pt, dash: "dashed"))
  box(m1, 1.9, palette.peach, [DSP], fill: 60%)
  box(m1 + 2.15, 2.0, palette.peach, [激光\ 调制])
  content((m1 + 2.1, -h / 2 - 0.45), anchor: "north", t([光模块 约 16 W], size: 13pt, fill: palette.peach.darken(15%)))

  // fiber
  let f0 = m1 + 4.35
  let f1 = f0 + 4.4
  for k in range(3) {
    let y = -0.35 + k * 0.35
    line((f0 + 0.1, y), (f1 - 0.1, y), stroke: (paint: palette.sapphire, thickness: 2pt))
  }
  content(((f0 + f1) / 2, 0.75), anchor: "south", t([光纤 500 m], size: 14pt, fill: palette.sapphire))
  content(((f0 + f1) / 2, -0.7), anchor: "north", t([每米约 5 ns，\ 几乎不耗电], size: 12pt, fill: palette.subtext0))

  // right module, mirrored
  let m2 = f1 + 0.15
  rect((m2 - 0.15, -h / 2 - 0.35), (m2 + 4.35, h / 2 + 0.35), radius: 0.14, fill: none, stroke: (paint: palette.peach, thickness: 1.6pt, dash: "dashed"))
  box(m2, 2.0, palette.peach, [光电\ 探测])
  box(m2 + 2.25, 1.9, palette.peach, [DSP], fill: 60%)
  content((m2 + 2.1, -h / 2 - 0.45), anchor: "north", t([光模块 约 16 W], size: 13pt, fill: palette.peach.darken(15%)))

  let c2 = m2 + 4.35
  for k in range(4) {
    let y = -0.6 + k * 0.4
    line((c2 - 0.05, y), (c2 + 1.05, y), stroke: (paint: palette.blue, thickness: 1.4pt))
  }
  content((c2 + 0.5, h / 2 + 0.1), anchor: "south", t([电], size: 12pt, fill: palette.blue))
  box(c2 + 1.1, 2.2, palette.blue, [交换\ 芯片])

  // headline numbers
  content(((f0 + f1) / 2, h / 2 + 1.5), anchor: "south", t([800G DR8：8 路 100G，每传 1 bit 约 20 pJ], size: 14pt))
})
