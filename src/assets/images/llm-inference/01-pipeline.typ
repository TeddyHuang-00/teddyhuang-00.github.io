#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.4pt))

  let node(x, y, w, h, label, kind: "compute", col: palette.blue) = {
    rect(
      (x, y - h / 2),
      (x + w, y + h / 2),
      radius: if kind == "data" { 0.42cm } else { 0cm },
      fill: col.transparentize(88%),
      stroke: (paint: col, thickness: 1.4pt),
    )
    content((x + w / 2, y), text(size: 15pt, fill: palette.text, label))
  }
  let arrow(a, b) = line(a, b, mark: (end: "stealth"), stroke: (paint: palette.text, thickness: 1.4pt))

  content(
    (0.2, 3.05),
    anchor: "west",
    text(size: 15pt, fill: palette.text)[One request, two phases: prefill then decode.],
  )

  // row 1
  node(0.2, 0, 3.0, 1.5, [prompt], kind: "data", col: palette.mauve)
  node(4.0, 0, 3.4, 1.5, [tokenizer])
  node(8.2, 0, 3.0, 1.5, [token IDs], kind: "data", col: palette.mauve)
  node(12.0, 0, 3.2, 1.5, [embedding])
  node(16.0, 0, 3.6, 1.9, [prefill\ all tokens, 1 step])

  arrow((3.2, 0), (3.95, 0))
  arrow((7.4, 0), (8.15, 0))
  arrow((11.2, 0), (11.95, 0))
  arrow((15.2, 0), (15.95, 0))

  // prefill -> decode
  arrow((17.8, -0.95), (17.8, -2.9))

  // row 2 (right to left)
  node(15.6, -3.9, 4.0, 1.9, [decode loop\ 1 token / step\ KV read/write])
  node(11.0, -3.9, 3.8, 1.5, [detokenizer])
  node(6.6, -3.9, 3.6, 1.5, [streamed text], kind: "data", col: palette.mauve)

  arrow((15.6, -3.9), (14.85, -3.9))
  arrow((11.0, -3.9), (10.25, -3.9))

  // repeat marker on the decode loop
  bezier(
    (19.6, -4.55),
    (20.9, -3.9),
    (20.9, -3.9),
    (19.6, -3.25),
    mark: (end: "stealth"),
    stroke: (paint: palette.yellow, thickness: 1.4pt),
  )

  // TTFT bracket
  line((0.2, 1.6), (19.6, 1.6), stroke: (paint: palette.green, thickness: 1.4pt))
  line((0.2, 1.6), (0.2, 1.25), stroke: (paint: palette.green, thickness: 1.4pt))
  line((19.6, 1.6), (19.6, 1.25), stroke: (paint: palette.green, thickness: 1.4pt))
  content(
    (9.9, 1.8),
    anchor: "south",
    text(size: 14pt, fill: palette.green)[TTFT: queue + network + prefill, up to the first token],
  )

  // TPOT bracket
  line((15.6, -5.35), (19.6, -5.35), stroke: (paint: palette.peach, thickness: 1.4pt))
  line((15.6, -5.35), (15.6, -5.0), stroke: (paint: palette.peach, thickness: 1.4pt))
  line((19.6, -5.35), (19.6, -5.0), stroke: (paint: palette.peach, thickness: 1.4pt))
  content(
    (17.6, -5.55),
    anchor: "north",
    text(size: 14pt, fill: palette.peach)[TPOT: gap between tokens],
  )

  // legend
  rect((0.2, -4.3), (0.75, -3.9), stroke: (paint: palette.text, thickness: 1.2pt))
  content((0.95, -4.1), anchor: "west", text(size: 14pt)[compute])
  rect((0.2, -5.35), (0.75, -4.95), radius: 0.12, stroke: (paint: palette.text, thickness: 1.2pt))
  content((0.95, -5.15), anchor: "west", text(size: 14pt)[data])
})
