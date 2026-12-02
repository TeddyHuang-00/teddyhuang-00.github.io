#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Re-reading the earlier text. Each row is one step; step n looks at n
// tokens. Without notes every cell is recomputed (a triangle of work). With
// the KV cache only the newest cell is computed; the rest is read back from
// the notes, which still costs bytes.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let n = 8
  let c = 0.55
  let g = 0.06
  let lsz = fs.label
  let tri = n * (n + 1) / 2

  let panel(x0, title, sub, cached) = {
    let cx = x0 + n * (c + g) / 2
    content((cx, 0.85), anchor: "south", t(title, size: fs.title))
    content((cx, 0.3), anchor: "south", t(
      sub,
      size: fs.note,
      fill: palette.subtext0,
    ))
    for r in range(n) {
      let y = -r * (c + g)
      for k in range(r + 1) {
        let x = x0 + k * (c + g)
        let fresh = k == r
        let col = if not cached or fresh { palette.red } else { palette.blue }
        let alpha = if not cached or fresh { 45% } else { 70% }
        rect(
          (x, y - c),
          (x + c, y),
          radius: 0.06cm,
          fill: col.transparentize(alpha),
          stroke: none,
        )
      }
    }
  }

  let labels = (
    tr[没有笔记][No notes],
    tr[有笔记（KV 缓存）][With notes (KV cache)],
  )
  let subs = (
    tr[算 #tri 格][#tri computed],
    tr[算 #n 格，读 #(tri - n) 格][#n computed, #(tri - n) read],
  )
  let pw = n * (c + g)
  // the second panel starts far enough right that the centred titles never touch
  let half(i) = (
    calc.max(pw, tw(labels.at(i), size: fs.title), tw(
      subs.at(i),
      size: fs.note,
    ))
      / 2
  )
  let x1 = pw / 2 + half(0) + half(1) + 1.0 - pw / 2
  panel(0, labels.at(0), subs.at(0), false)
  panel(x1, labels.at(1), subs.at(1), true)

  // step axis on the left
  let bottom = -n * (c + g)
  line(
    (-0.35, 0),
    (-0.35, bottom + g),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  content((-0.55, bottom / 2), anchor: "east", t(
    tr[第几步][step],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // legend
  let ly = bottom - 0.5
  let items = (
    (palette.red, 45%, tr[要算的][computed]),
    (palette.blue, 70%, tr[从笔记里读的][read from the notes]),
  )
  let total = (
    legend-xs(items.map(((_, _, l)) => l), size: fs.note).last()
      + 0.6
      + tw(items.last().at(2), size: fs.note)
  )
  let xs = legend-xs(
    items.map(((_, _, l)) => l),
    size: fs.note,
    start: (x1 + pw - total) / 2,
  )
  for (i, (col, a, l)) in items.enumerate() {
    rect(
      (xs.at(i), ly - 0.45),
      (xs.at(i) + 0.45, ly),
      radius: 0.06cm,
      fill: col.transparentize(a),
      stroke: none,
    )
    content((xs.at(i) + 0.6, ly - 0.22), anchor: "west", t(l, size: fs.note))
  }
})
