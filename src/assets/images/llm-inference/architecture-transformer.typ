#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let wire = (paint: p.overlay1, thickness: 1.2pt, cap: "round", join: "round")
  let flow(a, b) = line(a, b, stroke: wire, mark: (end: "stealth"))
  let x = 3.35
  let module(y, name, color) = {
    rect(
      (x - 2.24, y - 0.36),
      (x + 2.24, y + 0.36),
      radius: 0.14cm,
      fill: color.transparentize(87%),
      stroke: 1.2pt + color,
    )
    let size = fs.label * calc.min(1, 4.05 / tw(name, size: fs.label))
    content((x, y), t(name, size: size))
  }
  let token(y, body) = {
    for (i, word) in body.enumerate() {
      let a = x + (i - (body.len() - 1) / 2) * 1.78
      rect(
        (a - 0.82, y - 0.35),
        (a + 0.82, y + 0.35),
        radius: 0.1cm,
        fill: p.green.transparentize(84%),
        stroke: 1pt + p.green,
      )
      content((a, y), fit-label(word, 1.64cm, size: fs.label, padding: 5pt))
    }
  }
  let sublayer(y, title, color) = {
    let split = y + 2.0
    let sum = y - 1.0
    let r = 0.22
    line((x, split), (x, y + 1.51), stroke: wire)
    module(y + 1.15, tr[归一化][Normalize], p.mauve)
    flow((x, y + 0.79), (x, y + 0.36))
    module(y, title, color)
    line((x, y - 0.36), (x, sum + r), stroke: wire)
    line((x, split), (0.62, split), (0.62, sum), (x - r, sum), stroke: wire)
    circle((x, split), radius: 0.053, fill: p.overlay1, stroke: none)
    circle((x, sum), radius: r, stroke: 1.2pt + p.overlay1)
    line((x - 0.088, sum), (x + 0.088, sum), stroke: wire)
    line((x, sum - 0.088), (x, sum + 0.088), stroke: wire)
  }
  token(5.56, (tr[提前][early], tr[退租][exit], tr[费用][fee]))
  flow((x, 5.21), (x, 4.84))
  module(4.48, tr[词元嵌入][Embeddings], p.green)
  line((x, 4.12), (x, 2.2), stroke: wire)

  rect((0.19, 3.31), (11.15, -4.8), radius: 0.19cm, stroke: (
    paint: p.overlay0,
    thickness: 1pt,
    dash: "dashed",
  ))
  content(
    (0.55, 2.96),
    t(tr[解码层][Layer], size: fs.label),
    anchor: "west",
  )
  content((10.85, 2.96), t([$times L$], size: fs.label), anchor: "east")
  sublayer(0.2, tr[因果自注意力][Causal attention], p.blue)
  line((x, -1.02), (x, -1.3), stroke: wire)
  sublayer(-3.3, tr[前馈网络][Feed-forward], p.peach)

  line((5.61, 0.2), (6.48, 0.2), stroke: 1pt + p.blue)
  for (i, symbol) in ([$Q$], [$K$], [$V$]).enumerate() {
    content((7 + i * 0.56, 1.04), t(symbol, size: fs.label, fill: p.blue))
  }
  for row in range(3) {
    for col in range(3) {
      let (a, b) = (6.72 + col * 0.68, 0.54 - row * 0.40)
      rect(
        (a, b - 0.31),
        (a + 0.56, b),
        radius: 0.045cm,
        fill: if col <= row { p.blue.transparentize(68%) } else { none },
        stroke: 0.65pt + if col <= row { p.blue } else { p.overlay0 },
      )
    }
  }
  content((8.89, 0.2), t[RoPE], anchor: "west")

  line((5.61, -3.3), (6.48, -3.3), stroke: 1pt + p.peach)
  for (xx, yy) in ((7.0, -3.0), (7.0, -3.6), (9.8, -3.0), (9.8, -3.6)) {
    for zz in (-2.53, -3.03, -3.55, -4.02) {
      line((xx, yy), (8.39, zz), stroke: 0.65pt + p.peach.transparentize(40%))
    }
    circle((xx, yy), radius: 0.105, fill: p.peach, stroke: none)
  }
  for yy in (-2.53, -3.03, -3.55, -4.02) {
    circle((8.39, yy), radius: 0.12, fill: p.peach, stroke: none)
  }
  content((8.39, -4.42), t[FFN])

  line((x, -4.52), (x, -5.05), stroke: wire)
  module(-5.41, tr[归一化][Normalize], p.mauve)
  flow((x, -5.77), (x, -6.16))
  module(-6.52, tr[词表打分][Vocab scores], p.green)
  flow((x, -6.88), (x, -7.27))
  token(-7.64, (tr[为][is],))
  content(
    (5.1, -7.64),
    t(tr[下一词元][Next token], size: fs.label),
    anchor: "west",
  )
})
