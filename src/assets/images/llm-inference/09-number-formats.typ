#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let u = 0.72 // one bit, in canvas units
  let bh = 1.8
  let x0 = 3.4

  // name, sign bits, exponent bits, mantissa bits, max value (0 sign bits = plain int)
  let rows = (
    ("FP16", 1, 5, 10, "65,504"),
    ("BF16", 1, 8, 7, "3.4e38"),
    ("FP8", 1, 4, 3, "448"),
    ("INT4", 0, 4, 0, "7"),
  )

  for (i, row) in rows.enumerate() {
    let y = -i * 2.55
    let (name, s, e, m, maxv) = row
    content((2.85, y), anchor: "east", text(size: 18pt, fill: palette.text, name))

    let seg(b0, b1, col, fp) = rect(
      (x0 + b0 * u, y - bh / 2),
      (x0 + b1 * u, y + bh / 2),
      fill: col.transparentize(fp),
      stroke: (paint: col, thickness: 1.6pt),
    )

    if s == 0 {
      seg(0, e, palette.green, 72%)
    } else {
      seg(0, s, palette.mauve, 62%)
      seg(s, s + e, palette.blue, 80%)
      seg(s + e, s + e + m, palette.sky, 55%)
    }

    let end = if s == 0 { e } else { s + e + m }
    content((x0 + end * u + 0.4, y), anchor: "west", text(size: 20pt, fill: palette.text, maxv))
  }
})
