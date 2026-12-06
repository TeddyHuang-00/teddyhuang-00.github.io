#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Ring all-reduce with N = 4. Each card's message is cut into four chunks.
// Grids: rows = cards, columns = chunks.
//   start: every card holds only its own partial value of every chunk
//   after reduce-scatter (3 steps): card i holds the full sum of chunk i
//   after all-gather (3 more steps): every card holds every full sum
// Bottom: what a single step looks like, every card passes one chunk (S/4)
// to its neighbour at the same time.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  let c = 0.62 // cell
  let part = palette.yellow.transparentize(60%)
  let full = palette.blue.transparentize(25%)
  let stale = palette.overlay0.transparentize(90%)

  let grid(x0, y0, state, title) = {
    content((x0 + 2 * c, y0 + 0.35), anchor: "south", t(
      align(center, title),
      size: fs.label,
    ))
    for r in range(4) {
      for k in range(4) {
        let s = state(r, k)
        let fill = if s == "full" {
          full
        } else if s == "part" {
          part
        } else {
          stale
        }
        rect(
          (x0 + k * c, y0 - (r + 1) * c),
          (x0 + (k + 1) * c, y0 - r * c),
          fill: fill,
          stroke: (paint: palette.overlay1, thickness: 0.8pt),
        )
      }
    }
  }

  let titles = (
    tr[开始：\ 各有一份部分值][Start:\ partials only],
    tr[每卡凑齐\ 一块总和][Each GPU owns\ one full sum],
    tr[每卡都有\ 四块总和][Every GPU has\ all four sums],
  )
  let arrows = (
    (tr[归约散射][reduce-scatter], tr[3 步][3 steps]),
    (tr[全收集][all-gather], tr[3 步][3 steps]),
  )
  // grids are spaced by the arrow labels between them; titles may overhang
  // their grid, but never reach the next title
  let slots = (4 * c,) * 3
  let tws = titles.map(x => tw(x, size: fs.label))
  let gaps = range(2).map(i => calc.max(
    2.8,
    tw(arrows.at(i).at(0), size: fs.note) + 0.7,
    (tws.at(i) + tws.at(i + 1)) / 2 + 0.5 - 4 * c,
  ))
  let sx = (calc.max(1.4, tws.at(0) / 2 - 2 * c),)
  for i in range(2) { sx.push(sx.at(i) + slots.at(i) + gaps.at(i)) }
  let gx = range(3).map(i => sx.at(i) + (slots.at(i) - 4 * c) / 2)
  let gy = 0
  // row labels only on the first grid
  for r in range(4) {
    content((gx.at(0) - 0.2, gy - (r + 0.5) * c), anchor: "east", t(
      tr[卡 #r][GPU #r],
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  for k in range(4) {
    content((gx.at(0) + (k + 0.5) * c, gy - 4 * c - 0.15), anchor: "north", t(
      ("a", "b", "c", "d").at(k),
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  content((gx.at(0) + 2 * c, gy - 4 * c - 0.65), anchor: "north", t(
    tr[块][chunk],
    size: fs.note,
    fill: palette.subtext0,
  ))

  grid(
    gx.at(0),
    gy,
    (r, k) => "part",
    titles.at(0),
  )
  grid(
    gx.at(1),
    gy,
    (r, k) => if r == k { "full" } else { "stale" },
    titles.at(1),
  )
  grid(
    gx.at(2),
    gy,
    (r, k) => "full",
    titles.at(2),
  )

  let arrow(a, b, top, bottom) = {
    let y = gy - 2 * c
    line(
      (a + 0.2, y),
      (b - 0.2, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.text, thickness: 1.6pt),
    )
    content(((a + b) / 2, y + 0.15), anchor: "south", t(
      top,
      size: fs.note,
      fill: palette.blue,
    ))
    content(((a + b) / 2, y - 0.15), anchor: "north", t(
      bottom,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  arrow(gx.at(0) + 4 * c, gx.at(1), ..arrows.at(0))
  arrow(gx.at(1) + 4 * c, gx.at(2), ..arrows.at(1))

  // ---- one step on the ring
  // the ring sits to the right of the legend, whatever its width
  let legend = (
    tr[只是自己的部分值][its own partial value],
    tr[这一块的总和][full sum of the chunk],
    tr[已经交出去，不再需要][passed on, no longer needed],
  )
  let rx = (
    0.8 + calc.max(..legend.map(l => tw(l, size: fs.note))) + 1.0 + 1.35 + 0.4
  )
  let ry = -5.4
  let rr = 1.35
  let pos(i) = {
    let a = 90deg - i * 90deg
    (rx + rr * calc.cos(a), ry + rr * calc.sin(a))
  }
  circle((rx, ry), radius: rr, stroke: (
    paint: palette.overlay0,
    thickness: 1pt,
    dash: "dashed",
  ))
  for i in range(4) {
    let a0 = 90deg - i * 90deg - 14deg
    let a1 = 90deg - i * 90deg - 76deg
    arc(
      (rx + rr * calc.cos(a0), ry + rr * calc.sin(a0)),
      start: a0,
      stop: a1,
      radius: rr,
      mark: (end: "stealth"),
      stroke: (paint: palette.blue, thickness: 2.4pt),
    )
  }
  for i in range(4) {
    let (x, y) = pos(i)
    circle((x, y), radius: 0.34, fill: palette.surface1, stroke: (
      paint: palette.text,
      thickness: 1.6pt,
    ))
    content((x, y), t(str(i), size: fs.note))
  }

  // legend
  let item(y, fill, body) = {
    rect((0.2, y - 0.2), (0.65, y + 0.2), fill: fill, stroke: (
      paint: palette.overlay1,
      thickness: 0.8pt,
    ))
    content((0.8, y), anchor: "west", t(body, size: fs.note))
  }
  item(ry + 0.8, part, legend.at(0))
  item(ry, full, legend.at(1))
  item(ry - 0.8, stale, legend.at(2))
})
