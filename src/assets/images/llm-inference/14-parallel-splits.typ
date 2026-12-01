#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  let R(x, y, w, h, fill: none, paint: palette.overlay0, th: 1pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th),
  )

  let c = 0.42
  let cells() = range(9).map(i => (calc.rem(i, 3) * c, calc.floor(i / 3) * c))

  let thumb(cx, top, kind, paint) = {
    let x0 = cx - 1.5 * c
    if kind == "dp" {
      for (dx, dy) in cells() {
        R(x0 + dx + 0.36, top - dy - c - 0.36, c, c, paint: paint.transparentize(45%))
      }
      for (dx, dy) in cells() {
        R(x0 + dx, top - dy - c, c, c, fill: paint.transparentize(55%), paint: paint)
      }
    } else if kind == "tp" {
      for (dx, dy) in cells() {
        let i = calc.round(dx / c)
        R(x0 + dx, top - dy - c, c, c, fill: paint.transparentize(15% + i * 25%), paint: paint)
      }
    } else if kind == "pp" {
      for (dx, dy) in cells() {
        let i = calc.round(dy / c)
        R(x0 + dx, top - dy - c, c, c, fill: paint.transparentize(15% + i * 25%), paint: paint)
      }
    } else if kind == "ep" {
      for (dx, dy) in cells() {
        R(x0 + dx + 0.05, top - dy - c + 0.05, c - 0.1, c - 0.1, fill: paint.transparentize(55%), paint: paint)
      }
    } else {
      for (dx, dy) in cells() {
        R(x0 + dx + 0.03, top - dy - c, c / 2 - 0.07, c, fill: paint.transparentize(25%), paint: paint)
        R(x0 + dx + c / 2 + 0.02, top - dy - c, c / 2 - 0.05, c, fill: paint.transparentize(70%), paint: paint)
      }
    }
  }

  let xs = (1.55, 3.85, 6.15, 8.45, 10.75)
  let kinds = ("dp", "tp", "pp", "ep", "cp")
  let names = ("DP", "TP", "PP", "EP", "CP")
  let dims = ("(batch)", "(width)", "(layers)", "(experts)", "(sequence)")
  let colors = (palette.blue, palette.green, palette.mauve, palette.peach, palette.teal)

  for (i, x) in xs.enumerate() {
    thumb(x, 7.45, kinds.at(i), colors.at(i))
    lab(x, 8.8, names.at(i), anchor: "south")
    lab(x, 8.2, dims.at(i), anchor: "north")
  }

  lab(0.45, 5.2, [each block: 3 layers x 3 width tiles], anchor: "west")
  lab(0.45, 4.5, [colour shows what one rank owns], anchor: "west")

  lab(12.9, 8.8, [traffic per step], anchor: "south-west")
  let rows = (
    ("DP", palette.blue, "no traffic, replicas"),
    ("TP", palette.green, "4 all-reduces per layer"),
    ("PP", palette.mauve, "1 send per layer boundary"),
    ("EP", palette.peach, "2 all-to-all per MoE layer"),
    ("CP", palette.teal, "ring of KV blocks per layer"),
  )
  for (i, (n, col, txt)) in rows.enumerate() {
    let y = 7.55 - i * 0.78
    R(12.9, y - 0.15, 0.3, 0.3, fill: col.transparentize(40%), paint: col)
    lab(13.4, y, n, anchor: "west")
    lab(14.4, y, txt, anchor: "west")
  }
})
