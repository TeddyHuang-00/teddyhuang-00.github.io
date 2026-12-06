#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Generation step by step: each row is one pass. The model reads the whole
// row (everything so far) and emits one new token, which becomes the last
// cell of the next row.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let prompt = if lang == "zh" {
    ([今], [天], [天], [气])
  } else {
    ([The], [weather], [today])
  }
  let outs = if lang == "zh" { ([很], [好], [，]) } else { ([is], [nice], [.]) }
  let csz = fs.label
  let pad = 0.32
  let gap = 0.12
  let ch = 0.95
  let row = 1.75

  // every cell as wide as its own text; the same token keeps its width in all rows
  let cw(tok) = calc.max(0.95, tw(tok, size: csz) + 2 * pad)
  let steps = outs.len()
  let labels = range(steps).map(i => tr[第 #(i + 1) 步][Step #(i + 1)])
  let lw = calc.max(..labels.map(l => tw(l, size: fs.label))) + 0.5
  let mlabel = tr[模型][Model]
  let mw = tw(mlabel, size: fs.label) + 0.6

  let cell(x, y, tok, col, alpha) = {
    let w = cw(tok)
    rect(
      (x, y - ch / 2),
      (x + w, y + ch / 2),
      radius: 0.12cm,
      fill: col.transparentize(alpha),
      stroke: (paint: col, thickness: 1.8pt),
    )
    content((x + w / 2, y), t(tok, size: csz))
  }

  // width of the longest input row, so the model boxes line up in one column
  let seq-w(k) = (
    (prompt + outs.slice(0, k)).map(cw).sum() + gap * (prompt.len() + k - 1)
  )
  let maxin = seq-w(steps - 1)
  let mx = lw + maxin + 0.9

  for k in range(steps) {
    let y = -k * row
    content((0, y), anchor: "west", t(
      labels.at(k),
      size: fs.label,
      fill: palette.subtext0,
    ))
    let x = lw
    let seq = prompt + outs.slice(0, k)
    for (i, tok) in seq.enumerate() {
      let fresh = i == seq.len() - 1 and k > 0
      let col = if fresh { palette.green } else { palette.peach }
      cell(x, y, tok, col, if fresh { 70% } else { 84% })
      x += cw(tok) + gap
    }
    // brace-like bar under the row: the model reads all of it
    let x1 = x - gap
    line((lw, y - ch / 2 - 0.14), (x1, y - ch / 2 - 0.14), stroke: (
      paint: palette.blue,
      thickness: 1.4pt,
    ))
    line(
      (x1 + 0.1, y),
      (mx - 0.1, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.blue, thickness: 1.8pt),
    )
    rect(
      (mx, y - ch / 2),
      (mx + mw, y + ch / 2),
      radius: 0.16cm,
      fill: palette.blue.transparentize(84%),
      stroke: (paint: palette.blue, thickness: 1.8pt),
    )
    content((mx + mw / 2, y), t(mlabel, size: fs.label))
    let ox = mx + mw + 0.8
    line((mx + mw + 0.1, y), (ox - 0.1, y), mark: (end: "stealth"))
    cell(ox, y, outs.at(k), palette.green, 70%)
    let w = cw(outs.at(k))
    // the new token drops into the next row
    if k < steps - 1 {
      let tx = lw + seq-w(k + 1) - cw(outs.at(k)) / 2
      line(
        (ox + w / 2, y - ch / 2 - 0.08),
        (ox + w / 2, y - row / 2),
        (tx, y - row / 2),
        (tx, y - row + ch / 2 + 0.1),
        mark: (end: "stealth"),
        stroke: (paint: palette.green, thickness: 1.6pt, dash: "dashed"),
      )
    }
  }
})
