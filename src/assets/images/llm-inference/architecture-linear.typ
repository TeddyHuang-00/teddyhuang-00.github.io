#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let n = 3
  let ink = (p.blue, p.teal, p.peach)
  let arrow(a, b) = line(a, b, stroke: 1.25pt + p.overlay1, mark: (
    end: "stealth",
  ))
  let matrix(x, y, fills) = {
    for row in range(n) {
      for col in range(n) {
        let k = row * n + col
        let value = fills.at(k, default: p.overlay0.transparentize(95%))
        let (a, b) = (x + col * 0.75, y - row * 0.75)
        rect(
          (a, b),
          (a + 0.75, b - 0.75),
          fill: value,
          stroke: 0.55pt + p.overlay0,
        )
      }
    }
  }
  for i in range(3) {
    let x = 0.20 + 3.65 * i
    let fill = ink.at(i)
    content((x + 1.125, 4.37), t(
      [$k_(#(i + 1)) v_(#(i + 1))^top$],
      size: fs.label,
    ))
    let update = range(9).map(j => if j == i * 3 + i
      or j == i * 3 + calc.rem(i + 1, 3) {
      fill.transparentize(50%)
    } else {
      p.overlay0.transparentize(95%)
    })
    matrix(x, 3.94, update)
    arrow((x + 1.125, 1.58), (x + 1.125, 0.96))
    let state = range(9).map(j => if calc.floor(j / 3) <= i
      and (
        calc.rem(j, 3) == calc.floor(j / 3)
          or calc.rem(j, 3) == calc.rem(calc.floor(j / 3) + 1, 3)
      ) {
      ink.at(calc.floor(j / 3)).transparentize(50%)
    } else {
      p.overlay0.transparentize(95%)
    })
    matrix(x, 0.81, state)
    content((x + 1.125, -1.91), t([$S_(#(i + 1))$], size: fs.label))
    if i < 2 {
      arrow((x + 2.32, -0.31), (x + 3.52, -0.31))
    }
  }
  arrow((9.84, -0.31), (10.62, -0.31))
  content((10.72, -0.31), t([$q_3^top S_3$], size: fs.label), anchor: "west")
  content((5.05, -2.80), t([$S_t = S_(t-1) + k_t v_t^top$], size: fs.label))
})
