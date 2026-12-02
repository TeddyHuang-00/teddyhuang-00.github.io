#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

// Two layers only: the fast domain on top, the slow way out below.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let sz = 1.25
  let pitch = 1.62
  let top = 9.9
  let bus = 8.15

  // eight GPUs joined into one block by the thick NVLink bus
  for i in range(8) {
    let x = 1.3 + i * pitch
    rect(
      (x, top - sz),
      (x + sz, top),
      fill: palette.surface0,
      stroke: (paint: palette.text, thickness: 2.2pt),
      radius: 0.1cm,
    )
    line((x + sz / 2, top - sz), (x + sz / 2, bus), stroke: (paint: palette.blue, thickness: 2.4pt))
  }
  line((1.3 + sz / 2, bus), (1.3 + 7 * pitch + sz / 2, bus),
    stroke: (paint: palette.blue, thickness: 6pt))

  content((7.4, top + 0.35), anchor: "south", text(size: 22pt, fill: palette.blue, [NVLink]))
  content((14.1, bus), anchor: "west", text(size: 22pt, fill: palette.blue, [900 GB/s]))

  // one switch
  rect((5.2, 5.35), (9.6, 6.7), fill: palette.surface0, stroke: (paint: palette.text, thickness: 2.2pt), radius: 0.1cm)
  line((7.4, bus), (7.4, 6.7), stroke: (paint: palette.text, thickness: 2.4pt))

  // the long way out
  line((9.6, 6.25), (15.5, 6.25), mark: (end: "stealth"), stroke: (paint: palette.mauve, thickness: 3.2pt))
  content((12.55, 6.55), anchor: "south", text(size: 22pt, fill: palette.mauve, [50 GB/s]))

  // cloud: one closed path, three lobes, flat bottom
  svg-path(
    ("M", (15.6, 6.0)),
    ("C", (15.6, 7.15), (17.45, 7.15), (17.45, 6.45)),
    ("C", (17.45, 7.95), (19.95, 7.95), (19.95, 6.5)),
    ("C", (19.95, 7.3), (21.25, 7.05), (21.25, 6.0)),
    ("Z",),
    fill: palette.mauve.transparentize(82%),
    stroke: (paint: palette.mauve, thickness: 2.4pt),
  )
  content((18.7, 6.3), anchor: "south", text(size: 19pt, fill: palette.mauve, [network]))
})
