#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: the harness is one closed loop -- model calls a tool, the
// tool acts on an environment, the result returns to the model -- plus three
// constraints hanging off it: context, permissions, telemetry. "Loop" is the
// return wire itself, not another box.
#context cetz.canvas({
  import cetz.draw: *
  let wire = (paint: p.overlay1, thickness: 1.6pt, cap: "round", join: "round")
  let dash = (paint: p.mauve, thickness: 1pt, dash: "dashed", cap: "round")
  let arrow(pts) = line(..pts, stroke: wire, mark: (end: "stealth"))

  let block(x0, y0, x1, y1, body, col, size: 15pt) = {
    rect(
      (x0, y0),
      (x1, y1),
      radius: 0.14cm,
      fill: col.transparentize(88%),
      stroke: 1.8pt + col,
    )
    content(
      ((x0 + x1) / 2, (y0 + y1) / 2),
      fit-label(body, (x1 - x0) * 1cm, size: size, padding: 14pt),
    )
  }

  // ---- the main loop: model -> tools -> environment -> model
  block(1.5, 2.9, 6.1, 4.5, tr[模型][Model], p.blue, size: 17pt)
  block(9.0, 5.2, 12.2, 6.4, tr[工具][Tools], p.peach)
  block(9.0, 1.1, 12.2, 2.3, tr[环境][Environment], p.peach)

  // call: out of the model, across, then up into the tools
  arrow(((6.1, 4.0), (8.6, 4.0), (8.6, 5.6), (8.95, 5.6)))
  content(
    (7.35, 4.22),
    anchor: "south",
    t(tr[调用][Call], size: 13pt, fill: p.subtext0),
  )

  // execute: tools act on the environment
  arrow(((10.6, 5.2), (10.6, 2.35)))
  content(
    (10.82, 3.75),
    anchor: "west",
    t(tr[执行][Execute], size: 13pt, fill: p.subtext0),
  )

  // result: back into the model; the return wire is the loop
  arrow(((9.0, 1.7), (6.9, 1.7), (6.9, 3.4), (6.15, 3.4)))
  content(
    (7.95, 1.40),
    anchor: "north",
    t(tr[结果][Result], size: 13pt, fill: p.subtext0),
  )
  content(
    (6.60, 2.55),
    angle: 90deg,
    anchor: "east",
    t(tr[循环][Loop], size: 13pt, fill: p.overlay1),
  )

  // ---- three constraints, hung over the loop on short dashed leads
  let cards = (
    (0.0, 2.2, tr[上下文][Context]),
    (2.4, 5.6, tr[权限][Permissions]),
    (5.8, 8.4, tr[日志][Telemetry]),
  )
  for (x0, x1, body) in cards {
    rect(
      (x0, 5.2),
      (x1, 6.2),
      radius: 0.12cm,
      fill: p.mauve.transparentize(93%),
      stroke: (paint: p.mauve, thickness: 1.1pt, dash: "dashed"),
    )
    content(
      ((x0 + x1) / 2, 5.7),
      fit-label(body, (x1 - x0) * 1cm, size: 13pt, padding: 6pt),
    )
  }
  line((1.1, 5.2), (1.8, 4.5), stroke: dash)
  line((4.0, 5.2), (4.0, 4.5), stroke: dash)
  line((7.1, 5.2), (5.9, 4.5), stroke: dash)
})
