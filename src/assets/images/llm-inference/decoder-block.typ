#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// One layer = look back (attention) then think (MLP). The layer repeats 32
// times; only after the last layer does the model score the vocabulary once.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let labels = (
    (
      tr[看前文][Look back],
      tr[注意力：和前面每个词元比相关度][Attention: score every earlier token],
    ),
    (
      tr[自己琢磨][Think],
      tr[前馈网络：查表、加权、求和][MLP: look up, weight, sum],
    ),
    (
      tr[挑下一个词元][Pick the next token],
      tr[32 层都走完之后，只做一次][once, after all 32 layers],
    ),
  )
  // all three boxes share the width of the longest label
  let bw = calc.max(9.6, ..labels.map(((a, b)) => (
    calc.max(tw(a, size: fs.label), tw(b, size: fs.note)) + 1.0
  )))
  let bh = 2.1
  let x = 0

  let box(y, label, sub, col) = {
    rect(
      (x, y - bh / 2),
      (x + bw, y + bh / 2),
      radius: 0.24cm,
      fill: col.transparentize(84%),
      stroke: (paint: col, thickness: 2.2pt),
    )
    content((x + bw / 2, y + 0.35), t(label, size: fs.label))
    content((x + bw / 2, y - 0.45), t(
      sub,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  let down(y0, y1) = line((x + bw / 2, y0), (x + bw / 2, y1), mark: (
    end: "stealth",
  ))

  let y1 = 2.0 // look back
  let y2 = -1.0 // think
  let ft = y1 + bh / 2 + 0.5
  let fb = y2 - bh / 2 - 0.5
  let yo = fb - 1.0 - bh / 2 // pick a token

  // input
  content((x + bw / 2, ft + 1.35), t(
    tr[当前位置的一串数（4096 个）][The vector at this position (4096 numbers)],
    size: fs.note,
    fill: palette.subtext0,
  ))
  down(ft + 0.95, ft + 0.1)

  // the layer frame
  rect(
    (x - 0.5, fb),
    (x + bw + 0.5, ft),
    radius: 0.3cm,
    fill: none,
    stroke: (paint: palette.green, thickness: 1.6pt, dash: "dashed"),
  )
  content((x - 0.3, ft + 0.3), anchor: "south-west", t(
    tr[一层][One layer],
    size: fs.note,
    fill: palette.green,
  ))

  box(y1, ..labels.at(0), palette.blue)
  down(y1 - bh / 2 - 0.08, y2 + bh / 2 + 0.12)
  box(y2, ..labels.at(1), palette.blue)

  // the layer runs 32 times, each with its own weights
  let lx = x + bw + 0.5
  bezier(
    (lx + 0.05, y2),
    (lx + 0.05, y1),
    (lx + 1.8, y2 - 0.3),
    (lx + 1.8, y1 + 0.3),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2.2pt),
  )
  content((lx + 2.25, (y1 + y2) / 2 + 0.4), anchor: "west", t(
    [×32],
    size: fs.callout,
    fill: palette.green,
  ))
  content((lx + 2.25, (y1 + y2) / 2 - 0.55), anchor: "west", t(
    tr[每层各有\ 一套参数][each layer has\ its own weights],
    size: fs.note,
    fill: palette.green,
  ))

  // after the last layer
  down(fb - 0.08, yo + bh / 2 + 0.1)
  box(yo, ..labels.at(2), palette.peach)
})
