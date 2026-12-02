#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

// Rack power as a staircase; the air envelope ends where liquid cooling starts.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let base = 1.2
  let step = (
    (2.0, 7.2, 3.2),
    (7.2, 12.4, 6.6),
    (12.4, 17.6, 10.0),
  )

  // fills: two steps of air, one step of liquid
  for (i, (a, b, y)) in step.enumerate() {
    let col = if i < 2 { palette.green } else { palette.blue }
    rect((a, base), (b, y), fill: col.transparentize(70%), stroke: none)
  }

  // the staircase
  line((1.6, base), (2.0, base))
  for (i, (a, b, y)) in step.enumerate() {
    line((a, y), (b, y), stroke: (paint: palette.text, thickness: 3.2pt))
    if i < 2 { line((b, y), (b, step.at(i + 1).at(2)), stroke: (paint: palette.text, thickness: 3.2pt)) }
  }
  line((1.6, base), (17.6, base), stroke: (paint: palette.overlay1, thickness: 2pt))

  // one number per step, inside its own band
  let nums = (
    (4.6, 2.25, [8 kW]),
    (9.8, 4.9, [30 kW]),
    (15.0, 8.2, [120 kW]),
  )
  for (x, y, body) in nums {
    content((x, y), text(size: 24pt, fill: palette.text, body))
  }

  // zone labels above the steps
  content((9.8, 7.35), anchor: "north", text(size: 20pt, fill: palette.green, [air]))
  content((15.0, 10.85), anchor: "north", text(size: 20pt, fill: palette.blue, [liquid]))
})
