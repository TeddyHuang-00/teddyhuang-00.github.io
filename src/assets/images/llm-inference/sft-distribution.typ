#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: SFT moves the output distribution right, into the
// instruction zone, at the same height on the knowledge axis. The movement is
// format/tone; the instruction zone above the model's ceiling stays empty, so
// no new knowledge is added.
#context cetz.canvas({
  import cetz.draw: *
  let ink = p.overlay1
  let axis-ink = p.overlay0
  let arrow(a, b, paint: ink) = line(
    a,
    b,
    stroke: 1.5pt + paint,
    mark: (end: "stealth", fill: paint),
  )

  // ---- frame
  let x0 = 1.35
  let x1 = 13.35
  let y0 = 0.85
  let y1 = 9.0
  line((x0, y0), (x1, y0), stroke: 1.2pt + axis-ink, mark: (
    end: "stealth",
    fill: axis-ink,
  ))
  line((x0, y0), (x0, y1), stroke: 1.2pt + axis-ink, mark: (
    end: "stealth",
    fill: axis-ink,
  ))

  // ---- instruction zone, and the slice above the model's knowledge ceiling
  let bx0 = 8.45
  let bx1 = 13.15
  let ceil = 6.45
  rect(
    (bx0, y0),
    (bx1, y1),
    radius: 0.16cm,
    fill: p.peach.transparentize(90%),
    stroke: none,
  )
  rect(
    (bx0, ceil),
    (bx1, y1),
    radius: 0.16cm,
    fill: p.red.transparentize(89%),
    stroke: none,
  )
  line((x0, ceil), (bx0, ceil), stroke: (
    paint: axis-ink.transparentize(35%),
    thickness: 0.9pt,
    dash: "dashed",
  ))
  line(
    (bx0, ceil),
    (bx1, ceil),
    stroke: (
      paint: p.red.transparentize(20%),
      thickness: 1.05pt,
      dash: "dashed",
    ),
  )
  rect(
    (bx0, y0),
    (bx1, y1),
    radius: 0.16cm,
    stroke: (paint: p.peach, thickness: 1.2pt, dash: "dashed"),
  )

  // ---- density contours: nested rings read as one blob of probability
  let cloud(cx, cy, rx, ry, tint) = {
    let rings = (
      (1.0, 94, 0.0, 0.0),
      (0.70, 90, 0.16, -0.07),
      (0.42, 84, -0.11, 0.09),
    )
    for (f, trans, ox, oy) in rings {
      circle(
        (cx + ox, cy + oy),
        radius: (rx * f, ry * f),
        fill: tint.transparentize(trans * 1%),
        stroke: 1.2pt + tint.transparentize(12%),
      )
    }
  }
  cloud(5.0, 4.45, 2.45, 1.8, p.blue)
  cloud(10.8, 4.45, 1.95, 1.8, p.blue)

  // ---- labels on opaque chips, so no contour line runs through text
  let chip(cx, cy, body, tint, size: 14pt) = {
    let w = tw(body, size: size) + 0.42
    let h = 0.64
    rect(
      (cx - w / 2, cy - h / 2),
      (cx + w / 2, cy + h / 2),
      radius: h / 2,
      fill: p.base,
      stroke: 0.7pt + tint.transparentize(45%),
    )
    content((cx, cy), t(body, size: size))
  }
  chip(5.0, 3.3, tr[基座][Base], p.blue)
  chip(10.8, 3.3, tr[SFT 后][After SFT], p.blue)

  // ---- the shift: horizontal, hence format/tone; height is unchanged
  let ay = 2.02
  line((5.0, 2.5), (5.0, ay + 0.12), stroke: (
    paint: ink.transparentize(55%),
    thickness: 0.8pt,
  ))
  line((10.8, 2.5), (10.8, ay + 0.12), stroke: (
    paint: ink.transparentize(55%),
    thickness: 0.8pt,
  ))
  arrow((5.0, ay), (10.8, ay), paint: p.blue)
  content(
    (7.9, ay - 0.12),
    t(tr[只搬格式与语气][Format & tone], size: 14pt, fill: p.blue),
    anchor: "north",
  )

  // ---- zone title and the gap it leaves
  content(
    (10.8, 9.16),
    t(tr[指令区][Instruction zone], size: 14pt),
    anchor: "south",
  )
  content(
    (10.8, 7.62),
    t(tr[知识缺口][Knowledge gap], size: 14pt, fill: p.red),
  )

  // ---- axes labels
  content((x0, 9.16), t(tr[知识][Knowledge], size: 14pt), anchor: "south-west")
  content(
    (1.45, y0 - 0.22),
    t(tr[续写][Continuation], size: 14pt, fill: p.subtext0),
    anchor: "north-west",
  )
  content(
    (13.25, y0 - 0.22),
    t(tr[指令][Instruction], size: 14pt, fill: p.subtext0),
    anchor: "north-east",
  )
  content(
    (7.35, y0 - 0.72),
    t(tr[回答风格][Response style], size: 14pt, fill: p.subtext0),
  )
})
