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
  let box(x, y, w, h, fill: palette.surface0, paint: palette.overlay0, th: 1pt) = rect(
    (x, y), (x + w, y + h), radius: 0.08, fill: fill, stroke: (paint: paint, thickness: th),
  )
  let arr(a, b, col: palette.overlay1) = line(a, b, mark: (end: "stealth"), stroke: (paint: col, thickness: 1.2pt))

  // ---------- electrical side ----------
  box(0.2, -1.45, 2.7, 2.9)
  lab(1.55, 0.35, [switch])
  lab(1.55, -0.35, [ASIC])

  for k in range(8) {
    let y = -0.7 + k * 0.2
    line((2.9, y), (3.6, y), stroke: (paint: palette.mauve, thickness: 1pt))
  }
  lab(3.25, 1.85, "8 × 100G PAM4")

  box(3.6, -1.45, 3.3, 2.9, fill: palette.blue.transparentize(80%), paint: palette.blue)
  lab(5.25, 1.05, [DSP], size: 15pt)
  lab(5.25, 0.45, [equalization])
  lab(5.25, -0.15, [FEC])
  lab(5.25, -0.75, [gearbox])

  // ---------- optics ----------
  arr((6.9, 0), (7.45, 0))

  box(7.5, 0.2, 2.7, 1.25, fill: palette.peach.transparentize(85%), paint: palette.peach)
  lab(8.85, 0.82, [CW laser])
  box(7.5, -1.45, 2.7, 1.45, fill: palette.peach.transparentize(85%), paint: palette.peach)
  lab(8.85, -0.55, [modulator])
  lab(8.85, -1.15, [EML / SiPh])

  arr((10.2, 0), (10.75, 0))

  for k in range(8) {
    let y = -0.56 + k * 0.16
    bezier((10.8, y), (15.2, y), (12.1, y + 0.1), (13.9, y + 0.1), stroke: (paint: palette.sapphire, thickness: 1pt))
  }
  lab(13.0, 1.75, "8 SMF pairs")
  lab(13.0, -1.7, "500 m reach")

  // ---------- far end ----------
  box(15.2, -1.45, 2.2, 2.9)
  lab(16.3, 0.3, [PD])
  lab(16.3, -0.3, [TIA])

  arr((17.4, 0), (17.95, 0))

  box(18.0, -1.45, 2.2, 2.9, fill: palette.blue.transparentize(80%), paint: palette.blue)
  lab(19.1, 0.35, [DSP])
  lab(19.1, -0.35, [deskew])

  // ---------- numbers ----------
  lab(0.2, -2.5, "16 W per module; ≈20 pJ/bit over 8 × 100G lanes", anchor: "west")
  lab(0.2, -3.05, "500 m reach on 8 parallel single-mode fibers, no WDM", anchor: "west")
  lab(0.2, -3.6, "two DSPs per link: equalization, FEC, gearbox, CDR, deskew", anchor: "west")

  lab(0.2, -4.55, "Power and latency sit in the two O/E conversions and DSPs, not the fiber.", anchor: "west", size: 15pt, col: palette.peach)
})
