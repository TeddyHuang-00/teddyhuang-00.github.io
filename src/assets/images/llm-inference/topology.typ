#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Top: inside one 8-GPU machine every card reaches the NVSwitch at 450 GB/s each way;
// leaving the machine goes through a NIC at 50 GB/s (400 Gb/s IB NDR).
// Bottom: per-card bandwidth ladder, bars to linear scale.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let sz = calc.max(1.0, tw([GPU], size: fs.note) + 0.3)
  let pitch = sz + 0.3
  let top = 6.6
  let sw = 4.6 // switch line

  // chassis
  rect(
    (-0.4, 3.0),
    (8 * pitch + 0.1, top + 0.55),
    radius: 0.2,
    fill: none,
    stroke: (paint: palette.overlay1, thickness: 1.4pt, dash: "dashed"),
  )
  content((-0.4, top + 0.65), anchor: "south-west", t(
    tr[一台 8 卡机（NVLink 域）][One 8-GPU server (NVLink domain)],
    size: fs.label,
    fill: palette.subtext0,
  ))

  for i in range(8) {
    let x = i * pitch
    rect(
      (x, top - sz),
      (x + sz, top),
      fill: palette.surface0,
      stroke: (paint: palette.text, thickness: 1.8pt),
      radius: 0.08,
    )
    content((x + sz / 2, top - sz / 2), t([GPU], size: fs.note))
    line((x + sz / 2, top - sz), (x + sz / 2, sw), stroke: (
      paint: palette.blue,
      thickness: 3pt,
    ))
  }
  rect(
    (-0.1, sw - 0.35),
    (7 * pitch + sz + 0.1, sw),
    radius: 0.08,
    fill: palette.blue.transparentize(80%),
    stroke: (paint: palette.blue, thickness: 1.8pt),
  )
  content((0, sw - 0.55), anchor: "north-west", t(
    tr[NVSwitch：单向 450 GB/s][NVSwitch: 450 GB/s each way],
    size: fs.label,
    fill: palette.blue,
  ))

  // the way out
  let nx = 7 * pitch + sz / 2
  let nw = tw(tr[网卡][NIC], size: fs.note) / 2 + 0.25
  rect(
    (nx - nw, 3.25),
    (nx + nw, 3.85),
    radius: 0.08,
    fill: palette.mauve.transparentize(80%),
    stroke: (paint: palette.mauve, thickness: 1.6pt),
  )
  content((nx, 3.55), t(tr[网卡][NIC], size: fs.note))
  line((nx, sw - 0.35), (nx, 3.85), stroke: (
    paint: palette.mauve,
    thickness: 2pt,
  ))
  let fr = 8 * pitch + 0.1 // right edge of the domain frame
  line(
    (nx + 0.65, 3.55),
    (fr + 3.0, 3.55),
    mark: (end: "stealth"),
    stroke: (paint: palette.mauve, thickness: 2.4pt),
  )
  content((fr + 1.5, 3.7), anchor: "south", t(
    [50 GB/s],
    size: fs.label,
    fill: palette.mauve,
  ))
  content((fr + 3.15, 3.55), anchor: "west", t(
    tr[跨机网络][network],
    size: fs.label,
    fill: palette.mauve,
  ))

  // ---- ladder
  let ly = 1.6
  let k = 9.0 / 900 // cm per GB/s
  content((0, ly + 0.2), anchor: "south-west", t(
    tr[每张卡每个方向的带宽（条长按真实比例）][Bandwidth per GPU, each way (bars to scale)],
    size: fs.label,
    fill: palette.subtext0,
  ))
  let bars = (
    ([IB NDR], 50, palette.mauve),
    ([PCIe Gen5], 64, palette.overlay1),
    ([NVLink 4], 450, palette.blue),
    ([NVLink 5], 900, palette.blue),
  )
  let lx = calc.max(..bars.map(b => tw(b.at(0), size: fs.note))) + 0.4
  for (i, (name, v, col)) in bars.enumerate() {
    let y = ly - 0.4 - i * 0.75
    content((lx - 0.25, y), anchor: "east", t(name, size: fs.note))
    rect(
      (lx, y - 0.24),
      (lx + calc.max(v * k, 0.06), y + 0.24),
      fill: col.transparentize(40%),
      stroke: none,
    )
    content((lx + v * k + 0.2, y), anchor: "west", t(
      [#v GB/s],
      size: fs.note,
      fill: col.darken(10%),
    ))
  }
})
