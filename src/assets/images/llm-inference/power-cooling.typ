#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Power per machine / rack on a log axis (1 kW .. 1 MW). Shaded: where air
// cooling still works (up to the 20-30 kW rule of thumb). The NVL72 rack's
// 264 kW is installed supply capacity, not measured draw.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let dec = 4.0 // cm per decade

  let rows = (
    (tr[机房平均机柜][Average rack], 8, tr[不到 8 kW][under 8 kW]),
    (tr[DGX H100 整机][DGX H100 server], 10.2, [10.2 kW]),
    (
      tr[DGX B200 整机][DGX B200 server],
      14.3,
      tr[约 14.3 kW][≈ 14.3 kW],
    ),
    (
      tr[GB200 NVL72 机柜][GB200 NVL72 rack],
      264,
      tr[264 kW（装机容量）][264 kW (provisioned)],
    ),
  )
  // the axis starts right after the longest row name
  let x0 = calc.max(..rows.map(r => tw(r.at(0), size: fs.label))) + 0.5
  let px(kw) = x0 + calc.log(kw, base: 10) * dec
  let xend = px(1000)
  let pitch = 1.0
  let ytop = 0
  let ybot = -(rows.len() - 1) * pitch

  // air-cooling zone and its limit band
  rect(
    (x0, ybot - 0.6),
    (px(20), ytop + 0.6),
    fill: palette.green.transparentize(85%),
    stroke: none,
  )
  rect(
    (px(20), ybot - 0.6),
    (px(30), ytop + 0.6),
    fill: palette.green.transparentize(93%),
    stroke: none,
  )
  line((px(30), ybot - 0.6), (px(30), ytop + 1.0), stroke: (
    paint: palette.green,
    thickness: 1.6pt,
    dash: "dashed",
  ))
  content(((x0 + px(30)) / 2, ytop + 0.75), anchor: "south", t(
    tr[风冷够用][Air is enough],
    size: fs.label,
    fill: palette.green.darken(10%),
  ))
  content((px(30) + 0.2, ytop + 0.75), anchor: "south-west", t(
    tr[20–30 kW 以上要换液冷][Above 20–30 kW: liquid],
    size: fs.label,
    fill: palette.blue,
  ))

  for (i, (name, kw, lab)) in rows.enumerate() {
    let y = ytop - i * pitch
    content((x0 - 0.25, y), anchor: "east", t(name, size: fs.label))
    let col = if kw > 30 { palette.blue } else { palette.overlay1 }
    rect(
      (x0, y - 0.25),
      (px(kw), y + 0.25),
      fill: col.transparentize(35%),
      stroke: none,
    )
    // value inside the bar when it fits, otherwise just past its end
    if kw > 30 or tw(lab, size: fs.note) > px(kw) - x0 - 0.3 {
      content((px(kw) + 0.2, y), anchor: "west", t(
        lab,
        size: fs.note,
        fill: if kw > 30 { palette.blue } else { palette.text },
      ))
    } else {
      content((px(kw) - 0.15, y), anchor: "east", t(lab, size: fs.note))
    }
  }

  // log axis
  let ay = ybot - 0.75
  line(
    (x0, ay),
    (xend + 0.3, ay),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  for (kw, lab) in (
    (1, [1 kW]),
    (10, [10 kW]),
    (100, [100 kW]),
    (1000, [1 MW]),
  ) {
    line((px(kw), ay), (px(kw), ay - 0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.4pt,
    ))
    content((px(kw), ay - 0.25), anchor: "north", t(
      lab,
      size: fs.tick,
      fill: palette.subtext0,
    ))
  }
  content(((x0 + xend) / 2, ay - 0.85), anchor: "north", t(
    tr[功率（对数刻度，每一格差 10 倍）][Power (log scale, 10× per step)],
    size: fs.tick,
    fill: palette.subtext0,
  ))
})
