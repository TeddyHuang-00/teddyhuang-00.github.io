#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// What the model hands back for one step: a probability for every candidate
// token, given the text so far. The numbers are illustrative.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let ctx = tr[今天天气][The weather today is]
  let cands = (
    (tr[很][very], 38),
    (tr[不错][nice], 21),
    (tr[怎么样][sunny], 14),
    (tr[真][cold], 9),
    (tr[预报][warm], 6),
    ([…], 12),
  )
  let lsz = fs.label
  let ssz = fs.note
  let row = 0.95
  let barmax = 5.0
  let pad = 0.35

  // left: the text so far, as one box
  let sub = tr[前面所有的词元][all the tokens so far]
  let cw = calc.max(tw(ctx, size: fs.label), tw(sub, size: ssz)) + 2 * pad
  let ch = 1.6
  let top = 0
  let n = cands.len()
  let mid = -(n - 1) * row / 2
  rect(
    (0, mid - ch / 2),
    (cw, mid + ch / 2),
    radius: 0.22cm,
    fill: palette.peach.transparentize(84%),
    stroke: (paint: palette.peach, thickness: 2.2pt),
  )
  content((cw / 2, mid + 0.18), t(ctx, size: fs.label))
  content((cw / 2, mid - 0.45), t(
    sub,
    size: ssz,
    fill: palette.subtext0,
  ))

  // model in the middle
  let mx = cw + 0.8
  let mlabel = tr[模型][Model]
  let mw = tw(mlabel, size: fs.label) + 2 * pad
  line((cw + 0.1, mid), (mx - 0.1, mid), mark: (end: "stealth"))
  rect(
    (mx, mid - ch / 2),
    (mx + mw, mid + ch / 2),
    radius: 0.22cm,
    fill: palette.blue.transparentize(84%),
    stroke: (paint: palette.blue, thickness: 2.2pt),
  )
  content((mx + mw / 2, mid), t(mlabel, size: fs.label))

  // right: one bar per candidate
  let lx = mx + mw + 0.8
  let labw = calc.max(..cands.map(((c, _)) => tw(c, size: lsz))) + 0.4
  let bx = lx + labw
  for (i, (c, p)) in cands.enumerate() {
    let y = top - i * row
    let last = i == n - 1
    let col = if i == 0 {
      palette.green
    } else if last {
      palette.overlay0
    } else {
      palette.blue
    }
    content((bx - 0.3, y), anchor: "east", t(c, size: lsz, fill: if last {
      palette.subtext0
    } else {
      auto
    }))
    let w = barmax * p / 40
    rect(
      (bx, y - 0.3),
      (bx + w, y + 0.3),
      radius: 0.08cm,
      fill: col.transparentize(if i == 0 { 30% } else { 65% }),
      stroke: none,
    )
    // the tail row ("…") lumps the rest of the vocabulary together; the caption says so
    content((bx + w + 0.2, y), anchor: "west", t(
      [#p%],
      size: ssz,
      fill: palette.subtext0,
    ))
    // fan of arrows from the model to each candidate
    line(
      (mx + mw + 0.1, mid),
      (bx - 0.3 - tw(c, size: lsz) - 0.15, y),
      stroke: (paint: palette.overlay0, thickness: 1.2pt),
    )
  }
})
