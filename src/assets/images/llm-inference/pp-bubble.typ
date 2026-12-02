#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// A pipeline schedule, forward only: p = 4 stages (rows), m = 6 microbatches.
// Stage s works on microbatch j in time slot s + j, so the work runs down a
// diagonal. The grey cells at the start (fill) and end (drain) are the bubble:
// p - 1 idle slots per stage out of m + p - 1.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let p = 4
  let m = 6
  let slots = m + p - 1
  let c = 1.0 // cell width
  let h = 0.8 // cell height
  let g = 0.08
  let lsz = fs.label
  let hues = (
    palette.blue,
    palette.peach,
    palette.green,
    palette.mauve,
    palette.teal,
    palette.red,
  )

  let names = range(p).map(s => tr[阶段 #(s + 1)][Stage #(s + 1)])
  let x0 = calc.max(..names.map(n => tw(n, size: lsz))) + 0.5

  for s in range(p) {
    let y = -s * (h + g)
    content((0, y), anchor: "west", t(
      names.at(s),
      size: lsz,
      fill: palette.subtext0,
    ))
    for k in range(slots) {
      let x = x0 + k * (c + g)
      let j = k - s
      if j >= 0 and j < m {
        let col = hues.at(j)
        rect(
          (x, y - h / 2),
          (x + c, y + h / 2),
          radius: 0.06cm,
          fill: col.transparentize(65%),
          stroke: (paint: col, thickness: 1.4pt),
        )
        content((x + c / 2, y), t([#(j + 1)], size: fs.label))
      } else {
        rect(
          (x, y - h / 2),
          (x + c, y + h / 2),
          radius: 0.06cm,
          fill: palette.overlay0.transparentize(80%),
          stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
        )
      }
    }
  }

  // fill and drain brackets above the grid
  let top = h / 2 + 0.2
  let br(k0, k1, body) = {
    let a = x0 + k0 * (c + g)
    let b = x0 + k1 * (c + g) - g
    line((a, top), (a, top + 0.2), (b, top + 0.2), (b, top), stroke: (
      paint: palette.overlay1,
      thickness: 1.4pt,
    ))
    content(((a + b) / 2, top + 0.35), anchor: "south", t(
      body,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  br(0, p - 1, tr[填充][fill])
  br(slots - p + 1, slots, tr[排空][drain])

  // time axis
  let ay = -(p - 1) * (h + g) - h / 2 - 0.35
  let right = x0 + slots * (c + g) - g
  line(
    (x0, ay),
    (right + 0.4, ay),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  content((right + 0.55, ay), anchor: "west", t(
    tr[时间][time],
    size: fs.note,
    fill: palette.subtext0,
  ))
})
