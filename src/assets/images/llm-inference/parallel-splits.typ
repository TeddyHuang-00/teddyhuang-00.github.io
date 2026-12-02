#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Five ways to split, one row each. Every row draws the same two things:
// the input (a stack of requests, or one long request) and the model (rows =
// layers, columns = width; the EP model shows each layer as four experts).
// Dark = what one card holds; light = what other cards hold. The right column
// is the communication each split needs per step (inference, forward only).
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  let on = palette.blue
  let mine(c) = c.transparentize(35%)
  let other = palette.overlay0.transparentize(75%)
  let edge = palette.overlay1

  let pitch = 2.3
  let ix = 0 // input glyph, set once the row labels are measured
  let mw = 3.0
  let mh = 1.6

  // input glyphs
  let batch(ix, y, held) = {
    for k in range(4) {
      let yy = y + 0.6 - k * 0.4
      rect(
        (ix, yy - 0.14),
        (ix + 1.2, yy + 0.14),
        radius: 0.04,
        fill: if held.contains(k) { mine(on) } else { other },
        stroke: (paint: edge, thickness: 0.8pt),
      )
    }
  }
  let seq(ix, y, held) = {
    // one long request, cut along its length
    for k in range(4) {
      let x0 = ix + k * 0.42
      rect(
        (x0, y - 0.16),
        (x0 + 0.42, y + 0.16),
        fill: if held.contains(k) { mine(on) } else { other },
        stroke: (paint: edge, thickness: 0.8pt),
      )
    }
  }

  // model block: 3 layers × 3 width slices
  let grid(mx, y, pick) = {
    for r in range(3) {
      for c in range(3) {
        let x0 = mx + c * mw / 3
        let y1 = y + mh / 2 - r * mh / 3
        rect(
          (x0, y1 - mh / 3),
          (x0 + mw / 3, y1),
          fill: if pick(r, c) { mine(on) } else { other },
          stroke: (paint: edge, thickness: 0.8pt),
        )
      }
    }
  }
  // EP block: 3 layers × 4 experts
  let experts(mx, y, pick) = {
    for r in range(3) {
      for c in range(4) {
        let x0 = mx + c * mw / 4
        let y1 = y + mh / 2 - r * mh / 3
        rect(
          (x0 + 0.06, y1 - mh / 3 + 0.06),
          (x0 + mw / 4 - 0.06, y1 - 0.06),
          radius: 0.04,
          fill: if pick(r, c) { mine(on) } else { other },
          stroke: (paint: edge, thickness: 0.8pt),
        )
      }
    }
  }

  let rows = (
    (
      tr[数据并行 DP][Data parallel DP],
      tr[切请求][splits requests],
      "batch",
      (0, 1),
      (r, c) => true,
      tr[无稳态通信\ 代价：权重整份复制][no steady traffic\ cost: full weight copies],
    ),
    (
      tr[张量并行 TP][Tensor parallel TP],
      tr[切宽度][splits width],
      "batch",
      (0, 1, 2, 3),
      (r, c) => c == 0,
      tr[每层 2 次 all-reduce\ 次数 = 层数，必须在机内][2 all-reduces per layer\ count = layers, keep in-node],
    ),
    (
      tr[流水线并行 PP][Pipeline parallel PP],
      tr[切层][splits layers],
      "batch",
      (0, 1, 2, 3),
      (r, c) => r == 0,
      tr[每个阶段边界发一次激活\ 能跨机，代价是气泡][one send per stage boundary\ crosses nodes, costs bubbles],
    ),
    (
      tr[专家并行 EP][Expert parallel EP],
      tr[切专家][splits experts],
      "batch",
      (0, 1, 2, 3),
      (r, c) => c == 1,
      tr[每个 MoE 层 2 次 all-to-all\ 量随请求数涨][2 all-to-alls per MoE layer\ grows with requests],
    ),
    (
      tr[上下文并行 CP][Context parallel CP],
      tr[切序列][splits the sequence],
      "seq",
      (1,),
      (r, c) => true,
      tr[每层 KV 块绕环转一圈\ 只在预填充时有用][KV blocks circle the ring\ per layer, prefill only],
    ),
  )

  // columns follow the widest row label, so long names push everything right
  let ix = (
    calc.max(..rows.map(r => calc.max(tw(r.at(0), size: fs.label), tw(
      r.at(1),
      size: fs.note,
    ))))
      + 0.7
  )
  let mx = ix + 2.5
  let tx = mx + mw + 0.8
  content((ix + 0.6, 1.25), anchor: "south", t(
    tr[输入][Input],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((mx + mw / 2, 1.25), anchor: "south", t(
    tr[模型][Model],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((tx, 1.25), anchor: "south-west", t(
    tr[每一步要搬什么][What moves each step],
    size: fs.note,
    fill: palette.subtext0,
  ))
  for (i, (name, what, kind, held, pick, traffic)) in rows.enumerate() {
    let y = -i * pitch
    content((0, y + 0.25), anchor: "west", t(name, size: fs.label))
    content((0, y - 0.4), anchor: "west", t(
      what,
      size: fs.note,
      fill: palette.subtext0,
    ))
    if kind == "batch" { batch(ix, y, held) } else { seq(ix, y, held) }
    if name == tr[专家并行 EP][Expert parallel EP] {
      experts(mx, y, pick)
    } else {
      grid(
        mx,
        y,
        pick,
      )
    }
    content((tx, y), anchor: "west", t(traffic, size: fs.note))
  }

  // legend
  let ly = -5 * pitch + 0.75
  rect((0, ly - 0.2), (0.5, ly + 0.2), fill: mine(on), stroke: (
    paint: edge,
    thickness: 0.8pt,
  ))
  content((0.7, ly), anchor: "west", t(
    tr[一张卡负责的部分][held by one GPU],
    size: fs.note,
  ))
  rect((5.6, ly - 0.2), (6.1, ly + 0.2), fill: other, stroke: (
    paint: edge,
    thickness: 0.8pt,
  ))
  content((6.3, ly), anchor: "west", t(
    tr[其他卡负责的部分][held by other GPUs],
    size: fs.note,
  ))
  let full = tx + calc.max(..rows.map(r => tw(r.at(5), size: fs.note)))
})
