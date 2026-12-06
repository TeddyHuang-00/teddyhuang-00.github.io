#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Rows are the four seats of a batch, columns are steps, and a column's width
// is how long that step takes. Blue = one output token; purple = a newcomer's
// prompt (prefill); dashed = a seat that is idle or stalled.
//   top:    static batching, finished seats sit empty until the batch ends
//   middle: continuous batching, a freed seat is refilled at once, but the
//           newcomer's whole prompt makes that one step long for everybody
//   bottom: chunked prefill, the prompt is cut into three pieces, one per step
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  let titles = (
    tr[整批处理][Static batching],
    tr[连续批处理][Continuous batching],
    tr[分块预填充][Chunked prefill],
  )
  // the grid is 14 units wide; a chunk step (1.5 units) is wide enough for
  // its label ("F 3/3") at the series tick size
  let csz = fs.tick
  let u = calc.max(0.78, (tw([F 3/3], size: csz) + 0.45) / 1.5)
  let k = u / 0.78
  // rows grow less than columns, so the panels stay wide rather than tall
  let kh = calc.min(k, 1.3)
  let sh = 0.46 * kh
  let sg = 0.12 * kh
  let pstep = 4 * (sh + sg) + 1.3
  let dcol = palette.blue
  let pcol = palette.mauve

  // kinds: "d" decode, "p" whole prefill, "c1".."c3" a prefill chunk, "w" stalled
  // after a decode, "-" empty seat. A seat cell may carry a request letter.
  let cell(x, y, w, kind, letter) = {
    let y0 = y - sh / 2
    let y1 = y + sh / 2
    if kind == "d" or kind == "dw" {
      rect(
        (x + 0.04, y0),
        (x + u - 0.04, y1),
        radius: 0.05,
        fill: dcol.transparentize(65%),
        stroke: (paint: dcol, thickness: 1.2pt),
      )
      if kind == "dw" {
        rect(
          (x + u + 0.04, y0),
          (x + w - 0.04, y1),
          radius: 0.05,
          fill: none,
          stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
        )
      }
    } else if kind == "p" {
      rect(
        (x + 0.04, y0),
        (x + w - 0.04, y1),
        radius: 0.05,
        fill: pcol.transparentize(55%),
        stroke: (paint: pcol, thickness: 1.6pt),
      )
    } else if kind.starts-with("c") {
      rect(
        (x + 0.04, y0),
        (x + w - 0.04, y1),
        radius: 0.05,
        fill: pcol.transparentize(70%),
        stroke: (paint: pcol, thickness: 1.4pt),
      )
      content((x + w / 2, y), t(
        (if letter != none { letter + " " } else { "" }) + kind.slice(1) + "/3",
        size: csz,
        fill: pcol.darken(20%),
      ))
    } else if kind == "-" {
      rect(
        (x + 0.04, y0),
        (x + w - 0.04, y1),
        radius: 0.05,
        fill: none,
        stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
      )
    }
    if letter != none and not kind.starts-with("c") {
      content((x + 0.2 * k, y), anchor: "west", t(
        letter,
        size: csz,
        fill: palette.text,
      ))
    }
  }

  // widths: one entry per step, in units of u
  // seats: one list per seat, one (kind, letter) per step
  let panel(y0, title, widths, seats) = {
    content((0, y0 + sh / 2 + 0.25), anchor: "south-west", t(
      title,
      size: fs.title,
    ))
    for (r, seat) in seats.enumerate() {
      let y = y0 - r * (sh + sg)
      let x = 0
      for (k, (kind, letter)) in seat.enumerate() {
        let w = widths.at(k) * u
        cell(x, y, w, kind, letter)
        x += w
      }
    }
  }

  let D = ("d", none)
  let E = ("-", none)
  let DW = ("dw", none)

  // ---- static
  panel(
    0,
    titles.at(0),
    (1,) * 10,
    (
      (("d", "A"), D, D, D) + (E,) * 6,
      (("d", "B"),) + (D,) * 9,
      (("d", "C"),) + (D,) * 6 + (E,) * 3,
      (("d", "D"),) + (D,) * 9,
    ),
  )

  // ---- continuous
  panel(
    -pstep,
    titles.at(1),
    (1, 1, 1, 1, 3, 1, 1, 3, 1, 1),
    (
      (("d", "A"), D, D, D, ("p", "E"), D, D, DW, D, D),
      (("d", "B"), D, D, D, DW, D, D, DW, D, D),
      (("d", "C"), D, D, D, DW, D, D, ("p", "F"), D, D),
      (("d", "D"), D, D, D, DW, D, D, DW, D, D),
    ),
  )

  // ---- chunked
  panel(
    -2 * pstep,
    titles.at(2),
    (1, 1, 1, 1, 1.5, 1.5, 1.5, 1.5, 1.5, 1.5),
    (
      (("d", "A"), D, D, D, ("c1", "E"), ("c2", "E"), ("c3", "E"), DW, DW, DW),
      (("d", "B"), D, D, D, DW, DW, DW, DW, DW, DW),
      (("d", "C"), D, D, D, DW, DW, DW, ("c1", "F"), ("c2", "F"), ("c3", "F")),
      (("d", "D"), D, D, D, DW, DW, DW, DW, DW, DW),
    ),
  )

  // time axis
  let ay = -2 * pstep - 3 * (sh + sg) - 0.55
  line(
    (0, ay),
    (14 * u + 0.3, ay),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.2pt),
  )
  content((14 * u + 0.3, ay - 0.2), anchor: "north-east", t(
    tr[时间][time],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // legend
  let ly = ay - 1.15
  let sw(x, fill, paint, dash, body) = {
    rect(
      (x, ly - 0.2),
      (x + 0.55, ly + 0.2),
      radius: 0.05,
      fill: fill,
      stroke: (paint: paint, thickness: 1.2pt, dash: dash),
    )
    content((x + 0.7, ly), anchor: "west", t(body, size: fs.note))
  }
  let items = (
    (dcol.transparentize(65%), dcol, none, tr[出一个词元][one output token]),
    (
      pcol.transparentize(55%),
      pcol,
      none,
      tr[新请求的整段输入][a new request's whole prompt],
    ),
    (none, palette.overlay0, "dashed", tr[空着或干等][seat idle or stalled]),
  )
  // one legend row if it fits under the grid, otherwise wrap the last item
  let lx = legend-xs(items.map(i => i.at(3)), size: fs.note, swatch: 0.7)
  let fits = (
    lx.last() + 0.7 + tw(items.last().at(3), size: fs.note) <= 14 * u + 0.3
  )
  for (k, it) in items.enumerate() {
    if fits or k < 2 {
      sw(lx.at(k), ..it)
    } else {
      let ly = ly - 0.6
      rect(
        (0, ly - 0.2),
        (0.55, ly + 0.2),
        radius: 0.05,
        fill: it.at(0),
        stroke: (paint: it.at(1), thickness: 1.2pt, dash: it.at(2)),
      )
      content((0.7, ly), anchor: "west", t(it.at(3), size: fs.note))
    }
  }
})
