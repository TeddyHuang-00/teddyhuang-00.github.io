#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

// One model, four ways to cut it. The block is a stack of four layer bands;
// each colour is one split.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let x0 = 6.0
  let y0 = 2.4
  let s = 9.0
  let band = s / 4

  // the stack of layers
  for k in range(4) {
    rect(
      (x0, y0 + k * band),
      (x0 + s, y0 + (k + 1) * band),
      fill: if calc.odd(k) { palette.surface1.transparentize(30%) } else { palette.surface0.transparentize(30%) },
      stroke: (paint: palette.overlay0, thickness: 1pt),
    )
  }
  rect((x0, y0), (x0 + s, y0 + s), stroke: (paint: palette.text, thickness: 2.4pt))

  // DP: cut the batch (blue, dashed, across)
  line((x0, y0 + 1.1), (x0 + s, y0 + 1.1),
    stroke: (paint: palette.blue, thickness: 4pt, dash: "dashed"))

  // TP: cut the width (green, dashed, down)
  line((x0 + s / 2, y0), (x0 + s / 2, y0 + s),
    stroke: (paint: palette.green, thickness: 4pt, dash: "dashed"))

  // PP: cut the layers (mauve, solid, through the middle)
  line((x0, y0 + s / 2), (x0 + s, y0 + s / 2),
    stroke: (paint: palette.mauve, thickness: 5pt))

  // EP: carve out a grid of experts, inside one layer band so nothing straddles
  for i in range(3) {
    for j in range(2) {
      rect(
        (11.55 + i * 1.07, 4.78 + j * 1.07),
        (12.5 + i * 1.07, 5.73 + j * 1.07),
        fill: palette.peach.transparentize(35%),
        stroke: (paint: palette.peach, thickness: 2.4pt),
      )
    }
  }

  // legend, bottom left
  let lab(y, body, col) = content((1.9, y), anchor: "west", text(size: 19pt, fill: col, body))
  let rows = (
    ("DP", "batch", palette.blue),
    ("TP", "width", palette.green),
    ("PP", "layers", palette.mauve),
    ("EP", "experts", palette.peach),
  )
  for (i, (name, dim, col)) in rows.enumerate() {
    let y = 6.1 - i * 1.15
    if name == "TP" {
      line((1.05, y - 0.32), (1.05, y + 0.32), stroke: (paint: col, thickness: 4pt, dash: "dashed"))
    } else if name == "EP" {
      rect((0.75, y - 0.16), (1.35, y + 0.16), fill: col.transparentize(35%), stroke: (paint: col, thickness: 2.4pt))
    } else {
      line((0.65, y), (1.45, y), stroke: (paint: col, thickness: 4pt, dash: if name == "DP" { "dashed" } else { none }))
    }
    lab(y, name + " " + dim, col)
  }
})
