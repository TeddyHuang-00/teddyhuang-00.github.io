#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Why a switch: 8 GPUs wired pairwise need 28 links (7 ports per GPU);
// through a switch chip each GPU has one bundle to the centre, 8 in total.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let n = 8
  let r = 2.3
  let sz = 0.62
  let pos(cx, i) = {
    let a = 90deg - i * 360deg / n
    (cx + r * calc.cos(a), r * calc.sin(a))
  }
  let gpu(p) = {
    let (x, y) = p
    rect(
      (x - sz / 2, y - sz / 2),
      (x + sz / 2, y + sz / 2),
      radius: 0.06,
      fill: palette.surface0,
      stroke: (paint: palette.text, thickness: 1.6pt),
    )
  }

  let names = (tr[两两直连][Direct pairs], tr[经交换芯片][Through a switch])
  let notes = (tr[28 条链路][28 links], tr[8 条链路][8 links])
  let pw = calc.max(
    2 * r + sz,
    ..names.map(x => tw(x, size: fs.label)),
    ..notes.map(x => tw(x, size: fs.note)),
  )
  let cxs = (0, pw + 2.0)

  // left: full mesh
  for i in range(n) {
    for j in range(i + 1, n) {
      line(pos(cxs.at(0), i), pos(cxs.at(0), j), stroke: (
        paint: palette.red.transparentize(25%),
        thickness: 1.2pt,
      ))
    }
  }
  for i in range(n) { gpu(pos(cxs.at(0), i)) }

  // right: star through a switch
  let c = (cxs.at(1), 0)
  for i in range(n) {
    line(pos(cxs.at(1), i), c, stroke: (paint: palette.blue, thickness: 3pt))
  }
  let hw = tw([NVSwitch], size: fs.note) / 2 + 0.25
  rect(
    (cxs.at(1) - hw, -0.38),
    (cxs.at(1) + hw, 0.38),
    radius: 0.1,
    fill: palette.blue.lighten(70%),
    stroke: (paint: palette.blue, thickness: 1.8pt),
  )
  content(c, t([NVSwitch], size: fs.note, fill: palette.blue.darken(20%)))
  for i in range(n) { gpu(pos(cxs.at(1), i)) }

  for k in range(2) {
    content((cxs.at(k), -r - 0.85), t(names.at(k), size: fs.label))
    content((cxs.at(k), -r - 1.55), t(notes.at(k), size: fs.note, fill: if k
      == 0 {
      palette.red
    } else {
      palette.blue
    }))
  }
})
