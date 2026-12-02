#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Bit fields drawn to scale (box width = bit count), grouped into sign / exponent / mantissa, with the largest
// value each format can hold. INT4 has no fields at all: four bits, an integer
// from -8 to 7.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let u = 0.58 // one bit
  let bh = 1.1
  let x0 = 0
  let pitch = 1.75

  let cs = palette.mauve
  let ce = palette.blue
  let cm = palette.sky
  let ci = palette.green

  // name, sign bits, exponent bits, mantissa bits, max value
  let rows = (
    ([FP16], 1, 5, 10, [65504]),
    ([BF16], 1, 8, 7, tr[约 $3.4 times 10^38$][$approx 3.4 times 10^38$]),
    ([FP8（E4M3）], 1, 4, 3, [448]),
    ([INT4], 0, 4, 0, tr[7\ （范围 −8 到 7）][7\ (range −8 to 7)]),
  )

  // column headers
  content((-0.4, 1.25), anchor: "east", t(
    tr[格式][Format],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((x0, 1.25), anchor: "west", t(
    tr[每段几位（方框宽度按位数画）][Bits per field (width to scale)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((16 * u + 0.5, 1.25), anchor: "west", t(
    tr[能表示的最大值][Largest value],
    size: fs.note,
    fill: palette.subtext0,
  ))

  for (i, row) in rows.enumerate() {
    let y = -i * pitch
    let (name, s, e, m, maxv) = row
    content((-0.4, y), anchor: "east", t(name, size: fs.label))

    let seg(b0, b1, col) = {
      rect(
        (x0 + b0 * u, y - bh / 2),
        (x0 + b1 * u, y + bh / 2),
        fill: col.transparentize(72%),
        stroke: (paint: col, thickness: 1.8pt),
      )
      content((x0 + (b0 + b1) / 2 * u, y), t(str(b1 - b0), size: fs.tick))
    }

    if s == 0 {
      seg(0, e, ci)
    } else {
      seg(0, s, cs)
      seg(s, s + e, ce)
      seg(s + e, s + e + m, cm)
    }
    content((16 * u + 0.5, y), anchor: "west", t(maxv, size: fs.label))
  }

  // legend
  let ly = -4 * pitch + 0.2
  let item(x, col, body) = {
    rect(
      (x, ly - 0.22),
      (x + 0.44, ly + 0.22),
      fill: col.transparentize(72%),
      stroke: (paint: col, thickness: 1.6pt),
    )
    content((x + 0.6, ly), anchor: "west", t(body, size: fs.note))
  }
  let items = (
    (cs, tr[符号][Sign]),
    (ce, tr[指数][Exponent]),
    (cm, tr[尾数][Mantissa]),
    (ci, tr[整数][Integer]),
  )
  let lx = legend-xs(items.map(i => i.at(1)), size: fs.note)
  for (k, (col, body)) in items.enumerate() { item(lx.at(k), col, body) }
})
