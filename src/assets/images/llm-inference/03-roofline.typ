#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.4pt))

  let px(i) = 2.4 * (calc.log(i, base: 10) + 1) // I: 0.1 .. 10000
  let py(p) = 2.272 * calc.log(p, base: 10) // P: 1 .. 2000 TFLOPS

  content((0, 8.35), anchor: "west", text(size: 15pt)[Peak FLOPS shows up only above ~300 FLOP per byte.])

  // axes
  line((0, 0), (12.2, 0), stroke: (paint: palette.overlay0, thickness: 1.2pt))
  line((0, 0), (0, 7.4), stroke: (paint: palette.overlay0, thickness: 1.2pt))

  // roofline: 3.35 TB/s x I, up to 989 TFLOPS, then flat
  let ridge = (px(295), py(989))
  line((px(0.2985), 0), ridge, stroke: (paint: palette.mauve, thickness: 2pt))
  line(ridge, (12.2, py(989)), stroke: (paint: palette.mauve, thickness: 2pt))
  line((px(295), 0), ridge, stroke: (paint: palette.overlay0, thickness: 1pt, dash: (2pt, 4pt)))

  // working points, numbered so the legend can stay clear of the curves
  let pts = ((1, 3.35, "1"), (50, 167.5, "2"), (1000, 989, "3"))
  for (i, p, n) in pts {
    circle((px(i), py(p)), radius: 0.14cm, fill: palette.red, stroke: (paint: palette.base, thickness: 1pt))
    content((px(i) + 0.22, py(p) + 0.3), anchor: "south-west", text(size: 14pt, fill: palette.red, n))
  }

  // x ticks
  for (v, t) in ((0.1, "0.1"), (1, "1"), (10, "10"), (100, "100"), (1000, "1k"), (10000, "10k")) {
    line((px(v), 0), (px(v), -0.12), stroke: (paint: palette.overlay0, thickness: 1.2pt))
    content((px(v), -0.22), anchor: "north", text(size: 14pt, fill: palette.overlay0, t))
  }
  // y ticks
  for (v, t) in ((1, "1"), (10, "10"), (100, "100"), (1000, "1k")) {
    line((0, py(v)), (-0.12, py(v)), stroke: (paint: palette.overlay0, thickness: 1.2pt))
    content((-0.2, py(v)), anchor: "east", text(size: 14pt, fill: palette.overlay0, t))
  }

  content((6.1, -1.05), anchor: "north", text(size: 15pt)[arithmetic intensity (FLOP / Byte)])
  content((-1.65, 3.7), anchor: "center", angle: 90deg, text(size: 15pt)[TFLOPS])

  // annotations that stay clear of both curves
  content((0.35, 7.05), anchor: "south", text(size: 14pt, fill: palette.mauve)[989 TFLOPS, BF16 dense])
  content((4.9, 2.6), anchor: "west", text(size: 14pt, fill: palette.mauve)[3.35 TB/s $times$ I])
  content((8.55, 2.0), anchor: "west", text(size: 14pt, fill: palette.overlay0)[295 FLOP/Byte])

  // legend
  content((0, -2.05), anchor: "west", text(size: 14pt)[1  decode, I $approx$ 1])
  content((4.1, -2.05), anchor: "west", text(size: 14pt)[2  mid prefill, I $approx$ 50])
  content((9.9, -2.05), anchor: "west", text(size: 14pt)[3  large batch, I $>=$ 1000])
})
