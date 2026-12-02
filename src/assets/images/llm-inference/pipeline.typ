#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Four conversions on one line: text -> ids -> compute -> ids -> text.
// Only the compute box loops: every pass produces one more token.
// Box widths follow their labels, so both languages fit.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let h = 1.9
  let gap = 0.75
  let pad = 0.3
  let tsz = fs.label
  let ssz = fs.note

  let boxes = (
    (tr[文字][Text], tr[今天天气]["Weather"], palette.peach),
    (tr[编号][IDs], [47256 …], palette.peach),
    (tr[计算][Compute], tr[模型打分][model scores], palette.blue),
    (tr[编号][IDs], tr[选出新编号][next ID], palette.peach),
    (tr[文字][Text], tr[屏幕上的字][shown], palette.peach),
  )
  // each box as wide as its own labels
  let ws = boxes.map(((a, b, _)) => calc.max(
    2.4,
    calc.max(tw(a, size: tsz), tw(b, size: ssz)) + 2 * pad,
  ))
  let xs = lay-out-row(ws, gap: gap)

  for (i, (label, sub, col)) in boxes.enumerate() {
    let x = xs.at(i)
    let w = ws.at(i)
    rect(
      (x, -h / 2),
      (x + w, h / 2),
      radius: 0.24cm,
      fill: col.transparentize(84%),
      stroke: (paint: col, thickness: 2.2pt),
    )
    content((x + w / 2, 0.22), t(label, size: tsz))
    content((x + w / 2, -0.42), t(sub, size: ssz, fill: palette.subtext0))
  }

  for i in range(4) {
    let a = xs.at(i) + ws.at(i) + 0.1
    line((a, 0), (xs.at(i + 1) - 0.1, 0), mark: (end: "stealth"))
  }

  // the new id is appended and fed back in: one token per pass
  let cx = xs.at(2) + ws.at(2) / 2
  let ox = xs.at(3) + ws.at(3) / 2
  line(
    (ox, -h / 2 - 0.1),
    (ox, -h / 2 - 0.9),
    (cx, -h / 2 - 0.9),
    (cx, -h / 2 - 0.12),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2.2pt),
  )
  content(
    ((cx + ox) / 2, -h / 2 - 1.05),
    anchor: "north",
    t(
      tr[接到末尾，再算一圈：每圈多一个词元][Append it and go again: one token per loop],
      size: fs.note,
      fill: palette.green,
    ),
  )
})
