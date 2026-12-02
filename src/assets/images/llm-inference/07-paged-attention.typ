#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.2pt))

  let rows = (0, -1.6, -3.2)
  let names = ([seq A], [seq B], [seq C])
  let shared = palette.mauve
  let plain = palette.subtext0

  // left: three sequences, one loose page each
  for (i, y) in rows.enumerate() {
    rect(
      (-0.2, y - 0.6),
      (2.0, y + 0.6),
      radius: 0.08,
      fill: palette.surface0,
      stroke: (paint: palette.text, thickness: 2.2pt),
    )
    for k in range(3) {
      line(
        (0.05, y + 0.3 - k * 0.3),
        (1.75, y + 0.3 - k * 0.3),
        stroke: (paint: palette.subtext0, thickness: 1.4pt),
      )
    }
    content((-0.45, y), anchor: "east", text(size: 16pt, fill: palette.text, names.at(i)))
  }

  // middle: a three-row directory, the first two land in the same block
  content((5.9, 0.9), anchor: "south", text(size: 16pt, fill: palette.text, [table]))
  for (i, y) in rows.enumerate() {
    let col = if i < 2 { shared } else { plain }
    rect(
      (4.2, y - 0.6),
      (7.6, y + 0.6),
      radius: 0.08,
      fill: if i < 2 { shared.transparentize(86%) } else { palette.surface0 },
      stroke: (paint: col, thickness: 2.2pt),
    )
    line((6.2, y - 0.6), (6.2, y + 0.6), stroke: (paint: col, thickness: 1.2pt))
    line((2.3, y), (4.0, y), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 2pt))
  }

  // right: a scattered pool of blocks, one of them shared
  let cells = ((9.4, 0), (11.1, 0.1), (12.8, -0.05), (11.1, -1.6), (12.8, -1.5), (9.4, -3.2), (11.1, -3.3), (12.8, -3.15))
  for c in cells {
    let (bx, by) = c
    rect(
      (bx - 0.65, by - 0.5),
      (bx + 0.65, by + 0.5),
      radius: 0.08,
      fill: palette.surface0,
      stroke: (paint: palette.subtext0, thickness: 1.6pt),
    )
  }

  // the block both sequences point at
  rect(
    (8.75, -0.5),
    (10.05, 0.5),
    radius: 0.08,
    fill: shared.transparentize(78%),
    stroke: (paint: shared, thickness: 3.6pt),
  )

  line((7.8, 0), (8.55, 0), mark: (end: "stealth"), stroke: (paint: shared, thickness: 2.2pt))
  line((7.8, -1.6), (8.55, -0.3), mark: (end: "stealth"), stroke: (paint: shared, thickness: 2.2pt))

  content((13.2, 0.9), anchor: "south-east", text(size: 16pt, fill: palette.text, [blocks]))
  content((9.4, 0.9), anchor: "south", text(size: 16pt, fill: shared, [refcount = 2]))
})
