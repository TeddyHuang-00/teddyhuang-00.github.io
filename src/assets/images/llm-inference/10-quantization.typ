#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let x0 = 3.0
  let x1 = 20.0
  let n = 8 // coarse steps
  let cw = (x1 - x0) / n
  let fine = 10 // fine ticks per coarse step

  content((2.75, 0.35), anchor: "east", text(size: 17pt, fill: palette.text, "FP16"))
  content((2.75, -0.85), anchor: "east", text(size: 17pt, fill: palette.text, "FP8"))

  // the ruler body both scales sit on
  line((x0, 0), (x1, 0), stroke: (paint: palette.overlay1, thickness: 2.4pt))

  // fine scale: one short tick per number
  for i in range(n * fine) {
    let x = x0 + i * cw / fine
    line((x, 0), (x, 0.85), stroke: (paint: palette.blue, thickness: 1.4pt))
  }

  // coarse scale: one wide cell per step
  for i in range(n) {
    rect(
      (x0 + i * cw + 0.04, -1.7),
      (x0 + (i + 1) * cw - 0.04, -0.05),
      radius: 0.08cm,
      fill: palette.peach.transparentize(84%),
      stroke: (paint: palette.peach, thickness: 1.6pt),
    )
  }

  // one cell opened up: it holds 128 numbers
  let hx0 = x0 + 2 * cw + 0.04
  let hx1 = x0 + 3 * cw - 0.04
  rect(
    (hx0, -1.7),
    (hx1, -0.05),
    radius: 0.08cm,
    fill: palette.peach.transparentize(45%),
    stroke: (paint: palette.peach, thickness: 2.6pt),
  )
  for i in range(1, 12) {
    let x = hx0 + i * (hx1 - hx0) / 12
    line((x, -1.55), (x, -0.2), stroke: (paint: palette.peach, thickness: 1.2pt))
  }

  // bracket: 128 numbers share this one step
  line((hx0, -1.95), (hx0, -2.55), stroke: (paint: palette.text, thickness: 1.4pt))
  line((hx1, -1.95), (hx1, -2.55), stroke: (paint: palette.text, thickness: 1.4pt))
  line((hx0, -2.55), (hx1, -2.55), stroke: (paint: palette.text, thickness: 1.4pt))
  content(((hx0 + hx1) / 2, -2.7), anchor: "north", text(size: 20pt, fill: palette.text, "128"))
})
