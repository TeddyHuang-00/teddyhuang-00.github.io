#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// Success rate falls with difficulty; the strip below plots the slope. The
// slope is zero at both flat ends, so only the middle band produces a useful
// gradient. The sampling marker sits where that gradient peaks.
#context cetz.canvas({
  import cetz.draw: *
  let x0 = 1.6
  let x1 = 14.6
  let ytop = 4.6
  let bx(u) = x0 + u * (x1 - x0)
  let sig(u) = ytop / (1 + calc.exp(11 * (u - 0.5)))
  let grad(u) = {
    let e = calc.exp(11 * (u - 0.5))
    4 * e / ((1 + e) * (1 + e))
  }
  let bands = (
    (0.0, 0.30, p.overlay0, p.subtext0, tr[太容易][Too easy]),
    (0.30, 0.70, p.green, p.green, tr[可学习][Learnable]),
    (0.70, 1.0, p.red, p.red, tr[太难][Too hard]),
  )
  for (u0, u1, tint, ink, name) in bands {
    rect(
      (bx(u0), 0),
      (bx(u1), ytop),
      fill: tint.transparentize(90%),
      stroke: none,
    )
    content(
      (bx((u0 + u1) / 2), ytop + 0.18),
      anchor: "south",
      t(name, size: 13pt, fill: ink),
    )
  }

  // axes
  line((x0, 0), (x1 + 0.35, 0), stroke: 1.5pt + p.subtext0, mark: (
    end: "stealth",
  ))
  line((x0, 0), (x0, ytop + 0.35), stroke: 1.5pt + p.subtext0, mark: (
    end: "stealth",
  ))
  for (y, lab) in ((0, tr[$0$][$0$]), (ytop, tr[$1$][$1$])) {
    line((x0 - 0.14, y), (x0, y), stroke: 1.2pt + p.subtext0)
    content((x0 - 0.24, y), anchor: "east", t(
      lab,
      size: 12pt,
      fill: p.subtext0,
    ))
  }
  content(
    (x0 - 0.9, ytop / 2),
    anchor: "south",
    angle: 90deg,
    t(tr[成功率][Success rate], size: 12pt, fill: p.subtext0),
  )
  content(
    (x1 + 0.3, -0.32),
    anchor: "north-east",
    t(tr[难度][Difficulty], size: 12pt, fill: p.subtext0),
  )

  // success rate against difficulty
  let pts = range(81).map(i => {
    let u = i / 80
    (bx(u), sig(u))
  })
  line(..pts, stroke: 2.6pt + p.blue)

  // gradient strip: flat at both ends, a single hump in the middle
  rect(
    (x0, -2.3),
    (x1, -1.3),
    fill: p.overlay0.transparentize(96%),
    stroke: none,
  )
  let n = 80
  let bw = (x1 - x0) / n
  for i in range(n) {
    let u = (i + 0.5) / n
    rect(
      (bx(u) - bw * 0.38, -2.3),
      (bx(u) + bw * 0.38, -2.3 + 0.85 * grad(u)),
      fill: p.blue.transparentize(68%),
      stroke: none,
    )
  }
  line((x0, -2.3), (x1, -2.3), stroke: 1pt + p.overlay1)
  content(
    (x0 + 0.05, -0.92),
    anchor: "west",
    t(tr[梯度][Gradient], size: 12pt, fill: p.subtext0),
  )
  content(
    (x0, -2.52),
    anchor: "north",
    t(tr[$0$][$0$], size: 10pt, fill: p.subtext0),
  )
  content(
    (x1, -2.52),
    anchor: "north",
    t(tr[$1$][$1$], size: 10pt, fill: p.subtext0),
  )

  // the steepest point is also the gradient peak
  let sx = bx(0.5)
  let sy = sig(0.5)
  line(
    (sx, sy - 0.18),
    (sx, -1.45),
    stroke: (paint: p.blue, thickness: 1pt, dash: "dashed"),
  )
  circle((sx, sy), radius: 0.13, fill: p.blue, stroke: none)
  circle((sx, -1.45), radius: 0.07, fill: p.blue, stroke: none)
  content(
    (sx - 0.35, sy - 0.02),
    anchor: "south-east",
    t(tr[采样点][Sample here], size: 12.5pt, fill: p.blue),
  )
})
