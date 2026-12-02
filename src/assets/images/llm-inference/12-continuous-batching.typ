#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let x0 = 1.8
  let x1 = 16.8

  let bar(a, b, y, col, h: 0.62) = rect(
    (a, y - h / 2),
    (b, y + h / 2),
    radius: 0.06cm,
    fill: col.transparentize(72%),
    stroke: (paint: col, thickness: 1.6pt),
  )
  let ghost(a, b, y, h: 0.62) = rect(
    (a, y - h / 2),
    (b, y + h / 2),
    radius: 0.06cm,
    fill: palette.surface0,
    stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
  )
  let lane(y, label) = content((1.45, y), anchor: "east", text(size: 18pt, fill: palette.text, label))

  // ---- static: everything waits for the slowest
  lane(0, "static")
  bar(x0, 8.4, 0.75, palette.peach)
  ghost(8.4, x1, 0.75)
  bar(x0, 11.6, 0, palette.peach)
  ghost(11.6, x1, 0)
  bar(x0, x1, -0.75, palette.peach)

  // ---- continuous: someone leaves, someone enters
  lane(-3.0, "continuous")
  bar(x0, 9.0, -2.25, palette.blue)
  bar(4.6, 12.4, -3.0, palette.blue)
  bar(7.4, x1, -3.75, palette.blue)

  // ---- chunked: one long bar cut into four
  lane(-6.0, "chunked")
  let pieces = ((x0, 5.0), (5.5, 8.7), (9.2, 12.4), (12.9, 16.2))
  for (a, b) in pieces {
    bar(a, b, -5.6, palette.mauve, h: 0.9)
  }
  for (a, b) in ((5.15, 5.4), (8.85, 9.1), (12.55, 12.8)) {
    bar(a, b, -6.75, palette.blue)
  }
  bar(x0, 1.3, -6.75, palette.blue)

  // ---- time
  line((x0, -7.4), (x1, -7.4), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.4pt))
  content((x1 - 0.1, -7.55), anchor: "north-east", text(size: 16pt, fill: palette.subtext0, "time"))
})
