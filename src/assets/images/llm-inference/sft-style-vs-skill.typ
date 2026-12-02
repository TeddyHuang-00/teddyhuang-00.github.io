#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Raghavendra et al. 2024, Table 2 (math row): Llama-3 8B fine-tuned on
// 1,000 LIMA examples vs 1,000 GSM8K examples.
//   GPT-4o judge, head to head: LIMA-1k 84.4%, Task-1k 0.24%, neither 14.2%
//   GSM8K test accuracy:        LIMA-1k 14.7%, Task-1k 46.5%
// Same two colours in both panels: blue = style demos, orange = task data.
#context cetz.canvas({
  import cetz.draw: *

  let blue = palette.blue
  let orange = palette.peach
  let bw = 10.0
  let bh = 0.9
  let axis = (paint: palette.subtext0, thickness: 1.8pt)
  let rows = (
    (tr[1,000 条通用示范][1,000 general demos], blue),
    (tr[1,000 条数学题][1,000 math problems], orange),
  )

  // panel titles, centred on the bars
  let panel(y, title) = content((bw / 2, y), anchor: "south", t(
    title,
    size: fs.title,
  ))

  // two panels with the same layout: one bar per training set on 0..100%
  let panel-bars(y0, title, values) = {
    panel(y0 + 2 * bh + 0.75, title)
    for (i, (name, col)) in rows.enumerate() {
      let v = values.at(i)
      let y = y0 + (1 - i) * (bh + 0.3)
      rect(
        (0, y),
        (calc.max(v / 100 * bw, 0.05), y + bh),
        fill: col,
        stroke: none,
      )
      content((v / 100 * bw + 0.2, y + bh / 2), anchor: "west", t(
        [#v%],
        size: fs.note,
        fill: col,
      ))
    }
    line((0, y0 - 0.15), (bw, y0 - 0.15), stroke: axis)
    for v in (0, 50, 100) {
      line((v / 100 * bw, y0 - 0.15), (v / 100 * bw, y0 - 0.3), stroke: axis)
      content((v / 100 * bw, y0 - 0.4), anchor: "north", t(
        [#v%],
        size: fs.note,
        fill: palette.subtext0,
      ))
    }
  }
  panel-bars(4.4, tr[GPT-4o 裁判选它的回答][Picked by the GPT-4o judge], (
    84.4,
    0.24,
  ))
  panel-bars(0, tr[GSM8K 数学题答对][GSM8K math accuracy], (14.7, 46.5))

  // legend: the two training sets, centred under the figure
  let labels = rows.map(r => r.at(0))
  let xs = legend-xs(labels, size: fs.note)
  let total = xs.last() + 0.6 + tw(labels.last(), size: fs.note)
  let off = (bw - total) / 2
  for (i, (name, col)) in rows.enumerate() {
    let lx = off + xs.at(i)
    rect((lx, -1.55), (lx + 0.45, -1.15), fill: col, stroke: none)
    content((lx + 0.6, -1.35), anchor: "west", t(name, size: fs.note))
  }
})
