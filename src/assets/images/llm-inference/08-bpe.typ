#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let bh = 2.3
  let cell(x, w, label, col: palette.overlay1, strong: false) = {
    rect(
      (x, -bh / 2),
      (x + w, bh / 2),
      radius: if strong { 0.25cm } else { 0.06cm },
      fill: if strong { col.transparentize(58%) } else { col.transparentize(90%) },
      stroke: (paint: col, thickness: if strong { 2.4pt } else { 1.6pt }),
    )
    content((x + w / 2, 0), text(size: 21pt, fill: palette.text, label))
  }
  let step(a, b) = line(
    (a, 0),
    (b, 0),
    mark: (end: "stealth"),
    stroke: (paint: palette.text, thickness: 2pt),
  )

  // step 1: five characters, one cell each
  for (i, c) in ("l", "o", "w", "e", "r").enumerate() {
    cell(i * 1.1, 1.06, c)
  }

  step(5.9, 7.3)
  content((6.6, 0.62), anchor: "south", text(size: 15pt, fill: palette.subtext0, "merge 1"))

  // step 2: two chunks
  cell(7.7, 3.2, "low", col: palette.peach, strong: true)
  cell(11.05, 2.1, "er", col: palette.peach, strong: true)

  step(13.55, 14.95)
  content((14.25, 0.62), anchor: "south", text(size: 15pt, fill: palette.subtext0, "merge 2"))

  // step 3: one chunk
  cell(15.35, 5.4, "lower", col: palette.peach, strong: true)
})
