#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// Gao, Schulman, Hilton 2022: the further RL pushes the policy from where it
// started (x = d = sqrt(KL) to the initial policy, their axis), the higher the
// proxy reward model scores it, while the gold reward follows their fitted RL
// form R(d) = d (alpha - beta ln d): it rises, peaks, then falls.
// Coefficients are illustrative; the axis and the functional form are theirs.
#context cetz.canvas({
  import cetz.draw: *
  set-style(stroke: (
    paint: p.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let pw = 8.0
  let ph = 5.6
  // t in 0..1 maps to d in 0..dmax
  let dmax = 7.0
  let ys = ph / 6.0
  let px(t) = t * pw
  let form(d, a, b) = if d <= 0 { 0 } else { d * (a - b * calc.ln(d)) }
  let proxy(t) = ys * form(t * dmax, 1.0, 0.1)
  let truth(t) = ys * 2.2 * form(t * dmax, 1.0, 0.5)

  // sample both curves once, so the peak marker sits on the drawn polyline
  let n = 200
  let ts = range(0, n + 1).map(i => i / n)
  let peak-i = range(1, n + 1).fold(
    0,
    (best, i) => if truth(ts.at(i)) > truth(ts.at(best)) { i } else { best },
  )
  let peak = ts.at(peak-i)

  // the over-optimized region starts at the true peak
  rect(
    (px(peak), 0),
    (pw + 0.02, ph),
    fill: p.red.transparentize(90%),
    stroke: none,
  )

  // axes
  line(
    (0, 0),
    (pw + 0.28, 0),
    mark: (end: "stealth"),
    stroke: (paint: p.subtext0, thickness: 1.6pt),
  )
  line(
    (0, 0),
    (0, ph + 0.35),
    mark: (end: "stealth"),
    stroke: (paint: p.subtext0, thickness: 1.6pt),
  )
  content((-0.12, ph + 0.42), anchor: "south-west", t(
    tr[分数][Score],
    size: fs.note,
    fill: p.subtext0,
  ))
  content((pw / 2, -0.3), anchor: "north", align(center, t(
    tr[离初始模型的距离 √KL][Distance from the\ initial model, √KL],
    size: fs.note,
    fill: p.subtext0,
  )))

  // the two curves
  let curve(f) = range(0, n + 1).map(i => {
    let t = ts.at(i)
    (px(t), f(t))
  })
  line(..curve(proxy), stroke: (paint: p.mauve, thickness: 2.4pt))
  line(..curve(truth), stroke: (paint: p.green, thickness: 2.4pt))

  // the peak: where more optimization stops helping
  line(
    (px(peak), 0),
    (px(peak), truth(peak)),
    stroke: (paint: p.red, thickness: 1.2pt, dash: "dashed"),
  )
  circle((px(peak), truth(peak)), radius: 0.08, fill: p.red, stroke: none)
  content((pw + 0.06, ph + 0.42), anchor: "south-east", t(
    tr[过优化][Over-optimized],
    size: fs.note,
    fill: p.red,
  ))

  // legend, right of the plot so nothing sits on a curve
  let legend(y, col, body) = {
    line(
      (pw + 0.55, y),
      (pw + 1.15, y),
      stroke: (paint: col, thickness: 2.4pt),
    )
    content((pw + 1.3, y), anchor: "west", t(body, size: fs.note))
  }
  legend(3.4, p.mauve, tr[代理奖励][Proxy reward])
  legend(2.75, p.green, tr[基准奖励模型][Gold reward model])
})
