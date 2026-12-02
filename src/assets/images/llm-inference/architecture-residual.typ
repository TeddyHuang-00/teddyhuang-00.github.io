#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let titles = (
    tr[残差连接][Residual add],
    [mHC],
    tr[注意力残差][AttnRes],
  )
  let equation = [$sum_(j < l) alpha_(l j) u_j$]
  let equation-w = tw(equation, size: 17pt) + 0.82
  let width = calc.max(5.35, equation-w + 2.06, ..titles.map(n => (
    tw(n, size: 17pt) + 0.55
  )))
  let pitch = width + 0.85
  let y = (2.65, 0.42, -1.81)
  let eq-h = calc.max(0.76, th(equation, size: 17pt) + 0.58)
  let state-h = 0.62
  let wire = (paint: p.overlay1, thickness: 1.1pt, cap: "round", join: "round")
  let flow(a, b, color: p.overlay1) = line(a, b, stroke: 1.15pt + color, mark: (
    end: "stealth",
  ))
  let chip(x, y, body, w: 1.13, h: state-h, size: 16pt, tint: p.blue) = {
    rect(
      (x - w / 2, y - h / 2),
      (x + w / 2, y + h / 2),
      radius: 0.09cm,
      stroke: 1pt + tint,
      fill: tint.transparentize(83%),
    )
    content((x, y + 0.09), t(body, size: size))
  }
  let addition(x, y) = {
    circle((x, y), radius: 0.17, stroke: wire)
    line((x - 0.07, y), (x + 0.07, y), stroke: wire)
    line((x, y - 0.07), (x, y + 0.07), stroke: wire)
  }
  for (i, title) in titles.enumerate() {
    content((i * pitch + width / 2, 3.88), t(title, size: 17pt))
  }

  // All three panels show the same three successive blocks.
  let a = 1.43
  for (i, h) in y.enumerate() {
    chip(a, h, [$h_#i$])
    chip(3.57, h - 0.42, [$F_(#(i + 1))$], tint: p.peach)
    line((a + 0.57, h), (3.57, h), (3.57, h - 0.10), stroke: wire)
    line((a, h - 0.31), (a, h - 0.96), stroke: wire)
    line((3.57, h - 0.73), (3.57, h - 1.13), (a + 0.17, h - 1.13), stroke: wire)
    addition(a, h - 1.13)
    let end = if i == 2 { y.last() - 1.60 } else { y.at(i + 1) + 0.32 }
    flow((a, h - 1.31), (a, end))
  }
  chip(a, y.last() - 1.92, [$h_3$])

  let a = pitch + 1.04
  let lanes = (a - 0.46, a, a + 0.46)
  let f = pitch + 3.74
  for x in lanes {
    chip(x, 3.01, [], w: 0.32)
  }
  for (i, h) in y.enumerate() {
    let mix = h - 0.63
    for (j, x) in lanes.enumerate() {
      line((x, h + 0.05), (x, h - 0.24), stroke: 1pt + p.blue)
      for dest in lanes {
        line((x, h - 0.24), (dest, mix - 0.17), stroke: 0.62pt + p.mauve)
      }
      line((x, mix - 0.17), (x, h - 2.18), stroke: 1pt + p.blue)
      line(
        (f - 0.57, h - 0.99),
        (x, h - 1.34 - 0.10 * j),
        stroke: 0.8pt + p.peach,
      )
      circle(
        (x, h - 1.34 - 0.10 * j),
        radius: 0.045,
        fill: p.peach,
        stroke: none,
      )
      line((x, h - 0.13), (f - 0.55, h - 0.99), stroke: 0.6pt + p.blue)
    }
    chip(f, h - 0.99, [$F_(#(i + 1))$], tint: p.peach)
  }

  let origin = 2 * pitch
  let mixer = origin + equation-w / 2
  let store = origin + width - 0.62
  let compute-h = 0.62
  let out-row(h) = h - 1.40
  chip(store, 3.13, [$u_0$])
  for (i, h) in y.enumerate() {
    let formula-y = h - 0.16
    let compute-y = out-row(h)
    chip(
      mixer,
      formula-y,
      equation,
      w: equation-w,
      h: eq-h,
      size: 17pt,
      tint: p.mauve,
    )
    chip(mixer, compute-y, [$F_(#(i + 1))$], h: compute-h, tint: p.peach)
    flow(
      (mixer, formula-y - eq-h / 2 - 0.015),
      (mixer, compute-y + compute-h / 2 + 0.015),
    )
    chip(store, compute-y, [$u_(#(i + 1))$])
    flow((mixer + 0.57, compute-y), (store - 0.57, compute-y), color: p.blue)
    for j in range(i + 1) {
      let from = if j == 0 { 3.13 } else { out-row(y.at(j - 1)) }
      line(
        (store - 0.57, from),
        (mixer + equation-w / 2, formula-y + (j - i / 2) * 0.14),
        stroke: (
          paint: p.mauve,
          thickness: (0.7 + calc.rem(i + j, 3) * 0.4) * 1pt,
        ),
      )
    }
  }
})
