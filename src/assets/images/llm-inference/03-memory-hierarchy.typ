#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let widths = (2.6, 3.2, 4.4, 6.0)
  let heights = (3.8, 3.2, 2.6, 2.0)
  let names = ([registers], [shared\ memory], [L2], [HBM])
  let caps = ([256 KB], [228 KB], [50 MB], [80 GB])
  let cols = (palette.red, palette.peach, palette.yellow, palette.blue)

  let x = 0
  for i in range(4) {
    let w = widths.at(i)
    let h = heights.at(i)
    let col = cols.at(i)
    rect(
      (x, 0),
      (x + w, h),
      radius: 0.2cm,
      fill: col.transparentize(86%),
      stroke: (paint: col, thickness: 2.4pt),
    )
    content((x + w / 2, h - 0.3), anchor: "north", text(size: 15pt, fill: palette.text, names.at(i)))
    content((x + w / 2, 0.4), anchor: "south", text(size: 16pt, fill: col, caps.at(i)))
    x += w + 0.6
  }

  // speed runs from the right (slow) to the left (fast)
  line(
    (0.4, -0.9),
    (x - 1.0, -0.9),
    mark: (start: "stealth", end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 2pt),
  )
  content((0.4, -1.15), anchor: "north", text(size: 15pt, fill: palette.subtext0, [fast]))
  content((x - 1.0, -1.15), anchor: "north", text(size: 15pt, fill: palette.subtext0, [slow]))
})
