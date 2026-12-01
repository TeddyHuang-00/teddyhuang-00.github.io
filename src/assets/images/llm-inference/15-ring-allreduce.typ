#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  let R(x, y, w, h, fill: none, paint: palette.overlay0, th: 0.8pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th),
  )

  let cw = 0.325
  let barw = 4 * cw

  // one rank: four chunk cells; dark = complete, pale = partial, empty = not held
  let rank(x, y, held, complete) = {
    for k in range(4) {
      let h = held.contains(k)
      R(x + k * cw, y, cw, 0.38,
        fill: if complete.contains(k) { palette.blue } else if h { palette.blue.transparentize(62%) },
        paint: if h { palette.blue } else { palette.overlay0 })
    }
  }

  let panel(px, y, label, s, gather) = {
    let cs = range(4).map(i => px + 1.0 + i * 1.55)
    for (r, cx) in cs.enumerate() {
      lab(cx, y + 0.46, "P" + str(r), anchor: "south")
      let order = range(4).map(j => calc.rem(r + j, 4))
      if gather {
        // all-gather: rank r leads with its own finished chunk, then r+1, ...
        let have = order.slice(0, s + 2)
        rank(cx - barw / 2, y, have, have)
      } else {
        // reduce-scatter: window shrinks, only the rank's own chunk ends complete
        let have = order.slice(0, 3 - s)
        rank(cx - barw / 2, y, have, if s == 2 { (r,) } else { () })
      }
      if r < 3 {
        line((cx + barw / 2 + 0.04, y + 0.19), (cs.at(r + 1) - barw / 2 - 0.04, y + 0.19), mark: (end: ">"))
      }
    }
    lab(px + 0.35, y - 0.62, "after " + label, anchor: "west")
  }

  lab(0.4, 9.9, [reduce-scatter, 3 steps], anchor: "south-west")
  lab(7.9, 9.9, [every rank sends one S/4 block on, then adds what arrives], anchor: "south-west")

  for s in range(3) { panel(0.4 + s * 6.7, 8.25, "step " + str(s + 1), s, false) }

  lab(0.4, 4.75, [all-gather, 3 steps], anchor: "south-west")
  lab(7.9, 4.75, [every rank passes its finished block one hop further], anchor: "south-west")

  for s in range(3) { panel(0.4 + s * 6.7, 3.1, "step " + str(s + 1), s, true) }

  lab(0.4, 1.5, [per GPU 1.5S (N=4) · upper bound 2S · 2(N-1) = 6 steps], anchor: "west")

  R(0.4, 0.5, 0.3, 0.3, fill: palette.blue, paint: palette.blue)
  lab(0.85, 0.65, [complete], anchor: "west")
  R(2.95, 0.5, 0.3, 0.3, fill: palette.blue.transparentize(62%), paint: palette.blue)
  lab(3.4, 0.65, [still summing], anchor: "west")
  R(5.75, 0.5, 0.3, 0.3)
  lab(6.2, 0.65, [not held], anchor: "west")
  lab(8.3, 0.65, [4 cells = chunks A B C D in ring order], anchor: "west")
})
