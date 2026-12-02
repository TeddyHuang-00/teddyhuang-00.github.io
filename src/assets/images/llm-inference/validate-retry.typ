#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// Reliability is the red loop, not the first generation. The validator is the
// gate: matching arguments continue to the execute block, mismatching ones
// travel back to the model with the error. The schema is pinned above the gate
// as the rule it checks against, not as another step in the flow.
#context cetz.canvas({
  import cetz.draw: *
  let lab(zh, en) = (zh: zh, en: en)
  let L(l) = tr(l.zh, l.en)
  let lw(l, size: 14pt) = calc.max(tw(l.zh, size: size), tw(l.en, size: size))

  let model = lab([模型], [Model])
  let args = lab([参数], [Args])
  let validator = lab([校验器], [Validator])
  let schema = lab([参数模式], [Schema])
  let execute = lab([执行], [Execute])
  let valid = lab([参数合法], [Valid args])
  let error = lab([错误回传], [Error back])
  let retry = lab([重试], [Retry])

  let card(x0, y0, x1, y1, col, label, size: 15pt) = {
    rect(
      (x0, y0),
      (x1, y1),
      radius: 0.16cm,
      fill: col.transparentize(88%),
      stroke: 1.6pt + col,
    )
    content(((x0 + x1) / 2, (y0 + y1) / 2), t(L(label), size: size))
  }
  let arrow(a, b, col, width: 1.5pt) = line(
    a,
    b,
    stroke: width + col,
    mark: (end: "stealth"),
  )

  // ---- the forward path: model -> gate -> execute
  card(0, -1.5, 3.0, 1.5, p.blue, model, size: 16pt)
  card(5.4, -1.5, 8.6, 1.5, p.peach, validator, size: 15pt)
  card(12.2, -1.5, 15.0, 1.5, p.peach, execute, size: 15pt)
  arrow((3.06, 0.5), (5.34, 0.5), p.blue, width: 1.4pt)
  content((4.2, 0.68), anchor: "south", t(L(args), size: 13pt, fill: p.blue))
  arrow((8.66, 0.5), (12.14, 0.5), p.peach, width: 1.4pt)
  content((10.4, 0.68), anchor: "south", t(L(valid), size: 14pt, fill: p.peach))

  // ---- the schema is the rule pinned to the gate
  let sw = lw(schema, size: 13pt) + 0.5
  rect(
    (7.0 - sw / 2, 1.98),
    (7.0 + sw / 2, 2.5),
    radius: 0.06cm,
    fill: p.overlay0.transparentize(78%),
    stroke: 0.9pt + p.overlay0,
  )
  content((7.0, 2.24), t(L(schema), size: 13pt, fill: p.subtext0))
  line(
    (7.0, 1.98),
    (7.0, 1.5),
    stroke: (paint: p.overlay0, thickness: 0.9pt, dash: "dashed"),
  )

  // ---- the error loop is the reliability mechanism
  line(
    (7.0, -1.5),
    (7.0, -3.15),
    (1.5, -3.15),
    (1.5, -1.5),
    stroke: (paint: p.red, thickness: 1.9pt, dash: "dashed"),
    mark: (end: "stealth"),
  )
  content((4.25, -3.32), anchor: "north", t(L(error), size: 14pt, fill: p.red))
  content((1.72, -2.3), anchor: "west", t(L(retry), size: 13pt, fill: p.red))

  // ---- legend: runtime vs failure (the model is labelled on its own block)
  let legend = (
    (label: lab([运行时], [Runtime]), col: p.peach, dash: none, y: -2.0),
    (label: lab([失败], [Failure]), col: p.red, dash: "dashed", y: -2.58),
  )
  for item in legend {
    line(
      (12.3, item.y),
      (12.9, item.y),
      stroke: (paint: item.col, thickness: 1.6pt, dash: item.dash),
    )
    content((13.02, item.y), anchor: "west", t(
      L(item.label),
      size: 12pt,
      fill: item.col,
    ))
  }
})
