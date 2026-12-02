#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let bw = 7.4
  let bh = 2.4
  let gap = 1.4
  let x = 2.4

  let ys = (0, -(bh + gap), -2 * (bh + gap))

  let box(y, label, col) = {
    rect(
      (x, y - bh / 2),
      (x + bw, y + bh / 2),
      radius: 0.28cm,
      fill: col.transparentize(84%),
      stroke: (paint: col, thickness: 2.4pt),
    )
    content((x + bw / 2, y), text(size: 21pt, fill: palette.text, label))
  }

  box(ys.at(0), [look back], palette.blue)
  box(ys.at(1), [think], palette.blue)
  box(ys.at(2), [speak], palette.peach)

  // data flows down the stack
  for i in range(2) {
    line(
      (x + bw / 2, ys.at(i) - bh / 2 - 0.1),
      (x + bw / 2, ys.at(i + 1) + bh / 2 + 0.2),
      mark: (end: "stealth"),
    )
  }

  // the whole stack runs again and again
  bezier(
    (x + 0.05, ys.at(2)),
    (x + 0.05, ys.at(0)),
    (x - 2.6, ys.at(2)),
    (x - 2.6, ys.at(0)),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2.4pt),
  )
  content(
    (x - 2.85, (ys.at(0) + ys.at(2)) / 2),
    anchor: "east",
    text(size: 17pt, fill: palette.green, [32 times]),
  )
})
