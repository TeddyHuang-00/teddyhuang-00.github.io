#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center", size: 16pt, col: palette.text) = content(
    (x, y), anchor: anchor, text(size: size, fill: col, body),
  )
  let box(x, y, w, h, fill: palette.surface0, paint: palette.overlay0) = rect(
    (x, y), (x + w, y + h), radius: 0.06, fill: fill, stroke: (paint: paint, thickness: 1.2pt),
  )
  let arr(a, b, col: palette.overlay1) = line(a, b, mark: (end: "stealth"), stroke: (paint: col, thickness: 1.6pt))

  // three tiers; one column wire per column, boxes painted over it
  let tiers = (
    (8.4, palette.mauve),
    (5.4, palette.teal),
    (2.4, palette.blue),
  )
  let cols = (0.4, 3.2, 6.0)

  for x in cols {
    line((x + 0.95, 8.4), (x + 0.95, 3.6), stroke: (paint: palette.overlay0, thickness: 1.2pt))
  }
  for (y0, c) in tiers {
    for x in cols {
      box(x, y0, 1.9, 1.2, fill: c.transparentize(82%), paint: c)
    }
  }

  // four flows ride one uplink bundle into a single port
  for y in (3.0, 6.0, 9.0) {
    line((7.9, y), (9.4, y), stroke: (paint: palette.overlay0, thickness: 1.2pt))
  }
  line((9.4, 3.0), (9.4, 9.0), stroke: (paint: palette.overlay0, thickness: 1.2pt))

  let port = (11.7, 4.15, 1.8, 1.8)
  for (a, b) in ((3.2, 4.55), (4.1, 4.95), (5.0, 5.35), (5.85, 5.75)) {
    arr((9.4, a), (11.7, b))
  }

  rect(
    (port.at(0), port.at(1)), (port.at(0) + port.at(2), port.at(1) + port.at(3)),
    radius: 0.06, fill: palette.red.transparentize(72%), stroke: (paint: palette.red, thickness: 2pt),
  )
  lab(port.at(0) + port.at(2) + 0.35, port.at(1) + 0.9, [incast], anchor: "west", size: 20pt, col: palette.red)
})
