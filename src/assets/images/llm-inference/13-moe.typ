#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  // 14pt labels, centre anchor by default
  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  // CeTZ rect takes two corners
  let R(x, y, w, h, fill: none, paint: palette.overlay0, th: 1.2pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th), radius: 4pt,
  )

  // ---------- left: one MoE layer ----------
  R(0.8, 8.55, 5.0, 0.9, fill: palette.surface0)
  lab(3.3, 9.0, [hidden state $B times 4096$])
  line((3.3, 8.5), (3.3, 8.05), mark: (end: ">"))

  R(0.8, 7.15, 5.0, 0.9, fill: palette.surface0)
  lab(3.3, 7.6, [router $4096 times 8$])
  line((3.3, 7.1), (3.3, 6.72))
  lab(3.45, 6.88, [top-2 gate], anchor: "west")

  let pitch = 0.74
  let ex = range(8).map(i => 0.85 + i * pitch)
  for (i, x) in ex.enumerate() {
    let hot = i == 1 or i == 5
    R(x - 0.34, 5.65, 0.68, 0.9,
      fill: if hot { palette.peach.transparentize(50%) } else { palette.surface0 },
      paint: if hot { palette.peach } else { palette.overlay0 },
      th: if hot { 2pt } else { 1pt })
    lab(x, 6.1, "E" + str(i + 1))
  }
  line((3.3, 6.72), (ex.at(1) + 0.08, 6.6), mark: (end: ">"))
  line((3.3, 6.72), (ex.at(5) - 0.08, 6.6), mark: (end: ">"))

  line((ex.at(1), 5.6), (2.5, 5.2), mark: (end: ">"))
  line((ex.at(5), 5.6), (4.1, 5.2), mark: (end: ">"))
  R(0.8, 4.3, 5.0, 0.9, fill: palette.surface0)
  lab(3.3, 4.75, [combine $sum_i g_i dot E_i (x)$])

  lab(3.3, 3.9, [2 of 8 experts per token])

  // ---------- right: bytes touched per decode step ----------
  let x0 = 10.7
  let y0 = 1.9
  let xb(b) = x0 + 9.3 * calc.log(b, base: 10) / 3.4
  let yg(g) = y0 + 7.0 * g / 100

  line((x0, y0), (20.3, y0), mark: (end: ">"))
  line((x0, y0), (x0, 8.9), mark: (end: ">"))

  for g in (0, 50, 100) {
    line((x0, yg(g)), (20.2, yg(g)), stroke: (paint: palette.overlay0, thickness: 0.6pt, dash: "dotted"))
    lab(x0 - 0.15, yg(g), str(g), anchor: "east")
  }
  for b in (1, 10, 100, 1000) {
    line((xb(b), y0 - 0.07), (xb(b), y0), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    lab(xb(b), y0 - 0.16, str(b), anchor: "north")
  }
  lab(x0 - 0.15, 9.35, [weight bytes / step (GB)], anchor: "south-west")
  lab(15.8, 0.5, [batch size of one step (log)])

  line(
    (xb(1), yg(22.5)), (xb(4), yg(68)), (xb(9), yg(86)), (xb(16), yg(90)), (xb(2000), yg(90)),
    stroke: (paint: palette.blue, thickness: 2.4pt),
  )
  circle((xb(1), yg(22.5)), radius: 0.1, fill: palette.blue, stroke: none)
  circle((xb(16), yg(90)), radius: 0.1, fill: palette.blue, stroke: none)
  lab(xb(1) + 0.12, yg(22.5) - 0.1, [22.5 GB], anchor: "north-west")
  lab(xb(16) + 0.12, yg(90) + 0.1, [90 GB], anchor: "south-west")

  line((xb(2000), y0), (xb(2000), yg(90)), stroke: (paint: palette.red, thickness: 1.2pt, dash: "dashed"))
  lab(xb(2000) - 0.15, 6.4, align(right, [compute knee\ $B approx 2000$]), anchor: "east")

  lab(x0 + 0.15, 2.5, [memory-bound], anchor: "west")
  lab(18.3, 2.5, [compute-bound], anchor: "east")
})
