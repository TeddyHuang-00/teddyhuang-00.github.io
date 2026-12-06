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
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let bw = 0.75
  let bh = 1.5
  let x0 = 0
  let ex(i) = x0 + i * (bw + 0.1) + bw / 2
  let cx = (ex(0) + ex(7)) / 2
  let hot = (1, 5)

  let boxes = (
    tr[一个词元][One token],
    tr[路由][Router],
    tr[加权合并][Weighted sum],
  )
  // the three boxes share one width, wide enough for the longest label
  let boxw = calc.max(5.6, ..boxes.map(b => tw(b, size: fs.label) + 0.8))
  let box(x, y, w, h, col, label) = {
    rect(
      (x - w / 2, y - h / 2),
      (x + w / 2, y + h / 2),
      radius: 0.1cm,
      fill: col.transparentize(82%),
      stroke: (paint: col, thickness: 2pt),
    )
    content((x, y), t(label, size: fs.label))
  }

  // token -> router
  box(cx, 5.4, boxw, 1.1, palette.mauve, boxes.at(0))
  line(
    (cx, 4.8),
    (cx, 4.35),
    mark: (end: "stealth"),
    stroke: (paint: palette.text, thickness: 1.6pt),
  )
  box(cx, 3.75, boxw, 1.1, palette.blue, boxes.at(1))

  // eight experts, two of them chosen
  for i in range(8) {
    let on = hot.contains(i)
    rect(
      (ex(i) - bw / 2, 0),
      (ex(i) + bw / 2, bh),
      radius: 0.1cm,
      fill: if on {
        palette.peach.transparentize(50%)
      } else {
        palette.surface0
      },
      stroke: (
        paint: if on { palette.peach } else { palette.overlay0 },
        thickness: if on { 2.6pt } else { 1.2pt },
      ),
    )
    content((ex(i), bh / 2), t(str(i + 1), size: fs.note, fill: if on {
      palette.text
    } else {
      palette.overlay1
    }))
  }
  // the label sits under the unchosen experts on the right, clear of the arrows
  content((ex(7) + bw / 2, -0.15), anchor: "north-east", t(
    tr[专家][experts],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // router -> chosen experts -> out
  for i in hot {
    line(
      (cx, 3.2),
      (ex(i), bh + 0.1),
      mark: (end: "stealth"),
      stroke: (paint: palette.peach, thickness: 1.8pt),
    )
    line(
      (ex(i), -0.1),
      (cx, -1.3),
      mark: (end: "stealth"),
      stroke: (paint: palette.peach, thickness: 1.8pt),
    )
  }
  box(cx, -1.9, boxw, 1.1, palette.mauve, boxes.at(2))

  // ---- bytes per step against requests per step
  // the chart starts after whatever is furthest right on the left half
  let left-edge = calc.max(ex(7) + bw / 2, cx + boxw / 2)
  let gx = left-edge + 1.3
  let gy = -2.2
  let gh = 7.0
  let yv(v) = gy + v / 100 * gh

  // the chart's three stretches (rising, plateau before knee 2, after knee 2)
  // are as wide as the labels that sit in them
  let start-label = tr[1 条请求：\ 22.5 GB][1 request:\ 22.5 GB]
  let knee1 = tr[拐点一：\ 8 个专家\ 全被点到][Knee 1:\ all 8\ experts hit]
  let knee2 = tr[拐点二：\ 算力占满][Knee 2:\ compute\ saturates]
  let s1 = calc.max(3.0, tw(start-label, size: fs.note) + 0.7)
  let s2 = calc.max(2.8, tw(knee1, size: fs.note) + 0.5)
  let s3 = calc.max(1.4, tw(knee2, size: fs.note) + 0.3)
  let k1 = gx + s1 // all experts hit
  let k2 = k1 + s2 // compute saturates
  let gw = s1 + s2 + s3

  line(
    (gx, gy),
    (gx + gw + 0.3, gy),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  line(
    (gx, gy),
    (gx, gy + gh + 0.4),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.4pt),
  )
  content((gx - 0.3, gy + gh / 2), anchor: "south", angle: 90deg, t(
    tr[每步要搬的权重][Weight bytes read per step],
    size: fs.note,
    fill: palette.subtext0,
  ))
  content((gx + gw / 2, gy - 0.3), anchor: "north", t(
    tr[一步里同时处理的请求数][Requests in one step],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // the rise, as fractions of the first stretch
  let pts = (
    (0.04, 22.5),
    (0.25, 45),
    (0.5, 66),
    (0.75, 82),
    (0.92, 88.5),
    (1.0, 90),
  ).map(((f, v)) => (gx + f * s1, v))
  pts.push((gx + gw, 90))
  line(..pts.map(((x, v)) => (x, yv(v))), stroke: (
    paint: palette.peach,
    thickness: 3pt,
  ))
  let (x0, _) = pts.at(0)
  circle((x0, yv(22.5)), radius: 0.12, fill: palette.peach, stroke: none)

  content((x0 + 0.25, yv(22.5) - 0.05), anchor: "north-west", t(
    start-label,
    size: fs.note,
    fill: palette.peach.darken(15%),
  ))
  content((k1 + 0.15, yv(90) + 0.2), anchor: "south-west", t(
    tr[90 GB 封顶][capped at 90 GB],
    size: fs.note,
    fill: palette.peach.darken(15%),
  ))

  // first knee: every expert is hit
  line((k1, gy), (k1, yv(90)), stroke: (
    paint: palette.overlay1,
    thickness: 1.2pt,
    dash: "dashed",
  ))
  content((k1 + 0.15, yv(45)), anchor: "west", t(
    knee1,
    size: fs.note,
    fill: palette.subtext0,
  ))

  // second knee: compute saturates
  line((k2, gy), (k2, yv(90)), stroke: (
    paint: palette.red,
    thickness: 1.6pt,
    dash: "dashed",
  ))
  content((k2 + 0.15, yv(45)), anchor: "west", t(
    knee2,
    size: fs.note,
    fill: palette.red,
  ))
})
