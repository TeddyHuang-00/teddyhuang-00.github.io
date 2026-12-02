#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Recap of the post: every chapter finds one place where generation is slow
// (red), names the fix (blue) and what the fix saves (green). The last row is
// the wall no single-card trick gets past, handed on to the next post.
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
      tr[中间结果来回搬][Intermediates round-trip],
      tr[融合 · FlashAttention][Fusion · FlashAttention],
      tr[显存读写][Memory traffic],
    ),
    (
      tr[CPU 逐条发命令][CPU issues each kernel],
      [CUDA Graph],
      tr[等待][Idle time],
    ),
    (
      tr[前文每步重算][Context recomputed],
      tr[KV 缓存][KV cache],
      tr[计算][Compute],
    ),
    (
      tr[笔记太占地方][KV cache too big],
      tr[GQA · MLA · 分页 · 窗口][GQA · MLA · paging · window],
      tr[显存][Memory],
    ),
    (
      tr[序列太长][Sequences too long],
      tr[子词 BPE][Subword BPE],
      tr[步数][Steps],
    ),
    (
      tr[每个数太宽][Numbers too wide],
      tr[量化][Quantisation],
      tr[显存 · 带宽][Memory · bandwidth],
    ),
    (
      tr[一趟只服务一人][One trip, one request],
      tr[连续批处理][Continuous batching],
      tr[每人分摊的读取][Reads per request],
    ),
    (
      tr[一步只出一字][One token per step],
      tr[推测解码 · MTP][Speculative decoding · MTP],
      tr[读取次数][Number of reads],
    ),
    (tr[参数太多][Too many parameters], [MoE], tr[每步读取][Reads per step]),
  )
  let last = (
    tr[一张卡装不下][Does not fit on one GPU],
    tr[拆到多卡（下一篇）][Split across GPUs (next post)],
  )
  let heads = (tr[慢在哪][Where it is slow], tr[办法][Fix], tr[省下的][Saves])

  let pad = 0.5
  let gap = 1.3
  let col-w(i) = calc.max(
    ..rows.map(r => tw(r.at(i), size: sz)),
    tw(heads.at(i), size: hsz),
    if i < 2 { tw(last.at(i), size: sz) } else { 0 },
  )
  let ws = (col-w(0) + 0.5, col-w(1) + 2 * pad, col-w(2))
  let xs = lay-out-row(ws, gap: gap)
  let cx(i) = xs.at(i) + ws.at(i) / 2

  let bh = 0.8
  let pitch = 1.2

  for i in range(3) {
    content((cx(i), 0.75), t(heads.at(i), size: hsz, fill: palette.subtext0))
  }

  let row(k, wall, fix, save, fix-col) = {
    let y = -k * pitch
    line((xs.at(0), y - bh / 2), (xs.at(0), y + bh / 2), stroke: (
      paint: palette.red,
      thickness: 4pt,
    ))
    content((xs.at(0) + 0.25, y), anchor: "west", t(
      wall,
      size: sz,
      fill: palette.red,
    ))
    line(
      (xs.at(0) + ws.at(0) + 0.1, y),
      (xs.at(1) - 0.15, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
    rect(
      (xs.at(1), y - bh / 2),
      (xs.at(1) + ws.at(1), y + bh / 2),
      radius: 0.1,
      fill: fix-col.transparentize(82%),
      stroke: (paint: fix-col, thickness: 1.6pt),
    )
    content((cx(1), y), t(fix, size: sz, fill: fix-col))
    if save != none {
      line(
        (xs.at(1) + ws.at(1) + 0.1, y),
        (xs.at(2) - 0.15, y),
        mark: (end: "stealth"),
        stroke: (paint: palette.overlay1, thickness: 1.6pt),
      )
      content((cx(2), y), t(save, size: sz, fill: palette.green))
    }
  }

  for (k, (wall, fix, save)) in rows.enumerate() {
    row(k, wall, fix, save, palette.blue)
  }
  // separator, then the wall the next post takes over
  let sy = -(rows.len() - 0.5) * pitch
  line((xs.at(0), sy), (xs.at(2) + ws.at(2), sy), stroke: (
    paint: palette.overlay0,
    thickness: 1pt,
    dash: "dashed",
  ))
  row(rows.len(), last.at(0), last.at(1), none, palette.overlay1)
})
