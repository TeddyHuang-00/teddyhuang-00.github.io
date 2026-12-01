#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let bw = 9.4
  let bh = 1.0
  let p = 1.75
  let rows = (
    (label: "Embedding  128000 × 4096", kind: "data", size: 15pt),
    (label: "RMSNorm", kind: "op", size: 15pt),
    (label: "QKV proj  Q: 32×128   KV: 8×128", kind: "op", size: 15pt),
    (label: "RoPE  base 500 k", kind: "op", size: 15pt),
    (label: "Attention  causal · softmax(QKᵀ/√128)·V", kind: "op", size: 14pt),
    (label: "O proj  32×128 → 4096", kind: "op", size: 15pt),
    (label: "Residual add", kind: "add", size: 15pt),
    (label: "RMSNorm", kind: "op", size: 15pt),
    (label: "SwiGLU MLP  4096 → 14336 → 4096", kind: "op", size: 14pt),
    (label: "Residual add", kind: "add", size: 15pt),
    (label: "Final RMSNorm", kind: "op", size: 15pt),
    (label: "lm_head  4096 × 128000", kind: "op", size: 15pt),
    (label: "logits → sample  (T, top-p, top-k)", kind: "data", size: 14pt),
  )

  for (i, r) in rows.enumerate() {
    let y = -i * p
    let fill = if r.kind == "data" {
      palette.sky.transparentize(85%)
    } else if r.kind == "add" {
      palette.green.transparentize(88%)
    } else {
      palette.surface0
    }
    let edge = if r.kind == "data" {
      palette.sky
    } else if r.kind == "add" {
      palette.green
    } else {
      palette.overlay0
    }
    rect(
      (-bw / 2, y - bh / 2),
      (bw / 2, y + bh / 2),
      radius: if r.kind == "data" { 0.35 } else { 0.08 },
      fill: fill,
      stroke: (paint: edge, thickness: 1.2pt),
    )
    content((0, y), text(size: r.size, fill: palette.text, r.label))
    if i > 0 {
      line(
        (0, y + p - bh / 2),
        (0, y + bh / 2),
        mark: (end: ">"),
        stroke: (paint: palette.subtext0, thickness: 1.2pt),
      )
    }
  }

  // residual bypasses, left of the column
  for (top, bottom) in ((0, 6), (6, 9)) {
    let y0 = -((top + 0.5) * p)
    let y1 = -(bottom * p)
    circle((0, y0), radius: 0.05, fill: palette.green, stroke: none)
    line(
      (0, y0),
      (-5.4, y0),
      (-5.4, y1),
      (-bw / 2, y1),
      mark: (end: ">"),
      stroke: (paint: palette.green, thickness: 1.2pt),
    )
  }

  // KV cache panel
  rect(
    (10.0, -5.4),
    (16.2, -8.6),
    radius: 0.12,
    fill: palette.mauve.transparentize(85%),
    stroke: (paint: palette.mauve, thickness: 1.2pt),
  )
  content((13.1, -5.9), text(size: 15pt, fill: palette.text, "KV cache, 32 layers"))
  content((13.1, -6.55), text(size: 14pt, fill: palette.text, "8 heads × 128 dim, K and V"))
  content((13.1, -7.15), text(size: 14pt, fill: palette.text, "4 KiB / token per layer"))
  content((13.1, -7.8), text(size: 14pt, fill: palette.text, "128 KiB / token, BF16"))

  line(
    (10.0, -6.6),
    (bw / 2, -6.6),
    mark: (end: ">"),
    stroke: (paint: palette.mauve, thickness: 1.2pt),
  )
  line(
    (bw / 2, -7.4),
    (10.0, -7.4),
    mark: (end: ">"),
    stroke: (paint: palette.mauve, thickness: 1.2pt),
  )
  content((7.2, -6.5), anchor: "south", text(size: 14pt, fill: palette.mauve, "read history"))
  content((7.2, -7.5), anchor: "north", text(size: 14pt, fill: palette.mauve, "write current"))
})