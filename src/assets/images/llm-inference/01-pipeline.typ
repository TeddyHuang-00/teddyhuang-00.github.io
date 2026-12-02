#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Four conversions on one line: text -> ids -> compute -> ids -> text.
// Only the compute box loops: every pass produces one more token.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2pt))

  let w = 3.0
  let h = 1.9
  let gap = 1.2

  let box(x, label, sub, col) = {
    rect(
      (x, -h / 2),
      (x + w, h / 2),
      radius: 0.24cm,
      fill: col.transparentize(84%),
      stroke: (paint: col, thickness: 2.2pt),
    )
    content((x + w / 2, 0.22), t(label, size: 20pt))
    content((x + w / 2, -0.42), t(sub, size: 13pt, fill: palette.subtext0))
  }

  let xs = range(5).map(i => i * (w + gap))
  box(xs.at(0), [文字], [今天天气], palette.peach)
  box(xs.at(1), [编号], [47256 …], palette.peach)
  box(xs.at(2), [计算], [模型], palette.blue)
  box(xs.at(3), [编号], [新的一个], palette.peach)
  box(xs.at(4), [文字], [屏幕上的字], palette.peach)

  for i in range(4) {
    let a = xs.at(i) + w + 0.12
    line((a, 0), (a + gap - 0.24, 0), mark: (end: "stealth"))
  }

  // the new id is appended and fed back in: one token per pass
  let cx = xs.at(2) + w / 2
  let ox = xs.at(3) + w / 2
  line(
    (ox, -h / 2 - 0.1),
    (ox, -h / 2 - 0.9),
    (cx, -h / 2 - 0.9),
    (cx, -h / 2 - 0.12),
    mark: (end: "stealth"),
    stroke: (paint: palette.green, thickness: 2.2pt),
  )
  content(
    ((cx + ox) / 2, -h / 2 - 1.05),
    anchor: "north",
    t([接到末尾，再算一圈：每圈多一个词元], size: 15pt, fill: palette.green),
  )
})
