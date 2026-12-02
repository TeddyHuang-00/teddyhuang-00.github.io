#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// Pretraining has one task: predict the next token. The four peach stages only
// clean the text; they do not add labels. The blue box shows the one question,
// and the loop under it is the only thing that changes the weights.
#context cetz.canvas({
  import cetz.draw: *
  let wire = (paint: p.overlay1, thickness: 1.4pt, cap: "round", join: "round")
  let flow(a, b) = line(a, b, stroke: wire, mark: (end: "stealth"))
  let label-size = fs.label

  let stages = (
    (tr[原始网页][Raw web], "raw"),
    (tr[去重][Dedupe], "dedupe"),
    (tr[过滤][Filter], "filter"),
    (tr[词元流][Tokens], "token"),
  )
  let bw = 3.05
  let gap = 0.5
  let bh = 2.4
  let top = 9.4
  let bot = top - bh
  let x0 = 0.4

  let icon(kind, cx, cy) = {
    if kind == "raw" {
      rect(
        (cx - 0.36, cy - 0.44),
        (cx + 0.36, cy + 0.44),
        radius: 0.04cm,
        fill: p.peach.transparentize(92%),
        stroke: 0.9pt + p.peach,
      )
      for k in range(3) {
        line(
          (cx - 0.22, cy + 0.2 - k * 0.18),
          (cx + 0.22, cy + 0.2 - k * 0.18),
          stroke: 0.7pt + p.peach.transparentize(35%),
        )
      }
      for (dx, dy) in ((-0.48, 0.22), (0.47, -0.26), (0.49, 0.3)) {
        circle(
          (cx + dx, cy + dy),
          radius: 0.032,
          fill: p.overlay0,
          stroke: none,
        )
      }
    } else if kind == "dedupe" {
      rect(
        (cx - 0.46, cy - 0.36),
        (cx + 0.06, cy + 0.4),
        radius: 0.04cm,
        fill: none,
        stroke: (
          paint: p.peach.transparentize(35%),
          thickness: 0.8pt,
          dash: "dashed",
        ),
      )
      rect(
        (cx - 0.08, cy - 0.44),
        (cx + 0.46, cy + 0.32),
        radius: 0.04cm,
        fill: p.peach.transparentize(88%),
        stroke: 0.9pt + p.peach,
      )
      line(
        (cx - 0.36, cy + 0.28),
        (cx - 0.22, cy + 0.42),
        stroke: 0.9pt + p.overlay0,
      )
      line(
        (cx - 0.22, cy + 0.28),
        (cx - 0.36, cy + 0.42),
        stroke: 0.9pt + p.overlay0,
      )
    } else if kind == "filter" {
      line(
        (cx - 0.5, cy + 0.4),
        (cx + 0.5, cy + 0.4),
        (cx + 0.12, cy - 0.06),
        (cx + 0.12, cy - 0.44),
        (cx - 0.12, cy - 0.44),
        (cx - 0.12, cy - 0.06),
        close: true,
        fill: p.peach.transparentize(90%),
        stroke: 0.9pt + p.peach,
      )
      for dx in (-0.26, 0, 0.26) {
        circle((cx + dx, cy + 0.54), radius: 0.04, fill: p.peach, stroke: none)
      }
      line((cx, cy - 0.52), (cx, cy - 0.62), stroke: 0.9pt + p.peach)
    } else if kind == "token" {
      for k in range(4) {
        let tx = cx - 0.45 + k * 0.28
        rect(
          (tx, cy - 0.3),
          (tx + 0.22, cy + 0.1),
          radius: 0.04cm,
          fill: p.peach.transparentize(78%),
          stroke: 0.8pt + p.peach,
        )
      }
    }
  }

  for (i, (name, kind)) in stages.enumerate() {
    let bx = x0 + i * (bw + gap)
    rect(
      (bx, bot),
      (bx + bw, top),
      radius: 0.16cm,
      fill: p.peach.transparentize(90%),
      stroke: 1.5pt + p.peach,
    )
    icon(kind, bx + bw / 2, bot + 1.5)
    content(
      (bx + bw / 2, bot + 0.5),
      fit-label(name, (bw - 0.3) * 1cm, size: label-size, padding: 4pt),
    )
    if i < stages.len() - 1 {
      flow((bx + bw + 0.04, bot + bh / 2), (bx + bw + gap - 0.04, bot + bh / 2))
    }
  }

  let token-cx = x0 + 3 * (bw + gap) + bw / 2
  let mx0 = 2.8
  let mx1 = 11.4
  let my0 = 3.0
  let my1 = 6.3
  let mcx = (mx0 + mx1) / 2

  // token stream -> model
  line(
    (token-cx, bot),
    (token-cx, 6.65),
    (mcx, 6.65),
    (mcx, my1),
    stroke: wire,
    mark: (end: "stealth"),
  )

  rect(
    (mx0, my0),
    (mx1, my1),
    radius: 0.2cm,
    fill: p.blue.transparentize(91%),
    stroke: 1.8pt + p.blue,
  )

  // one input row, then the one predicted slot
  let row-w = 3.38
  let rx = mcx - row-w / 2
  let ry0 = 5.05
  let ry1 = 5.8
  for k in range(4) {
    let cx0 = rx + k * 0.62
    rect(
      (cx0, ry0),
      (cx0 + 0.55, ry1),
      radius: 0.07cm,
      fill: p.peach.transparentize(82%),
      stroke: 0.9pt + p.peach,
    )
    line(
      (cx0 + 0.14, (ry0 + ry1) / 2),
      (cx0 + 0.41, (ry0 + ry1) / 2),
      stroke: (paint: p.peach, thickness: 2.4pt, cap: "round"),
    )
  }
  let ax0 = rx + 4 * 0.62 + 0.42
  line(
    (ax0, (ry0 + ry1) / 2),
    (ax0 + 0.32, (ry0 + ry1) / 2),
    stroke: (paint: p.blue, thickness: 1.4pt),
    mark: (end: "stealth"),
  )
  let px0 = ax0 + 0.38
  rect(
    (px0, ry0),
    (px0 + 0.55, ry1),
    radius: 0.07cm,
    fill: p.blue.transparentize(55%),
    stroke: 1.1pt + p.blue,
  )
  content((px0 + 0.275, (ry0 + ry1) / 2), t([?], size: fs.label, fill: p.blue))

  // the question, stated once
  content(
    (mcx, 4.5),
    fit-label(
      tr[猜下一词][Predict next token],
      (mx1 - mx0 - 0.6) * 1cm,
      size: fs.label,
      padding: 12pt,
    ),
  )

  // no label tags are attached to this text
  let tag-x = mcx - 2.05
  let tag-y = 3.65
  line(
    (tag-x - 0.34, tag-y),
    (tag-x - 0.12, tag-y + 0.27),
    (tag-x + 0.34, tag-y + 0.27),
    (tag-x + 0.34, tag-y - 0.27),
    (tag-x - 0.12, tag-y - 0.27),
    close: true,
    fill: none,
    stroke: 0.8pt + p.overlay0,
  )
  circle((tag-x - 0.15, tag-y), radius: 0.035, fill: p.overlay0, stroke: none)
  line(
    (tag-x - 0.01, tag-y - 0.16),
    (tag-x + 0.22, tag-y + 0.16),
    stroke: 0.9pt + p.overlay0,
  )
  line(
    (tag-x - 0.01, tag-y + 0.16),
    (tag-x + 0.22, tag-y - 0.16),
    stroke: 0.9pt + p.overlay0,
  )
  let nl = tr[无标签][No labels]
  let nlw = tw(nl, size: fs.note) + 0.5
  rect(
    (tag-x + 0.48, tag-y - 0.26),
    (tag-x + 0.48 + nlw, tag-y + 0.26),
    radius: 0.08cm,
    fill: p.blue.transparentize(88%),
    stroke: 0.8pt + p.blue,
  )
  content(
    (tag-x + 0.48 + nlw / 2, tag-y),
    fit-label(nl, nlw * 1cm, size: fs.note, padding: 6pt, fill: p.blue),
  )

  // weights panel
  let wx0 = 4.6
  let wx1 = 9.4
  let wy0 = 0.5
  let wy1 = 2.6
  rect(
    (wx0, wy0),
    (wx1, wy1),
    radius: 0.14cm,
    fill: p.blue.transparentize(94%),
    stroke: (paint: p.overlay0, thickness: 1pt, dash: "dashed"),
  )
  content(
    ((wx0 + wx1) / 2, wy1 - 0.34),
    fit-label(
      tr[权重][Weights],
      (wx1 - wx0 - 0.4) * 1cm,
      size: fs.note,
      padding: 6pt,
    ),
  )
  for (i, w) in (0.8, 1.9, 1.2, 2.2, 1.5).enumerate() {
    let yy = wy1 - 0.72 - i * 0.27
    rect(
      (wx0 + 0.3, yy - 0.07),
      (wx0 + 0.3 + w, yy + 0.07),
      radius: 0.03cm,
      fill: p.blue.transparentize(40%),
      stroke: none,
    )
  }

  // the loop: prediction -> weights -> next pass
  let loop = (paint: p.blue, thickness: 1.9pt, cap: "round", join: "round")
  line(
    (px0 + 0.55, (ry0 + ry1) / 2),
    (13.2, (ry0 + ry1) / 2),
    (13.2, 1.5),
    (wx1, 1.5),
    stroke: loop,
    mark: (end: "stealth"),
  )
  line(
    (wx0, 1.5),
    (1.0, 1.5),
    (1.0, 4.55),
    (mx0, 4.55),
    stroke: loop,
    mark: (end: "stealth"),
  )

  let chip(label, cx, cy, fill) = {
    let w = tw(label, size: fs.note) + 0.5
    rect(
      (cx - w / 2, cy - 0.25),
      (cx + w / 2, cy + 0.25),
      radius: 0.08cm,
      fill: fill.transparentize(90%),
      stroke: 0.8pt + fill,
    )
    content(
      (cx, cy),
      fit-label(label, w * 1cm, size: fs.note, padding: 6pt, fill: fill),
    )
  }
  chip(tr[更新][Update], 11.3, 1.88, p.blue)
  chip(tr[重复][Repeat], 2.8, 1.88, p.subtext0)
})
