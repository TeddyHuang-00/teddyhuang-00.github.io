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

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.4pt))

  let u = 0.78
  let sh = 0.46
  let sg = 0.12
  let dcol = palette.blue
  let pcol = palette.mauve

  // kinds: "d" decode, "p" whole prefill, "c1".."c3" a prefill chunk, "w" stalled
  // after a decode, "-" empty seat. A seat cell may carry a request letter.
  let cell(x, y, w, kind, letter) = {
    let y0 = y - sh / 2
    let y1 = y + sh / 2
    if kind == "d" or kind == "dw" {
      rect((x + 0.04, y0), (x + u - 0.04, y1), radius: 0.05, fill: dcol.transparentize(65%), stroke: (paint: dcol, thickness: 1.2pt))
      if kind == "dw" {
        rect((x + u + 0.04, y0), (x + w - 0.04, y1), radius: 0.05, fill: none, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
      }
    } else if kind == "p" {
      rect((x + 0.04, y0), (x + w - 0.04, y1), radius: 0.05, fill: pcol.transparentize(55%), stroke: (paint: pcol, thickness: 1.6pt))
    } else if kind.starts-with("c") {
      rect((x + 0.04, y0), (x + w - 0.04, y1), radius: 0.05, fill: pcol.transparentize(70%), stroke: (paint: pcol, thickness: 1.4pt))
      content((x + w / 2, y), t((if letter != none { letter + " " } else { "" }) + kind.slice(1) + "/3", size: 10pt, fill: pcol.darken(20%)))
    } else if kind == "-" {
      rect((x + 0.04, y0), (x + w - 0.04, y1), radius: 0.05, fill: none, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
    }
    if letter != none and not kind.starts-with("c") {
      content((x + 0.2, y), anchor: "west", t(letter, size: 10pt, fill: palette.text))
    }
  }

  // widths: one entry per step, in units of u
  // seats: one list per seat, one (kind, letter) per step
  let panel(y0, title, widths, seats) = {
    content((0, y0 + 0.55), anchor: "south-west", t(title, size: 15pt))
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
    tr[整批处理：先完事的座位空等到最慢那条结束][Static batching: finished seats idle until the slowest one ends],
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
    -3.6,
    tr[连续批处理：空位马上补人，但新人的整段输入让这一步变长][Continuous batching: seats refill at once, but a whole prompt stretches that step],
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
    -7.2,
    tr[分块预填充：整段输入切成三块，每步只带一块][Chunked prefill: the prompt is cut into three, one piece per step],
    (1, 1, 1, 1, 1.5, 1.5, 1.5, 1.5, 1.5, 1.5),
    (
      (("d", "A"), D, D, D, ("c1", "E"), ("c2", "E"), ("c3", "E"), DW, DW, DW),
      (("d", "B"), D, D, D, DW, DW, DW, DW, DW, DW),
      (("d", "C"), D, D, D, DW, DW, DW, ("c1", "F"), ("c2", "F"), ("c3", "F")),
      (("d", "D"), D, D, D, DW, DW, DW, DW, DW, DW),
    ),
  )

  // time axis
  let ay = -7.2 - 3 * (sh + sg) - 0.55
  line((0, ay), (14 * u + 0.3, ay), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.2pt))
  content((14 * u + 0.45, ay), anchor: "west", t(tr[时间][time], size: 13pt, fill: palette.subtext0))

  // legend
  let ly = ay - 0.8
  let sw(x, fill, paint, dash, body) = {
    rect((x, ly - 0.2), (x + 0.55, ly + 0.2), radius: 0.05, fill: fill, stroke: (paint: paint, thickness: 1.2pt, dash: dash))
    content((x + 0.7, ly), anchor: "west", t(body, size: 12pt))
  }
  let items = (
    (dcol.transparentize(65%), dcol, none, tr[出一个词元][one output token]),
    (pcol.transparentize(55%), pcol, none, tr[新请求的整段输入][a new request's whole prompt]),
    (none, palette.overlay0, "dashed", tr[空着或干等][seat idle or stalled]),
  )
  let lx = legend-xs(items.map(i => i.at(3)), size: 12pt, swatch: 0.7)
  for (k, it) in items.enumerate() { sw(lx.at(k), ..it) }
})
