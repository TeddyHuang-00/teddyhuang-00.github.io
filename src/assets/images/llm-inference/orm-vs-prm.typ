#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// Same trajectory twice: step 2 is wrong in both rows, the answer is right in
// both rows. ORM sees only the final answer and pays 0.9; PRM scores every
// step, crosses step 2, and pays 0.4. The only difference is where the signal
// lands.
#context cetz.canvas({
  import cetz.draw: *
  set-style(stroke: (
    paint: p.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let bh = 1.1
  let ws = (2.45, 2.45, 2.45, 2.75)
  let xs = (2.6, 5.55, 8.5, 11.45)
  let cx(i) = xs.at(i) + ws.at(i) / 2
  let score-x = 14.85

  let box(x, y, w, body, col) = {
    rect(
      (x, y - bh),
      (x + w, y + bh),
      radius: 0.12cm,
      fill: col.transparentize(90%),
      stroke: 1.6pt + col,
    )
    content((x + w / 2, y), fit-label(
      body,
      w * 1cm,
      size: fs.label,
      padding: 12pt,
    ))
  }
  let arrow(x0, x1, y) = line(
    (x0, y),
    (x1, y),
    mark: (end: "stealth"),
    stroke: (paint: p.overlay1, thickness: 1.6pt),
  )
  let tick(x, y) = line(
    (x - 0.17, y - 0.02),
    (x - 0.05, y - 0.15),
    (x + 0.18, y + 0.13),
    stroke: (paint: p.green, thickness: 2.6pt),
  )
  let cross(x, y) = {
    line(
      (x - 0.15, y - 0.15),
      (x + 0.15, y + 0.15),
      stroke: (paint: p.red, thickness: 2.6pt),
    )
    line(
      (x - 0.15, y + 0.15),
      (x + 0.15, y - 0.15),
      stroke: (paint: p.red, thickness: 2.6pt),
    )
  }

  content((score-x, 1.45), anchor: "west", t(
    tr[得分][Score],
    size: fs.note,
    fill: p.subtext0,
  ))

  let row(y, name, sub, marks, score) = {
    content((0, y + 0.45), anchor: "west", t(
      name,
      size: fs.title,
      weight: "bold",
    ))
    content((0, y - 0.58), anchor: "west", t(
      sub,
      size: fs.note,
      fill: p.subtext0,
    ))

    let names = (
      tr[第 1 步][Step 1],
      tr[第 2 步][Step 2],
      tr[第 3 步][Step 3],
      tr[答案][Answer],
    )
    let cols = (p.overlay1, p.red, p.overlay1, p.green)
    for i in range(4) {
      box(xs.at(i), y, ws.at(i), names.at(i), cols.at(i))
      if i > 0 {
        arrow(xs.at(i - 1) + ws.at(i - 1) + 0.05, xs.at(i) - 0.07, y)
      }
    }

    // the scorer's signal, one slot above each step
    for (i, m) in marks.enumerate() {
      if m == "tick" { tick(cx(i), y + bh + 0.45) }
      if m == "cross" { cross(cx(i), y + bh + 0.45) }
    }

    content((score-x, y), anchor: "west", t(
      score,
      size: fs.callout,
      weight: "bold",
    ))
  }

  row(
    0,
    tr[ORM][ORM],
    tr[只看结果][Outcome],
    ("none", "none", "none", "tick"),
    tr[0.9][0.9],
  )
  row(
    -3.5,
    tr[PRM][PRM],
    tr[逐步打分][Per step],
    ("tick", "cross", "tick", "tick"),
    tr[0.4][0.4],
  )
})
