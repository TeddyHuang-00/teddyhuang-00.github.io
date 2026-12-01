#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  let R(x, y, w, h, fill: palette.surface0, paint: palette.overlay0, th: 1pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th),
  )

  // ---------- top left: NVLink domain ----------
  lab(0.5, 14.0, [NVLink domain, 8 GPUs, 900 GB/s each], anchor: "south-west")

  let gx = (1.3, 2.5, 3.7, 4.9)
  for (i, x) in gx.enumerate() {
    R(x - 0.5, 12.9, 1.0, 0.6)
    lab(x, 13.2, str(i))
    R(x - 0.5, 10.9, 1.0, 0.6)
    lab(x, 11.2, str(i + 4))
    line((x, 12.9), (x, 12.5), stroke: (paint: palette.overlay0, thickness: 0.8pt))
    line((x, 12.0), (x, 11.5), stroke: (paint: palette.overlay0, thickness: 0.8pt))
  }
  R(0.7, 12.0, 4.7, 0.5, fill: palette.blue.transparentize(75%), paint: palette.blue)
  lab(3.05, 12.25, [NVSwitch])

  lab(0.5, 10.2, [GB200 NVL72: 72 GPUs, 130 TB/s], anchor: "south-west")

  // ---------- top right: bandwidth ladder ----------
  lab(12.4, 14.0, [bandwidth per GPU], anchor: "south-west")
  let bw = (
    ("PCIe Gen5 128 GB/s", 0.91),
    ("IB NDR 50 GB/s", 0.57),
    ("NVLink 4 900 GB/s", 2.40),
    ("NVLink 5 1800 GB/s", 3.40),
  )
  for (i, (name, w)) in bw.enumerate() {
    let y = 13.0 - i * 0.9
    lab(12.4, y, name, anchor: "west")
    R(17.0, y - 0.17, w, 0.34, fill: palette.blue.transparentize(55%), paint: palette.blue)
  }
  lab(12.4, 9.9, [bar length ~ sqrt of GB/s], anchor: "west")

  // ---------- bottom: rail-optimized fat tree ----------
  lab(0.5, 8.9, [rail-optimized fat tree: 8 GPUs, 8 rails, 2 spines], anchor: "south-west")

  R(0.9, 7.6, 18.6, 0.5, fill: palette.mauve.transparentize(80%), paint: palette.mauve)
  lab(1.05, 7.85, [spine 0], anchor: "west")
  R(0.9, 6.7, 18.6, 0.5, fill: palette.mauve.transparentize(80%), paint: palette.mauve)
  lab(1.05, 6.95, [spine 1], anchor: "west")

  let cols = range(8).map(i => 1.55 + i * 2.45)
  for (i, x) in cols.enumerate() {
    R(x - 0.75, 4.8, 1.5, 0.55, fill: palette.teal.transparentize(70%), paint: palette.teal)
    lab(x, 5.08, "leaf " + str(i))
    R(x - 0.8, 1.4, 1.6, 0.7)
    lab(x, 1.75, "GPU " + str(i))
    line((x, 2.1), (x, 4.8), stroke: (paint: palette.overlay0, thickness: 0.8pt))
    line((x, 5.35), (x, 6.7), stroke: (paint: palette.overlay0, thickness: 0.8pt))
    line((x, 7.2), (x, 7.6), stroke: (paint: palette.overlay0, thickness: 0.8pt))
  }

  lab(0.5, 0.6, [GPU i reaches leaf i: one rail each, 8 rails per server], anchor: "west")
})
