#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Attention's score table for one head: rows are query tokens, columns are
// key tokens, lower triangle only (a token looks back, never ahead).
// Left: the standard way writes the whole table to HBM and reads it back.
// Right: FlashAttention computes one tile at a time in on-chip SRAM; tiles
// already done are thrown away, later ones are not computed yet.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let n = 8
  let c = 0.46 // cell size
  let gw = n * c
  let names = ([#tr[标准做法][Standard]], [FlashAttention])
  let mems = (tr[显存 HBM][HBM], tr[片上共享内存][On-chip shared memory])
  let notes = (
    tr[整张表写回显存][Whole table to HBM],
    tr[一次一块，算完即弃][One tile at a time,\ then thrown away],
  )
  let pw = calc.max(
    gw + 0.6,
    ..notes.map(x => tw(x, size: fs.note)),
    ..names.map(
      x => tw(x, size: fs.label),
    ),
  )
  let x0s = (0, pw + 1.6)

  // the tile FlashAttention is on: rows 4-5, columns 2-3
  let cur-r = 2
  let cur-c = 1

  for (k, x0) in x0s.enumerate() {
    let left = x0 + (pw - gw) / 2
    let top = 0
    content((x0 + pw / 2, top + 1.05), t(names.at(k), size: fs.label))
    content((left - 0.25, top - gw / 2), anchor: "east", t(
      [$Q$],
      size: fs.note,
      fill: palette.subtext0,
    ))
    content((left + gw / 2, top + 0.3), t(
      [$K$],
      size: fs.note,
      fill: palette.subtext0,
    ))
    for i in range(n) {
      for j in range(i + 1) {
        let x = left + j * c
        let y = top - i * c
        let (fill, paint) = if k == 0 {
          (palette.red.transparentize(55%), palette.red)
        } else {
          let ti = calc.quo(i, 2)
          let tj = calc.quo(j, 2)
          if ti == cur-r and tj == cur-c {
            (palette.green.transparentize(30%), palette.green)
          } else if ti < cur-r or (ti == cur-r and tj < cur-c) {
            (palette.overlay0.transparentize(85%), palette.overlay0)
          } else {
            (none, palette.overlay1)
          }
        }
        rect(
          (x + 0.03, y - c + 0.03),
          (x + c - 0.03, y - 0.03),
          fill: fill,
          stroke: (paint: paint, thickness: 0.8pt),
        )
      }
    }
    // memory box under the grid
    let mw = tw(mems.at(k), size: fs.note) + 0.6
    let my = top - gw - 1.1
    let mcol = if k == 0 { palette.red } else { palette.green }
    rect(
      (x0 + pw / 2 - mw / 2, my - 0.35),
      (x0 + pw / 2 + mw / 2, my + 0.35),
      radius: 0.1,
      fill: mcol.transparentize(85%),
      stroke: (paint: mcol, thickness: 1.6pt),
    )
    content((x0 + pw / 2, my), t(mems.at(k), size: fs.note))
    if k == 0 {
      line(
        (x0 + pw / 2 - 0.25, top - gw - 0.1),
        (x0 + pw / 2 - 0.25, my + 0.4),
        mark: (end: "stealth"),
        stroke: (paint: palette.red, thickness: 2.4pt),
      )
      line(
        (x0 + pw / 2 + 0.25, my + 0.4),
        (x0 + pw / 2 + 0.25, top - gw - 0.1),
        mark: (end: "stealth"),
        stroke: (paint: palette.red, thickness: 2.4pt),
      )
    } else {
      let tx = left + (cur-c * 2 + 1) * c
      let ty = top - (cur-r * 2 + 2) * c
      line(
        (tx, ty - 0.05),
        (tx, top - gw - 0.1),
        (x0 + pw / 2, my + 0.4),
        mark: (end: "stealth"),
        stroke: (paint: palette.green, thickness: 2pt),
      )
    }
    content((x0 + pw / 2, my - 0.5), anchor: "north", align(center, t(
      notes.at(k),
      size: fs.note,
      fill: mcol,
    )))
  }
})
