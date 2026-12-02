#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One call is a round trip. The model owns only the intent arrow: it stops at
// the runtime boundary. Validation and execution sit inside that boundary, and
// the result is the runtime's arrow back. Box widths come from the measured
// English strings; the Chinese build is checked at the same sizes.
#context cetz.canvas({
  import cetz.draw: *
  let lab(zh, en) = (zh: zh, en: en)
  let L(l) = tr(l.zh, l.en)

  // Fixed geometry is sized to the measured English strings: "Intent only"
  // is 3.0 cm at 13 pt inside a 3.6 cm model block, and "Tool call" is 2.7 cm
  // across a 3.4 cm gap, so neither build can touch a border.
  let model = lab([模型], [Model])
  let intent-only = lab([只出意图], [Intent only])
  let runtime = lab([运行时], [Runtime])
  let validate = lab([校验], [Validate])
  let execute = lab([执行], [Execute])
  let intent = lab([调用意图], [Tool call])
  let result = lab([执行结果], [Result])

  let card(x0, y0, x1, y1, col, label, size: 15pt, dy: 0) = {
    rect(
      (x0, y0),
      (x1, y1),
      radius: 0.16cm,
      fill: col.transparentize(88%),
      stroke: 1.6pt + col,
    )
    content(((x0 + x1) / 2, (y0 + y1) / 2 + dy), t(L(label), size: size))
  }
  let arrow(a, b, col, width: 1.5pt) = line(
    a,
    b,
    stroke: width + col,
    mark: (end: "stealth"),
  )

  // ---- model: one role, one outgoing message
  card(0, -2.7, 3.6, 2.7, p.blue, model, size: 16pt, dy: 0.3)
  content((1.8, -0.5), t(L(intent-only), size: 13pt, fill: p.subtext0))

  // ---- runtime: the whole execution side, walled off from the model
  rect(
    (7.0, -3.6),
    (12.6, 3.6),
    radius: 0.22cm,
    fill: p.peach.transparentize(93%),
    stroke: 1.8pt + p.peach,
  )
  content((9.8, 3.12), t(L(runtime), size: 15pt, fill: p.peach))
  card(7.8, 0.5, 11.8, 2.7, p.peach, validate, size: 15pt)
  card(7.8, -2.7, 11.8, -0.5, p.peach, execute, size: 15pt)
  arrow((9.8, 0.44), (9.8, -0.44), p.peach, width: 1.4pt)

  // ---- the round trip: intent stops at the boundary, result crosses back
  arrow((3.66, 1.6), (6.94, 1.6), p.blue, width: 1.7pt)
  content((5.3, 1.8), anchor: "south", t(L(intent), size: 14pt, fill: p.blue))
  arrow((6.94, -1.6), (3.66, -1.6), p.peach, width: 1.7pt)
  content((5.3, -1.8), anchor: "north", t(L(result), size: 14pt, fill: p.peach))
})
