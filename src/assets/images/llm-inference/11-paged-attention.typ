#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let bw = 0.95
  let bh = 0.7

  // ---- logical blocks ----
  content((0.0, 0.55), anchor: "west", text(size: 15pt, fill: palette.text, "sequences"))
  content((0.0, 0.1), anchor: "west", text(size: 14pt, fill: palette.subtext0, "16 tokens per block"))

  let seq(x0, y, n, name) = {
    content((x0 - 0.05, y - bh / 2), anchor: "east", text(size: 15pt, fill: palette.text, name))
    for k in range(n) {
      rect((x0 + k * 1.05, y - bh / 2), (x0 + k * 1.05 + bw, y + bh / 2), fill: palette.surface0, stroke: (paint: palette.overlay0, thickness: 1.1pt))
      content((x0 + k * 1.05 + bw / 2, y), text(size: 14pt, fill: palette.text, str(k)))
    }
  }
  seq(0.6, -0.85, 3, "A")
  seq(0.6, -2.05, 4, "B")
  content((0.6, -2.85), anchor: "north", text(size: 14pt, fill: palette.subtext0, "A and B share a prefix"))

  // ---- block table ----
  content((5.7, 0.55), anchor: "west", text(size: 15pt, fill: palette.text, "block table"))
  content((5.7, 0.1), anchor: "west", text(size: 14pt, fill: palette.subtext0, "logical to physical"))

  let cx = (5.7, 6.45, 7.35, 8.45)
  let cwid = (0.75, 0.9, 1.1, 1.2)
  let ty0 = -0.5
  let rh = 0.62

  rect((5.7, ty0 - rh), (9.65, ty0), fill: palette.surface1, stroke: (paint: palette.overlay0, thickness: 1pt))
  for (j, h) in ("seq", "log", "phys", "used").enumerate() {
    content((cx.at(j) + cwid.at(j) / 2, ty0 - rh / 2), text(size: 14pt, fill: palette.subtext0, h))
  }

  let rows = (("A", "0", "7", "16/16"), ("A", "1", "2", "16/16"), ("A", "2", "5", "6/16"), ("B", "0", "7", "16/16"), ("B", "1", "9", "16/16"), ("B", "2", "4", "16/16"), ("B", "3", "1", "3/16"))
  for (i, r) in rows.enumerate() {
    let ry = ty0 - rh * (i + 2)
    let tint = if r.at(2) == "7" {
      palette.mauve.transparentize(82%)
    } else if r.at(2) == "5" or r.at(2) == "1" {
      palette.peach.transparentize(82%)
    } else {
      none
    }
    if tint != none {
      rect((5.7, ry + rh), (9.65, ry), fill: tint, stroke: none)
    }
    line((5.7, ry), (9.65, ry), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    for (j, v) in r.enumerate() {
      content((cx.at(j) + cwid.at(j) / 2, ry + rh / 2), text(size: 14pt, fill: palette.text, v))
    }
  }
  rect((5.7, ty0 - rh * 9), (9.65, ty0), stroke: (paint: palette.overlay0, thickness: 1pt))

  // ---- physical pool ----
  content((11.0, 0.55), anchor: "west", text(size: 15pt, fill: palette.text, "physical block pool"))
  content((11.0, 0.1), anchor: "west", text(size: 14pt, fill: palette.subtext0, "blocks of many sequences, scattered"))

  let pw = 1.2
  let ph = 1.1
  let pool = (("7", "ref=2", 16), ("2", "16/16", 16), ("9", "16/16", 16), ("4", "16/16", 16), ("1", "3/16", 3), ("5", "6/16", 6), ("3", "16/16", 16), ("8", "16/16", 16), ("6", "16/16", 16), ("10", "free", 0))
  for (i, b) in pool.enumerate() {
    let col = calc.rem(i, 5)
    let row = calc.quo(i, 5)
    let bx = 11.0 + col * 1.45
    let by = -0.15 - row * 1.35
    let shared = b.at(0) == "7"
    let tail = b.at(2) < 16 and b.at(2) > 0
    let fill = if shared {
      palette.mauve.transparentize(78%)
    } else if tail {
      palette.peach.transparentize(78%)
    } else {
      palette.surface0
    }
    rect(
      (bx, by - ph),
      (bx + pw, by),
      radius: 0.05,
      fill: fill,
      stroke: (
        paint: if b.at(1) == "free" { palette.overlay0 } else { palette.text },
        thickness: 1.1pt,
        dash: if b.at(1) == "free" { "dashed" } else { none },
      ),
    )
    if tail {
      rect(
        (bx + 0.03, by - ph + 0.03),
        (bx + pw - 0.03, by - ph + 0.03 + b.at(2) / 16 * ph),
        fill: palette.peach.transparentize(45%),
        stroke: none,
      )
    }
    content((bx + pw / 2, by - 0.28), text(size: 15pt, fill: palette.text, b.at(0)))
    content((bx + pw / 2, by - 0.78), text(size: 14pt, fill: if shared { palette.mauve } else { palette.subtext0 }, b.at(1)))
  }

  // ---- mapping arrows for the shared and the tail blocks ----
  line((9.65, -1.43), (10.15, -1.43), (10.15, -0.6), (11.0, -0.6), mark: (end: ">"), stroke: (paint: palette.mauve, thickness: 1.2pt))
  line((9.65, -3.29), (10.35, -3.29), (10.35, -0.9), (11.0, -0.9), mark: (end: ">"), stroke: (paint: palette.mauve, thickness: 1.2pt))

  line((11.3, -3.05), (11.3, -2.62), mark: (end: ">"), stroke: (paint: palette.peach, thickness: 1pt))
  content((11.3, -3.2), anchor: "north", text(size: 14pt, fill: palette.peach, "tail block of A"))

  content((5.7, -6.5), anchor: "west", text(size: 14pt, fill: palette.subtext0, "the shared block is stored once: refcount 2"))
  content((5.7, -7.0), anchor: "west", text(size: 14pt, fill: palette.subtext0, "waste is confined to the tail block of each sequence"))
})