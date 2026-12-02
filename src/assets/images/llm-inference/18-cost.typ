#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center", size: 18pt, col: palette.text) = content(
    (x, y), anchor: anchor, text(size: size, fill: col, body),
  )

  // ---------- left: the bill, GPU vs optics ----------
  let bx = 0.8
  let bw = 10.4
  let by = 4.2
  let bh = 2.0
  // 2% of bw is ~5.9pt of fill; floor it at 8.5pt so the block stays visible.
  let pw = calc.max(bw * 0.02, 0.30)
  let gap = 0.06

  let blue-w = bw - pw - gap

  line((bx, by), (bx + blue-w, by), (bx + blue-w, by + bh), (bx, by + bh), close: true,
    fill: palette.blue, stroke: (paint: palette.blue, thickness: 1.2pt))
  line((bx + bw - pw, by), (bx + bw, by), (bx + bw, by + bh), (bx + bw - pw, by + bh), close: true,
    fill: palette.red, stroke: (paint: palette.red, thickness: 1.2pt))

  lab(bx + blue-w / 2, by + bh / 2, [GPU 100%], size: 20pt, col: palette.base)

  // label sits straight under the sliver so it clearly points at it
  line((bx + bw - pw / 2, by), (bx + bw - pw / 2, 3.75),
    stroke: (paint: palette.overlay1, thickness: 1.2pt))
  lab(bx + bw - pw / 2, 3.4, [optics 2%], size: 20pt, col: palette.red)

  // ---------- right: cost falls as time goes on ----------
  let x0 = 15.2
  let y0 = 3.2
  line((x0, y0), (21.2, y0), stroke: (paint: palette.overlay0, thickness: 1.2pt))
  line((x0, y0), (x0, 7.6), stroke: (paint: palette.overlay0, thickness: 1.2pt))

  bezier((x0 + 0.2, 7.3), (20.9, 3.5), (x0 + 1.4, 4.0), (18.4, 3.5),
    stroke: (paint: palette.blue, thickness: 2.6pt))

  lab(x0 + 0.2, 7.9, [\$ per M token], anchor: "west")
  lab(18.2, 2.75, [time], anchor: "center")
  lab(x0 + 0.7, 7.15, [28], anchor: "west", size: 24pt)
  lab(20.5, 4.1, [3.5], anchor: "east", size: 24pt)
})
