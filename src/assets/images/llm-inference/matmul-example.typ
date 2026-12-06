#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The worked example from the text: a 3-column table times the numbers
// (1, 0, 2). Each number scales its own column; the scaled columns are added
// up. Top row: table and input. Bottom row: the same thing, column by column.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let nsz = fs.label
  let cell = 0.75
  let cols = ((1, 0, 0), (1, 1, 0), (0, 1, 1))
  let input = (1, 0, 2)
  let tint = (palette.red, palette.overlay1, palette.blue)
  let out = (1, 2, 2)

  // a column of numbers in brackets; `col` tints the numbers
  let vec(x, y, vals, col: auto) = {
    let h = vals.len() * cell
    for (i, v) in vals.enumerate() {
      content((x + cell / 2, y + h / 2 - (i + 0.5) * cell), t(
        [#v],
        size: nsz,
        fill: col,
      ))
    }
    // brackets
    let b = 0.15
    line(
      (x + b, y + h / 2),
      (x, y + h / 2),
      (x, y - h / 2),
      (x + b, y - h / 2),
      stroke: (paint: palette.subtext0, thickness: 1.5pt),
    )
    line(
      (x + cell - b, y + h / 2),
      (x + cell, y + h / 2),
      (x + cell, y - h / 2),
      (x + cell - b, y - h / 2),
      stroke: (paint: palette.subtext0, thickness: 1.5pt),
    )
  }
  let op(x, y, s) = content((x, y), t(
    s,
    size: fs.callout,
    fill: palette.subtext0,
  ))

  // ---- top: table x input = output. Each item sits centred in a slot as
  // wide as the larger of itself and its label, so labels never collide.
  let y1 = 0
  let lsz = fs.note
  let labs = (
    tr[一张表（3 列）][A table (3 columns)],
    tr[手上的数][your numbers],
    tr[输出][output],
  )
  let iws = (3 * cell, cell, cell)
  let slots = range(3).map(k => calc.max(iws.at(k), tw(labs.at(k), size: lsz)))
  // centre the top row over the wider bottom row
  let bottom-w = 3 * (1.2 + 2 * cell + 0.8 + 0.9) + 0.4 + cell
  let top-w = slots.sum() + 2 * 1.0
  let sx = lay-out-row(slots, gap: 1.0, start: (bottom-w - top-w) / 2)
  let ixs = range(3).map(k => sx.at(k) + (slots.at(k) - iws.at(k)) / 2)
  for k in range(3) {
    content(
      (sx.at(k) + slots.at(k) / 2, y1 + 1.5 * cell + 0.25),
      anchor: "south",
      t(labs.at(k), size: lsz, fill: palette.subtext0),
    )
  }
  let tx = ixs.at(0)
  for (j, c) in cols.enumerate() {
    let x = tx + j * cell
    rect(
      (x + 0.04, y1 - 1.5 * cell),
      (x + cell - 0.04, y1 + 1.5 * cell),
      radius: 0.08cm,
      fill: tint.at(j).transparentize(85%),
      stroke: none,
    )
    for (i, v) in c.enumerate() {
      content((x + cell / 2, y1 + cell - i * cell), t([#v], size: nsz))
    }
  }
  op(sx.at(1) - 0.5, y1, sym.times)
  let ix = ixs.at(1)
  for (i, v) in input.enumerate() {
    rect(
      (ix + 0.04, y1 + cell - i * cell - cell / 2 + 0.04),
      (ix + cell - 0.04, y1 + cell - i * cell + cell / 2 - 0.04),
      radius: 0.08cm,
      fill: tint.at(i).transparentize(80%),
      stroke: none,
    )
  }
  vec(ix, y1, input)
  op(sx.at(2) - 0.5, y1, [=])
  vec(ixs.at(2), y1, out, col: palette.green)

  // ---- bottom: column by column
  let y2 = -3.6
  let x = 0
  let parts = ()
  for j in range(3) {
    let m = input.at(j)
    let sc = cols.at(j).map(v => v * m)
    // "1 x [col]"
    content((x + 0.3, y2), t([#m], size: nsz, fill: tint.at(j)))
    op(x + 0.85, y2, sym.dot.c)
    rect(
      (x + 1.2 + 0.04, y2 - 1.5 * cell),
      (x + 1.2 + cell - 0.04, y2 + 1.5 * cell),
      radius: 0.08cm,
      fill: tint.at(j).transparentize(85%),
      stroke: none,
    )
    vec(x + 1.2, y2, cols.at(j))
    op(x + 1.2 + cell + 0.4, y2, [=])
    vec(x + 1.2 + cell + 0.8, y2, sc, col: if m == 0 {
      palette.overlay1
    } else {
      tint.at(j)
    })
    let nx = x + 1.2 + 2 * cell + 0.8
    if j < 2 {
      op(nx + 0.45, y2, [+])
    }
    x = nx + 0.9
  }
  op(x - 0.45 + 0.45, y2, [=])
  vec(x + 0.4, y2, out, col: palette.green)
})
