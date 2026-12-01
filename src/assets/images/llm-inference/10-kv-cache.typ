#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let x0 = 2.4
  let x1 = 16.4
  let y0 = 0.0
  let y1 = 9.2
  let px(t) = x0 + t / 128000 * (x1 - x0)
  let py(g) = y0 + g / 64 * (y1 - y0)

  // grid
  for i in range(9) {
    let gx = px(16000 * i)
    line((gx, y0), (gx, y1), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    content((gx, y0 - 0.22), anchor: "north", text(size: 14pt, fill: palette.subtext0, if i == 0 { "0" } else { str(16 * i) + "k" }))
  }
  for i in range(9) {
    let gy = py(8 * i)
    line((x0, gy), (x1, gy), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    content((x0 - 0.15, gy), anchor: "east", text(size: 14pt, fill: palette.subtext0, str(8 * i)))
  }

  line((x0 - 0.2, y0), (x1 + 0.15, y0), mark: (end: ">"), stroke: (paint: palette.text, thickness: 1.2pt))
  line((x0, y0 - 0.2), (x0, y1 + 0.15), mark: (end: ">"), stroke: (paint: palette.text, thickness: 1.2pt))

  content((0.8, (y0 + y1) / 2), angle: 90deg, text(size: 15pt, fill: palette.text, "KV cache (GiB)"))
  content(((x0 + x1) / 2, -0.95), text(size: 15pt, fill: palette.text, "context length (tokens)"))

  // weight lines
  line((x0, py(16)), (x1, py(16)), stroke: (paint: palette.yellow, thickness: 1.4pt, dash: "dashed"))
  content((x0 + 0.15, py(16) + 0.16), anchor: "south-west", text(size: 14pt, fill: palette.yellow, "8B weights 16 GB"))
  line((x0, y1 + 0.45), (x1, y1 + 0.45), stroke: (paint: palette.yellow, thickness: 1.4pt, dash: "dashed"))
  content((x0 + 0.15, y1 + 0.62), anchor: "south-west", text(size: 14pt, fill: palette.yellow, "70B weights 140 GB, 2.2× above this axis"))

  // series
  let k8(t) = t * 128 / 1048576
  let k70(t) = t * 320 / 1048576
  let kmla(t) = t * 68.6 / 1048576

  line((px(0), py(0)), (px(131072), py(k8(131072))), stroke: (paint: palette.blue, thickness: 2pt))
  line((px(0), py(0)), (px(131072), py(k70(131072))), stroke: (paint: palette.green, thickness: 2pt))
  line((px(0), py(0)), (px(131072), py(kmla(131072))), stroke: (paint: palette.mauve, thickness: 2pt))

  // intersection of 8B KV and 8B weights
  circle((px(131072), py(16)), radius: 0.08, fill: palette.yellow, stroke: (paint: palette.text, thickness: 0.8pt))
  content((px(131072) - 0.2, py(16) + 0.3), anchor: "east", text(size: 14pt, fill: palette.text, "8B KV = 8B weights at 128k"))

  // endpoint markers
  circle((px(131072), py(40)), radius: 0.07, fill: palette.green, stroke: none)
  content((px(131072) - 0.2, py(40) + 0.3), anchor: "east", text(size: 14pt, fill: palette.green, "40 GiB at 128k"))

  // legend
  content((16.8, 9.0), anchor: "west", text(size: 14pt, fill: palette.subtext0, "KV per token"))
  line((16.8, 8.45), (17.5, 8.45), stroke: (paint: palette.blue, thickness: 2pt))
  content((17.6, 8.45), anchor: "west", text(size: 14pt, fill: palette.text, "Llama 3 8B"))
  content((17.6, 8.0), anchor: "west", text(size: 14pt, fill: palette.subtext0, "128 KiB / token"))
  line((16.8, 7.1), (17.5, 7.1), stroke: (paint: palette.green, thickness: 2pt))
  content((17.6, 7.1), anchor: "west", text(size: 14pt, fill: palette.text, "Llama 3 70B"))
  content((17.6, 6.65), anchor: "west", text(size: 14pt, fill: palette.subtext0, "320 KiB / token"))
  line((16.8, 5.75), (17.5, 5.75), stroke: (paint: palette.mauve, thickness: 2pt))
  content((17.6, 5.75), anchor: "west", text(size: 14pt, fill: palette.text, "DeepSeek-V3"))
  content((17.6, 5.3), anchor: "west", text(size: 14pt, fill: palette.text, "MLA"))
  content((17.6, 4.85), anchor: "west", text(size: 14pt, fill: palette.subtext0, "68.6 KiB / token"))

  content((x0 + 0.2, y1 - 0.3), anchor: "north-west", text(size: 14pt, fill: palette.subtext0, "single sequence, BF16 KV"))
})
