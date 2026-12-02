#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Left, pluggable: the electrical signal leaves the chip package, crosses the
// board to the front panel, and only becomes light inside the module there
// (about 22 dB of loss on the way). Right, CPO: optical engines sit on the
// same package as the chip, the electrical path is a few cm (about 4 dB), and
// fiber leaves the package directly.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let chip(x, y, s) = {
    rect(
      (x, y),
      (x + s, y + s),
      radius: 0.08,
      fill: palette.blue.transparentize(80%),
      stroke: (paint: palette.blue, thickness: 2pt),
    )
    content((x + s / 2, y + s / 2), t(
      tr[交换\ 芯片][Switch\ ASIC],
      size: fs.label,
    ))
  }
  let engine(x, y, w, h) = rect(
    (x, y),
    (x + w, y + h),
    radius: 0.05,
    fill: palette.peach.transparentize(45%),
    stroke: (paint: palette.peach, thickness: 1.4pt),
  )

  // ---------- pluggable ----------
  // both boards are wide enough for their loss note; the "front panel" tag
  // sits on its own line under the title
  let titles = (
    tr[可插拔光模块][Pluggable optics],
    tr[共封装光学 CPO][Co-packaged (CPO)],
  )
  let notes = (
    tr[电信号要走过整块板：\ 约 22 dB 损耗][Electrical path crosses\ the board: ≈ 22 dB],
    tr[电信号只走几厘米：\ 约 4 dB 损耗][Electrical path is\ a few cm: ≈ 4 dB],
  )
  let fp = tw(tr[前面板][front panel], size: fs.note)
  let pw = calc.max(
    7.0,
    ..titles.map(x => tw(x, size: fs.title)),
    ..notes.map(x => tw(x, size: fs.note) + 0.4),
  )
  content((0, 6.75), anchor: "south-west", t(
    tr[可插拔光模块][Pluggable optics],
    size: fs.title,
    fill: palette.peach.darken(15%),
  ))
  // board
  rect(
    (0, 0),
    (pw, 6.0),
    radius: 0.12,
    fill: palette.surface0.transparentize(40%),
    stroke: (paint: palette.overlay1, thickness: 1.2pt),
  )
  content((0.2, 5.8), anchor: "north-west", t(
    tr[电路板][board],
    size: fs.note,
    fill: palette.subtext0,
  ))
  // package
  rect((0.8, 1.6), (4.0, 4.8), radius: 0.12, fill: none, stroke: (
    paint: palette.overlay1,
    thickness: 1.4pt,
    dash: "dashed",
  ))
  chip(1.3, 2.1, 2.2)
  content((2.4, 4.95), anchor: "south", t(
    tr[芯片封装][package],
    size: fs.note,
    fill: palette.subtext0,
  ))
  // modules at the front panel
  let fx = pw - 1.5
  for k in range(4) {
    let y = 1.0 + k * 1.1
    engine(fx, y, 1.3, 0.75)
    line((3.55, 3.2 - 0.45 + k * 0.3), (fx - 0.05, y + 0.37), stroke: (
      paint: palette.blue,
      thickness: 1.4pt,
    ))
    line((fx + 1.35, y + 0.37), (pw + 0.9, y + 0.37), stroke: (
      paint: palette.sapphire,
      thickness: 2pt,
    ))
  }
  line((pw, 0), (pw, 6.0), stroke: (paint: palette.text, thickness: 2.4pt))
  content((pw - 0.1, 6.05), anchor: "south-east", t(
    tr[前面板][front panel],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((pw / 2, -0.25), anchor: "north", align(
    center,
    t(
      tr[电信号要走过整块板：\ 约 22 dB 损耗][Electrical path crosses\ the board: ≈ 22 dB],
      size: fs.note,
      fill: palette.red,
    ),
  ))

  // ---------- CPO ----------
  let ox = pw + 2.0
  content((ox, 6.75), anchor: "south-west", t(
    tr[共封装光学 CPO][Co-packaged (CPO)],
    size: fs.title,
    fill: palette.green.darken(10%),
  ))
  rect(
    (ox, 0),
    (ox + pw, 6.0),
    radius: 0.12,
    fill: palette.surface0.transparentize(40%),
    stroke: (paint: palette.overlay1, thickness: 1.2pt),
  )
  content((ox + 0.2, 5.8), anchor: "north-west", t(
    tr[电路板][board],
    size: fs.note,
    fill: palette.subtext0,
  ))
  // package with engines around the chip
  let px0 = ox + 0.8
  rect((px0, 1.0), (px0 + 4.6, 5.4), radius: 0.12, fill: none, stroke: (
    paint: palette.green,
    thickness: 2pt,
  ))
  chip(px0 + 1.2, 2.1, 2.2)
  content((px0 + 1.75, 1.15), anchor: "south", t(
    tr[同一个封装][one package],
    size: fs.note,
    fill: palette.green.darken(10%),
  ))
  for k in range(4) {
    let y = 1.35 + k * 0.95
    engine(px0 + 3.65, y, 0.7, 0.7)
    line((px0 + 3.42, 2.45 + k * 0.5), (px0 + 3.63, y + 0.35), stroke: (
      paint: palette.blue,
      thickness: 1.4pt,
    ))
    line((px0 + 4.4, y + 0.35), (ox + pw + 0.9, y + 0.35), stroke: (
      paint: palette.sapphire,
      thickness: 2pt,
    ))
  }
  line((ox + pw, 0), (ox + pw, 6.0), stroke: (
    paint: palette.text,
    thickness: 2.4pt,
  ))
  content((ox + pw - 0.1, 6.05), anchor: "south-east", t(
    tr[前面板][front panel],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((ox + pw / 2, -0.25), anchor: "north", align(
    center,
    t(
      tr[电信号只走几厘米：\ 约 4 dB 损耗][Electrical path is\ a few cm: ≈ 4 dB],
      size: fs.note,
      fill: palette.green.darken(10%),
    ),
  ))

  // legend
  let ly = -2.0
  let item(x, body, col, kind) = {
    if kind == "box" {
      rect(
        (x, ly - 0.2),
        (x + 0.5, ly + 0.2),
        fill: col.transparentize(45%),
        stroke: (paint: col, thickness: 1.2pt),
      )
    } else {
      line((x, ly), (x + 0.5, ly), stroke: (
        paint: col,
        thickness: if kind == "fiber" { 2pt } else { 1.4pt },
      ))
    }
    content((x + 0.7, ly), anchor: "west", t(body, size: fs.note))
  }
  let lx = legend-xs(
    (
      tr[电光转换（光模块 / 光引擎）][optical module / engine],
      tr[电信号][electrical],
      tr[光纤][fiber],
    ),
    size: fs.note,
    swatch: 0.7,
  )
  item(
    lx.at(0),
    tr[电光转换（光模块 / 光引擎）][optical module / engine],
    palette.peach,
    "box",
  )
  item(lx.at(1), tr[电信号][electrical], palette.blue, "wire")
  item(lx.at(2), tr[光纤][fiber], palette.sapphire, "fiber")
})
