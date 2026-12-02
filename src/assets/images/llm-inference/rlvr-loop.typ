#import "common.typ": *

#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: a program verdict has replaced the human grader, so the
// reward scales on its own — but only for tasks a program can decide. The ring
// closes without a person in it; the gray card outside cannot get in.
#context cetz.canvas({
  import cetz.draw: *
  set-style(stroke: (
    paint: p.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  // Size every block from the wider of its two labels, so zh and en lay out
  // the same and neither overflows.
  let w2(zh, en, size: 16pt) = calc.max(tw(zh, size: size), tw(en, size: size))
  let wire = (paint: p.overlay1, thickness: 1.4pt, cap: "round", join: "round")
  let box(cx, cy, w, h, body, col) = {
    rect(
      (cx - w / 2, cy - h / 2),
      (cx + w / 2, cy + h / 2),
      radius: 0.14cm,
      fill: col.transparentize(88%),
      stroke: 1.8pt + col,
    )
    content((cx, cy), t(body, size: 16pt))
  }

  let pw = calc.max(w2("策略", "Policy") + 0.9, 2.6)
  let sw = calc.max(w2("采样", "Sample") + 0.9, 2.6)
  let vw = calc.max(w2("验证器", "Verifier") + 0.9, 2.8)
  let uw = calc.max(w2("更新", "Update") + 0.9, 2.6)

  let px = 2.3
  let sx = 7.6
  let vx = 11.8
  let sy = 3.7
  let uy = -3.7

  box(px, 0, pw, 2.2, tr[策略][Policy], p.blue)
  box(sx, sy, sw, 2.2, tr[采样][Sample], p.peach)
  box(vx, 0, vw, 2.4, tr[验证器][Verifier], p.green)
  box(sx, uy, uw, 2.2, tr[更新][Update], p.blue)

  // ---- the ring, clockwise, no crossings
  line((px, 1.1), (px, sy), (sx - sw / 2 - 0.07, sy), stroke: wire, mark: (
    end: "stealth",
  ))
  line(
    (sx + sw / 2 + 0.05, sy),
    (vx, sy),
    (vx, 1.2 + 0.07),
    stroke: wire,
    mark: (end: "stealth"),
  )
  line((vx, -1.2), (vx, -2.05), stroke: wire)

  // ---- the reward sits on the wire, a small stage, not a big box
  let rw = calc.max(w2("奖励", "Reward", size: 14pt) + 0.5, 1.5)
  rect(
    (vx - rw / 2, -2.95),
    (vx + rw / 2, -2.05),
    radius: 0.35cm,
    fill: p.mauve.transparentize(86%),
    stroke: 1.4pt + p.mauve,
  )
  content((vx, -2.5), t(tr[奖励][Reward], size: 14pt))

  line((vx, -2.95), (vx, uy), (sx + uw / 2 + 0.07, uy), stroke: wire, mark: (
    end: "stealth",
  ))
  line(
    (sx - uw / 2 - 0.05, uy),
    (px, uy),
    (px, -1.1 - 0.07),
    stroke: wire,
    mark: (end: "stealth"),
  )

  // ---- the human grader is not part of the loop
  let hx = 7.1
  let hw = w2("人类评分", "Human", size: 15pt) + 1.3
  rect(
    (hx - hw / 2, -0.75),
    (hx + hw / 2, 0.75),
    radius: 0.12cm,
    fill: p.overlay0.transparentize(94%),
    stroke: (paint: p.overlay0, thickness: 1pt, dash: "dashed"),
  )
  content((hx - 0.45, 0), t(tr[人类评分][Human], size: 15pt, fill: p.subtext0))
  let xx = hx + 1.3
  line((xx - 0.15, -0.15), (xx + 0.15, 0.15), stroke: 2.4pt + p.red)
  line((xx - 0.15, 0.15), (xx + 0.15, -0.15), stroke: 2.4pt + p.red)

  // ---- tasks a program cannot decide stay outside
  let cw = w2("不可判定", "Unverifiable", size: 13pt) + 0.7
  let cy = -0.1
  rect(
    (15.6, cy - 0.7),
    (15.6 + cw, cy + 0.7),
    radius: 0.12cm,
    fill: p.overlay0.transparentize(95%),
    stroke: (paint: p.overlay0, thickness: 1.1pt, dash: "dashed"),
  )
  content(
    (15.6 + cw / 2, cy),
    t(tr[不可判定][Unverifiable], size: 13pt, fill: p.subtext0),
  )
  line(
    (15.54, cy),
    (vx + vw / 2 + 0.07, cy),
    stroke: (paint: p.overlay0, thickness: 1.1pt, dash: "dashed"),
    mark: (end: "stealth"),
  )
  let mx = 15.05
  line((mx - 0.17, cy - 0.17), (mx + 0.17, cy + 0.17), stroke: 2.4pt + p.red)
  line((mx - 0.17, cy + 0.17), (mx + 0.17, cy - 0.17), stroke: 2.4pt + p.red)
})
