#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#let lab(body, size: fs.label, fill: p.text) = t(body, size: size, fill: fill)
#let tile(body, ink: p.overlay0, strength: 94%) = box(
  width: 59pt,
  height: 29pt,
  radius: 3pt,
  stroke: 0.6pt + ink.transparentize(45%),
  fill: ink.transparentize(strength),
  align(center + horizon, fit-label(body, 59pt, size: fs.label)),
)
#let tokens = (tr[提前][early], tr[退租][exit], tr[费用][fee], tr[为][is])
#let soft-row(title, values) = (lab(title, size: fs.note), ..values, [])
#let bar(label, width) = box(
  width: 59pt,
  height: 29pt,
  radius: 3pt,
  fill: p.peach.transparentize(94%),
  stroke: 0.6pt + p.peach.transparentize(45%),
  place(left + horizon, rect(
    width: width,
    height: 28pt,
    fill: p.peach.transparentize(70%),
    stroke: none,
    radius: 2pt,
  ))
    + align(center + horizon, lab(label)),
)
#align(center)[
  #grid(
    columns: (82pt,) + (59pt,) * 4,
    gutter: 4pt,
    align: center + horizon,
    fit-label(
      tr[查询 ╲ 键][Query ╲ Key],
      82pt,
      size: fs.note,
      fill: p.subtext0,
    ),
    ..tokens.map(label => lab(label)),
    ..range(1, 4)
      .map(i => (
        lab([$Q_#i$], fill: if i == 3 { p.peach } else { p.text }),
        ..range(1, 5).map(j => {
          if j > i {
            tile(lab([–], fill: p.overlay1))
          } else if i == 3 {
            tile([$K_#j$], ink: p.peach, strength: 78%)
          } else {
            tile([], ink: p.blue, strength: 82%)
          }
        }),
      ))
      .flatten(),
  )
  #v(11pt)
  #grid(
    columns: (82pt,) + (59pt,) * 4,
    gutter: 4pt,
    align: center + horizon,
    lab([$Q_3$], fill: p.peach), lab([$K_1$]), lab([$K_2$]), lab([$K_3$]), [],
    ..soft-row([$(Q_3 dot K_j) / sqrt(d_k)$], (
      tile[0],
      tile[ln 2],
      tile[0],
    )),
    ..soft-row([Softmax], (
      bar([25%], 14.75pt),
      bar([50%], 29.5pt),
      bar([25%], 14.75pt),
    )),
    ..soft-row(tr[值][Value], (
      tile[$V_1 = 2$],
      tile[$V_2 = 6$],
      tile[$V_3 = 2$],
    )),
  )
  #v(5pt)
  #lab([$1/4 times 2 + 1/2 times 6 + 1/4 times 2 = 4$], size: fs.label)
]
