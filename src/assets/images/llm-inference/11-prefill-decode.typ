#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Top: prefill multiplies a tall input (one row per prompt token) by the d×d
// weights. Middle: decode multiplies a single row by the same weights. The
// weights are read in full both times. Bottom: the timeline the user sees.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let d = 2.6 // weight matrix side
  let wcol = palette.yellow
  let pcol = palette.blue
  let dcol = palette.peach

  let mat(x, y, w, h, col, body) = {
    rect((x, y - h), (x + w, y), fill: col.transparentize(78%), stroke: (paint: col, thickness: 2pt))
    content((x + w / 2, y - h / 2), t(body, size: 13pt))
  }
  let op(x, y, s) = content((x, y), t(s, size: 22pt, fill: palette.subtext0))

  // ---- prefill
  let y = 0
  // the prompt matrix is at least as tall as its dimension label
  let nlabel = tr[n 行（n 个词元）][n rows (n tokens)]
  let rows = calc.max(3.2, tw(nlabel, size: 13pt) + 0.4)
  content((-0.2, y + 0.3), anchor: "south-west", t(tr[预填充：整段提示词一次算完][Prefill: the whole prompt at once], size: 16pt, fill: pcol))
  mat(0, y, 1.0, rows, pcol, [])
  // dimension mark on the left: the input has one row per prompt token
  line((-0.25, y), (-0.25, y - rows), stroke: (paint: pcol, thickness: 1.2pt), mark: (start: "|", end: "|"))
  content((-0.55, y - rows / 2), anchor: "south", angle: 90deg, t(nlabel, size: 13pt, fill: pcol))
  op(1.6, y - rows / 2, [×])
  mat(2.2, y - (rows - d) / 2, d, d, wcol, tr[权重\ d×d][weights\ d×d])
  op(5.4, y - rows / 2, [=])
  mat(6.0, y, 1.0, rows, pcol, [])
  content((7.5, y - rows / 2), anchor: "west", t(tr[读一遍权重\ 算 n 个词元][one read of the weights,\ n tokens computed], size: 14pt, fill: pcol))

  // ---- decode
  let y2 = -rows - 1.4
  content((-0.2, y2 + 0.3), anchor: "south-west", t(tr[解码：每次只算一个新词元][Decode: one new token per step], size: 16pt, fill: dcol.darken(10%)))
  let rh = 0.32
  mat(0, y2 - (d - rh) / 2, 1.0, rh, dcol, [])
  content((0.5, y2 - (d - rh) / 2 + 0.3), anchor: "south", t(tr[1 行][1 row], size: 13pt))
  op(1.6, y2 - d / 2, [×])
  mat(2.2, y2, d, d, wcol, tr[权重\ d×d][weights\ d×d])
  op(5.4, y2 - d / 2, [=])
  mat(6.0, y2 - (d - rh) / 2, 1.0, rh, dcol, [])
  content((7.5, y2 - d / 2), anchor: "west", t(tr[同样读一遍权重\ 只算 1 个词元][the same full read,\ only 1 token], size: 14pt, fill: dcol.darken(10%)))

  // ---- timeline
  let ty = y2 - 5.5
  let th = 0.6
  content((-0.2, ty + 1.75), anchor: "south-west", t(tr[屏幕前感受到的两段等待][The two waits the user sees], size: 16pt, fill: palette.subtext0))
  let pw = 4.2
  rect((0, ty), (pw, ty + th), fill: pcol.transparentize(70%), stroke: (paint: pcol, thickness: 1.6pt))
  content((pw / 2, ty + th / 2), t(tr[预填充][prefill], size: 13pt))
  let sw = 0.62
  for i in range(9) {
    let x = pw + 0.12 + i * (sw + 0.1)
    rect((x, ty), (x + sw, ty + th), fill: dcol.transparentize(70%), stroke: (paint: dcol, thickness: 1.4pt))
  }
  let tend = pw + 0.12 + 9 * (sw + 0.1)
  line((0, ty - 0.25), (tend + 0.4, ty - 0.25), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.2pt))
  content((tend + 0.5, ty - 0.25), anchor: "west", t(tr[时间][time], size: 13pt, fill: palette.subtext0))

  // TTFT bracket (above)
  let br(a, b, yb, up, col, body) = {
    let s = if up { 1 } else { -1 }
    line((a, yb), (a, yb + s * 0.25), (b, yb + s * 0.25), (b, yb), stroke: (paint: col, thickness: 1.3pt))
    content(((a + b) / 2, yb + s * 0.35), anchor: if up { "south" } else { "north" }, t(body, size: 13pt, fill: col))
  }
  br(0, pw + 0.06, ty + th + 0.1, true, pcol, tr[首字延迟 TTFT（还要加上排队）][TTFT (plus queueing)])
  let g0 = pw + 0.12 + 3 * (sw + 0.1)
  br(g0, g0 + sw, ty - 0.4, false, dcol.darken(10%), tr[每词元耗时 TPOT：相邻两个词元的间隔][TPOT: gap between two tokens])
})
