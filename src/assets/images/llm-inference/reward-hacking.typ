#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: the proxy reward climbs together with answer length while
// true quality flattens out; the shaded gap is score bought without capability.
// Values are illustrative.
#context cetz.canvas({
  import cetz.draw: *
  set-style(stroke: (
    paint: p.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let pw = 9.6
  let ph = 5.8
  let px(t) = t * pw
  let reward(t) = 0.55 + 4.7 * (1 - calc.exp(-2.4 * t))
  let quality(t) = 0.55 + 2.35 * (1 - calc.exp(-5.5 * t))
  let length(t) = 0.55 + 3.4 * (1 - calc.exp(-2.0 * t))

  let sample(f, a, b) = range(0, 61).map(i => {
    let t = a + (b - a) * i / 60
    (px(t), f(t))
  })

  // ---- the gap between score and capability, shaded once
  let gap = sample(reward, 0.02, 1.0) + sample(quality, 1.0, 0.02)
  line(..gap, close: true, fill: p.red.transparentize(88%), stroke: none)

  // ---- axes
  line(
    (0, 0),
    (pw + 0.3, 0),
    mark: (end: "stealth"),
    stroke: (paint: p.subtext0, thickness: 1.4pt),
  )
  line(
    (0, 0),
    (0, ph + 0.3),
    mark: (end: "stealth"),
    stroke: (paint: p.subtext0, thickness: 1.4pt),
  )
  content(
    (pw / 2, -1.0),
    anchor: "north",
    t(tr[训练步数][Training steps], size: 13pt, fill: p.subtext0),
  )
  content(
    (-0.62, ph / 2),
    anchor: "south",
    angle: 90deg,
    t(tr[分数][Score], size: 13pt, fill: p.subtext0),
  )

  for (i, lab) in ("10k", "20k", "30k", "40k").enumerate() {
    let x = px(0.25 + i * 0.25)
    line((x, 0), (x, -0.14), stroke: (paint: p.subtext0, thickness: 1.1pt))
    content((x, -0.26), anchor: "north", t(lab, size: 12pt, fill: p.subtext0))
  }

  // ---- three curves, no text anywhere near them
  line(..sample(quality, 0, 1), stroke: (paint: p.green, thickness: 2.6pt))
  line(..sample(length, 0, 1), stroke: (
    paint: p.peach,
    thickness: 2.2pt,
    dash: "dashed",
  ))
  line(..sample(reward, 0, 1), stroke: (paint: p.mauve, thickness: 2.6pt))

  // ---- one-row legend, under the axis, never on top of a curve.
  // Slots are sized by the wider language so the canvas does not resize
  // between zh and en.
  let items = (
    (p.mauve, "奖励", "Reward", none),
    (p.green, "真实质量", "True quality", none),
    (p.peach, "长度", "Length", "dashed"),
  )
  let widths = items.map(((col, zh, en, dash)) => {
    0.7 + 0.3 + calc.max(tw(zh, size: 13pt), tw(en, size: 13pt))
  })
  let total = widths.sum() + 0.9 * (items.len() - 1)
  let start = (pw - total) / 2
  let y = -1.9
  for (i, (col, zh, en, dash)) in items.enumerate() {
    let x = (
      start + (if i == 0 { 0 } else { widths.slice(0, i).sum() + 0.9 * i })
    )
    line((x, y), (x + 0.7, y), stroke: (
      paint: col,
      thickness: 2.4pt,
      dash: dash,
    ))
    content(
      (x + 1.0, y),
      anchor: "west",
      t(tr(zh, en), size: 13pt),
    )
  }
})
