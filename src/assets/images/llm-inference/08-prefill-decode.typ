#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let mat = (fill: palette.blue.transparentize(88%), stroke: (paint: palette.blue, thickness: 1.2pt))

  // ---- prefill ----
  content((0.2, 0), anchor: "west", text(size: 16pt, fill: palette.text, "Prefill: all S tokens at once"))
  rect((0.7, -4.8), (1.6, -1.8), ..mat)
  for i in range(1, 12) {
    line((0.7, -1.8 - i * 0.25), (1.6, -1.8 - i * 0.25), stroke: (paint: palette.blue, thickness: 0.6pt))
  }
  content((2.05, -3.3), text(size: 17pt, fill: palette.subtext0, "×"))
  rect((2.5, -4.3), (4.5, -2.3), ..mat)
  content((4.85, -3.3), text(size: 17pt, fill: palette.subtext0, "="))
  rect((5.3, -4.8), (6.2, -1.8), ..mat)
  for i in range(1, 12) {
    line((5.3, -1.8 - i * 0.25), (6.2, -1.8 - i * 0.25), stroke: (paint: palette.blue, thickness: 0.6pt))
  }

  content((1.15, -5.15), anchor: "north", text(size: 15pt, fill: palette.text, "S × d"))
  content((3.5, -4.5), anchor: "north", text(size: 15pt, fill: palette.text, "d × d"))
  content((5.75, -5.15), anchor: "north", text(size: 15pt, fill: palette.text, "S × d"))
  content((0.2, -5.9), anchor: "west", text(size: 14pt, fill: palette.subtext0, "weights reused S times: compute bound"))

  // ---- decode ----
  content((0.2, -7.3), anchor: "west", text(size: 16pt, fill: palette.text, "Decode: 1 token per step"))
  for i in range(3) {
    rect((0.7 + i * 0.31, -9.55), (0.98 + i * 0.31, -9.25), fill: palette.yellow.transparentize(85%), stroke: (paint: palette.yellow, thickness: 1pt))
  }
  content((2.05, -9.4), text(size: 17pt, fill: palette.subtext0, "×"))
  rect((2.5, -10.4), (4.5, -8.4), ..mat)
  content((4.85, -9.4), text(size: 17pt, fill: palette.subtext0, "="))
  rect((5.3, -9.55), (6.2, -9.25), fill: palette.yellow.transparentize(85%), stroke: (paint: palette.yellow, thickness: 1pt))

  content((1.15, -9.8), anchor: "north", text(size: 15pt, fill: palette.text, "1 × d"))
  content((3.5, -10.6), anchor: "north", text(size: 15pt, fill: palette.text, "d × d"))
  content((5.75, -9.8), anchor: "north", text(size: 15pt, fill: palette.text, "1 × d"))
  content((0.2, -11.1), anchor: "west", text(size: 14pt, fill: palette.subtext0, "each weight is read once: bandwidth bound"))
  content((0.2, -11.6), anchor: "west", text(size: 14pt, fill: palette.subtext0, "the same bytes buy 1 token, not S"))

  // ---- timeline ----
  content((8.8, -3.15), anchor: "west", text(size: 16pt, fill: palette.text, "one request on the time axis"))

  rect((9.2, -6.45), (11.9, -5.05), fill: palette.peach.transparentize(80%), stroke: (paint: palette.peach, thickness: 1.2pt))
  content((10.55, -5.75), text(size: 14pt, fill: palette.text, "prefill"))

  for i in range(8) {
    rect((12.1 + i * 0.72, -6.45), (12.62 + i * 0.72, -5.9), fill: palette.blue.transparentize(80%), stroke: (paint: palette.blue, thickness: 1pt))
  }
  content((17.95, -6.17), anchor: "west", text(size: 14pt, fill: palette.subtext0, "..."))

  line((9.0, -6.7), (18.4, -6.7), mark: (end: ">"), stroke: (paint: palette.subtext0, thickness: 1.2pt))
  content((18.5, -6.7), anchor: "west", text(size: 14pt, fill: palette.subtext0, "time"))

  line((9.2, -4.85), (11.9, -4.85), stroke: (paint: palette.subtext0, thickness: 1pt))
  line((9.2, -4.95), (9.2, -4.75), stroke: (paint: palette.subtext0, thickness: 1pt))
  line((11.9, -4.95), (11.9, -4.75), stroke: (paint: palette.subtext0, thickness: 1pt))
  content((10.55, -4.68), anchor: "south", text(size: 14pt, fill: palette.text, "TTFT"))

  line((12.1, -5.6), (12.82, -5.6), stroke: (paint: palette.subtext0, thickness: 1pt))
  line((12.1, -5.7), (12.1, -5.5), stroke: (paint: palette.subtext0, thickness: 1pt))
  line((12.82, -5.7), (12.82, -5.5), stroke: (paint: palette.subtext0, thickness: 1pt))
  content((12.46, -5.43), anchor: "south", text(size: 14pt, fill: palette.text, "TPOT"))

  content((8.8, -7.3), anchor: "west", text(size: 14pt, fill: palette.subtext0, "prefill: one GEMM over S rows"))
  content((8.8, -7.8), anchor: "west", text(size: 14pt, fill: palette.subtext0, "decode: one GEMV per token"))
  content((8.8, -8.3), anchor: "west", text(size: 14pt, fill: palette.subtext0, "TPOT grows once the KV read dominates"))
})
