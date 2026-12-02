#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: a person's choice between two answers becomes two numbers
// on one axis. Only their gap is the training signal; neither absolute score
// means anything on its own.
#context cetz.canvas({
  import cetz.draw: *
  let ink = p.overlay1
  let axis-ink = p.overlay0
  let wire = (paint: ink, thickness: 1.15pt, cap: "round", join: "round")
  let arrow(a, b, paint: ink, width: 1.5pt) = line(
    a,
    b,
    stroke: width + paint,
    mark: (end: "stealth", fill: paint),
  )
  let card(x0, y0, x1, y1, body, tint, size: fs.label) = {
    rect(
      (x0, y0),
      (x1, y1),
      radius: 0.16cm,
      fill: tint.transparentize(89%),
      stroke: 1.3pt + tint,
    )
    content(
      ((x0 + x1) / 2, (y0 + y1) / 2),
      fit-label(body, (x1 - x0) * 1cm, size: size, padding: 14pt),
    )
  }

  // ---- one prompt, two candidate answers
  card(0.5, 3.6, 3.5, 5.8, tr[提示][Prompt], p.peach)
  card(4.3, 6.2, 7.5, 8.4, tr[回答 A][Answer A], p.peach)
  card(4.3, 1.0, 7.5, 3.2, tr[回答 B][Answer B], p.peach)

  line((3.5, 4.7), (3.9, 4.7), stroke: wire)
  line((3.9, 2.1), (3.9, 7.3), stroke: wire)
  arrow((3.9, 7.3), (4.3, 7.3))
  arrow((3.9, 2.1), (4.3, 2.1))

  // ---- the human's choice: a check inside A, labelled above it
  circle((7.12, 7.98), radius: 0.24, fill: p.green, stroke: none)
  line(
    (7.0, 7.98),
    (7.09, 7.89),
    (7.24, 8.08),
    stroke: 1.8pt + p.base,
    cap: "round",
    join: "round",
  )
  content(
    (5.9, 8.55),
    t(tr[人选][Human pick], size: fs.note, fill: p.green),
    anchor: "south",
  )

  // ---- both answers go through the same reward model
  arrow((7.5, 7.3), (8.3, 5.4))
  arrow((7.5, 2.1), (8.3, 4.0))
  card(8.3, 3.5, 11.4, 5.9, tr[奖励模型][Reward \ model], p.mauve)

  // ---- one score axis: two comparable numbers, no absolute scale
  line((13.2, 0.8), (13.2, 8.55), stroke: 1.2pt + axis-ink, mark: (
    end: "stealth",
    fill: axis-ink,
  ))
  arrow((11.4, 5.4), (13.2, 7.3), paint: p.mauve, width: 1.3pt)
  arrow((11.4, 4.0), (13.2, 2.1), paint: p.mauve, width: 1.3pt)
  for (y, name) in ((7.3, tr[A][A]), (2.1, tr[B][B])) {
    circle((13.2, y), radius: 0.12, fill: p.mauve, stroke: none)
    content((13.4, y), t(name, size: fs.label, fill: p.mauve), anchor: "west")
  }
  content(
    (13.2, 8.7),
    t(tr[分数][Score], size: fs.note, fill: p.subtext0),
    anchor: "south",
  )

  // ---- the signal is the gap, not either score
  line((14.05, 2.1), (14.05, 7.3), stroke: 1pt + p.mauve)
  line((13.9, 2.1), (14.05, 2.1), stroke: 1pt + p.mauve)
  line((13.9, 7.3), (14.05, 7.3), stroke: 1pt + p.mauve)
  content(
    (14.22, 4.7),
    t(tr[差值][Gap], size: fs.note, fill: p.mauve),
    anchor: "west",
  )
})
