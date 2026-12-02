#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// Left: absolute position vectors are added to content, so shifting both
// tokens changes what gets compared. Right: RoPE turns q and k by an angle
// proportional to position (18° per position), so only the gap survives.
#context cetz.canvas({
  import cetz.draw: *
  let rows = (-0.85, -3.75)
  let box-h = 0.9

  // ---- left: absolute position
  let left-labels = (
    ([$x_2 + p_2$], [$x_5 + p_5$], [$s$]),
    ([$x_12 + p_12$], [$x_15 + p_15$], [$s'$ #tr[可能][may] $!= s$]),
  )
  let bw = (
    calc.max(..left-labels.map(r => calc.max(
      tw(r.at(0), size: fs.label),
      tw(r.at(1), size: fs.label),
    )))
      + 0.5
  )
  let dot-gap = 0.62
  let score-w = calc.max(..left-labels.map(r => tw(
    [$= #r.at(2)$],
    size: fs.label,
  )))
  let left-w = 2 * bw + dot-gap + 0.3 + score-w
  let lx = 0
  for (i, y) in rows.enumerate() {
    let (a, b, s) = left-labels.at(i)
    for (j, body) in ((0, a), (1, b)) {
      let x0 = lx + j * (bw + dot-gap)
      rect(
        (x0, y - box-h / 2),
        (x0 + bw, y + box-h / 2),
        radius: 0.13cm,
        fill: (p.peach, p.blue).at(j).transparentize(86%),
        stroke: 1.1pt + (p.peach, p.blue).at(j),
      )
      content((x0 + bw / 2, y), t(body, size: fs.label))
    }
    content((lx + bw + dot-gap / 2, y), t([$dot$], size: fs.label))
    content(
      (lx + 2 * bw + dot-gap + 0.3, y),
      t([$= #s$], size: fs.label, fill: if i == 1 { p.red } else { p.mauve }),
      anchor: "west",
    )
  }

  // ---- right: rotary position
  let r = 0.82
  let right-labels = (
    ((5, 90deg), (2, 36deg)),
    ((15, 270deg), (12, 216deg)),
  )
  let tag-w = calc.max(
    tw([$Q_15$ $270 degree$], size: fs.label),
    tw([$K_12$ $216 degree$], size: fs.label),
  )
  let right-w = 2 * r + 0.6 + tag-w
  let gap = 1.6
  let rx = left-w + gap
  let xc = rx + r
  for (i, y) in rows.enumerate() {
    let ((qp, qa), (kp, ka)) = right-labels.at(i)
    circle((xc, y), radius: r, stroke: 1pt + p.overlay0)
    let arc = range(13).map(j => {
      let a = ka + (qa - ka) * j / 12
      (xc + 0.46 * calc.cos(a), y + 0.46 * calc.sin(a))
    })
    line(..arc, stroke: 1.3pt + p.mauve)
    for (a, color) in ((qa, p.blue), (ka, p.peach)) {
      line(
        (xc, y),
        (xc + 0.8 * calc.cos(a), y + 0.8 * calc.sin(a)),
        mark: (end: "stealth"),
        stroke: 2.0pt + color,
      )
    }
    let tx = xc + r + 0.6
    content(
      (tx, y + 0.56),
      t(
        [$Q_#qp$ $#calc.round(qa / 1deg) degree$],
        size: fs.label,
        fill: p.blue,
      ),
      anchor: "west",
    )
    content(
      (tx, y - 0.02),
      t(
        [$K_#kp$ $#calc.round(ka / 1deg) degree$],
        size: fs.label,
        fill: p.peach,
      ),
      anchor: "west",
    )
    content(
      (tx, y - 0.56),
      t([$Delta = 54 degree$], size: fs.label, fill: p.mauve),
      anchor: "west",
    )
  }

  // ---- titles and shift arrows
  let shift = tr[同时 +10][Both +10]
  for (cx, title, ax) in (
    (
      lx + left-w / 2,
      tr[绝对位置编码][Absolute position],
      lx + bw + dot-gap / 2,
    ),
    (rx + right-w / 2, tr[旋转位置编码][Rotary position], xc),
  ) {
    content((cx, 0.55), t(title, size: fs.title))
    line(
      (ax, rows.first() - (if ax == xc { r + 0.12 } else { box-h / 2 + 0.1 })),
      (ax, rows.last() + (if ax == xc { r + 0.12 } else { box-h / 2 + 0.1 })),
      mark: (end: "stealth"),
      stroke: 1.2pt + p.overlay1,
    )
    content(
      (ax + 0.22, (rows.first() + rows.last()) / 2),
      t(shift, size: fs.note),
      anchor: "west",
    )
  }
})
