#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: CoT does not add knowledge. The same question and answer are
// joined either by one forward pass or by four serial forward passes (three
// written steps plus the answer), all run by the same weights and depth.
#context cetz.canvas({
  import cetz.draw: *
  let wire = (paint: p.overlay1, thickness: 1.5pt, cap: "round", join: "round")
  let arrow(a, b) = line(a, b, stroke: wire, mark: (end: "stealth"))
  let bh = 1.2

  let box(x, w, y, body, col, size: fs.label) = {
    rect(
      (x, y - bh / 2),
      (x + w, y + bh / 2),
      radius: 0.12cm,
      fill: col.transparentize(88%),
      stroke: 1.8pt + col,
    )
    content((x + w / 2, y), fit-label(body, w * 1cm, size: size, padding: 12pt))
  }

  // ---- top row: question straight to answer, one forward
  let top = 6.35
  box(0.3, 2.7, top, tr[问题][Question], p.peach)
  box(12.7, 2.7, top, tr[答案][Answer], p.green)
  arrow((3.08, top), (12.62, top))
  content(
    (7.85, top + 0.42),
    anchor: "south",
    t(tr[1 次前向][1 pass], size: fs.note, fill: p.subtext0),
  )

  // ---- bottom row: the same endpoints, four serial forwards in between
  let low = 3.55
  let xs = (0.3, 3.55, 6.6, 9.65, 12.7)
  let ws = (2.7, 2.5, 2.5, 2.5, 2.7)
  let cells = (
    (tr[问题][Question], p.peach),
    (tr[第 1 步][Step 1], p.blue),
    (tr[第 2 步][Step 2], p.blue),
    (tr[第 3 步][Step 3], p.blue),
    (tr[答案][Answer], p.green),
  )
  for i in range(5) {
    box(xs.at(i), ws.at(i), low, cells.at(i).at(0), cells.at(i).at(1))
  }
  for i in range(4) {
    let x0 = xs.at(i) + ws.at(i) + 0.05
    let x1 = xs.at(i + 1) - 0.05
    arrow((x0, low), (x1, low))
  }

  // bracket under the four arrow segments: each segment is one forward
  line(
    (3.0, 2.55),
    (3.0, 2.42),
    (12.7, 2.42),
    (12.7, 2.55),
    stroke: (paint: p.overlay0, thickness: 1.1pt, join: "round"),
  )
  content(
    (7.85, 2.10),
    anchor: "north",
    t(tr[4 次前向][4 passes], size: fs.note, fill: p.subtext0),
  )

  // ---- one base under both rows: same weights, same depth
  line(
    (0.3, 1.42),
    (0.3, 1.28),
    (15.4, 1.28),
    (15.4, 1.42),
    stroke: (paint: p.overlay0, thickness: 1.1pt, join: "round"),
  )
  for i in range(3) {
    let y = 0.72 + (i - 1) * 0.11
    rect(
      (6.45, y - 0.035),
      (7.00, y + 0.035),
      radius: 0.03cm,
      fill: p.blue.transparentize(15%),
      stroke: none,
    )
  }
  content(
    (7.18, 0.72),
    anchor: "west",
    t(tr[同一模型、同一层数][Same model], size: fs.note, fill: p.subtext0),
  )
})
