#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let w = 3.5
  let h = 2.6
  let gap = 1.3
  let y = 0

  let box(x, label, col) = {
    rect(
      (x, y - h / 2),
      (x + w, y + h / 2),
      radius: 0.28cm,
      fill: col.transparentize(84%),
      stroke: (paint: col, thickness: 2.4pt),
    )
    content((x + w / 2, y), text(size: 21pt, fill: palette.text, label))
  }

  let xs = (0, w + gap, 2 * (w + gap), 3 * (w + gap))
  box(xs.at(0), [text], palette.peach)
  box(xs.at(1), [token ids], palette.peach)
  box(xs.at(2), [compute], palette.blue)
  box(xs.at(3), [text], palette.peach)

  for i in range(3) {
    let a = xs.at(i) + w + 0.12
    line((a, y), (a + gap - 0.24, y), mark: (end: "stealth"))
  }

  // the compute box loops back into itself: one token per pass
  let cx = xs.at(2)
  let top = y + h / 2
  bezier(
    (cx + 0.6, top + 0.05),
    (cx + w - 0.6, top + 0.05),
    (cx - 1.0, top + 2.9),
    (cx + w + 1.0, top + 2.9),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2.4pt),
  )
  content(
    (cx + w / 2, top + 2.55),
    anchor: "south",
    text(size: 17pt, fill: palette.green, [one token]),
  )
})
