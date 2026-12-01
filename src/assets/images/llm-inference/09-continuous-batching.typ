#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round"))

  let sx = k => 4.6 + k * 0.95
  let cw = 0.88
  let ch = 0.55
  let pitch = 0.67

  let cell(k, y, col, letter: "") = {
    rect((sx(k), y), (sx(k) + cw, y + ch), fill: col.transparentize(80%), stroke: (paint: col, thickness: 1pt))
    if letter != "" {
      content((sx(k) + cw / 2, y + ch / 2), text(size: 14pt, fill: palette.text, letter))
    }
  }
  let pad(k, y, letter: "") = {
    rect(
      (sx(k), y),
      (sx(k) + cw, y + ch),
      fill: palette.surface1,
      stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
    )
    if letter != "" {
      content((sx(k) + cw / 2, y + ch / 2), text(size: 14pt, fill: palette.subtext0, letter))
    }
  }
  let lane(y, i) = y - 1.85 - i * pitch

  // ---------- row 1: static batching ----------
  let y = 0
  content((0.1, y - 0.28), anchor: "west", text(size: 15pt, fill: palette.text, "Static batch"))
  content((0.1, y - 0.78), anchor: "west", text(size: 14pt, fill: palette.subtext0, "wait for the slowest"))
  rect((sx(0), y - 1.75), (17.9, y - 1.12), fill: palette.surface0, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
  content((11.2, y - 1.435), text(size: 14pt, fill: palette.text, "no prefill work after admission"))

  for k in range(8) { cell(k, lane(y, 0), palette.blue, letter: if k == 0 { "A" } else { "" }) }
  for k in range(5) { cell(k, lane(y, 1), palette.green, letter: if k == 0 { "B" } else { "" }) }
  for k in range(5, 8) { pad(k, lane(y, 1), letter: if k == 5 { "pad" } else { "" }) }
  for k in range(6) { cell(k, lane(y, 2), palette.mauve, letter: if k == 0 { "C" } else { "" }) }
  for k in range(6, 8) { pad(k, lane(y, 2)) }
  for k in range(3) { cell(k, lane(y, 3), palette.peach, letter: if k == 0 { "D" } else { "" }) }
  for k in range(3, 8) { pad(k, lane(y, 3), letter: if k == 3 { "pad" } else { "" }) }

  rect((sx(8), lane(y, 3)), (17.9, lane(y, 0) + ch), fill: palette.surface1, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
  content((15.05, lane(y, 1) + ch / 2), text(size: 14pt, fill: palette.subtext0, "GPU idle"))

  // ---------- row 2: continuous batching ----------
  let y = -4.8
  content((0.1, y - 0.28), anchor: "west", text(size: 15pt, fill: palette.text, "Continuous batch"))
  content((0.1, y - 0.78), anchor: "west", text(size: 14pt, fill: palette.subtext0, "refill each step"))
  rect((sx(0), y - 1.75), (17.9, y - 1.12), fill: palette.surface0, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
  rect((sx(4), y - 1.72), (sx(6) + cw, y - 1.15), fill: palette.peach.transparentize(70%), stroke: (paint: palette.peach, thickness: 1.2pt))
  content((sx(4) + 1.4, y - 1.435), text(size: 14pt, fill: palette.text, "prefill 2k"))
  content((sx(8) + 0.1, y - 1.435), anchor: "west", text(size: 14pt, fill: palette.peach, "stalls decodes: 28.3× TBT"))

  for k in (0, 1, 2, 3) { cell(k, lane(y, 0), palette.blue, letter: if k == 0 { "A" } else { "" }) }
  for k in (7, 8, 9, 10) { cell(k, lane(y, 0), palette.blue) }
  for k in (0, 1, 2, 3) { cell(k, lane(y, 1), palette.green, letter: if k == 0 { "B" } else { "" }) }
  for k in (7, 8, 9, 10) { cell(k, lane(y, 1), palette.green) }
  for k in (0, 1, 2, 3) { cell(k, lane(y, 2), palette.mauve, letter: if k == 0 { "C" } else { "" }) }
  for k in (7, 8) { cell(k, lane(y, 2), palette.mauve) }
  for k in range(9, 14) { cell(k, lane(y, 2), palette.teal, letter: if k == 9 { "E" } else { "" }) }
  for k in (0, 1, 2, 3) { cell(k, lane(y, 3), palette.peach, letter: if k == 0 { "D" } else { "" }) }
  for k in range(7, 11) { cell(k, lane(y, 3), palette.peach) }
  for k in range(11, 14) { cell(k, lane(y, 3), palette.yellow, letter: if k == 11 { "F" } else { "" }) }

  for i in range(4) {
    rect(
      (sx(4), lane(y, i)),
      (sx(6) + cw, lane(y, i) + ch),
      fill: palette.surface1,
      stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"),
    )
  }
  content((sx(4) + 1.4, lane(y, 0) + ch / 2), text(size: 14pt, fill: palette.subtext0, "stall"))

  // ---------- row 3: chunked prefill ----------
  let y = -9.6
  content((0.1, y - 0.28), anchor: "west", text(size: 15pt, fill: palette.text, "Chunked prefill"))
  content((0.1, y - 0.78), anchor: "west", text(size: 14pt, fill: palette.subtext0, "sliced, mixed in"))
  rect((sx(0), y - 1.75), (17.9, y - 1.12), fill: palette.surface0, stroke: (paint: palette.overlay0, thickness: 1pt, dash: "dashed"))
  for (j, k) in (2, 4, 6, 8).enumerate() {
    rect((sx(k), y - 1.72), (sx(k) + cw, y - 1.15), fill: palette.peach.transparentize(70%), stroke: (paint: palette.peach, thickness: 1.2pt))
    content((sx(k) + cw / 2, y - 1.435), text(size: 14pt, fill: palette.text, "P" + str(j + 1)))
  }
  content((sx(9) + 0.1, y - 1.435), anchor: "west", text(size: 14pt, fill: palette.text, "chunks of 512, budget 2048"))

  for (i, col, letter) in ((0, palette.blue, "A"), (1, palette.green, "B"), (2, palette.mauve, "C"), (3, palette.peach, "D")) {
    for k in range(14) {
      cell(k, lane(y, i), col, letter: if k == 0 { letter } else { "" })
    }
  }

  content((sx(0), y - 4.95), anchor: "west", text(size: 14pt, fill: palette.subtext0, "every round runs one decode per lane plus one chunk: interval stays even"))

  line((sx(0), y - 5.65), (17.9, y - 5.65), mark: (end: ">"), stroke: (paint: palette.subtext0, thickness: 1.2pt))
  for k in (0, 4, 8, 12) {
    line((sx(k), y - 5.95), (sx(k), y - 5.55), stroke: (paint: palette.subtext0, thickness: 1pt))
    content((sx(k), y - 5.95), anchor: "north", text(size: 14pt, fill: palette.subtext0, str(k)))
  }
  content((18.0, y - 5.65), anchor: "west", text(size: 14pt, fill: palette.subtext0, "time"))
})