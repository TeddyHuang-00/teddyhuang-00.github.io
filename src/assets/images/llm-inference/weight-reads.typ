#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The first waste: every token moves the whole parameter set from storage to
// the (small) compute units, uses it once, and drops it. Three tokens, three
// full trips; the load per trip never shrinks.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let toks = if lang == "zh" { ([很], [好], [，]) } else { ([is], [nice], [.]) }
  let rows = toks.len()
  let row = 1.7
  let bh = 0.8
  let lsz = fs.label

  let labels = range(rows).map(i => tr[第 #(i + 1) 个词元][Token #(i + 1)])
  let lw = calc.max(..labels.map(l => tw(l, size: lsz))) + 0.6

  // storage column: one tall box holding the parameters
  let sx = lw
  let slabel = tr[存储（显存）][Storage (GPU memory)]
  let sw = calc.max(tw(slabel, size: fs.label) + 0.6, 4.6)
  let top = 1.4
  let bottom = -(rows - 1) * row - bh / 2 - 0.4
  rect(
    (sx, bottom),
    (sx + sw, top),
    radius: 0.2cm,
    fill: palette.peach.transparentize(90%),
    stroke: (paint: palette.peach, thickness: 2pt),
  )
  content((sx + sw / 2, top - 0.45), t(slabel, size: fs.label))

  // compute column: small
  let clabel = tr[计算单元][Compute]
  let cw = (
    calc.max(tw(clabel, size: fs.label), tw(
      tr[用一次][used once],
      size: fs.note,
    ))
      + 0.6
  )
  // the trip in between is labelled, so leave room for the text
  let trip = tr[整套参数搬一遍][the whole parameter set, moved]
  // the label wraps above the first arrow instead of widening the gap
  // two lines at most: wrap at a bit over half the label width
  let tripw = tw(trip, size: fs.note) * 0.7
  let gapw = calc.max(4.2, tripw + 0.8)
  let cx = sx + sw + gapw
  rect(
    (cx, bottom),
    (cx + cw, top),
    radius: 0.2cm,
    fill: palette.blue.transparentize(90%),
    stroke: (paint: palette.blue, thickness: 2pt),
  )
  content((cx + cw / 2, top - 0.45), t(clabel, size: fs.label))

  // the parameter strip: many small cells
  let cells = 14
  let pad = 0.3
  let cwid = (sw - 2 * pad) / cells
  let strip(x0, y, col, alpha) = {
    for j in range(cells) {
      let x = x0 + j * cwid
      rect(
        (x + 0.02, y - bh / 2),
        (x + cwid - 0.02, y + bh / 2),
        fill: col.transparentize(alpha),
        stroke: none,
      )
    }
  }

  for k in range(rows) {
    let y = -k * row
    content((0, y), anchor: "west", t(
      labels.at(k),
      size: lsz,
      fill: palette.subtext0,
    ))
    strip(sx + pad, y, palette.peach, 40%)
    // the trip
    line(
      (sx + sw + 0.15, y),
      (cx - 0.15, y),
      mark: (end: "stealth"),
      stroke: (paint: palette.red, thickness: 2.4pt),
    )
    if k == 0 {
      content(((sx + sw + cx) / 2, y + 0.25), anchor: "south", wrap(
        trip,
        tripw,
        size: fs.note,
        fill: palette.red,
        align: center,
      ))
    }
    // used once, then dropped
    let ux = cx + cw / 2
    content((ux, y), t(
      tr[用一次][used once],
      size: fs.note,
      fill: palette.blue,
    ))
    // out comes one token
    let ox = cx + cw + 0.8
    line((cx + cw + 0.1, y), (ox - 0.1, y), mark: (end: "stealth"))
    let tw0 = calc.max(0.95, tw(toks.at(k), size: fs.label) + 0.6)
    rect(
      (ox, y - bh / 2 - 0.05),
      (ox + tw0, y + bh / 2 + 0.05),
      radius: 0.12cm,
      fill: palette.green.transparentize(70%),
      stroke: (paint: palette.green, thickness: 1.8pt),
    )
    content((ox + tw0 / 2, y), t(toks.at(k), size: fs.label))
  }
})
