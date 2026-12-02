#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let qs = 0.5
  let qg = 0.12
  let pw = 8 * qs + 7 * qg
  let qy = 0
  let ky = -1.6
  let kh = 1.8

  let panel(ox, name, bytes, kind) = {
    for i in range(8) {
      rect(
        (ox + i * (qs + qg), qy - qs / 2),
        (ox + i * (qs + qg) + qs, qy + qs / 2),
        radius: 0.06,
        fill: palette.blue.transparentize(80%),
        stroke: (paint: palette.blue, thickness: 1.6pt),
      )
    }
    if kind == "per-head" {
      for i in range(8) {
        rect(
          (ox + i * (qs + qg), ky - kh / 2),
          (ox + i * (qs + qg) + qs, ky + kh / 2),
          radius: 0.06,
          fill: palette.peach.transparentize(80%),
          stroke: (paint: palette.peach, thickness: 1.6pt),
        )
      }
    } else if kind == "shared" {
      for j in range(2) {
        rect(
          (ox + j * (4 * qs + 3 * qg + qg), ky - kh / 2),
          (ox + j * (4 * qs + 3 * qg + qg) + 4 * qs + 3 * qg, ky + kh / 2),
          radius: 0.06,
          fill: palette.peach.transparentize(80%),
          stroke: (paint: palette.peach, thickness: 1.6pt),
        )
      }
    } else {
      rect(
        (ox, ky - 0.35),
        (ox + pw, ky + 0.35),
        radius: 0.06,
        fill: palette.peach.transparentize(80%),
        stroke: (paint: palette.peach, thickness: 1.6pt),
      )
    }
    content((ox + pw / 2, qy + 0.75), anchor: "south", text(size: 19pt, fill: palette.text, name))
    content((ox + pw / 2, -kh / 2 + ky - 0.45), anchor: "north", text(size: 17pt, fill: palette.peach, bytes))
  }

  panel(0, [MHA], [512 KiB], "per-head")
  panel(6.4, [GQA], [128 KiB], "shared")
  panel(12.8, [MLA], [68.6 KiB], "latent")
})
