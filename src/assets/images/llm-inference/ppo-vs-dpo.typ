#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One conclusion: the same preference data feeds two pipelines. PPO spends a
// reward model and an on-policy rollout; DPO goes straight to the policy. Both
// keep the frozen reference model and its beta.
#context cetz.canvas({
  import cetz.draw: *
  let ink = p.overlay1
  let mute = p.overlay0
  let wire = (paint: ink, thickness: 1.15pt, cap: "round", join: "round")
  let arrow(a, b, paint: ink, width: 1.5pt) = line(
    a,
    b,
    stroke: width + paint,
    mark: (end: "stealth", fill: paint),
  )
  let node(x0, y0, x1, y1, body, tint, size: 14pt) = {
    rect(
      (x0, y0),
      (x1, y1),
      radius: 0.15cm,
      fill: tint.transparentize(89%),
      stroke: 1.3pt + tint,
    )
    content(
      ((x0 + x1) / 2, (y0 + y1) / 2),
      fit-label(body, (x1 - x0) * 1cm, size: size, padding: 14pt),
    )
  }

  // ---- the one input both pipelines share
  node(0.3, 4.4, 4.0, 7.6, tr[偏好数据][Preference \ pairs], p.peach)
  line((4.0, 6.0), (4.3, 6.0), stroke: wire)
  let spine = 4.3
  line((spine, 2.4), (spine, 9.6), stroke: wire)

  // ---- PPO row: reward model, then fresh samples, then the update
  let ty = 9.6
  node(5.4, 8.4, 7.8, 10.8, tr[奖励模型][Reward \ model], p.mauve)
  node(8.4, 8.4, 11.1, 10.8, tr[在线采样][Rollout], p.blue)
  node(11.7, 8.4, 14.1, 10.8, tr[策略更新][Policy \ update], p.blue)
  arrow((spine, ty), (5.4, ty))
  arrow((7.8, ty), (8.4, ty))
  arrow((11.1, ty), (11.7, ty))

  // online sampling: the updated policy feeds the next rollout
  line(
    (12.9, 10.8),
    (12.9, 11.6),
    (9.75, 11.6),
    (9.75, 10.8),
    stroke: (paint: p.blue, thickness: 1.3pt),
    mark: (end: "stealth", fill: p.blue),
  )

  // ---- DPO row: straight from the pairs to the policy
  let by = 2.4

  // ---- what DPO drops: a flat empty band under the two PPO-only columns
  let bx0 = 5.4
  let bx1 = 11.1
  rect(
    (bx0, 1.2),
    (bx1, 3.6),
    radius: 0.15cm,
    fill: mute.transparentize(91%),
    stroke: (paint: mute.transparentize(35%), thickness: 1pt, dash: "dashed"),
  )
  content(
    ((bx0 + bx1) / 2, 3.35),
    t(tr[省掉][Dropped], size: 13pt, fill: p.subtext0),
    anchor: "north",
  )
  node(11.7, 1.2, 14.1, 3.6, tr[策略更新][Policy \ update], p.blue)
  arrow((spine, by), (11.7, by))

  // ---- both rows still use the frozen reference model, with beta
  rect(
    (11.25, 4.9),
    (14.55, 7.1),
    radius: 0.15cm,
    fill: mute.transparentize(93%),
    stroke: (paint: mute, thickness: 1.1pt, dash: "dashed"),
  )
  content(
    (12.9, 6.0),
    fit-label(
      tr[参考模型][Reference \ model],
      3.3cm,
      size: 14pt,
      padding: 10pt,
      fill: p.text,
    ),
  )
  line(
    (12.9, 7.1),
    (12.9, 8.4),
    stroke: (paint: mute, thickness: 1.1pt, dash: "dashed"),
    mark: (end: "stealth", fill: mute),
  )
  line(
    (12.9, 4.9),
    (12.9, 3.6),
    stroke: (paint: mute, thickness: 1.1pt, dash: "dashed"),
    mark: (end: "stealth", fill: mute),
  )
  content(
    (14.7, 6.0),
    t([$beta$], size: 16pt, fill: p.mauve),
    anchor: "west",
  )

  // ---- row titles in the gap between the shared input and each path
  content(
    (4.42, 9.78),
    t(tr[PPO][PPO], size: 13pt, weight: "bold", fill: p.subtext0),
    anchor: "south-west",
  )
  content(
    (4.42, 2.58),
    t(tr[DPO][DPO], size: 13pt, weight: "bold", fill: p.subtext0),
    anchor: "south-west",
  )
})
