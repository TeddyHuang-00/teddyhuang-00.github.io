#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  // left: the whole prompt at once
  rect(
    (0, -1.75),
    (7, 1.75),
    radius: 0.12cm,
    fill: palette.blue.transparentize(80%),
    stroke: (paint: palette.blue, thickness: 2.4pt),
  )
  content((3.5, 0), text(size: 23pt, fill: palette.text, "prompt"))
  content((3.5, -1.95), anchor: "north", text(size: 16pt, fill: palette.text, "1 step"))

  line((7.15, 0), (8.75, 0), mark: (end: "stealth"), stroke: (paint: palette.text, thickness: 2pt))

  // right: one token per step, one after another
  for i in range(5) {
    let x = 8.9 + i * 1.85
    rect(
      (x, -0.75),
      (x + 1.4, 0.75),
      radius: 0.1cm,
      fill: palette.peach.transparentize(70%),
      stroke: (paint: palette.peach, thickness: 1.8pt),
    )
    if i < 4 {
      line((x + 1.45, 0), (x + 1.82, 0), mark: (end: "stealth"), stroke: (paint: palette.text, thickness: 1.4pt))
    }
  }
  content((13.3, -0.95), anchor: "north", text(size: 16pt, fill: palette.text, "1 token"))

  // timeline
  rect(
    (0, -5.15),
    (7, -4.45),
    fill: palette.blue.transparentize(70%),
    stroke: (paint: palette.blue, thickness: 1.6pt),
  )
  for i in range(9) {
    let x = 7.5 + i * 1.15
    rect(
      (x, -5.15),
      (x + 1.05, -4.45),
      fill: palette.peach.transparentize(78%),
      stroke: (paint: palette.peach, thickness: 1.4pt),
    )
  }

  // first token
  line((7.25, -3.55), (7.25, -5.5), stroke: (paint: palette.green, thickness: 1.4pt, dash: "dashed"))
  content((7.4, -3.5), anchor: "north-west", text(size: 16pt, fill: palette.green, "first token"))

  // gap between tokens
  let gx0 = 7.5 + 2 * 1.15
  let gx1 = gx0 + 1.05
  line((gx0, -5.35), (gx0, -5.8), stroke: (paint: palette.peach, thickness: 1.3pt))
  line((gx1, -5.35), (gx1, -5.8), stroke: (paint: palette.peach, thickness: 1.3pt))
  line((gx0, -5.8), (gx1, -5.8), stroke: (paint: palette.peach, thickness: 1.3pt))
  content(((gx0 + gx1) / 2, -5.95), anchor: "north", text(size: 16pt, fill: palette.peach, "token gap"))
})
