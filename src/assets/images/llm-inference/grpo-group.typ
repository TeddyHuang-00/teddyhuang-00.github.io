#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// GRPO's group baseline on two questions, 8 sampled answers each.
// The verifier gives 1 (correct) or 0. Each answer is scored against its
// group's mean: r - mean. (GRPO also divides by the group's standard
// deviation; that rescales the numbers but not their signs.)
//   Question A: 3 of 8 correct, mean 0.375 -> +0.63 / -0.38
//   Question B: 8 of 8 correct, mean 1     -> 0 everywhere: nothing to learn
#context cetz.canvas({
  import cetz.draw: *

  let rows = (
    (tr[题 A][Question A], (1, 0, 0, 1, 0, 0, 1, 0)),
    (tr[题 B][Question B], (1, 1, 1, 1, 1, 1, 1, 1)),
  )
  let lab-size = fs.label
  let num = fs.note
  let cw = tw([−0.38], size: num) + 0.3
  let ch = 0.95
  let gap = 0.12
  let label-w = (
    calc.max(
      ..rows.map(r => tw(r.at(0), size: lab-size)),
      tw(tr[答对？][Correct?], size: num),
      tw(tr[比平均][vs. mean], size: num),
    )
      + 0.5
  )
  let x0 = label-w
  let xs = range(8).map(i => x0 + i * (cw + gap))
  let x-end = xs.last() + cw
  let fmt(v) = {
    let s = str(calc.round(calc.abs(v), digits: 2))
    if v > 0.001 { "+" + s } else if v < -0.001 { "−" + s } else { "0" }
  }

  for (r, (name, rewards)) in rows.enumerate() {
    let top = -r * 3.6
    let mean = rewards.sum() / rewards.len()
    content((0, top + 0.5), anchor: "west", t(
      name,
      size: lab-size,
      weight: "bold",
    ))
    content((x-end, top + 0.5), anchor: "east", t(
      if mean == 1 {
        tr[组平均 1 · 没有信号][group mean 1 · no signal]
      } else {
        tr[组平均 #str(mean)][group mean #str(mean)]
      },
      size: num,
      fill: if mean == 1 { palette.red } else { palette.subtext0 },
    ))

    // verifier: correct or not
    let y1 = top - 0.2 - ch
    content((0, y1 + ch / 2), anchor: "west", t(
      tr[答对？][Correct?],
      size: num,
      fill: palette.subtext0,
    ))
    // relative to the group mean
    let y2 = y1 - gap - ch
    content((0, y2 + ch / 2), anchor: "west", t(
      tr[比平均][vs. mean],
      size: num,
      fill: palette.subtext0,
    ))
    for (i, rw) in rewards.enumerate() {
      let x = xs.at(i)
      let ok = rw == 1
      let col = if ok { palette.green } else { palette.red }
      rect(
        (x, y1),
        (x + cw, y1 + ch),
        radius: 0.1,
        fill: col.transparentize(85%),
        stroke: (
          paint: col,
          thickness: 1.4pt,
        ),
      )
      content((x + cw / 2, y1 + ch / 2), t(
        if ok { [✓ 1] } else { [✗ 0] },
        size: num,
        fill: col,
      ))
      let a = rw - mean
      let acol = if a > 0.001 {
        palette.green
      } else if a < -0.001 {
        palette.red
      } else {
        palette.overlay1
      }
      rect((x, y2), (x + cw, y2 + ch), radius: 0.1, fill: none, stroke: (
        paint: acol,
        thickness: 1.4pt,
        dash: if a == 0 { "dashed" } else { none },
      ))
      content((x + cw / 2, y2 + ch / 2), t(fmt(a), size: num, fill: acol))
    }
  }
})
