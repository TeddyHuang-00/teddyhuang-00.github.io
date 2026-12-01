#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.3pt))

  let down(y0, y1, x, label) = {
    line((x, y0), (x, y1), mark: (end: "stealth"))
    content((x + 0.12, (y0 + y1) / 2), anchor: "west", text(size: 14pt, fill: palette.overlay0, label))
  }

  content(
    (0, 1.55),
    anchor: "west",
    text(size: 15pt)[Learn merges from counts, then apply them by rank.],
  )
  content((0, 0.85), anchor: "west", text(size: 14pt, fill: palette.blue)[train])
  content((9.2, 0.85), anchor: "west", text(size: 14pt, fill: palette.blue)[encode])

  // ---------- training side ----------
  rect((0, -0.75), (2.6, 0.5), radius: 0.1cm, fill: palette.mauve.transparentize(88%), stroke: (paint: palette.mauve, thickness: 1.3pt))
  content((1.3, -0.12), align(center, text(size: 15pt)[low: 5\ lower: 2\ lowest: 1]))

  down(-0.75, -2.15, 1.3, [count pairs])

  rect((0, -3.15), (2.6, -2.15), radius: 0.1cm, fill: palette.mauve.transparentize(88%), stroke: (paint: palette.mauve, thickness: 1.3pt))
  content((1.3, -2.65), align(center, text(size: 15pt)[(l,o): 8\ (o,w): 8\ (w,e): 3]))

  down(-3.15, -4.55, 1.3, [merge top pair])

  // merge list
  rect((0, -6.55), (3.7, -4.55), fill: palette.green.transparentize(90%), stroke: (paint: palette.green, thickness: 1.3pt))
  content((1.85, -5.55), align(center, text(size: 15pt)[1  (l,o) $arrow.r$ lo\ 2  (lo,w) $arrow.r$ low\ 3  (e,r) $arrow.r$ er]))
  content((3.95, -5.55), anchor: "west", text(size: 14pt, fill: palette.green)[merge list\ 256 $arrow.r$ 259])

  // ---------- encoding side ----------
  content((9.2, -0.12), anchor: "west", text(size: 15pt)[lowest])

  let chip(x, y, s, col, w: 0.62) = {
    rect((x, y - 0.32), (x + w, y + 0.32), radius: 0.08cm, fill: col.transparentize(80%), stroke: (paint: col, thickness: 1.2pt))
    content((x + w / 2, y), text(size: 15pt, s))
  }

  for (k, s) in ("l", "o", "w", "e", "s", "t").enumerate() {
    chip(9.2 + k * 0.78, -1.1, s, palette.mauve)
  }

  line((9.5, -1.6), (11.0, -2.5), mark: (end: "stealth"))
  content((11.15, -2.15), anchor: "west", text(size: 14pt, fill: palette.overlay0)[apply by rank])

  chip(9.2, -3.0, [low], palette.green, w: 0.95)
  for (k, s) in ("e", "s", "t").enumerate() {
    chip(10.3 + k * 0.78, -3.0, s, palette.mauve)
  }
  content((12.9, -3.0), anchor: "west", text(size: 14pt)[4 tokens, not 6])

  content(
    (9.2, -4.4),
    anchor: "north-west",
    text(size: 14pt, fill: palette.overlay0)[byte-level: 256-byte base table,\ 1 CJK character = 3 bytes],
  )
})
