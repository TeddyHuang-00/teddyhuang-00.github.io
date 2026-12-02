#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// One phrase, "the runners loved it", cut three ways, aligned on its letters
// so every cell spans exactly the letters it covers. By word it is short, but
// a word missing from the vocabulary becomes "unknown" and its meaning is
// lost. By letter nothing is ever unknown, but the sequence is long. Subwords
// sit in between. The cuts are illustrative, not a real tokenizer's output.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let csz = fs.label
  let lsz = fs.label
  let ch = 0.85
  let row = 1.4
  let lw = 0.62 // one letter
  let lg = 0.08 // between letters of a word
  let wg = 0.4 // between words

  let words = ("the", "runners", "loved", "it")
  // x of every letter, words separated by a wider gap
  let lx = ()
  let x = 0
  for w in words {
    for _ in w.clusters() {
      lx.push(x)
      x += lw + lg
    }
    x += wg - lg
  }
  // a cell covering letters a..b (inclusive)
  let span(a, b) = (lx.at(a), lx.at(b) + lw)

  // cuts as letter ranges; "unk" marks a word the vocabulary lacks
  let unk = tr[未知][unknown]
  let rows = (
    (
      tr[按词][By word],
      (
        (0, 2, [the], none),
        (3, 9, unk, "unk"),
        (10, 14, [loved], none),
        (15, 16, [it], none),
      ),
    ),
    (
      tr[按字母][By letter],
      words.join().clusters().enumerate().map(((i, c)) => (i, i, [#c], none)),
    ),
    (
      tr[子词][Subword],
      (
        (0, 2, [the], none),
        (3, 5, [run], none),
        (6, 9, [ners], none),
        (10, 14, [loved], none),
        (15, 16, [it], none),
      ),
    ),
  )
  let x0 = calc.max(..rows.map(((n, _)) => tw(n, size: lsz))) + 0.6
  let right = x0 + lx.last() + lw

  for (r, (name, cuts)) in rows.enumerate() {
    let y = -r * row
    content((0, y), anchor: "west", t(name, size: lsz, fill: palette.subtext0))
    for (a, b, tok, kind) in cuts {
      let (s, e) = span(a, b)
      let bad = kind == "unk"
      let col = if bad { palette.red } else { palette.peach }
      rect(
        (x0 + s, y - ch / 2),
        (x0 + e, y + ch / 2),
        radius: 0.1cm,
        fill: col.transparentize(if bad { 75% } else { 84% }),
        stroke: (
          paint: col,
          thickness: if bad { 2pt } else { 1.5pt },
          dash: if bad { "dashed" } else { none },
        ),
      )
      content((x0 + (s + e) / 2, y), t(
        tok,
        size: if bad { fs.label } else { csz },
        fill: if bad { palette.red } else { auto },
      ))
    }
    // how many tokens this cut takes, in one column on the right
    content((right + 0.5, y), anchor: "west", t(
      tr[#cuts.len() 个][#cuts.len() tokens],
      size: fs.note,
      fill: palette.blue,
    ))
  }
})
