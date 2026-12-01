#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.4pt))

  // log10(KB) -> x in units (1u = 1cm)
  let lx(kb) = 0.6 + 1.35 * calc.log(kb, base: 10)

  content(
    (-0.4, 2.0),
    anchor: "west",
    text(size: 15pt)[On-chip storage: ~10x faster, 2 to 3 orders of magnitude smaller.],
  )
  content((-0.4, 0.95), anchor: "east", text(size: 14pt, fill: palette.overlay0)[capacity])
  content((12.0, 0.95), anchor: "west", text(size: 14pt, fill: palette.overlay0)[bandwidth])

  let level(y, name, size, kb, bw, col) = {
    content((-0.4, y + 0.16), anchor: "east", text(size: 15pt, name))
    content((-0.4, y - 0.38), anchor: "east", text(size: 14pt, fill: palette.overlay0, size))
    rect((0, y - 0.6), (lx(kb), y + 0.6), fill: col.transparentize(80%), stroke: (paint: col, thickness: 1.4pt))
    content((12.0, y), anchor: "west", text(size: 14pt, fill: palette.text, bw))
  }

  level(0, [registers], [256 KB / SM], 256, [per-thread], palette.red)
  level(-2.2, [SMEM + L1], [256 KB, 228 SMEM], 256, [~10x HBM], palette.peach)
  level(-4.4, [L2 cache], [50 MB], 51200, [~3x HBM], palette.yellow)
  level(-6.6, [HBM3], [80 GB], 83886080, [3.35 TB/s], palette.blue)

  // capacity axis, log scale
  line((0, -7.5), (11.9, -7.5), stroke: (paint: palette.overlay0, thickness: 1.2pt))
  for (v, t) in ((1, "1 KB"), (1000, "1 MB"), (1000000, "1 GB"), (100000000, "100 GB")) {
    let x = lx(v)
    line((x, -7.5), (x, -7.75), stroke: (paint: palette.overlay0, thickness: 1.2pt))
    content((x, -7.9), anchor: "north", text(size: 14pt, fill: palette.overlay0, t))
  }
  content((12.0, -7.5), anchor: "west", text(size: 14pt, fill: palette.overlay0)[capacity, log scale])
})
