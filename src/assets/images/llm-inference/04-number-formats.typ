#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let bw = 0.2625 // width of one bit, in units
  let h = 0.62 // bar height

  content(
    (0, 1.4),
    anchor: "west",
    text(size: 15pt)[Exponent bits set range, mantissa bits set resolution.],
  )
  content(
    (-0.35, 0.8),
    anchor: "east",
    text(size: 14pt, fill: palette.overlay0)[S | E | M],
  )
  content((8.6, 0.8), anchor: "west", text(size: 14pt, fill: palette.overlay0)[layout])
  content((12.4, 0.8), anchor: "west", text(size: 14pt, fill: palette.overlay0)[max normal])

  // float row: s sign bits, e exponent bits, m mantissa bits, u unused bits
  let float-row(y, name, s, e, m, u, maxv) = {
    content((-0.35, y), anchor: "east", text(size: 15pt, name))
    let fields = ((s, palette.mauve, "S"), (e, palette.sapphire, "E"), (m, palette.green, "M"))
    let x = 0
    for (n, col, tag) in fields {
      let w = n * bw
      rect(
        (x, y - h / 2),
        (x + w, y + h / 2),
        fill: col.transparentize(72%),
        stroke: (paint: col, thickness: 1.2pt),
      )
      if w > 0.8 {
        content((x + w / 2, y), text(size: 14pt, fill: palette.text)[#tag#n])
      }
      x += w
    }
    if u > 0 {
      rect(
        (x, y - h / 2),
        (32 * bw, y + h / 2),
        fill: none,
        stroke: (paint: palette.overlay0, thickness: 1.2pt, dash: (2.5pt, 3pt)),
      )
      content(((x + 32 * bw) / 2, y), text(size: 14pt, fill: palette.overlay0)[#u unused])
    }
    content((8.6, y), anchor: "west", text(size: 14pt, fill: palette.overlay0)[#s+#e+#m])
    content((12.4, y), anchor: "west", text(size: 14pt, maxv))
  }

  float-row(0, [FP32], 1, 8, 23, 0, [3.4e38])
  float-row(-1.15, [TF32], 1, 8, 10, 13, [3.4e38])
  float-row(-2.3, [FP16], 1, 5, 10, 0, [65504])
  float-row(-3.45, [BF16], 1, 8, 7, 0, [3.4e38])
  float-row(-4.6, [E4M3], 1, 4, 3, 0, [448])
  float-row(-5.75, [E5M2], 1, 5, 2, 0, [57344])
  float-row(-6.9, [E2M1], 1, 2, 1, 0, [6])

  // integer rows: uniform steps
  let int-row(y, name, n, maxv) = {
    content((-0.35, y), anchor: "east", text(size: 15pt, name))
    for k in range(n) {
      rect(
        (k * 0.36, y - h / 2),
        ((k + 1) * 0.36 - 0.05, y + h / 2),
        fill: palette.teal.transparentize(72%),
        stroke: (paint: palette.teal, thickness: 1.1pt),
      )
    }
    content((8.6, y), anchor: "west", text(size: 14pt, fill: palette.overlay0)[#n bits, uniform])
    content((12.4, y), anchor: "west", text(size: 14pt, maxv))
  }

  int-row(-8.05, [INT8], 8, [127])
  int-row(-9.2, [INT4], 4, [7])

  content(
    (0, -9.95),
    anchor: "north",
    text(size: 14pt, fill: palette.overlay0)[float bars are drawn to the 32-bit grid, one cell = 1 bit],
  )
})
