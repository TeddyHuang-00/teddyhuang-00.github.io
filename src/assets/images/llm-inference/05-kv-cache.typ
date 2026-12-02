#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let x0 = 2.8
  let x1 = 13.6
  let y0 = 0
  let y1 = 8.4
  let ctx = 131072.0
  let px(t) = x0 + t / ctx * (x1 - x0)
  let py(g) = y0 + g / 85 * y1

  // axes
  line((x0, y0), (x1 + 0.4, y0), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 2pt))
  line((x0, y0), (x0, y1 + 0.4), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 2pt))
  content(((x0 + x1) / 2, -0.5), anchor: "north", text(size: 17pt, fill: palette.subtext0, [context length]))
  content((1.2, 4.4), anchor: "center", angle: 90deg, text(size: 17pt, fill: palette.subtext0, [KV cache]))

  line((x1, 0), (x1, -0.12), stroke: (paint: palette.subtext0, thickness: 2pt))
  content((x1, -0.22), anchor: "north", text(size: 16pt, fill: palette.subtext0, [128k]))

  // weights: one flat line, unchanged by context
  let wy = py(74.5)
  line((x0, wy), (x1, wy), stroke: (paint: palette.yellow, thickness: 2.6pt, dash: "dashed"))
  content((x0 + 0.15, wy + 0.2), anchor: "south-west", text(size: 16pt, fill: palette.yellow, [weights]))
  content((x1 - 0.1, wy + 0.2), anchor: "south-east", text(size: 16pt, fill: palette.yellow, [80 GB]))

  // caches grow with every token
  line((px(0), py(0)), (px(ctx), py(40)), stroke: (paint: palette.green, thickness: 2.8pt))
  line((px(0), py(0)), (px(ctx), py(16)), stroke: (paint: palette.blue, thickness: 2.8pt))
  line((px(0), py(0)), (px(ctx), py(8.6)), stroke: (paint: palette.mauve, thickness: 2.8pt))

  content((x1 - 0.1, py(40) + 0.1), anchor: "south-east", text(size: 16pt, fill: palette.green, [70B 320 KiB]))
  content((x1 - 0.1, py(16) + 0.1), anchor: "south-east", text(size: 16pt, fill: palette.blue, [8B 128 KiB]))
  content((x1 - 0.1, py(8.6) - 0.1), anchor: "north-east", text(size: 16pt, fill: palette.mauve, [V3 68.6 KiB]))
})
