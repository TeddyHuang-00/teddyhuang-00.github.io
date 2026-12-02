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
    (x, y), (x + w, y + h), radius: 0.1, fill: fill, stroke: (paint: paint, thickness: 2pt),
  )
  let arr(a, b, col: palette.overlay1) = line(a, b, mark: (end: "stealth"), stroke: (paint: col, thickness: 2pt))

  let s = 5.4

  box(0.2, 1.6, s, s, fill: palette.blue.transparentize(82%), paint: palette.blue)
  lab(0.2 + s / 2, 1.6 + s / 2, [chip])

  box(7.0, 1.6, s, s, fill: palette.peach.transparentize(82%), paint: palette.peach)
  lab(7.0 + s / 2, 1.6 + s / 2 + 0.5, [optics])

  box(13.8, 1.6, s, s, fill: palette.sapphire.transparentize(82%), paint: palette.sapphire)
  lab(13.8 + s / 2, 1.6 + s / 2, [fiber])

  arr((0.2 + s + 0.2, 1.6 + s / 2), (7.0 - 0.2, 1.6 + s / 2))
  arr((7.0 + s + 0.2, 1.6 + s / 2), (13.8 - 0.2, 1.6 + s / 2))

  lab(7.0 + s / 2, 1.0, [16 W], size: 28pt, col: palette.peach)
  lab(13.8 + s / 2, 1.0, [500 m], size: 28pt, col: palette.sapphire)
})
