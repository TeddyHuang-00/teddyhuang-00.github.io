#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The same row of weights, three ways of handing out scales. Each bar is a
// weight (height = magnitude, mostly small, a few outliers); each orange square
// under a group is one 16-bit scale shared by that group. 64 bars stand for
// 512 weights, so a group of 16 bars is "128" and a group of 4 bars is "32".
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let n = 64
  let bw = 0.19
  let x0 = 0
  let width = n * bw
  let hmax = 1.0

  // deterministic "weights": small values with two outliers
  let mags = range(n).map(i => {
    let v = calc.rem(i * 37 + 11, 23) / 23
    0.12 + 0.28 * v
  })
  let mags = mags
    .enumerate()
    .map(((i, m)) => if i == 9 or i == 45 { 1.0 } else { m })

  let rows = (
    (
      tr[整张表一把尺子][One scale for the whole tensor],
      n,
      tr[约 4 位][≈ 4 bits],
      tr[大数把刻度撑开，\ 小数挤进同一格][outliers stretch\ the scale, small\ values collapse],
    ),
    (
      tr[每 128 个数一把尺子][One scale per 128 numbers],
      16,
      tr[4.125 位][4.125 bits],
      tr[常用][the usual choice],
    ),
    (
      tr[每 32 个数一把尺子][One scale per 32 numbers],
      4,
      tr[4.5 位][4.5 bits],
      tr[尺子自己变贵][the scales\ cost bits],
    ),
  )
  let pitch = 2.9

  content((width + 0.6, 1.55), anchor: "west", t(
    tr[每个参数实际占几位][Real bits per weight],
    size: fs.note,
    fill: palette.subtext0,
  ))

  for (r, (name, g, bits, note)) in rows.enumerate() {
    let y = -r * pitch
    content((x0, y + 1.55), anchor: "west", t(name, size: fs.label))

    // the weights
    for i in range(n) {
      let x = x0 + i * bw
      rect(
        (x + 0.04, y + 0.1),
        (x + bw - 0.04, y + 0.1 + mags.at(i) * hmax),
        fill: palette.blue.transparentize(55%),
        stroke: none,
      )
    }
    line((x0, y + 0.1), (x0 + width, y + 0.1), stroke: (
      paint: palette.overlay1,
      thickness: 1pt,
    ))

    // one scale per group
    let groups = calc.quo(n, g)
    let sq = calc.min(0.36, g * bw - 0.08)
    for k in range(groups) {
      let a = x0 + k * g * bw
      let b = a + g * bw
      if k > 0 {
        line((a, y + 0.02), (a, y + 1.2), stroke: (
          paint: palette.peach,
          thickness: 1pt,
          dash: "dashed",
        ))
      }
      let cx = (a + b) / 2
      rect(
        (cx - sq / 2, y - 0.5),
        (cx + sq / 2, y - 0.5 + sq),
        fill: palette.peach,
        stroke: (paint: palette.peach.darken(10%), thickness: 1pt),
      )
    }

    content((width + 0.6, y + 0.75), anchor: "west", t(
      bits,
      size: fs.callout,
      fill: palette.peach.darken(10%),
    ))
    content((width + 0.6, y + 0.2), anchor: "north-west", t(
      note,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }

  // legend
  let ly = -2 * pitch - 1.4
  rect(
    (x0, ly - 0.25),
    (x0 + 0.2, ly + 0.25),
    fill: palette.blue.transparentize(55%),
    stroke: none,
  )
  content((x0 + 0.4, ly), anchor: "west", t(
    tr[一根 = 一个权重，高度 = 大小][bar = one weight, height = its magnitude],
    size: fs.note,
  ))
  // the second item goes on the same line if it fits under the chart, else below
  let l1w = (
    0.4
      + tw(
        tr[一根 = 一个权重，高度 = 大小][bar = one weight, height = its magnitude],
        size: fs.note,
      )
  )
  let l2text = tr[一块 = 一把 16 位的尺子，管它上面那一组][square = one 16-bit scale, shared by the group above it]
  let l2x = x0 + calc.max(9.0, l1w + 0.8)
  let l2 = if l2x + 0.55 + tw(l2text, size: fs.note) <= width + 0.2 {
    (l2x, ly)
  } else {
    (x0, ly - 1.0)
  }
  rect(
    (l2.at(0), l2.at(1) - 0.18),
    (l2.at(0) + 0.36, l2.at(1) + 0.18),
    fill: palette.peach,
    stroke: none,
  )
  content((l2.at(0) + 0.55, l2.at(1)), anchor: "west", t(l2text, size: fs.note))
})
