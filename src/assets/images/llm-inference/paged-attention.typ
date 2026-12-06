#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Three conversations, each with two pages of KV. The table row of each
// conversation only says which physical block holds that page. Blocks are
// scattered; A and B start with the same prompt, so their first page points
// at the same block, with a reference count of 2.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let ca = palette.peach
  let cb = palette.green
  let cc = palette.blue
  let shared = palette.mauve

  // (name, colour, block of page 1, block of page 2)
  let convs = (
    (tr[对话 A][Chat A], ca, 3, 6),
    (tr[对话 B][Chat B], cb, 3, 1),
    (tr[对话 C][Chat C], cc, 5, 0),
  )
  let rows = (0, -1.5, -3.0)

  // ---- table: starts right after the widest conversation name
  let tx = calc.max(..convs.map(c => tw(c.at(0), size: fs.label))) + 0.4
  let cw = 2.0
  let ch = 1.0
  let thead = tr[目录：\ 每页放在几号格][Block table:\ where each\ page lives]
  content((tx, 1.3), anchor: "south-west", t(
    thead,
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((tx + cw / 2, 0.85), t(
    tr[第 1 页][page 1],
    size: fs.tick,
    fill: palette.subtext0,
  ))
  content((tx + 1.5 * cw, 0.85), t(
    tr[第 2 页][page 2],
    size: fs.tick,
    fill: palette.subtext0,
  ))
  for (i, (name, col, p1, p2)) in convs.enumerate() {
    let y = rows.at(i)
    content((tx - 0.3, y - 0.05), anchor: "east", t(
      name,
      size: fs.label,
      fill: col.darken(10%),
    ))
    for (k, blk) in (p1, p2).enumerate() {
      let isshared = blk == 3
      rect(
        (tx + k * cw, y - ch / 2 + 0.1),
        (tx + (k + 1) * cw, y + ch / 2 - 0.1),
        fill: if isshared {
          shared.transparentize(80%)
        } else {
          col.transparentize(86%)
        },
        stroke: (paint: if isshared { shared } else { col }, thickness: 1.6pt),
      )
      content((tx + (k + 0.5) * cw, y - 0.05), t(
        tr[#blk 号][\##blk],
        size: fs.label,
      ))
    }
  }

  // ---- physical blocks: two rows of four, in GPU memory
  let phead = tr[显存里的格子\ 每格存 16 个词元][Blocks in GPU memory,\ 16 tokens each]
  // the pool starts after the table, or after the table header if that is longer
  let bx = calc.max(tx + 2 * cw + 1.0, tx + tw(thead, size: fs.note) + 0.5)
  let bw = 1.35
  let bh = 1.0
  let bgap = 0.3
  let owner = (
    (0, cc),
    (1, cb),
    (2, none),
    (3, shared),
    (4, none),
    (5, cc),
    (6, ca),
    (7, none),
  )
  let pos(n) = {
    let col = calc.rem(n, 4)
    let row = calc.quo(n, 4)
    (bx + col * (bw + bgap), -0.6 - row * 1.9)
  }
  content((bx, 0.5), anchor: "south-west", t(
    phead,
    size: fs.note,
    fill: palette.subtext0,
  ))
  for (n, col) in owner {
    let (x, y) = pos(n)
    let fill = if col == none {
      palette.surface0
    } else {
      col.transparentize(80%)
    }
    let paint = if col == none { palette.overlay0 } else { col }
    rect(
      (x, y - bh / 2),
      (x + bw, y + bh / 2),
      radius: 0.08,
      fill: fill,
      stroke: (
        paint: paint,
        thickness: if n == 3 { 3pt } else { 1.6pt },
        dash: if col == none { "dashed" } else { none },
      ),
    )
    content((x + bw / 2, y), t([#n], size: fs.label, fill: if col == none {
      palette.overlay1
    } else {
      palette.text
    }))
  }
  // label under the shared block
  let (sx, sy) = pos(3)
  content((sx + bw + 0.3, sy), anchor: "west", t(
    tr[A、B 开头相同\ 共用这一格\ 引用计数 = 2][A and B\ share this block,\ refcount = 2],
    size: fs.note,
    fill: shared,
  ))
  let (ex, ey) = pos(7)
  content((ex + bw + 0.3, ey), anchor: "west", t(
    tr[虚线 = 空格\ 用到再租][dashed: free,\ taken on demand],
    size: fs.note,
    fill: palette.overlay1,
  ))
})
