#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Four tiers from the compute units outwards. Width grows with capacity
// (not to scale: the real span is six orders of magnitude). Weights only fit
// in the last one.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2pt))

  let h = 3.0
  let names = ([寄存器], [共享内存], [L2 缓存], [显存 HBM])
  let caps = ([256 KB], [228 KB], [50 MB], [80 GB])
  let scopes = ([每个 SM], [每个 SM], [全卡共用], [全卡])
  // each box fits its own text, and is always wider than the one before it,
  // so the row still reads "bigger as you go out"; HBM is drawn much wider
  let widths = ()
  for i in range(4) {
    let need = calc.max(tw(names.at(i), size: 18pt), tw(caps.at(i), size: 18pt), tw(scopes.at(i), size: 13pt)) + 0.8
    let prev = if i == 0 { 2.6 } else { widths.last() + 0.4 }
    let w = calc.max(need, prev, if i == 3 { 6.0 } else { 0 })
    widths.push(w)
  }
  let cols = (palette.red, palette.peach, palette.yellow, palette.blue)
  let gap = 0.5

  let x = 0
  let xs = ()
  for i in range(4) {
    let w = widths.at(i)
    let col = cols.at(i)
    xs.push(x)
    rect(
      (x, 0),
      (x + w, h),
      radius: 0.2cm,
      fill: col.transparentize(86%),
      stroke: (paint: col, thickness: 2.2pt),
    )
    content((x + w / 2, h - 0.6), t(names.at(i), size: 18pt))
    content((x + w / 2, 1.2), t(caps.at(i), size: 18pt, fill: col.darken(10%)))
    content((x + w / 2, 0.5), t(scopes.at(i), size: 13pt, fill: palette.subtext0))
    x += w + gap
  }
  let right = x - gap

  // where the weights live
  let hx = xs.at(3) + widths.at(3) / 2
  content((hx, h + 0.75), t([参数只放得下这里], size: 15pt, fill: palette.blue))
  line((hx, h + 0.45), (hx, h + 0.08), mark: (end: "stealth"), stroke: (paint: palette.blue, thickness: 1.8pt))

  // one arrow, two readings
  let ay = -0.75
  line((0.2, ay), (right - 0.2, ay), mark: (end: "stealth"), stroke: (paint: palette.subtext0, thickness: 1.8pt))
  content((0.2, ay - 0.3), anchor: "north-west", t([离计算单元近：快、小], size: 14pt, fill: palette.subtext0))
  content((right - 0.2, ay - 0.3), anchor: "north-east", t([远：慢、大], size: 14pt, fill: palette.subtext0))
})
