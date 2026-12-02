#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// H100 roofline on log-log axes (same scale on both, so the slope is 45°):
// slope = 3.35 TB/s, roof = 989 TFLOPS, ridge at 295 FLOP/Byte.
// Decode sits at 1 FLOP/Byte, i.e. 3.35 TFLOPS.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let lsz = fs.note
  let mem-label = tr[访存受限\ 斜线 = 带宽\ 3.35 TB/s][Memory bound\ slope = bandwidth\ 3.35 TB/s]
  let dec-label = tr[出字（解码）\ 3.35 TFLOPS][Decode\ 3.35 TFLOPS]
  let (wm, hm) = (tw(mem-label, size: lsz), th(mem-label, size: lsz))
  let wd = tw(dec-label, size: lsz)

  // cm per decade, same on both axes. Start at 2.2 and widen the plot until
  // the memory-bound label fits under the slope, right-aligned against the
  // ridge line, without running into the decode label.
  let fits(k) = {
    let c = k * calc.log(3.35, base: 10) // the slope line is y = x + c
    let rx = k * (calc.log(295, base: 10) + 0.5)
    let dx = k * 0.5
    let dy = dx + c
    let left = rx - 0.25 - wm
    let bottom = left + c - 0.3 - hm
    left > dx + 0.2 and (bottom > dy + 0.1 or left > dx + 0.35 + wd + 0.2)
  }
  let k = 2.2
  while not fits(k) { k += 0.1 }
  let px(i) = k * (calc.log(i, base: 10) + 0.5)
  let py(p) = k * (calc.log(p, base: 10) + 0.5)
  let xmax = px(10000)
  let ymax = py(2500)

  // axes
  line(
    (0, 0),
    (xmax + 0.3, 0),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.8pt),
  )
  line(
    (0, 0),
    (0, ymax + 0.3),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.8pt),
  )
  content((xmax / 2, -1.0), anchor: "north", t(
    tr[每搬一个字节配几次运算（FLOP/Byte）][Operations per byte moved (FLOP/Byte)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((-0.5, ymax / 2), anchor: "south", angle: 90deg, t(
    tr[每秒运算（TFLOPS）][Operations per second (TFLOPS)],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // roofline: slope up to the ridge, then flat
  let rx = px(295)
  let ry = py(989)
  line((0, py(3.35 * 0.3162)), (rx, ry), stroke: (
    paint: palette.blue,
    thickness: 3pt,
  ))
  line((rx, ry), (xmax, ry), stroke: (paint: palette.blue, thickness: 3pt))

  // the two regimes
  // memory-bound label: right edge against the ridge line, top just under the slope
  let ml = rx - 0.25 - wm
  content(
    (ml, ml + k * calc.log(3.35, base: 10) - 0.3),
    anchor: "north-west",
    t(mem-label, size: lsz, fill: palette.blue),
  )
  content((xmax, ry + 0.25), anchor: "south-east", t(
    tr[计算受限\ 平顶 = 算力 989 TFLOPS][Compute bound\ roof = 989 TFLOPS],
    size: fs.note,
    fill: palette.blue,
  ))

  // ridge point
  line((rx, ry), (rx, 0), stroke: (
    paint: palette.blue,
    thickness: 1.2pt,
    dash: "dashed",
  ))
  content((rx, -0.2), anchor: "north", t(
    [295],
    size: fs.note,
    fill: palette.blue,
  ))
  circle((rx, ry), radius: 0.13, fill: palette.blue, stroke: none)
  content((rx + 0.2, ry - 0.25), anchor: "north-west", t(
    tr[屋脊点][Ridge point],
    size: fs.note,
    fill: palette.blue,
  ))

  // decode
  let dx = px(1)
  let dy = py(3.35)
  line((dx, dy), (dx, 0), stroke: (
    paint: palette.red,
    thickness: 1.2pt,
    dash: "dashed",
  ))
  content((dx, -0.2), anchor: "north", t([1], size: fs.note, fill: palette.red))
  circle((dx, dy), radius: 0.17, fill: palette.red, stroke: none)
  content((dx + 0.35, dy - 0.15), anchor: "north-west", t(
    dec-label,
    size: lsz,
    fill: palette.red,
  ))

  // the gap to the roof
  line(
    (dx, dy + 0.3),
    (dx, ry - 0.08),
    mark: (end: "stealth", start: "stealth"),
    stroke: (paint: palette.red, thickness: 1.6pt),
  )
  content((dx + 0.25, ry - 0.6), anchor: "north-west", t(
    tr[离算力上限\ 差约 300 倍][≈ 300× below\ the roof],
    size: fs.note,
    fill: palette.red,
  ))

  // batching: 32 requests share one weight read, so the point slides up the slope
  let bx = px(32)
  let by = py(3.35 * 32)
  line(
    (dx + 0.6 - 0.3, dy + 0.6 + 0.3),
    (bx - 0.3 - 0.3, by - 0.3 + 0.3),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 1.6pt, dash: "dashed"),
  )
  circle((bx, by), radius: 0.15, fill: palette.green, stroke: none)
  content((bx + 0.3, by - 0.1), anchor: "north-west", box(
    fill: palette.background,
    inset: 2pt,
    t(
      tr[32 条请求一起解码\ 约 107 TFLOPS][32 requests batched\ ≈ 107 TFLOPS],
      size: lsz,
      fill: palette.green,
    ),
  ))
})
