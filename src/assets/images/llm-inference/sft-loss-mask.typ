#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One chat sample, token by token. The prompt (system + user) is still read by
// the model, but its label band is hatched out; only the assistant segment has
// an active loss band. The two brackets name the two halves of the sample.
#context cetz.canvas({
  import cetz.draw: *
  let roles = (
    (tr[系统][System], 2),
    (tr[用户][User], 4),
    (tr[助手][Assistant], 5),
  )
  let cw = 1.15
  let cg = 0.06
  let sg = 0.36
  let ch = 1.25
  let top = 4.55
  let bot = top - ch
  let band-top = 3.10
  let band-bot = 2.35
  let tag-top = 5.45
  let tag-bot = 4.72

  let spans = ()
  let x = 0
  for (name, n) in roles {
    let w = n * cw + (n - 1) * cg
    spans.push((x, x + w, name, n))
    x += w + sg
  }

  // role tags, one above each segment
  for (a, b, name, n) in spans {
    let w = calc.max(b - a, tw(name, size: fs.label) + 0.5)
    let cx = (a + b) / 2
    rect(
      (cx - w / 2, tag-bot),
      (cx + w / 2, tag-top),
      radius: 0.12cm,
      fill: p.surface0,
      stroke: 0.8pt + p.overlay0,
    )
    content(
      (cx, (tag-bot + tag-top) / 2),
      fit-label(name, w * 1cm, size: fs.label, padding: 8pt),
    )
  }

  // token strip: the same treatment on both halves; only the label bands differ
  for (a, b, name, n) in spans {
    for i in range(n) {
      let x0 = a + i * (cw + cg)
      rect(
        (x0, bot),
        (x0 + cw, top),
        radius: 0.1cm,
        fill: p.surface0,
        stroke: 0.8pt + p.overlay1,
      )
      let barw = (0.40, 0.56, 0.48).at(calc.rem(i + n, 3))
      line(
        (x0 + cw / 2 - barw / 2, (bot + top) / 2),
        (x0 + cw / 2 + barw / 2, (bot + top) / 2),
        stroke: (paint: p.overlay0, thickness: 3pt, cap: "round"),
      )
    }
  }

  // prompt label band: masked, drawn as a hatch so the tokens stay visible
  let (pa, pb) = (spans.at(0).at(0) - 0.02, spans.at(1).at(1) + 0.02)
  let pw = pb - pa
  let bh = band-top - band-bot
  rect(
    (pa, band-bot),
    (pb, band-top),
    radius: 0.08cm,
    fill: p.overlay0.transparentize(84%),
    stroke: 0.9pt + p.overlay0,
  )
  let step = 0.18
  let o = -bh
  while o < pw {
    let xa = calc.max(0, o)
    let xb = calc.min(pw, o + bh)
    if xb > xa {
      line(
        (pa + xa, band-bot + (xa - o)),
        (pa + xb, band-bot + (xb - o)),
        stroke: (paint: p.overlay0.transparentize(35%), thickness: 0.5pt),
      )
    }
    o += step
  }
  let mid = (band-bot + band-top) / 2
  let mask-lab = tr[掩码][Masked]
  let mlw = tw(mask-lab, size: fs.note) + 0.45
  rect(
    ((pa + pb) / 2 - mlw / 2, mid - 0.24),
    ((pa + pb) / 2 + mlw / 2, mid + 0.24),
    radius: 0.06cm,
    fill: p.base,
    stroke: none,
  )
  content(
    ((pa + pb) / 2, mid),
    fit-label(mask-lab, mlw * 1cm, size: fs.note, padding: 6pt),
  )

  // response label band: the only place the loss is computed
  let (ra, rb) = (spans.at(2).at(0) - 0.02, spans.at(2).at(1) + 0.02)
  rect(
    (ra, band-bot),
    (rb, band-top),
    radius: 0.08cm,
    fill: p.green.transparentize(72%),
    stroke: 1.1pt + p.green,
  )
  content(
    ((ra + rb) / 2, mid),
    fit-label(
      tr[计入损失][Loss here],
      (rb - ra) * 1cm,
      size: fs.note,
      padding: 10pt,
    ),
  )

  // name the two halves below the bands
  let bracket(a, b, label) = {
    let y = 1.92
    line(
      (a, y + 0.18),
      (a, y),
      (b, y),
      (b, y + 0.18),
      stroke: (paint: p.overlay1, thickness: 1.1pt, join: "round"),
    )
    content(
      ((a + b) / 2, y - 0.34),
      fit-label(
        label,
        (b - a) * 1cm,
        size: fs.note,
        padding: 8pt,
        fill: p.subtext0,
      ),
    )
  }
  bracket(pa, pb, tr[提示][Prompt])
  bracket(ra, rb, tr[回答][Response])
})
