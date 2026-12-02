#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let bw = 1.3
  let bh = 1.7
  let x0 = 1.2
  let cx = 7.0
  let ex(i) = x0 + i * (bw + 0.18) + bw / 2
  let hot = (1, 5)

  let box(x, y, w, h, col, label) = {
    rect((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), radius: 0.1cm, fill: col.transparentize(82%), stroke: (paint: col, thickness: 2pt))
    content((x, y), text(size: 17pt, fill: palette.text, label))
  }

  // token -> router
  box(cx, 5.25, 2.6, 1.4, palette.mauve, "token")
  line((cx, 4.5), (cx, 4.15), mark: (end: "stealth"), stroke: (paint: palette.text, thickness: 1.8pt))
  box(cx, 3.4, 2.6, 1.4, palette.blue, "router")

  // eight experts, two of them chosen
  for i in range(8) {
    let on = hot.contains(i)
    rect(
      (ex(i) - bw / 2, -0.35),
      (ex(i) + bw / 2, -0.35 + bh),
      radius: 0.1cm,
      fill: if on { palette.peach.transparentize(55%) } else { palette.surface0 },
      stroke: (paint: if on { palette.peach } else { palette.overlay0 }, thickness: if on { 2.6pt } else { 1.2pt }),
    )
  }

  // router -> chosen experts -> out
  for i in hot {
    line((cx, 2.65), (ex(i), -0.35 + bh + 0.12), mark: (end: "stealth"), stroke: (paint: palette.peach, thickness: 1.8pt))
    line((ex(i), -0.47), (cx, -2.05), mark: (end: "stealth"), stroke: (paint: palette.peach, thickness: 1.8pt))
  }
  box(cx, -2.75, 2.6, 1.4, palette.mauve, "out")

  // bytes per step against batch size
  let bx0 = 14.6
  let by0 = -3.6
  let yv(v) = by0 + v * 0.068
  line((bx0, by0), (21.2, by0), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.4pt))
  line((bx0, by0), (bx0, 3.6), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.4pt))
  content((bx0 - 0.1, 3.6), anchor: "north-east", text(size: 16pt, fill: palette.subtext0, "bytes"))
  content((21.2, by0 - 0.15), anchor: "north-east", text(size: 16pt, fill: palette.subtext0, "batch"))

  let xs = (15.0, 15.9, 16.8, 17.7, 18.6, 19.5, 20.3, 21.0)
  let vs = (22.5, 42, 62, 78, 87, 90, 90, 90)
  line(..xs.enumerate().map(((i, x)) => (x, yv(vs.at(i)))), stroke: (paint: palette.peach, thickness: 2.8pt))

  content((15.3, yv(22.5) - 0.25), anchor: "north-west", text(size: 17pt, fill: palette.text, "22.5 GB"))
  content((19.7, yv(90) + 0.25), anchor: "south-east", text(size: 17pt, fill: palette.text, "90 GB"))
})
