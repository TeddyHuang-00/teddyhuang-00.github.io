#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// KV cache size against context length, linear axes, 0 .. 128k tokens.
// Slopes are per-token bytes: 320 KiB (Llama 3 70B), 128 KiB (Llama 3 8B),
// 68.6 KiB (DeepSeek-V3). At 128k they reach 40, 16 and 8.6 GiB. Two
// reference lines: the 8B weights (16 GB) and a whole H100 (80 GB).
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let x0 = 0
  let x1 = 11.0
  let ytop = 85.0
  let yh = 8.0
  let ctx = 131072.0
  let px(tk) = x0 + tk / ctx * (x1 - x0)
  let py(g) = g / ytop * yh

  // axes
  line(
    (x0, 0),
    (x1 + 0.3, 0),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.8pt),
  )
  line(
    (x0, 0),
    (x0, yh + 0.4),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.8pt),
  )
  content(((x0 + x1) / 2, -0.95), anchor: "north", t(
    tr[上下文长度（词元）][Context length (tokens)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((x0 - 1.4, yh / 2), anchor: "south", angle: 90deg, t(
    tr[KV 缓存大小（GiB）][KV cache size (GiB)],
    size: fs.note,
    fill: palette.subtext0,
  ))

  for (tk, lab) in ((0, [0]), (65536, [64k]), (131072, [128k])) {
    line((px(tk), 0), (px(tk), -0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.6pt,
    ))
    content((px(tk), -0.25), anchor: "north", t(
      lab,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  for g in (0, 20, 40, 60, 80) {
    line((x0, py(g)), (x0 - 0.15, py(g)), stroke: (
      paint: palette.subtext0,
      thickness: 1.6pt,
    ))
    content((x0 - 0.25, py(g)), anchor: "east", t(
      str(g),
      size: fs.note,
      fill: palette.subtext0,
    ))
  }

  // reference lines
  let ref(g, body) = {
    line((x0, py(g)), (x1, py(g)), stroke: (
      paint: palette.yellow,
      thickness: 2pt,
      dash: "dashed",
    ))
    content((x0 + 0.15, py(g) + 0.12), anchor: "south-west", t(
      body,
      size: fs.note,
      fill: palette.yellow.darken(15%),
    ))
  }
  ref(80, tr[一张 H100 的全部显存 80 GB][All of one H100's memory: 80 GB])
  ref(16, tr[Llama 3 8B\ 权重 16 GB][Llama 3 8B\ weights 16 GB])

  // caches grow with every token
  let series = (
    (40.0, palette.green, [Llama 3 70B], tr[每词元 320 KiB][320 KiB per token]),
    (16.0, palette.blue, [Llama 3 8B], tr[每词元 128 KiB][128 KiB per token]),
    (
      8.6,
      palette.mauve,
      [DeepSeek-V3],
      tr[每词元 68.6 KiB][68.6 KiB per token],
    ),
  )
  for (g, col, name, per) in series {
    line((px(0), py(0)), (px(ctx), py(g)), stroke: (paint: col, thickness: 3pt))
    circle((px(ctx), py(g)), radius: 0.1, fill: col, stroke: none)
  }
  // labels to the right of the line ends, spread apart vertically
  let lab(y, gy, col, name, per, gib) = {
    content((x1 + 0.5, y), anchor: "west", t(
      [#name #gib\ #per],
      size: fs.note,
      fill: col,
    ))
  }
  lab(
    py(40),
    40,
    palette.green,
    [Llama 3 70B],
    tr[每词元 320 KiB][320 KiB per token],
    [40 GiB],
  )
  lab(
    py(16) + 0.7,
    16,
    palette.blue,
    [Llama 3 8B],
    tr[每词元 128 KiB][128 KiB per token],
    [16 GiB],
  )
  lab(
    py(8.6) - 0.15,
    8.6,
    palette.mauve,
    [DeepSeek-V3],
    tr[每词元 68.6 KiB][68.6 KiB per token],
    [8.6 GiB],
  )

  // where the 8B cache catches up with its own weights
  circle((px(ctx), py(16)), radius: 0.2, fill: none, stroke: (
    paint: palette.red,
    thickness: 2pt,
  ))
})
