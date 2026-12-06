#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// BPE on "lower", one merge per row, exactly the order the text walks through:
// l+o -> lo, lo+w -> low, e+r -> er, low+er -> lower.
// The pair merged in that row is highlighted.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let u = 1.05 // width of one letter
  let g = 0.16 // gap between chunks
  let bh = 0.9
  let rowh = 1.45

  // each row: the chunks after the merge, which chunk is new, and the label
  let rows = (
    (
      ("l", "o", "w", "e", "r"),
      none,
      tr[拆成最小零件][Split into smallest pieces],
    ),
    (("lo", "w", "e", "r"), 0, tr[第 1 次合并：l + o][Merge 1: l + o]),
    (("low", "e", "r"), 0, tr[第 2 次合并：lo + w][Merge 2: lo + w]),
    (("low", "er"), 1, tr[第 3 次合并：e + r][Merge 3: e + r]),
    (("lower",), 0, tr[第 4 次合并：low + er][Merge 4: low + er]),
  )

  for (r, (chunks, hot, label)) in rows.enumerate() {
    let y = -r * rowh
    let x = 0
    for (i, c) in chunks.enumerate() {
      let w = c.len() * u + (c.len() - 1) * g
      let on = hot != none and i == hot
      rect(
        (x, y - bh / 2),
        (x + w, y + bh / 2),
        radius: 0.1,
        fill: if on {
          palette.peach.transparentize(55%)
        } else {
          palette.overlay1.transparentize(88%)
        },
        stroke: (
          paint: if on { palette.peach } else { palette.overlay1 },
          thickness: if on { 2.4pt } else { 1.4pt },
        ),
      )
      content((x + w / 2, y), t(c, size: fs.label))
      x += w + g
    }
    content((5 * u + 4 * g + 0.6, y), anchor: "west", t(
      label,
      size: fs.note,
      fill: if hot == none {
        palette.subtext0
      } else {
        palette.peach.darken(15%)
      },
    ))
    if r > 0 {
      line(
        (-0.45, y + rowh - 0.35),
        (-0.45, y + 0.35),
        mark: (end: "stealth"),
        stroke: (paint: palette.overlay1, thickness: 1.4pt),
      )
    }
  }
})
