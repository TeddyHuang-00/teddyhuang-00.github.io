#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One token position, three sublayers F1..F3. Each colour is one earlier
// result: the input u0 (blue), F1's output u1 (peach), F2's output u2 (green).
// A bar's segments show, illustratively, how much of each result a state
// carries. The bottom row is what F3 gets to read in each design.
#context cetz.canvas({
  import cetz.draw: *
  let (B, P, G) = (p.blue, p.peach, p.green)
  let bar-w = 3.1
  let bar-h = 0.52
  let f-w = 0.95
  let f-gap = 0.75
  let lane-w = 0.92
  let lane-gap = (bar-w - 3 * lane-w) / 2

  let rows = (
    r0: -1.25,
    f1: -2.35,
    r1: -3.45,
    f2: -4.55,
    r2: -5.65,
    r3: -7.35,
  )

  // A bar split into coloured segments: parts = ((fraction, colour), ...).
  let bar(x, y, w, parts, strong: false) = {
    let cx = x
    for (f, c) in parts {
      rect(
        (cx, y - bar-h / 2),
        (cx + f * w, y + bar-h / 2),
        fill: c.transparentize(30%),
        stroke: none,
      )
      cx += f * w
    }
    rect(
      (x, y - bar-h / 2),
      (x + w, y + bar-h / 2),
      stroke: (if strong { 1.5pt } else { 0.8pt }) + p.overlay2,
    )
  }
  let fbox(x, y, k) = {
    rect(
      (x, y - 0.3),
      (x + f-w, y + 0.3),
      radius: 0.1cm,
      fill: p.surface0.transparentize(40%),
      stroke: 1pt + p.overlay1,
    )
    content((x + f-w / 2, y), t([$F_#k$], size: fs.label))
  }
  let arrow(a, b, color: p.overlay1, width: 1.1pt) = line(
    a,
    b,
    mark: (end: "stealth", fill: color),
    stroke: width + color,
  )
  // Read from the row above into F, write F's output into the row below.
  let step(x, k, out-color, read-x: auto, write-x: auto) = {
    let read-x = if read-x == auto { x + bar-w } else { read-x }
    let write-x = if write-x == auto { x + bar-w } else { write-x }
    let fx = x + bar-w + f-gap
    let fy = rows.at("f" + str(k))
    let above = rows.at("r" + str(k - 1))
    let below = rows.at("r" + str(k))
    fbox(fx, fy, k)
    arrow((read-x + 0.08, above), (fx + 0.2, fy + 0.3))
    arrow(
      (fx + 0.2, fy - 0.3),
      (write-x + 0.08, below),
      color: out-color,
      width: 1.6pt,
    )
  }
  let lanes-x(x) = range(3).map(i => x + i * (lane-w + lane-gap))
  // F3 reads the bottom bar.
  let last(x, parts, sources, weights) = {
    let y = rows.r3
    let target = (x + bar-w / 2, y + bar-h / 2 + 0.05)
    for ((sx, sw), wgt) in sources.zip(weights) {
      line(
        (sx + sw / 2, rows.r2 - bar-h / 2),
        target,
        stroke: (0.5pt + 5pt * wgt) + p.overlay1.transparentize(15%),
      )
    }
    bar(x, y, bar-w, parts, strong: true)
    let fx = x + bar-w + f-gap
    fbox(fx, y, 3)
    arrow((x + bar-w + 0.08, y), (fx - 0.05, y))
  }

  // ---- row labels
  let labels = (
    (rows.r0, tr[输入][Input]),
    (rows.r1, tr[$F_1$ 之后][After $F_1$]),
    (rows.r2, tr[$F_2$ 之后][After $F_2$]),
    (rows.r3, tr[$F_3$ 读到][$F_3$ reads]),
  )
  let label-w = calc.max(..labels.map(((_, b)) => tw(b, size: fs.label)))
  for (y, body) in labels {
    content((label-w, y), t(body, size: fs.label), anchor: "east")
  }

  let titles = (
    tr[普通残差][Residual],
    [mHC],
    tr[注意力残差][AttnRes],
  )
  let col-w = calc.max(
    bar-w + f-gap + f-w,
    ..titles.map(b => tw(b, size: fs.title)),
  )
  let col-gap = 0.7
  let xs = range(3).map(i => label-w + 0.5 + i * (col-w + col-gap))
  for (x, title) in xs.zip(titles) {
    content((x + col-w / 2, 0), t(title, size: fs.title))
  }

  // ---- residual: one running sum
  let x = xs.at(0)
  let states = (
    ((1, B),),
    ((0.5, B), (0.5, P)),
    ((1 / 3, B), (1 / 3, P), (1 / 3, G)),
  )
  for (i, parts) in states.enumerate() {
    bar(x, rows.at("r" + str(i)), bar-w, parts)
  }
  for k in (0, 1) {
    arrow(
      (x + bar-w / 2, rows.at("r" + str(k)) - bar-h / 2),
      (x + bar-w / 2, rows.at("r" + str(k + 1)) + bar-h / 2),
    )
  }
  step(x, 1, P)
  step(x, 2, G)
  last(x, states.at(2), ((x, bar-w),), (0.6,))

  // ---- mHC: three lanes, mixed (purple) before each sublayer
  let x = xs.at(1)
  let lane-states = (
    (((1, B),), ((1, B),), ((1, B),)),
    (((0.7, B), (0.3, P)), ((0.3, B), (0.7, P)), ((0.5, B), (0.5, P))),
    (
      ((0.5, B), (0.2, P), (0.3, G)),
      ((0.15, B), (0.6, P), (0.25, G)),
      ((0.3, B), (0.3, P), (0.4, G)),
    ),
  )
  for (i, lanes) in lane-states.enumerate() {
    for (lx, parts) in lanes-x(x).zip(lanes) {
      bar(lx, rows.at("r" + str(i)), lane-w, parts)
    }
  }
  for k in (0, 1) {
    let y-top = rows.at("r" + str(k)) - bar-h / 2
    let y-bot = rows.at("r" + str(k + 1)) + bar-h / 2
    let ym = rows.at("f" + str(k + 1))
    rect(
      (x - 0.08, ym - 0.17),
      (x + bar-w + 0.08, ym + 0.17),
      radius: 0.08cm,
      fill: p.mauve.transparentize(60%),
      stroke: 0.9pt + p.mauve,
    )
    for lx in lanes-x(x) {
      arrow((lx + lane-w / 2, y-top), (lx + lane-w / 2, y-bot))
    }
  }
  step(x, 1, P)
  step(x, 2, G)
  last(
    x,
    ((0.25, B), (0.46, P), (0.29, G)),
    lanes-x(x).map(lx => (lx, lane-w)),
    (0.2, 0.6, 0.2),
  )

  // ---- AttnRes: every result kept apart, F3 weights them
  let x = xs.at(2)
  let colors = (B, P, G)
  for i in range(3) {
    for (j, lx) in lanes-x(x).enumerate() {
      if j <= i {
        bar(lx, rows.at("r" + str(i)), lane-w, ((1, colors.at(j)),))
      }
    }
  }
  for k in (0, 1) {
    for (j, lx) in lanes-x(x).enumerate() {
      if j <= k {
        arrow(
          (lx + lane-w / 2, rows.at("r" + str(k)) - bar-h / 2),
          (lx + lane-w / 2, rows.at("r" + str(k + 1)) + bar-h / 2),
        )
      }
    }
  }
  let ends = lanes-x(x).map(lx => lx + lane-w)
  step(x, 1, P, read-x: ends.at(0), write-x: ends.at(1))
  step(x, 2, G, read-x: ends.at(1), write-x: ends.at(2))
  last(
    x,
    ((0.15, B), (0.6, P), (0.25, G)),
    lanes-x(x).map(lx => (lx, lane-w)),
    (0.15, 0.6, 0.25),
  )

  // ---- legend
  let keys = (
    (tr[输入 $u_0$][Input $u_0$], B),
    (tr[$F_1$ 的结果 $u_1$][$F_1$ result $u_1$], P),
    (tr[$F_2$ 的结果 $u_2$][$F_2$ result $u_2$], G),
    (tr[混合][Mixing], p.mauve),
  )
  let total = xs.at(2) + col-w
  let lx = legend-xs(
    keys.map(k => k.first()),
    size: fs.note,
    swatch: 0.6,
    gap: 0.9,
  )
  let legend-w = lx.last() + 0.6 + tw(keys.last().first(), size: fs.note)
  let x0 = (total - legend-w) / 2
  for ((body, c), x) in keys.zip(lx) {
    rect(
      (x0 + x, -8.95),
      (x0 + x + 0.42, -8.53),
      fill: c.transparentize(30%),
      stroke: 0.8pt + p.overlay2,
    )
    content((x0 + x + 0.6, -8.74), t(body, size: fs.note), anchor: "west")
  }
})
