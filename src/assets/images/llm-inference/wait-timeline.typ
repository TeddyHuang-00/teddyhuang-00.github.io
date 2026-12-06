#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// One request on a time axis: queue, prefill, then one decode step per token.
// TTFT spans everything up to the first token; TPOT is the gap between two
// neighbouring tokens. Lengths are illustrative.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let bh = 0.8
  let lsz = fs.label
  let toks = if lang == "zh" {
    ([很], [好], [，], [适], [合], [出], [门])
  } else {
    ([is], [nice], [,], [good], [for], [a], [walk])
  }
  let qlabel = tr[排队][queue]
  let plabel = tr[预填充][prefill]
  let sw = calc.max(1.0, ..toks.map(k => tw(k, size: fs.label) + 0.2))
  // segment widths come from their labels; decode steps fit the widest token
  let qw = tw(qlabel, size: lsz) + 0.6
  // prefill is drawn long on purpose: it is the long wait
  let pw = calc.max(tw(plabel, size: lsz) + 0.8, 2.6 * sw)
  // slight jitter: not every token takes exactly as long
  let steps = (1.05, 0.95, 1.1, 1.0, 0.92, 1.05).map(f => f * sw)

  // segments
  rect((0, 0), (qw, bh), fill: palette.overlay0.transparentize(70%), stroke: (
    paint: palette.overlay0,
    thickness: 1.6pt,
  ))
  content((qw / 2, bh / 2), t(qlabel, size: lsz))
  rect((qw, 0), (qw + pw, bh), fill: palette.blue.transparentize(78%), stroke: (
    paint: palette.blue,
    thickness: 1.8pt,
  ))
  content((qw + pw / 2, bh / 2), t(plabel, size: lsz))
  let x = qw + pw
  let ticks = (x,)
  for (i, w) in steps.enumerate() {
    rect((x, 0), (x + w, bh), fill: palette.peach.transparentize(75%), stroke: (
      paint: palette.peach,
      thickness: 1.6pt,
    ))
    x += w
    ticks.push(x)
  }
  let end = x

  // tokens appear on screen at the end of prefill and of each decode step
  for (i, tx) in ticks.slice(0, toks.len()).enumerate() {
    line((tx, bh + 0.05), (tx, bh + 0.45), stroke: (
      paint: palette.green,
      thickness: 1.6pt,
    ))
    content((tx, bh + 0.85), t(toks.at(i), size: fs.label, fill: palette.green))
  }

  // time axis
  line(
    (-0.2, -0.35),
    (end + 0.8, -0.35),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.6pt),
  )
  content((end + 0.9, -0.35), anchor: "west", t(
    tr[时间][time],
    size: fs.note,
    fill: palette.subtext0,
  ))
  line((0, -0.2), (0, -0.5), stroke: (
    paint: palette.subtext0,
    thickness: 1.6pt,
  ))
  content((0, -0.65), anchor: "north", t(
    tr[按下回车][press Enter],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content(((qw + pw + end) / 2, -0.65), anchor: "north", t(
    tr[解码][decode],
    size: lsz,
    fill: palette.peach.darken(15%),
  ))

  // brackets
  let bracket(x0, x1, y, label, col) = {
    line((x0, y + 0.2), (x0, y), (x1, y), (x1, y + 0.2), stroke: (
      paint: col,
      thickness: 2pt,
    ))
    content(((x0 + x1) / 2, y - 0.2), anchor: "north", t(
      label,
      size: lsz,
      fill: col,
    ))
  }
  let by = -1.6
  bracket(0, qw + pw, by, tr[首字延迟][TTFT], palette.blue)
  bracket(ticks.at(3), ticks.at(4), by, tr[每输出词元耗时][TPOT], palette.red)
})
