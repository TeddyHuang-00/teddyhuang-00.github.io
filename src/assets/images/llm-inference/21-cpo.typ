#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center", size: 14pt, col: palette.text) = content(
    (x, y), anchor: anchor, text(size: size, fill: col, body),
  )
  let box(x, y, w, h, fill: palette.surface0, paint: palette.overlay0, th: 1pt, rad: 0.06, dash: none) = rect(
    (x, y), (x + w, y + h), radius: rad, fill: fill,
    stroke: (paint: paint, thickness: th, dash: dash),
  )

  // two equal panels, 24pt apart
  let pw = 9.4
  let lx = 0.2
  let rx = lx + pw + 24pt / 1cm // 24pt gutter = 0.847cm

  // ================= left: pluggable =================
  lab(lx, 6.1, [pluggable: optics in the cage], anchor: "west", size: 15pt)
  box(lx, 1.0, pw, 4.4, fill: palette.surface0, paint: palette.overlay0, th: 0.8pt, rad: 0.12, dash: "dashed")

  box(lx + 1.0, 2.0, 2.8, 2.6, fill: palette.blue.transparentize(80%), paint: palette.blue)
  lab(lx + 2.4, 3.65, [switch])
  lab(lx + 2.4, 2.95, [ASIC])

  // 64 cages, 8 x 8
  for j in range(8) {
    for i in range(8) {
      box(lx + 5.0 + i * 0.47, 1.5 + j * 0.44, 0.4, 0.28, fill: palette.peach.transparentize(80%), paint: palette.peach, th: 0.8pt)
    }
    line((lx + 3.8, 3.3), (lx + 4.95, 1.64 + j * 0.44), stroke: (paint: palette.overlay0, thickness: 0.7pt))
  }

  lab(lx, 0.55, "64 × 16 W = 1 kW", anchor: "west", size: 15pt, col: palette.peach)
  lab(lx, 0.0, "one retimer and a long trace per cage", anchor: "west")

  // ================= right: co-packaged =================
  lab(rx, 6.1, [co-packaged: optics on the substrate], anchor: "west", size: 15pt)
  box(rx, 1.0, pw, 4.4, fill: palette.surface0, paint: palette.overlay0, th: 0.8pt, rad: 0.12, dash: "dashed")

  box(rx + 0.4, 1.6, 5.6, 3.4, fill: palette.mantle, paint: palette.blue, th: 0.8pt, rad: 0.1, dash: "densely-dotted")
  box(rx + 0.6, 2.0, 2.6, 2.6, fill: palette.blue.transparentize(80%), paint: palette.blue)
  lab(rx + 1.9, 3.65, [switch])
  lab(rx + 1.9, 2.95, [ASIC])

  for k in range(3) {
    let y = 2.0 + k * 0.9
    box(rx + 3.5, y, 2.3, 0.72, fill: palette.peach.transparentize(80%), paint: palette.peach, th: 0.8pt)
    lab(rx + 4.65, y + 0.36, [SiPh])
    line((rx + 1.9, 3.3), (rx + 3.5, y + 0.36), stroke: (paint: palette.blue, thickness: 0.9pt))
  }

  for k in range(3) {
    let y = 2.2 + k * 0.95
    box(rx + 7.0, y, 1.4, 0.7, fill: palette.peach.transparentize(80%), paint: palette.peach, th: 0.8pt)
    lab(rx + 7.7, y + 0.35, [MPO])
    line((rx + 6.0, y + 0.35), (rx + 7.0, y + 0.35), stroke: (paint: palette.sapphire, thickness: 1pt))
  }

  lab(rx, 0.55, "144 × 800G = 115.2 Tbps", anchor: "west", size: 15pt, col: palette.peach)
  lab(rx, 0.0, "22 dB → 4 dB path loss, 3.5× efficiency", anchor: "west")

  lab(10.0, -0.95, "Co-packaging moves the conversion onto the package: fewer retimers, less power per bit.", anchor: "center", size: 15pt)
})
