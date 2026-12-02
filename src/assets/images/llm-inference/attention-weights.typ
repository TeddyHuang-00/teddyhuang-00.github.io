#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// "Looking back": the current token scores every earlier token for relevance,
// then mixes their content by those scores. Arc thickness and the bars below
// are the scores. The numbers are illustrative.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let toks = if lang == "zh" {
    (
      ([他], 3),
      ([把], 2),
      ([钥匙], 45),
      ([放在], 6),
      ([桌上], 25),
      ([，], 1),
      ([转身], 5),
      ([去], 4),
      ([拿], 9),
    )
  } else {
    (
      ([she], 3),
      ([put], 4),
      ([the], 1),
      ([keys], 45),
      ([on], 2),
      ([the], 1),
      ([table], 22),
      ([and], 2),
      ([turned], 4),
      ([to], 2),
      ([pick], 6),
      ([them], 8),
    )
  }
  let n = toks.len()
  let csz = fs.label
  let ch = 0.9
  let gap = 0.12
  let widths = toks.map(((k, _)) => calc.max(0.8, tw(k, size: csz) + 0.3))
  let xs = lay-out-row(widths, gap: gap)
  let mids = range(n).map(i => xs.at(i) + widths.at(i) / 2)
  let me = n - 1

  // arcs from the current token back to every token it can see (itself included)
  let tx = mids.at(me)
  for i in range(n - 1) {
    let (_, p) = toks.at(i)
    let x0 = mids.at(i)
    let h = 0.8 + (tx - x0) * 0.16
    bezier(
      (tx, ch / 2 + 0.08),
      (x0, ch / 2 + 0.08),
      (tx, ch / 2 + h),
      (x0, ch / 2 + h),
      stroke: (
        paint: palette.blue.transparentize(calc.max(0%, 85% - p * 2.5%)),
        thickness: 0.6pt + p * 0.16pt,
      ),
      mark: (end: "stealth", scale: 0.6),
    )
  }

  // the tokens
  for (i, (k, p)) in toks.enumerate() {
    let col = if i == me { palette.green } else { palette.peach }
    rect(
      (xs.at(i), -ch / 2),
      (xs.at(i) + widths.at(i), ch / 2),
      radius: 0.12cm,
      fill: col.transparentize(if i == me { 70% } else { 86% }),
      stroke: (paint: col, thickness: 1.6pt),
    )
    content((mids.at(i), 0), t(k, size: csz))
  }

  // score bars under each token
  let base = -ch / 2 - 0.35
  for (i, (k, p)) in toks.enumerate() {
    let bw = calc.min(widths.at(i) - 0.2, 0.7)
    let h = p * 0.045
    rect(
      (mids.at(i) - bw / 2, base - h),
      (mids.at(i) + bw / 2, base),
      fill: palette.blue.transparentize(40%),
      stroke: none,
    )
    content((mids.at(i), base - h - 0.12), anchor: "north", t(
      [#p%],
      size: fs.tick,
      fill: palette.subtext0,
    ))
  }
})
