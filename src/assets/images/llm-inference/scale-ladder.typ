#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The thread of the post: each row is one step of scaling up. A scale hits a
// wall (red), a new piece of hardware or software gets past it (blue), and
// that lets the next row's scale happen (the arrows down the scale column).
// Column widths come from the widest label in each column.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let sz = fs.label
  let hsz = fs.note
  let rows = (
    (
      [—],
      tr[一张卡][One GPU],
      tr[权重装不下][Won't fit],
      tr[拆模型：TP · PP][Split: TP · PP],
    ),
    (
      [2016–18],
      tr[一台 8 卡机][8-GPU server],
      tr[PCIe 太窄][Slow PCIe],
      [NVLink · NVSwitch],
    ),
    (
      [2017–20],
      tr[几十台机器][Tens of nodes],
      tr[网络要过 CPU][CPU in path],
      tr[RDMA：IB · RoCE][RDMA: IB · RoCE],
    ),
    (
      [2019–23],
      tr[上万张卡][10,000+ GPUs],
      tr[布线与拥塞][Congestion],
      tr[Clos · 树形归约][Clos, tree reduce],
    ),
    (
      [2020–25],
      tr[MoE、长上下文][MoE, long seq],
      tr[全对全跨机][All-to-all],
      tr[超节点][Superpods],
    ),
    (
      [2024–],
      tr[一柜 72 卡][72-GPU rack],
      tr[铜线够不着][Copper reach],
      tr[光：CPO · OCS][Optics: CPO · OCS],
    ),
    (
      [2024–],
      tr[十万卡机房][100k-GPU site],
      tr[一柜 264 kW][264 kW/rack],
      tr[液冷 · 新配电][Liquid · new grid],
    ),
  )
  let heads = (
    tr[年代][Years],
    tr[规模][Scale],
    tr[撞到的墙][Wall],
    tr[解法][Fix],
  )

  let pad = 0.3 // horizontal padding inside a box
  let gap = 0.75 // between columns (room for the arrows)
  let col-w(i) = calc.max(
    ..rows.map(r => tw(r.at(i), size: if i == 0 {
      fs.note
    } else {
      sz
    })),
    tw(
      heads.at(i),
      size: hsz,
    ),
  )
  let ws = (col-w(0), col-w(1) + 2 * pad, col-w(2) + 0.35, col-w(3) + 2 * pad)
  // the years column has no arrow after it, so it sits closer
  let xs = lay-out-row(ws, gap: gap)
    .enumerate()
    .map(((i, x)) => if i == 0 { x } else { x - 0.35 })
  let cx(i) = xs.at(i) + ws.at(i) / 2

  let bh = 0.85 // box height
  let pitch = 1.45 // row pitch

  // headers
  for i in range(4) {
    content((cx(i), 0.75), t(heads.at(i), size: hsz, fill: palette.subtext0))
  }

  for (k, (yr, scale, wall, fix)) in rows.enumerate() {
    let y = -k * pitch
    // years
    content((cx(0), y), t(yr, size: fs.note, fill: palette.subtext0))
    // scale
    rect(
      (xs.at(1), y - bh / 2),
      (xs.at(1) + ws.at(1), y + bh / 2),
      radius: 0.1,
      fill: palette.surface0,
      stroke: (paint: palette.overlay1, thickness: 1.4pt),
    )
    content((cx(1), y), t(scale, size: sz))
    // arrow into the wall
    line(
      (xs.at(1) + ws.at(1) + 0.1, y),
      (xs.at(2) - 0.15, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
    // the wall: a short red bar and the label
    line((xs.at(2), y - bh / 2), (xs.at(2), y + bh / 2), stroke: (
      paint: palette.red,
      thickness: 4pt,
    ))
    content((xs.at(2) + 0.25, y), anchor: "west", t(
      wall,
      size: sz,
      fill: palette.red,
    ))
    // arrow into the fix
    line(
      (xs.at(2) + ws.at(2) + 0.1, y),
      (xs.at(3) - 0.15, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
    rect(
      (xs.at(3), y - bh / 2),
      (xs.at(3) + ws.at(3), y + bh / 2),
      radius: 0.1,
      fill: palette.blue.transparentize(82%),
      stroke: (paint: palette.blue, thickness: 1.6pt),
    )
    content((cx(3), y), t(fix, size: sz, fill: palette.blue))
    // the fix lets the next scale happen
    if k < rows.len() - 1 {
      line(
        (cx(1), y - bh / 2 - 0.05),
        (cx(1), y - pitch + bh / 2 + 0.05),
        mark: (end: "stealth"),
        stroke: (paint: palette.green, thickness: 1.8pt),
      )
    }
  }
})
