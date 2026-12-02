#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let text-label(body, size: 15pt) = t(body, size: size)
#let tile(body, w: 24pt, color: p.blue, filled: false) = box(
  width: w,
  height: 26pt,
  radius: 3pt,
  stroke: 0.8pt + color,
  fill: if filled { color.transparentize(73%) } else {
    color.transparentize(95%)
  },
  align(center + horizon, fit-label(body, w, size: 15pt, padding: 4pt)),
)
#let row(values, picked: (), w: 24pt) = grid(
  columns: (w,) * values.len(), column-gutter: 3pt,
  ..values
    .enumerate()
    .map(((i, body)) => tile(
      body,
      w: w,
      color: if i in picked { p.peach } else { p.blue },
      filled: i in picked,
    )),
)
#let read-row(values, picked, w: 24pt) = grid(
  columns: (w,) * values.len(), column-gutter: 3pt,
  ..values
    .enumerate()
    .map(((i, body)) => if i in picked {
      tile(body, w: w, color: p.peach, filled: true)
    } else {
      box(width: w, height: 26pt, radius: 3pt, stroke: (
        paint: p.overlay0,
        thickness: 0.7pt,
        dash: "dashed",
      ))
    }),
)
#let numbers = range(1, 13).map(i => [$#i$])
#let panel(title, rows) = context stack(
  dir: ttb,
  spacing: 6pt,
  text-label(title, size: 19pt),
  grid(columns: (
      calc.max(..(
        tr[组 $B$ 细读][Group $B$ reads],
        tr[组 $B$ 最大分][Group $B$ max],
        tr[主注意力][Attention],
        tr[压缩项][Compressed],
      ).map(l => measure(text-label(l)).width))
        + 3pt,
      auto,
    ), row-gutter: 5pt, column-gutter: 9pt, align: left + horizon, ..rows),
)
#panel([DSA], (
  text-label(tr[位置][Positions]),
  row(numbers),
  text-label(tr[索引分][Index scores]),
  row((2, 9, 4, 1, 0, 3, 8, 5, 0, 3, 4, 6).map(s => [$#s$]), picked: (1, 6)),
  text-label(tr[主注意力][Attention]),
  read-row(numbers, (1, 6)),
))
#v(15pt)
#panel([MSA], (
  text-label(tr[分块][Blocks]),
  row(([$1$–$4$], [$5$–$8$], [$9$–$12$]), w: 105pt),
  text-label(tr[组 $A$ 最大分][Group $A$ max]),
  row(([$9$], [$8$], tr[本块][Local]), picked: (0, 2), w: 105pt),
  text-label(tr[组 $B$ 最大分][Group $B$ max]),
  row(([$5$], [$9$], tr[本块][Local]), picked: (1, 2), w: 105pt),
  text-label(tr[组 $A$ 细读][Group $A$ reads]),
  read-row(numbers, range(4) + range(8, 12)),
  text-label(tr[组 $B$ 细读][Group $B$ reads]),
  read-row(numbers, range(4, 12)),
))
#v(15pt)
#panel([CSA], (
  text-label(tr[压缩项][Compressed]),
  row(([$c_1$], [$c_2$], [$c_3$]), picked: (1,), w: 105pt),
  text-label(tr[主注意力][Attention]),
  read-row(([$c_1$], [$c_2$], [$c_3$]), (1,), w: 105pt),
))
