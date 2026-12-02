#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Left: one MoE layer. The router picks 2 of 8 experts for this token; the
// other six are not read at all this step.
// Right: weight bytes read per step against requests per step (Mixtral, BF16,
// derived in the text): 22.5 GB for one request, rising until every expert is
// hit, then flat at 90 GB. Far to the right, compute saturates (second knee).
// The curve's shape is schematic; only the two end values are computed.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let bw = 1.0
  let bh = 1.5
  let x0 = 0
  let ex(i) = x0 + i * (bw + 0.16) + bw / 2
  let cx = (ex(0) + ex(7)) / 2
  let hot = (1, 5)

  let box(x, y, w, h, col, label) = {
    rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), radius: 0.1cm, fill: col.transparentize(82%), stroke: (paint: col, thickness: 2pt))
    content((x, y), t(label, size: 15pt))
  }

  // token -> router
  box(cx, 5.4, 6.8, 1.1, palette.mauve, [一个词元])
  line((cx, 4.8), (cx, 4.35), mark: (end: "stealth"), stroke: (paint: palette.text, thickness: 1.6pt))
  box(cx, 3.75, 6.8, 1.1, palette.blue, [路由：打分，挑前两名])

  // eight experts, two of them chosen
  for i in range(8) {
    let on = hot.contains(i)
    rect(
      (ex(i) - bw / 2, 0),
      (ex(i) + bw / 2, bh),
      radius: 0.1cm,
      fill: if on { palette.peach.transparentize(50%) } else { palette.surface0 },
      stroke: (paint: if on { palette.peach } else { palette.overlay0 }, thickness: if on { 2.6pt } else { 1.2pt }),
    )
    content((ex(i), bh / 2), t(str(i + 1), size: 14pt, fill: if on { palette.text } else { palette.overlay1 }))
  }
  content((ex(7) + bw / 2 + 0.2, bh / 2), anchor: "west", t([专家], size: 14pt, fill: palette.subtext0))

  // router -> chosen experts -> out
  for i in hot {
    line((cx, 3.2), (ex(i), bh + 0.1), mark: (end: "stealth"), stroke: (paint: palette.peach, thickness: 1.8pt))
    line((ex(i), -0.1), (cx, -1.3), mark: (end: "stealth"), stroke: (paint: palette.peach, thickness: 1.8pt))
  }
  box(cx, -1.9, 6.8, 1.1, palette.mauve, [两份结果加权合并])
  content((cx, -2.75), anchor: "north", t([灰色的 6 个专家这一步不用读], size: 13pt, fill: palette.subtext0))

  // ---- bytes per step against requests per step
  let gx = 11.6
  let gy = -2.2
  let gw = 8.4
  let gh = 7.0
  let yv(v) = gy + v / 100 * gh
  line((gx, gy), (gx + gw + 0.3, gy), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.4pt))
  line((gx, gy), (gx, gy + gh + 0.4), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.4pt))
  content((gx - 0.3, gy + gh / 2), anchor: "south", angle: 90deg, t([每步要搬的权重], size: 13pt, fill: palette.subtext0))
  content((gx + gw / 2, gy - 0.3), anchor: "north", t([一步里同时处理的请求数], size: 13pt, fill: palette.subtext0))

  let k1 = gx + 3.6 // all experts hit
  let k2 = gx + 7.0 // compute saturates
  let pts = (
    (gx + 0.15, 22.5),
    (gx + 0.9, 45),
    (gx + 1.8, 66),
    (gx + 2.7, 82),
    (gx + 3.3, 88.5),
    (k1, 90),
    (gx + gw, 90),
  )
  line(..pts.map(((x, v)) => (x, yv(v))), stroke: (paint: palette.peach, thickness: 3pt))
  circle((gx + 0.15, yv(22.5)), radius: 0.12, fill: palette.peach, stroke: none)

  content((gx + 0.4, yv(22.5) - 0.05), anchor: "north-west", t([1 条请求：22.5 GB], size: 13pt, fill: palette.peach.darken(15%)))
  content((k1 + 0.15, yv(90) + 0.2), anchor: "south-west", t([90 GB 封顶], size: 13pt, fill: palette.peach.darken(15%)))

  // first knee: every expert is hit
  line((k1, gy), (k1, yv(90)), stroke: (paint: palette.overlay1, thickness: 1.2pt, dash: "dashed"))
  content((k1 + 0.15, yv(45)), anchor: "west", t([拐点一：\ 8 个专家\ 全被点到], size: 12pt, fill: palette.subtext0))

  // second knee: compute saturates
  line((k2, gy), (k2, yv(90)), stroke: (paint: palette.red, thickness: 1.6pt, dash: "dashed"))
  content((k2 + 0.15, yv(45)), anchor: "west", t([拐点二：\ 算力占满], size: 12pt, fill: palette.red))
})
