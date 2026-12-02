#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: a fixed compute budget is one falling line. The old recipe
// sits at the lower-right (many parameters, few tokens); sliding part of the
// budget into data moves up-left and lands on the better point.
#context cetz.canvas({
  import cetz.draw: *
  let axis-ink = p.subtext0
  let ox = 1.9
  let oy = 1.1
  let ax = 11.6
  let ay = 7.3

  // axes
  line(
    (ox, oy),
    (ox + ax, oy),
    mark: (end: "stealth"),
    stroke: 1.5pt + axis-ink,
  )
  line(
    (ox, oy),
    (ox, oy + ay),
    mark: (end: "stealth"),
    stroke: 1.5pt + axis-ink,
  )
  content(
    (ox + ax / 2, oy - 0.58),
    t(tr[参数量][Parameters], size: 14pt),
  )
  content(
    (ox - 0.84, oy + ay / 2),
    angle: 90deg,
    t(tr[数据量][Tokens], size: 14pt),
  )

  // one compute budget: N * D = const
  let a = (2.5, 8.15)
  let b = (13.5, 1.55)
  line(a, b, stroke: 1.8pt + p.blue)

  // the budget label sits above the line's upper end, clear of the stroke
  content(
    (2.75, 8.40),
    anchor: "west",
    t(tr[同一算力][Same compute], size: 13pt, fill: p.subtext0),
  )

  // two allocations on that one line
  let more-params = (10.4, 3.41)
  let more-data = (5.6, 6.29)
  circle(more-params, radius: 0.14, fill: p.red, stroke: 1.2pt + p.base)
  circle(more-data, radius: 0.14, fill: p.green, stroke: 1.2pt + p.base)

  // shifting budget from parameters to data is the better direction
  line(
    (10.05, 3.62),
    (5.95, 6.08),
    stroke: (paint: p.green, thickness: 2.2pt, cap: "round"),
    mark: (end: "stealth", fill: p.green),
  )
  content(
    (8.0, 4.42),
    anchor: "north",
    t(tr[更优][Better], size: 14pt, fill: p.green),
  )

  // point labels, each on a short leader clear of the budget line
  line(
    (5.72, 6.38),
    (6.08, 6.86),
    stroke: (paint: p.green, thickness: 0.9pt),
  )
  content(
    (6.18, 7.02),
    anchor: "west",
    t(tr[参数少、数据多][More data], size: 13pt, fill: p.green),
  )
  line(
    (10.28, 3.30),
    (10.02, 2.98),
    stroke: (paint: p.red, thickness: 0.9pt),
  )
  content(
    (9.92, 2.72),
    anchor: "east",
    t(tr[参数多、数据少][More parameters], size: 13pt, fill: p.red),
  )

  // one-line legend
  circle((2.20, 1.62), radius: 0.10, fill: p.green, stroke: none)
  content(
    (2.42, 1.62),
    anchor: "west",
    t(tr[更优][Better], size: 12.5pt, fill: p.subtext0),
  )
  circle((5.30, 1.62), radius: 0.10, fill: p.red, stroke: none)
  content(
    (5.52, 1.62),
    anchor: "west",
    t(tr[更差][Worse], size: 12.5pt, fill: p.subtext0),
  )
})
