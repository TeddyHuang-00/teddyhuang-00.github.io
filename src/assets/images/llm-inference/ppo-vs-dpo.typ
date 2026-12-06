#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// What each method keeps in memory during training, and where its data
// comes from. PPO (as in InstructGPT): policy and value model are trained,
// reference and reward model are frozen, answers are sampled on the fly.
// DPO: policy and frozen reference only, trained on a fixed set of pairs.
// The two models DPO drops stay as dashed, crossed-out slots in its row.
#context cetz.canvas({
  import cetz.draw: *

  let trained = palette.blue
  let frozen = palette.overlay1
  let gone = palette.red
  let size = fs.label
  let small = fs.note

  let cols = (
    (tr[策略][Policy], tr[训练][trained], trained),
    (tr[参考模型][Reference], tr[冻结][frozen], frozen),
    (tr[奖励模型][Reward\ model], tr[冻结][frozen], frozen),
    (tr[价值模型][Value\ model], tr[训练][trained], trained),
  )
  let data = (
    tr[现场采样\ 的回答][Live\ samples],
    tr[现成的\ 偏好对][Fixed\ pairs],
  )
  let row-names = ([PPO], [DPO])

  // every model box has the same size, set by the widest label
  let bw = calc.max(..cols.map(c => tw(c.at(0), size: size))) + 0.5
  let name-h = calc.max(..cols.map(c => th(c.at(0), size: size)))
  let sub-h = th(cols.at(0).at(1), size: small)
  let bh = name-h + sub-h + 1.0
  let gap = 0.3
  let name-w = calc.max(..row-names.map(n => tw(n, size: size))) + 0.4
  let data-w = calc.max(..data.map(d => tw(d, size: small))) + 0.6
  let x0 = name-w
  let xs = range(cols.len()).map(i => x0 + i * (bw + gap))
  let xd = xs.last() + bw + 1.0

  let box-at(x, y, name, sub, col, dropped: false) = {
    rect(
      (x, y),
      (x + bw, y + bh),
      radius: 0.15,
      fill: if dropped { none } else { col.transparentize(85%) },
      stroke: if dropped {
        (paint: palette.overlay0, thickness: 1.3pt, dash: "dashed")
      } else {
        (paint: col, thickness: 1.6pt)
      },
    )
    let fg = if dropped { palette.overlay0 } else { palette.text }
    content((x + bw / 2, y + 0.3 + sub-h + 0.35), anchor: "south", align(
      center,
      t(name, size: size, fill: fg),
    ))
    content((x + bw / 2, y + 0.3), anchor: "south", t(
      sub,
      size: small,
      fill: if dropped { palette.overlay0 } else { col },
    ))
    if dropped {
      line((x + 0.2, y + 0.2), (x + bw - 0.2, y + bh - 0.2), stroke: (
        paint: gone,
        thickness: 2pt,
      ))
    }
  }

  for (r, rn) in row-names.enumerate() {
    let y = (1 - r) * (bh + 1.1)
    content((name-w - 0.5, y + bh / 2), anchor: "east", t(
      rn,
      size: size,
      weight: "bold",
    ))
    for (i, (name, sub, col)) in cols.enumerate() {
      box-at(xs.at(i), y, name, sub, col, dropped: r == 1 and i >= 2)
    }
    // where the training data comes from
    line(
      (xd - 0.3, y + bh / 2),
      (xd - 0.85, y + bh / 2),
      stroke: (
        paint: palette.overlay1,
        thickness: 1.5pt,
      ),
      mark: (end: "stealth"),
    )
    content((xd, y + bh / 2), anchor: "west", t(
      data.at(r),
      size: small,
      fill: if r == 0 { palette.peach } else { palette.green },
    ))
  }
})
