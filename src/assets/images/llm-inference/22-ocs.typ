#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center", size: 18pt, col: palette.text) = content(
    (x, y), anchor: anchor, text(size: size, fill: col, body),
  )

  // ---------- cube of chips ----------
  let A = (1.0, 1.2)
  let B = (6.2, 1.2)
  let C = (6.2, 6.4)
  let D = (1.0, 6.4)
  let off = (1.7, 1.4)
  let Bp = (B.at(0) + off.at(0), B.at(1) + off.at(1))
  let Cp = (C.at(0) + off.at(0), C.at(1) + off.at(1))
  let Dp = (D.at(0) + off.at(0), D.at(1) + off.at(1))

  line(D, C, Cp, Dp, close: true, fill: palette.blue.transparentize(88%), stroke: (paint: palette.blue, thickness: 1.6pt))
  line(B, Bp, Cp, C, close: true, fill: palette.blue.transparentize(78%), stroke: (paint: palette.blue, thickness: 1.6pt))
  line(A, B, C, D, close: true, fill: palette.blue.transparentize(70%), stroke: (paint: palette.blue, thickness: 1.6pt))

  lab(3.6, 2.9, [cube], size: 22pt)

  // ---------- mirror ----------
  let m = ((12.4, 3.0), (15.6, 3.4), (15.6, 7.0), (12.4, 6.6))
  line(..m, close: true, fill: palette.mauve.transparentize(80%), stroke: (paint: palette.mauve, thickness: 2pt))
  lab(14.0, 6.0, [OCS], col: palette.mauve, size: 20pt)

  // three faces, three beams
  let src = ((6.2, 1.5), (7.9, 4.6), (7.9, 7.6))
  let dst = ((12.4, 3.6), (12.4, 4.9), (12.4, 6.2))
  for i in range(3) {
    line(src.at(i), dst.at(i), mark: (end: "stealth"), stroke: (paint: palette.sapphire, thickness: 2pt))
    circle(src.at(i), radius: 0.09, fill: palette.sapphire, stroke: none)
  }

  // two separate facts, each carrying its own unit
  lab(14.0, 2.15, [136×136 ports], size: 20pt)
  lab(14.0, 1.15, [\~ms switch], size: 20pt, col: palette.mauve)
})
