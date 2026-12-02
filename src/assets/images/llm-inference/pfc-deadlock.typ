#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// PFC deadlock. Four switches pass traffic around a loop (blue, clockwise).
// Every switch's buffer for that priority is full, so each sends a pause frame
// upstream (red, against the traffic). The pauses close into a loop of their
// own: every port waits for the one downstream to release, and nobody can send.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let lsz = fs.label
  let names = (
    tr[交换机 A][Switch A],
    tr[交换机 B][Switch B],
    tr[交换机 C][Switch C],
    tr[交换机 D][Switch D],
  )
  let bw = calc.max(..names.map(n => tw(n, size: lsz))) + 0.7
  let bh = 1.5
  let side = bw + 2.8 // centre-to-centre distance
  // A top-left, B top-right, C bottom-right, D bottom-left: traffic runs clockwise
  let pos = ((0, side), (side, side), (side, 0), (0, 0))

  for (i, (x, y)) in pos.enumerate() {
    rect(
      (x - bw / 2, y - bh / 2),
      (x + bw / 2, y + bh / 2),
      radius: 0.15cm,
      fill: palette.surface0.transparentize(30%),
      stroke: (paint: palette.overlay1, thickness: 1.8pt),
    )
    content((x, y + 0.25), t(names.at(i), size: lsz))
    // the buffer for this priority: full
    let qw = bw - 0.8
    for k in range(6) {
      let x1 = x - qw / 2 + k * qw / 6
      rect(
        (x1 + 0.03, y - 0.5),
        (x1 + qw / 6 - 0.03, y - 0.15),
        fill: palette.red.transparentize(35%),
        stroke: none,
      )
    }
  }

  // traffic (inner lane, clockwise) and pause frames (outer lane, counter-clockwise)
  let off = 0.35
  let edge(a, b) = {
    let (ax, ay) = pos.at(a)
    let (bx, by) = pos.at(b)
    let dx = bx - ax
    let dy = by - ay
    let len = calc.sqrt(dx * dx + dy * dy)
    let (ux, uy) = (dx / len, dy / len)
    // trim to the box edges
    let ta = if ux != 0 { bw / 2 + 0.15 } else { bh / 2 + 0.15 }
    (ax + ux * ta, ay + uy * ta, bx - ux * ta, by - uy * ta, -uy, ux)
  }
  for i in range(4) {
    let j = calc.rem(i + 1, 4)
    let (x0, y0, x1, y1, nx, ny) = edge(i, j)
    // traffic i -> j, on the inner lane
    line(
      (x0 - nx * off, y0 - ny * off),
      (x1 - nx * off, y1 - ny * off),
      mark: (end: "stealth"),
      stroke: (paint: palette.blue, thickness: 2.4pt),
    )
    // pause j -> i, on the outer lane
    line(
      (x1 + nx * off, y1 + ny * off),
      (x0 + nx * off, y0 + ny * off),
      mark: (end: "stealth"),
      stroke: (paint: palette.red, thickness: 2pt, dash: "dashed"),
    )
  }

  // the loop of waits
  content((side / 2, side / 2), t(
    tr[死锁][deadlock],
    size: fs.callout,
    fill: palette.red,
  ))

  // legend
  let ly = -bh / 2 - 0.8
  let items = (
    (palette.blue, none, tr[数据][traffic]),
    (palette.red, "dashed", tr[pause 帧][pause frame]),
    (palette.red, none, tr[缓冲区已满][buffer full]),
  )
  let lx = legend-xs(
    items.map(i => i.at(2)),
    size: fs.note,
    swatch: 0.8,
    gap: 0.9,
  )
  let total = lx.last() + 0.8 + tw(items.last().at(2), size: fs.note)
  let shift = (side - total) / 2
  for (k, (col, dash, body)) in items.enumerate() {
    let x = lx.at(k) + shift
    if k < 2 {
      line((x, ly), (x + 0.6, ly), stroke: (
        paint: col,
        thickness: 2.2pt,
        dash: dash,
      ))
    } else {
      rect(
        (x + 0.1, ly - 0.17),
        (x + 0.5, ly + 0.17),
        fill: col.transparentize(35%),
        stroke: none,
      )
    }
    content((x + 0.75, ly), anchor: "west", t(body, size: fs.note))
  }
})
