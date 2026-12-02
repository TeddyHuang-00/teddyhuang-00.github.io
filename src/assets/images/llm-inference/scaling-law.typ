#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Maple Mono's superscript digits keep a full advance, so raise small digits by hand
#let sup(body) = box(text(
  size: 0.62em,
  baseline: -0.5em,
  tracking: -0.05em,
  body,
))

// Parameters against training tokens for real models, both axes log10.
//   GPT-3        175B, 300B  (C = 6ND = 3.2e23)
//   Gopher       280B, 300B  (5.0e23)
//   Chinchilla    70B, 1.4T  (5.9e23, the same budget as Gopher)
//   Llama 3 405B 405B, 15.6T (3.8e25)
//   Llama 3 8B     8B, 15T
// Green dashed: the compute-optimal ratio, about 20 tokens per parameter.
// Grey: one compute budget (Gopher's, 5.76e23 FLOPs): D = C / 6N.
#context cetz.canvas({
  import cetz.draw: *

  let (lx0, lx1) = (9.5, 12.3)
  let (ly0, ly1) = (11.0, 13.55)
  let (w, h) = (11.0, 8.0)
  let px(l) = (l - lx0) / (lx1 - lx0) * w
  let py(l) = (l - ly0) / (ly1 - ly0) * h
  let pt(n, d) = (px(calc.log(n)), py(calc.log(d)))
  let axis = (paint: palette.subtext0, thickness: 1.8pt)

  // axes
  line((0, 0), (w + 0.3, 0), mark: (end: "stealth"), stroke: axis)
  line((0, 0), (0, h + 0.4), mark: (end: "stealth"), stroke: axis)
  content((w / 2, -0.95), anchor: "north", t(
    tr[参数量（对数刻度）][Parameters (log scale)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((-1.55, h / 2), anchor: "south", angle: 90deg, t(
    tr[训练词元数（对数刻度）][Training tokens (log scale)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  for (l, lab) in ((10, [10B]), (11, [100B]), (12, [1T])) {
    line((px(l), 0), (px(l), -0.15), stroke: axis)
    content((px(l), -0.25), anchor: "north", t(
      lab,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  for (l, lab) in ((11, [100B]), (12, [1T]), (13, [10T])) {
    line((0, py(l)), (-0.15, py(l)), stroke: axis)
    content((-0.25, py(l)), anchor: "east", t(
      lab,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }

  // one compute budget: log D = log(C / 6) - log N, clipped to the plot
  let c6 = calc.log(5.76e23 / 6)
  let xa = calc.max(lx0, c6 - ly1)
  let xb = calc.min(lx1, c6 - ly0)
  line((px(xa), py(c6 - xa)), (px(xb), py(c6 - xb)), stroke: (
    paint: palette.overlay1,
    thickness: 2.4pt,
  ))
  content((px(11.25), py(12.42)), anchor: "north-west", t(
    tr[同一份算力\ 5.8×10#sup[23] FLOPs][Same compute\ 5.8×10#sup[23] FLOPs],
    size: fs.note,
    fill: palette.overlay2,
  ))

  // compute-optimal: D = 20 N
  let r = calc.log(20)
  let xs = ly0 - r
  let xe = calc.min(lx1, ly1 - r)
  line((px(xs), py(xs + r)), (px(xe), py(xe + r)), stroke: (
    paint: palette.green,
    thickness: 2.4pt,
    dash: "dashed",
  ))
  // labelled beside the line's end, like the series in the KV cache chart
  content((px(xe) + 0.3, py(xe + r) - 0.2), anchor: "north-west", t(
    tr[算力最优：\ 每个参数\ 约 20 个词元][Compute-optimal:\ \~20 tokens\ per parameter],
    size: fs.note,
    fill: palette.green,
  ))

  // models
  let dot(n, d, col, body, anchor, dx: 0, dy: 0) = {
    let p = pt(n, d)
    circle(p, radius: 0.14, fill: col, stroke: none)
    content((p.at(0) + dx, p.at(1) + dy), anchor: anchor, t(
      body,
      size: fs.note,
      fill: col,
    ))
  }
  dot(175e9, 300e9, palette.red, [GPT-3], "east", dx: -0.25)
  dot(280e9, 300e9, palette.red, [Gopher], "west", dx: 0.25)
  dot(70e9, 1.4e12, palette.green, [Chinchilla], "east", dx: -0.35)
  dot(405e9, 15.6e12, palette.blue, [Llama 3 405B], "east", dx: -0.25)
  dot(8e9, 15e12, palette.blue, [Llama 3 8B], "south-west", dx: 0.15, dy: 0.15)

  // Gopher -> Chinchilla on the same budget
  let (g, c) = (pt(280e9, 300e9), pt(70e9, 1.4e12))
  line(
    (g.at(0) - 0.25, g.at(1) + 0.25),
    (c.at(0) + 0.3, c.at(1) - 0.3),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2pt),
  )
})
