#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: five samples cover more answers, the vote picks the one three
// of them agree on, and the weights never move. The padlock and the fact that
// no arrow ever returns into the weight block carry the last clause.
#context cetz.canvas({
  import cetz.draw: *
  set-style(stroke: (
    paint: p.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  // Size every block from the wider of its two labels, so zh and en lay out
  // the same and neither overflows.
  let w2(zh, en, size: fs.label) = calc.max(tw(zh, size: size), tw(
    en,
    size: size,
  ))
  let wire = (paint: p.overlay1, thickness: 1.4pt, cap: "round", join: "round")

  // ---- the frozen weights: nothing flows back into this block
  let ww = calc.max(w2("权重", "Weights") + 0.9, 2.6)
  let wx = 1.7
  rect(
    (wx - ww / 2, -1.2),
    (wx + ww / 2, 1.2),
    radius: 0.14cm,
    fill: p.blue.transparentize(90%),
    stroke: 1.8pt + p.blue,
  )
  line(
    (wx - 0.15, 0.28),
    (wx - 0.15, 0.50),
    (wx + 0.15, 0.50),
    (wx + 0.15, 0.28),
    stroke: 1.4pt + p.blue,
  )
  rect(
    (wx - 0.25, -0.04),
    (wx + 0.25, 0.28),
    radius: 0.05cm,
    fill: p.blue.transparentize(12%),
    stroke: none,
  )
  content((wx, -0.64), t(tr[权重][Weights], size: fs.label))
  // the second half of the claim, said once, in words
  content(
    (wx, -1.52),
    anchor: "north",
    t(tr[冻结][Frozen], size: fs.note, fill: p.subtext0),
  )

  // ---- five sampled answers out of the same weights
  let cx0 = 6.5
  let cw = 2.3
  let ch = 1.4
  let ys = (3.7, 1.85, 0, -1.85, -3.7)
  let vals = ("42", "17", "42", "42", "8")
  let hit = (true, false, true, true, false)

  rect(
    (cx0 - 0.32, -4.87),
    (cx0 + cw + 0.32, 4.87),
    radius: 0.2cm,
    fill: p.blue.transparentize(95%),
    stroke: none,
  )
  content(
    (cx0 + cw / 2, 5.1),
    anchor: "south",
    t(tr[采样][Sample], size: fs.note, fill: p.blue),
  )
  for (i, y) in ys.enumerate() {
    let col = if hit.at(i) { p.green } else { p.overlay1 }
    line(
      (wx + ww / 2 + 0.04, 0),
      (cx0 - 0.07, y),
      stroke: (paint: col, thickness: 1.3pt),
      mark: (end: "stealth"),
    )
    rect(
      (cx0, y - ch / 2),
      (cx0 + cw, y + ch / 2),
      radius: 0.1cm,
      fill: col.transparentize(78%),
      stroke: 1.6pt + col,
    )
    content(
      (cx0 + cw / 2, y),
      t(vals.at(i), size: fs.label, fill: if hit.at(i) {
        p.green
      } else {
        p.text
      }),
    )
  }

  // ---- all five feed one tally: a bus, not five crossing arrows
  let bus = 9.45
  for y in ys {
    line((cx0 + cw + 0.05, y), (bus, y), stroke: 1pt + p.overlay0)
  }
  line((bus, ys.first()), (bus, ys.last()), stroke: 1pt + p.overlay0)
  line(
    (bus, 0),
    (10.33, 0),
    stroke: wire,
    mark: (end: "stealth"),
  )

  // ---- the vote: three for 42, one each for 17 and 8
  let vx = 10.4
  let vw = 3.0
  let vh = 2.2
  rect(
    (vx, -vh),
    (vx + vw, vh),
    radius: 0.14cm,
    fill: p.mauve.transparentize(93%),
    stroke: 1.8pt + p.mauve,
  )
  content(
    (vx + vw / 2, vh + 0.25),
    anchor: "south",
    t(tr[投票][Vote], size: fs.label),
  )
  let bars = (
    (2.0, p.green, "42"),
    (0.66, p.overlay1, "17"),
    (0.66, p.overlay1, "8"),
  )
  for (i, (len, col, val)) in bars.enumerate() {
    let by = 1.32 - i * 1.32
    rect(
      (vx + 0.22, by - 0.26),
      (vx + 0.22 + len, by + 0.26),
      radius: 0.06cm,
      fill: col,
      stroke: none,
    )
    content(
      (vx + 0.22 + len + 0.16, by),
      anchor: "west",
      t(val, size: fs.note, fill: if i == 0 { p.green } else { p.subtext0 }),
    )
  }

  // ---- the answer the vote lands on
  let aw = calc.max(w2("答案", "Answer") + 0.9, 2.4)
  let ax = vx + vw + 0.75
  line((vx + vw + 0.05, 0), (ax - 0.07, 0), stroke: wire, mark: (
    end: "stealth",
  ))
  rect(
    (ax, -1.2),
    (ax + aw, 1.2),
    radius: 0.14cm,
    fill: p.green.transparentize(86%),
    stroke: 1.8pt + p.green,
  )
  content((ax + aw / 2, 0.48), t(tr[答案][Answer], size: fs.label))
  content((ax + aw / 2, -0.52), t("42", size: fs.callout, fill: p.green))
})
