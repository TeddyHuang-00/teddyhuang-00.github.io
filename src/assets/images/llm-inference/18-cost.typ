#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  let R(x, y, w, h, fill: palette.surface0, paint: palette.overlay0, th: 1pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th),
  )

  // ---------- left: what an hour of 8 x H100 costs ----------
  lab(0.5, 8.6, [cost per hour, 8 x H100], anchor: "south-west")

  lab(0.5, 7.6, [rental], anchor: "west")
  R(1.9, 7.45, 6.35, 0.3, fill: palette.blue.transparentize(45%), paint: palette.blue)
  lab(10.2, 7.6, [49.28], anchor: "east")

  lab(0.5, 6.7, [power], anchor: "west")
  R(1.9, 6.55, 0.15, 0.3, fill: palette.red, paint: palette.red)
  lab(10.2, 6.7, [1.18], anchor: "east")

  line((2.2, 6.5), (2.55, 6.25), stroke: (paint: palette.overlay0, thickness: 0.6pt))
  lab(2.65, 6.2, [1.18 = 2.3% of the bill], anchor: "west")

  lab(0.5, 5.2, [rental + power = 50.46 per hour], anchor: "west")
  lab(0.5, 4.4, [throughput, not power, sets \$/M token], anchor: "west")

  // ---------- right: $ per million tokens against output throughput ----------
  let x0 = 12.6
  let y0 = 1.7
  let xt(t) = x0 + 7.4 * t / 4200
  let yc(c) = y0 + 6.7 * c / 30

  line((x0, y0), (20.2, y0), mark: (end: ">"))
  line((x0, y0), (x0, 8.4), mark: (end: ">"))

  for c in (0, 10, 20, 30) {
    line((x0, yc(c)), (20.1, yc(c)), stroke: (paint: palette.overlay0, thickness: 0.5pt, dash: "dotted"))
    lab(x0 - 0.12, yc(c), str(c), anchor: "east")
  }
  for t in (0, 1000, 2000, 3000, 4000) {
    line((xt(t), y0 - 0.06), (xt(t), y0), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    lab(xt(t), y0 - 0.15, str(t), anchor: "north")
  }
  lab(x0 - 0.12, 8.85, [\$/M tokens], anchor: "south-west")
  lab(16.4, 0.95, [output throughput (tokens/s)])

  let pts = ()
  for i in range(38) {
    let t = 470 + i * 100
    pts.push((xt(t), yc(14016.0 / t)))
  }
  line(..pts, stroke: (paint: palette.blue, thickness: 2.4pt))

  for (t, c, name, anch) in (
    (500, 28.0, "28.0", "north-west"),
    (1000, 14.0, "14.0", "north-west"),
    (2000, 7.0, "7.0", "north-west"),
    (4000, 3.5, "3.5", "north-east"),
  ) {
    circle((xt(t), yc(c)), radius: 0.1, fill: palette.blue, stroke: none)
    let dx = if anch == "north-east" { -0.12 } else { 0.12 }
    lab(xt(t) + dx, yc(c) - 0.1, name, anchor: anch)
  }

  lab(12.7, 0.35, [at 2000 tok/s: \$7.00 per M token], anchor: "west")
})
