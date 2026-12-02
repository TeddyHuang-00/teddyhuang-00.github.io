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
  let box(x, y, w, h, fill: palette.surface0, paint: palette.overlay0) = rect(
    (x, y), (x + w, y + h), radius: 0.08, fill: fill, stroke: (paint: paint, thickness: 2pt),
  )
  let slot(x, y) = rect(
    (x, y), (x + 1.5, y + 0.4), radius: 0.04,
    fill: palette.peach.transparentize(72%), stroke: (paint: palette.peach, thickness: 1.4pt),
  )

  let cw = 4.6

  // ---------- pluggable: optics pushed into cage slots ----------
  box(0.8, 2.0, cw, cw, fill: palette.blue.transparentize(82%), paint: palette.blue)
  lab(0.8 + cw / 2, 2.0 + cw / 2, [chip])

  for k in range(8) {
    slot(6.6, 2.05 + k * 0.6)
  }
  // cage outline: the slots sit outside the package
  rect((6.25, 1.95), (8.45, 6.85), radius: 0.1, fill: none, stroke: (paint: palette.overlay0, thickness: 1.2pt, dash: "dashed"))

  lab(0.8, 7.4, [pluggable], anchor: "west", col: palette.peach)
  lab(4.6, 0.9, [22 dB], size: 26pt, col: palette.peach)

  // ---------- co-packaged: optics on the same package ----------
  box(11.6, 2.0, cw, cw, fill: palette.blue.transparentize(82%), paint: palette.blue)
  lab(11.6 + cw / 2, 2.0 + cw / 2, [chip])

  for k in range(8) {
    slot(16.4, 2.05 + k * 0.6)
  }
  rect((11.3, 1.7), (18.2, 6.9), radius: 0.14, fill: none, stroke: (paint: palette.green, thickness: 2pt))

  lab(11.6, 7.4, [CPO], anchor: "west", col: palette.green)
  lab(16.4, 0.9, [4 dB], size: 26pt, col: palette.green)
})
