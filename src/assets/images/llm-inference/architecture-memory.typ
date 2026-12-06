#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let label(body) = t(body, size: fs.label)
#let slot(body, color: p.overlay0, filled: false) = box(
  width: 23pt,
  height: 25pt,
  radius: 2pt,
  fill: if filled { color.transparentize(74%) } else { none },
  stroke: 0.7pt + color,
  align(center + horizon, label(body)),
)
#let state(body) = box(
  width: 48pt,
  height: 25pt,
  radius: 2pt,
  fill: p.mauve.transparentize(74%),
  stroke: 0.7pt + p.mauve,
  align(center + horizon, label(body)),
)
#let slots(stored, read) = grid(
  columns: (auto,) * 12, column-gutter: 2pt,
  ..range(1, 13).map(i => {
    let color = if i in read {
      p.peach
    } else if i in stored {
      p.blue
    } else {
      p.overlay0
    }
    slot(
      if i in stored { [] } else { [·] },
      color: color,
      filled: i in stored,
    )
  }),
)
#grid(
  columns: (auto, auto),
  column-gutter: 8pt,
  row-gutter: 5pt,
  align: left + horizon,
  label(tr[位置][Position]),
  grid(
    columns: (auto,) * 12, column-gutter: 2pt,
    ..range(1, 13).map(i => box(width: 23pt, align(center, label([#i])))),
  ),

  label(tr[全注意力][Full attention]), slots(range(1, 13), range(1, 13)),
  label(tr[滑动窗口][Sliding window]), slots(range(9, 13), range(9, 13)),
  label(tr[开头 + 窗口][Sink + window]),
  slots((1,) + range(9, 13), (1,) + range(9, 13)),

  label(tr[稀疏索引][Sparse index]), slots(range(1, 13), (2, 7)),
  label(tr[递推层][Recurrent layer]),
  stack(dir: ltr, spacing: 6pt, slots((), ()), state[$S_12$]),
)
#v(6pt)
#grid(
  columns: (auto,) * 8,
  column-gutter: (5pt, 16pt) * 4,
  align: left + horizon,
  slot([], color: p.peach, filled: true),
  label(tr[读取][Read]),
  slot([], color: p.blue, filled: true),
  label(tr[仅存储][Stored only]),
  slot([·]),
  label(tr[未保留][Absent]),
  box(
    width: 23pt,
    height: 25pt,
    radius: 2pt,
    fill: p.mauve.transparentize(74%),
    stroke: 0.7pt + p.mauve,
  ),
  label(tr[固定大小状态][Fixed-size state]),
)
