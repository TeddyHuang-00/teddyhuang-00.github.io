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

  lab(0.2, 12.2, [three-tier Clos: fabric and one oversubscribed uplink], anchor: "west", size: 15pt)

  // ---------- tier labels ----------
  lab(0.2, 11.05, [spine], anchor: "west")
  lab(0.2, 9.4, [aggregation], anchor: "west")
  lab(0.2, 8.9, [1:7 uplink], anchor: "west", col: palette.peach)
  lab(0.2, 7.15, [ToR], anchor: "west")
  lab(0.2, 6.65, [1:1 uplink], anchor: "west", col: palette.green)

  // ---------- spine ----------
  box(8.4, 10.6, 3.2, 0.7, fill: palette.mauve.transparentize(80%), paint: palette.mauve)
  lab(10.0, 10.95, [spine 0])
  box(12.8, 10.6, 3.2, 0.7, fill: palette.mauve.transparentize(80%), paint: palette.mauve)
  lab(14.4, 10.95, [spine 1])

  // ---------- aggregation ----------
  box(8.4, 8.6, 3.2, 0.7, fill: palette.teal.transparentize(80%), paint: palette.teal)
  lab(10.0, 8.95, [agg 0])
  box(12.8, 8.6, 3.2, 0.7, fill: palette.teal.transparentize(80%), paint: palette.teal)
  lab(14.4, 8.95, [agg 1])

  for a in (10.0, 14.4) {
    for s in (10.0, 14.4) {
      line((a, 9.3), (s, 10.6), stroke: (paint: palette.overlay0, thickness: 0.9pt))
    }
  }

  // ---------- ToR ----------
  let tors = (4.0, 7.6, 11.2, 14.8)
  for (i, x) in tors.enumerate() {
    box(x, 6.2, 2.6, 0.7, fill: palette.blue.transparentize(80%), paint: palette.blue)
    lab(x + 1.3, 6.55, "ToR " + str(i))
    for a in (10.0, 14.4) {
      line((x + 1.3, 6.9), (a, 8.6), stroke: (paint: palette.overlay0, thickness: 0.9pt))
    }
  }

  lab(0.2, 5.75, "24K GPUs, 400 Gb/s each, full bisection inside a pod, 1:7 to spine", anchor: "west")

  // ---------- incast ----------
  lab(0.2, 4.95, [one 1:7 uplink under incast], anchor: "west", size: 15pt)

  for k in range(4) {
    let y = 1.9 + k * 0.6
    box(0.4, y, 1.6, 0.5, fill: palette.blue.transparentize(85%), paint: palette.blue)
    lab(1.2, y + 0.25, "src " + str(k))
    arr((2.0, y + 0.25), (3.4, 3.05))
  }

  box(3.45, 2.85, 1.2, 0.4, fill: palette.red.transparentize(60%), paint: palette.red)
  lab(4.05, 3.05, [400G], col: palette.text)

  arr((4.65, 3.05), (6.6, 3.05))

  // ---------- queue curve ----------
  line((6.8, 1.2), (6.8, 3.9), stroke: (paint: palette.text, thickness: 1.2pt))
  line((6.8, 1.2), (12.2, 1.2), stroke: (paint: palette.text, thickness: 1.2pt))
  bezier((6.8, 1.3), (12.0, 4.1), (9.0, 1.35), (11.3, 2.4), stroke: (paint: palette.peach, thickness: 1.6pt))
  line((6.8, 3.5), (12.2, 3.5), stroke: (paint: palette.red, thickness: 1pt, dash: "dashed"))
  lab(6.95, 3.78, [tail latency], anchor: "west", col: palette.red)
  content((6.6, 2.55), anchor: "east", text(size: 14pt, fill: palette.text)[queue\ depth])
  lab(12.3, 1.2, [time], anchor: "west")

  // ---------- what it costs ----------
  lab(13.6, 3.4, "incast: 4 × 400G → one port", anchor: "west")
  lab(13.6, 2.85, "buffer fills, then PFC or drop", anchor: "west")
  lab(13.6, 2.3, "p99 follows the queue", anchor: "west")
  lab(13.6, 1.75, "MoE all-to-all hits this", anchor: "west")

  lab(0.2, 0.3, "Ratios are not average bandwidth: they are tail latency.", anchor: "west", size: 15pt, col: palette.peach)
})
