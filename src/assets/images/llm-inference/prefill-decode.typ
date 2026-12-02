#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Top: prefill multiplies a tall input (one row per prompt token) by the $d times d$
// weights. Middle: decode multiplies a single row by the same weights. The
// weights are read in full both times. (The timeline of the two waits has
// its own figure earlier in the post.)
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let d = 2.6 // weight matrix side
  let wcol = palette.yellow
  let pcol = palette.blue
  let dcol = palette.peach

  let mat(x, y, w, h, col, body) = {
    rect((x, y - h), (x + w, y), fill: col.transparentize(78%), stroke: (
      paint: col,
      thickness: 2pt,
    ))
    content((x + w / 2, y - h / 2), t(body, size: fs.label))
  }
  let op(x, y, s) = content((x, y), t(
    s,
    size: fs.callout,
    fill: palette.subtext0,
  ))

  // ---- prefill
  let y = 0
  // the prompt matrix is at least as tall as its dimension label
  let nlabel = tr[n 行（n 个词元）][n rows (n tokens)]
  let rows = calc.max(3.2, tw(nlabel, size: fs.note) + 0.4)
  content((-0.2, y + 0.3), anchor: "south-west", t(
    tr[预填充：整段提示词一次算完][Prefill: the whole prompt at once],
    size: fs.title,
    fill: pcol,
  ))
  mat(0, y, 1.0, rows, pcol, [])
  // dimension mark on the left: the input has one row per prompt token
  line(
    (-0.25, y),
    (-0.25, y - rows),
    stroke: (paint: pcol, thickness: 1.2pt),
    mark: (start: "|", end: "|"),
  )
  content((-0.55, y - rows / 2), anchor: "south", angle: 90deg, t(
    nlabel,
    size: fs.note,
    fill: pcol,
  ))
  op(1.6, y - rows / 2, [×])
  mat(
    2.2,
    y - (rows - d) / 2,
    d,
    d,
    wcol,
    tr[权重\ $d times d$][weights\ $d times d$],
  )
  op(5.4, y - rows / 2, [$=$])
  mat(6.0, y, 1.0, rows, pcol, [])
  content((7.5, y - rows / 2), anchor: "west", t(
    tr[读一遍权重\ 算 n 个词元][one read of the weights,\ n tokens computed],
    size: fs.note,
    fill: pcol,
  ))

  // ---- decode
  let y2 = -rows - 1.4
  content((-0.2, y2 + 0.3), anchor: "south-west", t(
    tr[解码：每次只算一个新词元][Decode: one new token per step],
    size: fs.title,
    fill: dcol.darken(10%),
  ))
  let rh = 0.32
  mat(0, y2 - (d - rh) / 2, 1.0, rh, dcol, [])
  content((0.5, y2 - (d - rh) / 2 + 0.3), anchor: "south", t(
    tr[1 行][1 row],
    size: fs.note,
  ))
  op(1.6, y2 - d / 2, [×])
  mat(2.2, y2, d, d, wcol, tr[权重\ $d times d$][weights\ $d times d$])
  op(5.4, y2 - d / 2, [$=$])
  mat(6.0, y2 - (d - rh) / 2, 1.0, rh, dcol, [])
  content((7.5, y2 - d / 2), anchor: "west", t(
    tr[同样读一遍权重\ 只算 1 个词元][the same full read,\ only 1 token],
    size: fs.note,
    fill: dcol.darken(10%),
  ))
})
