#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let cw = 0.45 // element cell width
  let gap = 0.12 // gap between groups

  content(
    (0, 1.5),
    anchor: "west",
    text(size: 15pt)[Finer scales buy accuracy; metadata grows by 16 bits per group.],
  )
  content((-0.4, 0.95), anchor: "east", text(size: 14pt, fill: palette.overlay0)[granularity])
  content((6.9, 0.95), anchor: "west", text(size: 14pt, fill: palette.overlay0)[bits / param])

  // n cells split into g groups of n/g, plus one scale marker per group
  let row(y, name, groups, per, bits) = {
    content((-0.4, y), anchor: "east", text(size: 15pt, name))
    let x = 0
    for gi in range(groups) {
      for k in range(per) {
        rect(
          (x + k * cw, y - 0.35),
          (x + (k + 1) * cw - 0.05, y + 0.35),
          fill: palette.blue.transparentize(72%),
          stroke: (paint: palette.blue, thickness: 1.1pt),
        )
      }
      let cx = x + per * cw / 2
      line((cx, y - 0.35), (cx, y - 0.62), stroke: (paint: palette.peach, thickness: 1pt))
      rect((cx - 0.11, y - 0.84), (cx + 0.11, y - 0.62), fill: palette.peach.transparentize(40%), stroke: (paint: palette.peach, thickness: 1pt))
      x += per * cw + gap
    }
    content((6.9, y), anchor: "west", text(size: 15pt, bits))
  }

  row(0, [per-tensor], 1, 12, [4.125])
  row(-2.2, [per-channel], 3, 4, [4.25])
  row(-4.4, [per-group, 128], 4, 3, [4.5])
  row(-6.6, [per-group 32, NVFP4], 6, 2, [4.5])

  // level-2 scale for NVFP4
  line((0, -7.55), (5.88, -7.55), stroke: (paint: palette.red, thickness: 1.2pt))
  line((0, -7.55), (0, -7.35), stroke: (paint: palette.red, thickness: 1.2pt))
  line((5.88, -7.55), (5.88, -7.35), stroke: (paint: palette.red, thickness: 1.2pt))
  content((6.9, -7.55), anchor: "west", text(size: 14pt, fill: palette.red)[second-level FP32 scale])

  // legend
  rect((0, -8.65), (0.3, -8.35), fill: palette.blue.transparentize(72%), stroke: (paint: palette.blue, thickness: 1.1pt))
  content((0.45, -8.5), anchor: "west", text(size: 14pt)[4-bit element])
  rect((2.75, -8.6), (2.97, -8.38), fill: palette.peach.transparentize(40%), stroke: (paint: palette.peach, thickness: 1pt))
  content((3.12, -8.5), anchor: "west", text(size: 14pt)[E4M3 scale])
})
