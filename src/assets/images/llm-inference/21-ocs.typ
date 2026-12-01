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
    (x, y), (x + w, y + h), radius: 0.06, fill: fill, stroke: (paint: paint, thickness: th),
  )
  let arr(a, b, col: palette.overlay1) = line(a, b, mark: (end: "stealth"), stroke: (paint: col, thickness: 1.2pt))

  lab(0.2, 8.6, [TPU v4 cube: 4 × 4 × 4 = 64 chips], anchor: "west", size: 15pt)

  // ---------- cube ----------
  let A = (1.2, 2.0)
  let B = (5.2, 2.0)
  let C = (5.2, 6.0)
  let D = (1.2, 6.0)
  let Bp = (6.9, 3.1)
  let Cp = (6.9, 7.1)
  let Dp = (2.9, 7.1)

  line(D, C, Cp, Dp, close: true, fill: palette.surface2, stroke: (paint: palette.overlay0, thickness: 1pt))
  line(B, Bp, Cp, C, close: true, fill: palette.surface1, stroke: (paint: palette.overlay0, thickness: 1pt))
  line(A, B, C, D, close: true, fill: palette.surface0, stroke: (paint: palette.overlay0, thickness: 1pt))

  // 4 x 4 links leaving each visible face
  for j in range(4) {
    for i in range(4) {
      let x = 1.55 + i * 0.9
      let y = 2.35 + j * 0.9
      line((x, y), (x - 0.26, y - 0.26), stroke: (paint: palette.sapphire, thickness: 0.8pt))
      circle((x, y), radius: 0.055, fill: palette.sapphire, stroke: none)
    }
  }
  for j in range(4) {
    for i in range(4) {
      let v = 0.12 + j * 0.26
      let x = 1.55 + i * 0.9 + 1.7 * v
      let y = 6.0 + 1.1 * v
      line((x, y), (x, y + 0.26), stroke: (paint: palette.sapphire, thickness: 0.8pt))
      circle((x, y), radius: 0.055, fill: palette.sapphire, stroke: none)
    }
  }
  for j in range(4) {
    for i in range(4) {
      let v = 0.12 + i * 0.26
      let x = 5.2 + 1.7 * v
      let y = 2.35 + j * 0.9 + 1.1 * v
      line((x, y), (x + 0.26, y), stroke: (paint: palette.sapphire, thickness: 0.8pt))
      circle((x, y), radius: 0.055, fill: palette.sapphire, stroke: none)
    }
  }

  lab(0.2, 1.45, "16 links per face, 96 links per cube", anchor: "west")

  // ---------- three groups of OCS ----------
  let ocs(x0, y0, name) = {
    box(x0, y0, 2.8, 2.4, fill: palette.mauve.transparentize(88%), paint: palette.mauve)
    lab(x0 + 1.4, y0 + 2.1, name, size: 15pt, col: palette.mauve)
    for j in range(4) {
      for i in range(4) {
        box(x0 + 0.56 + i * 0.42, y0 + 0.2 + j * 0.4, 0.3, 0.28, fill: palette.mauve.transparentize(70%), paint: palette.mauve, th: 0.7pt)
      }
    }
  }
  ocs(10.0, 5.6, "16 links, y")
  ocs(10.0, 3.0, "16 links, x")
  ocs(10.0, 0.4, "16 links, z")

  arr((6.3, 7.35), (9.95, 7.05), col: palette.mauve)
  arr((7.2, 4.55), (9.95, 4.2), col: palette.mauve)
  arr((5.4, 1.7), (9.95, 1.55), col: palette.mauve)

  // ---------- numbers ----------
  lab(0.2, -0.5, "136 × 136 non-blocking per OCS, under 2 dB insertion loss", anchor: "west")
  lab(0.2, -1.1, "switching in milliseconds; 4096-chip pod = 64 cubes × 64 chips, 48 OCS", anchor: "west")
  lab(0.2, -2.0, "The OCS swaps the electrical fabric for a mirror, not the optics.", anchor: "west", size: 15pt, col: palette.peach)
})
