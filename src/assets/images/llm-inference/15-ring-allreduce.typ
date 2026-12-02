#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

// Two phases of a ring: every step is the same hop, so only one hop is drawn.
#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 2.4pt))

  let ring(cx, cy, col, name) = {
    let r = 2.5
    circle((cx, cy), radius: r, stroke: (paint: palette.overlay0, thickness: 1.4pt))
    arc(
      (cx, cy),
      start: 12deg,
      stop: 78deg,
      radius: r,
      stroke: (paint: col, thickness: 6pt),
      mark: (end: "stealth"),
    )
    for a in (0, 90, 180, 270) {
      circle(
        (cx + r * calc.cos(a * 1deg), cy + r * calc.sin(a * 1deg)),
        radius: 0.36,
        fill: palette.surface1,
        stroke: (paint: palette.text, thickness: 2.2pt),
      )
    }
    content((cx, cy - r - 0.9), anchor: "north", text(size: 22pt, fill: col, name))
    content((cx, cy - r - 1.8), anchor: "north", text(size: 17pt, fill: palette.text, [3 steps]))
  }

  ring(4.4, 6.4, palette.blue, [reduce-scatter])
  ring(12.6, 6.4, palette.green, [all-gather])
})
