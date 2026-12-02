#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: the reward is a proxy. As optimization runs on, the proxy
// score keeps climbing while true preference peaks and then falls.
// Values are illustrative; the shape is the claim.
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
  let px(t) = t * pw
  let proxy(t) = 5.1 * (1 - calc.exp(-2.2 * t))
  let truth(t) = 6.4 * (1 - calc.exp(-4.4 * t)) * calc.exp(-1.55 * t * t)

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
    size: 13pt,
    fill: p.subtext0,
  ))
  content((pw / 2, -0.95), anchor: "north", t(
    tr[优化步数][Optimization steps],
    size: 13pt,
    fill: p.subtext0,
  ))

  // four ticks; numbers read the same in both languages
  for (i, lab) in (
    (0.20, tr[10k][10k]),
    (0.40, tr[20k][20k]),
    (0.60, tr[30k][30k]),
    (0.80, tr[40k][40k]),
  ) {
    let x = px(i)
    line((x, 0), (x, -0.15), stroke: (paint: p.subtext0, thickness: 1.4pt))
    content((x, -0.25), anchor: "north", t(lab, size: 12pt, fill: p.subtext0))
  }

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
    size: 13pt,
    fill: p.red,
  ))

  // legend, right of the plot so nothing sits on a curve
  let legend(y, col, body) = {
    line(
      (pw + 0.55, y),
      (pw + 1.15, y),
      stroke: (paint: col, thickness: 2.4pt),
    )
    content((pw + 1.3, y), anchor: "west", t(body, size: 13pt))
  }
  legend(3.4, p.mauve, tr[代理奖励][Proxy reward])
  legend(2.75, p.green, tr[真实偏好][True preference])
})
