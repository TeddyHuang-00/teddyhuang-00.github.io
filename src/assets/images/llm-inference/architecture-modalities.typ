#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let label(body) = t(body, size: fs.label)
#let chip(body, color) = box(
  inset: 4pt,
  radius: 3pt,
  fill: color.transparentize(86%),
  stroke: 0.7pt + color,
  label(body),
)
#let down = align(center, t([↓], size: fs.label))
#let signature = (
  "100 111 1001",
  "100 010 1101",
  "100 010 1011",
  "100 010 1001",
  "111 111 1001",
)
#let draw-signature(draw, left, top, unit, show-grid: false) = {
  for (row, bits) in signature.enumerate() {
    for (col, bit) in bits.clusters().enumerate() {
      let (x, y) = (left + col * unit, top - row * unit)
      draw.rect(
        (x, y),
        (x + unit, y + unit),
        fill: if bit == "1" { p.peach } else { none },
        stroke: if show-grid { 0.5pt + p.overlay0 } else { none },
      )
    }
  }
}
#let contract = context cetz.canvas({
  import cetz.draw: *
  rect((0, 0), (3.6, 2.7), stroke: 0.8pt + p.overlay0)
  rect((2.4, 0), (3.6, 0.9), fill: p.peach.transparentize(78%), stroke: none)
  content((1.8, 2.33), label(tr[租房合同][Lease]))
  for y in (1.98, 1.72, 1.45, 1.18) {
    line((0.24, y), (3.32, y), stroke: 0.9pt + p.subtext0)
  }
  for x in (1.2, 2.4) {
    line((x, 0), (x, 2.7), stroke: (paint: p.blue, dash: "dotted"))
  }
  for y in (0.9, 1.8) {
    line((0, y), (3.6, y), stroke: (paint: p.blue, dash: "dotted"))
  }
  draw-signature(cetz.draw, 2.56, 0.55, 0.08)
  content((0.62, 0.43), t(tr[签名][Signed], size: 10pt))
})
#let patch = context cetz.canvas({
  import cetz.draw: *
  draw-signature(cetz.draw, 0, 0, 0.21, show-grid: true)
})
#let stamp = context cetz.canvas({
  import cetz.draw: *
  rect(
    (0, 0),
    (1.45, 1.15),
    stroke: 1.6pt + p.red,
    fill: p.red.transparentize(92%),
    radius: 0.10,
  )
  rect((0.12, 0.12), (1.33, 1.03), stroke: 0.8pt + p.red)
  content((0.725, 0.575), t(tr[已签][SIGNED], fill: p.red, size: 9pt))
})
#let transformer = context cetz.canvas({
  import cetz.draw: *
  for i in range(3) {
    let y = -i * 0.36
    rect(
      (0, y),
      (0.95, y - 0.29),
      radius: 0.055cm,
      fill: p.blue.transparentize(78%),
      stroke: 0.8pt + p.blue,
    )
    for j in range(3) {
      let x = 0.19 + j * 0.27
      circle((x, y - 0.145), radius: 0.044, stroke: none, fill: p.blue)
    }
  }
})
#let diffusion = context cetz.canvas({
  import cetz.draw: *
  for step in range(3) {
    let x = 0.75 * step
    for row in range(4) {
      for col in range(4) {
        let pixel = if step == 0 {
          calc.rem(row * 9 + col * 5 + row * col * 7, 16) / 16
        } else if step == 1 {
          if row == 0 or row == 3 or col == 0 or col == 3 { 0.59 } else { 0.24 }
        } else {
          if row == 0 or row == 3 or col == 0 or col == 3 { 0.83 } else { 0.10 }
        }
        let (a, b) = (x + col * 0.125, -row * 0.125)
        rect(
          (a, b),
          (a + 0.12, b - 0.12),
          fill: p.peach.transparentize((1 - pixel) * 100%),
          stroke: none,
        )
      }
    }
    if step < 2 {
      line((x + 0.53, -0.23), (x + 0.72, -0.23), stroke: p.overlay1, mark: (
        end: "stealth",
      ))
    }
  }
})
#let model(icon, name) = grid(
  columns: (auto, auto),
  column-gutter: 7pt,
  align: center + horizon,
  icon, label(name),
)
#let title(body) = t(body, size: fs.title)
#let right-arrow = t([→], size: fs.label)
#let panel(body) = block(width: 250pt, align(center, stack(
  dir: ttb,
  spacing: 8pt,
  ..body,
)))
#let pixels = grid(
  columns: (auto, auto, auto),
  column-gutter: 7pt,
  row-gutter: 4pt,
  align: center + horizon,
  label(tr[合同][Lease]), [], label(tr[像素][Pixels]),
  contract, right-arrow, patch,
)
#grid(
  columns: (250pt, 250pt),
  column-gutter: 15pt,
  align: center + top,
  panel((
    title(tr[图像输入][Image input]),
    pixels,
    down,
    label(tr[展开与投影][Flatten & project]),
    align(center, t([\[1, 0, 0, …\]\ → \[0.3, −0.7, …\]], size: fs.label)),
    down,
    label(tr[视觉嵌入][Visual embeddings]),
    stack(dir: ltr, spacing: 4pt, chip(tr[左上块][Top left], p.blue), chip(
      tr[右下块][Bottom right],
      p.peach,
    )),
    chip(tr[谁签了名？][Who signed?], p.mauve),
    down,
    model(transformer, [Transformer]),
    down,
    chip(tr[答案「Lin」][Answer “Lin”], p.green),
  )),
  panel((
    title(tr[图像输出][Image output]),
    chip(tr[「画方形印章」][“Draw a square stamp”], p.mauve),
    down,
    model(transformer, [Transformer]),
    down,
    label(tr[图像词元][Image tokens]),
    stack(
      dir: ltr,
      spacing: 3pt,
      chip([17], p.peach),
      chip([42], p.peach),
      chip([8], p.peach),
      chip([…], p.peach),
    ),
    down,
    model(diffusion, tr[扩散解码器][Diffusion decoder]),
    down,
    stamp,
    label(tr[像素][Pixels]),
  )),
)
