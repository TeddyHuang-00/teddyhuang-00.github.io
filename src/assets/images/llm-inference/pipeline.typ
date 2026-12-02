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
  let gap = 1.2
  let pad = 0.5
  let tsz = fs.label
  let ssz = fs.note

  let boxes = (
    (tr[文字][Text], tr[今天天气]["The weather"], palette.peach),
    (tr[编号][IDs], tr[47256 …][integers], palette.peach),
    (tr[计算][Compute], tr[模型打分][score candidates], palette.blue),
    (tr[编号][IDs], tr[选出新编号][pick new ID], palette.peach),
    (tr[文字][Text], tr[屏幕上的字][on screen], palette.peach),
  )
  // one width for all boxes: the widest label plus padding
  let w = calc.max(3.0, ..boxes.map(((a, b, _)) => (
    calc.max(tw(a, size: tsz), tw(b, size: ssz)) + 2 * pad
  )))
  let xs = lay-out-row((w,) * boxes.len(), gap: gap)

  for (i, (label, sub, col)) in boxes.enumerate() {
    let x = xs.at(i)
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
    let a = xs.at(i) + w + 0.12
    line((a, 0), (a + gap - 0.24, 0), mark: (end: "stealth"))
  }

  // the new id is appended and fed back in: one token per pass
  let cx = xs.at(2) + w / 2
  let ox = xs.at(3) + w / 2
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
      tr[接到末尾，再算一圈：每圈多一个词元][Append it and go round again: one more token per loop],
      size: fs.note,
      fill: palette.green,
    ),
  )
})
