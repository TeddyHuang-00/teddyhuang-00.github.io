#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let words = (
  tr[请付][Pay],
  tr[一个][one],
  tr[月的][month’s],
  tr[房租][rent],
)
#let mask = [▧]
#let wrong = tr[两个][two]
#let blocks(values, draft: (), revised: ()) = grid(
  columns: (59pt,) * 4, gutter: 4pt,
  ..values
    .enumerate()
    .map(((index, value)) => {
      let color = if value == mask {
        p.overlay0
      } else if index in revised {
        p.peach
      } else if index in draft {
        p.blue
      } else {
        p.green
      }
      box(
        width: 59pt,
        height: 29pt,
        radius: 3pt,
        stroke: 0.7pt + color,
        fill: color.transparentize(84%),
        align(center + horizon, fit-label(value, 59pt, size: fs.label)),
      )
    }),
)
#let row(label, marks) = (t(label, size: fs.note), marks)
#let panel(title, rows) = context block(
  below: 24pt,
  stack(
    dir: ttb,
    spacing: 4pt,
    t(title, size: fs.title),
    grid(
      columns: (
        measure(t(tr[填空与修订][Fill & edit], size: fs.note)).width + 2pt,
        auto,
      ), row-gutter: 5pt, column-gutter: 12pt, align: left + horizon,
      ..rows.flatten(),
    ),
  ),
)
#panel(
  tr[自回归][Autoregression],
  (
    row(tr[第 1 步][Step 1], blocks((words.at(0), mask, mask, mask))),
    row(tr[第 2 步][Step 2], blocks((
      words.at(0),
      words.at(1),
      mask,
      mask,
    ))),
    row(tr[续写][Continue], blocks(words)),
  ),
)
#panel(
  tr[推测解码][Speculative decoding],
  (
    row(tr[起草][Draft], blocks(
      (words.at(0), wrong, words.at(2), mask),
      draft: (0, 1, 2),
    )),
    row(tr[验证][Verify], blocks(
      (words.at(0), words.at(1), mask, mask),
      revised: (1,),
    )),
    row(tr[续写][Continue], blocks(words)),
  ),
)
#panel(
  tr[可编辑块扩散][Editable block diffusion],
  (
    row(tr[掩码][Mask], blocks((mask,) * 4)),
    row(tr[填空][Fill], blocks(
      (mask, wrong, mask, words.at(3)),
      draft: (1, 3),
    )),
    row(tr[填空与修订][Fill & edit], blocks(
      words,
      draft: (0, 2, 3),
      revised: (1,),
    )),
    row(tr[定稿][Finalize], blocks(words)),
  ),
)
