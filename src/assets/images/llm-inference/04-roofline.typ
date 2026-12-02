#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// H100 roofline on log-log axes (same scale on both, so the slope is 45°):
// slope = 3.35 TB/s, roof = 989 TFLOPS, ridge at 295 FLOP/Byte.
// Decode sits at 1 FLOP/Byte, i.e. 3.35 TFLOPS.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2pt))

  let k = 2.2 // cm per decade, both axes
  let px(i) = k * (calc.log(i, base: 10) + 0.5)
  let py(p) = k * (calc.log(p, base: 10) + 0.5)
  let xmax = px(10000)
  let ymax = py(2500)

  // axes
  line((0, 0), (xmax + 0.3, 0), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.8pt))
  line((0, 0), (0, ymax + 0.3), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.8pt))
  content((xmax / 2, -1.0), anchor: "north", t([每搬一个字节配几次运算（FLOP/Byte）], size: 14pt, fill: palette.subtext0))
  content((-0.5, ymax / 2), anchor: "south", angle: 90deg, t([每秒运算（TFLOPS）], size: 14pt, fill: palette.subtext0))

  // roofline: slope up to the ridge, then flat
  let rx = px(295)
  let ry = py(989)
  line((0, py(3.35 * 0.3162)), (rx, ry), stroke: (paint: palette.blue, thickness: 3pt))
  line((rx, ry), (xmax, ry), stroke: (paint: palette.blue, thickness: 3pt))

  // the two regimes
  content((px(30) + 0.3, py(3.35 * 30) - 0.85), anchor: "north-west", t([访存受限\ 斜线 = 带宽\ 3.35 TB/s], size: 14pt, fill: palette.blue))
  content((xmax, ry + 0.25), anchor: "south-east", t([计算受限\ 平顶 = 算力 989 TFLOPS], size: 14pt, fill: palette.blue))

  // ridge point
  line((rx, ry), (rx, 0), stroke: (paint: palette.blue, thickness: 1.2pt, dash: "dashed"))
  content((rx, -0.2), anchor: "north", t([295], size: 15pt, fill: palette.blue))
  circle((rx, ry), radius: 0.13, fill: palette.blue, stroke: none)
  content((rx + 0.2, ry - 0.25), anchor: "north-west", t([屋脊点], size: 14pt, fill: palette.blue))

  // decode
  let dx = px(1)
  let dy = py(3.35)
  line((dx, dy), (dx, 0), stroke: (paint: palette.red, thickness: 1.2pt, dash: "dashed"))
  content((dx, -0.2), anchor: "north", t([1], size: 15pt, fill: palette.red))
  circle((dx, dy), radius: 0.17, fill: palette.red, stroke: none)
  content((dx + 0.35, dy - 0.15), anchor: "north-west", t([出字（解码）\ 3.35 TFLOPS], size: 14pt, fill: palette.red))

  // the gap to the roof
  line((dx, dy + 0.3), (dx, ry - 0.08), mark: (end: "stealth", start: "stealth"), stroke: (paint: palette.red, thickness: 1.6pt))
  content((dx + 0.25, ry - 0.6), anchor: "north-west", t([离算力上限\ 差约 300 倍], size: 14pt, fill: palette.red))
})
