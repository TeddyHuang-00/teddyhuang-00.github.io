#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let qs = 0.34
  let qp = 0.62
  let qy = -2.0
  let ky = -3.6
  let qtint = palette.blue.transparentize(78%)
  let ktint = palette.mauve.transparentize(78%)

  let cols = (
    (cx: 2.5, name: "MHA", ratio: "1 to 1", note: "8B skeleton: 32 KV", bytes: "512 KiB / token", kv: 8),
    (cx: 7.6, name: "MQA", ratio: "1 to 8", note: "hypothetical 8B", bytes: "16 KiB / token", kv: 1),
    (cx: 12.7, name: "GQA", ratio: "1 to 4", note: "Llama 3 8B: 8 KV", bytes: "128 KiB / token", kv: 2),
    (cx: 17.8, name: "MLA", ratio: "low rank", note: "= 2.25 GQA groups", bytes: "68.6 KiB / token", kv: 0),
  )

  for c in cols {
    let cx = c.cx
    let qx = i => cx - 1.95 + i * qp + qs / 2
    content((cx, 0.2), text(size: 16pt, fill: palette.text, c.name))
    content((cx, -0.45), text(size: 14pt, fill: palette.subtext0, c.ratio))

    content((cx - 2.5, qy), anchor: "east", text(size: 14pt, fill: palette.subtext0, "Q"))
    content((if c.kv == 0 { cx - 1.72 } else { cx - 2.5 }, ky), anchor: "east", text(size: 14pt, fill: palette.subtext0, if c.kv == 0 { "latent" } else { "KV" }))

    for i in range(8) {
      rect((qx(i) - qs / 2, qy - qs / 2), (qx(i) + qs / 2, qy + qs / 2), fill: qtint, stroke: (paint: palette.blue, thickness: 1pt))
    }

    if c.kv == 8 {
      for i in range(8) {
        rect((qx(i) - qs / 2, ky - qs / 2), (qx(i) + qs / 2, ky + qs / 2), fill: ktint, stroke: (paint: palette.mauve, thickness: 1pt))
        line((qx(i), qy - qs / 2), (qx(i), ky + qs / 2), stroke: (paint: palette.overlay1, thickness: 0.9pt))
      }
    } else if c.kv == 1 {
      rect((cx - 0.35, ky - 0.3), (cx + 0.35, ky + 0.3), fill: ktint, stroke: (paint: palette.mauve, thickness: 1pt))
      for i in range(8) {
        line((qx(i), qy - qs / 2), (cx, ky + 0.3), stroke: (paint: palette.overlay1, thickness: 0.9pt))
      }
    } else if c.kv == 2 {
      for j in range(2) {
        let kx = cx - 0.85 + j * 1.7
        rect((kx - 0.35, ky - 0.3), (kx + 0.35, ky + 0.3), fill: ktint, stroke: (paint: palette.mauve, thickness: 1pt))
        for i in range(4) {
          line((qx(j * 4 + i), qy - qs / 2), (kx, ky + 0.3), stroke: (paint: palette.overlay1, thickness: 0.9pt))
        }
      }
    } else {
      rect((cx - 1.65, ky - 0.32), (cx + 1.65, ky + 0.32), fill: ktint, stroke: (paint: palette.mauve, thickness: 1pt))
      content((cx, ky), text(size: 14pt, fill: palette.text, "576 = 512 + 64"))
      line((cx + 1.65, ky), (cx + 1.95, ky), mark: (end: ">"), stroke: (paint: palette.mauve, thickness: 1.1pt))
      rect((cx + 1.95, ky - 0.27), (cx + 2.62, ky + 0.27), fill: ktint, stroke: (paint: palette.mauve, thickness: 1pt))
      content((cx + 2.285, ky), text(size: 14pt, fill: palette.text, "KV"))
      for i in range(8) {
        line((qx(i), qy - qs / 2), (cx - 1.5 + i * 0.43, ky + 0.32), stroke: (paint: palette.overlay1, thickness: 0.9pt))
      }
    }

    content((cx, -4.55), text(size: 15pt, fill: palette.text, c.bytes))
    content((cx, -5.1), text(size: 14pt, fill: palette.subtext0, c.note))
  }

  content((0.0, -5.9), anchor: "west", text(size: 14pt, fill: palette.subtext0, "8 query heads drawn; Llama 3 8B has 32, grouped 4 to 1 over 8 KV heads"))
  content((0.0, -6.45), anchor: "west", text(size: 14pt, fill: palette.subtext0, "MLA caches one 576-dim latent per token per layer; $W_UK$ and $W_UV$ rebuild K and V"))
})