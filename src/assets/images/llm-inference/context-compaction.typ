#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// One full context forks into two digest routes, compaction and a subagent.
// Both come back as a short summary; the red constraint at the top of the
// full window is missing from both summaries and from the fresh window.
#context cetz.canvas({
  import cetz.draw: *
  let lw(zh, en, size) = calc.max(tw(zh, size: size), tw(en, size: size))
  let full_w = lw("完整上下文", "Full context", 15pt) + 0.6
  let card_w = calc.max(4.0, lw("压缩", "Compaction", 15pt) + 0.8)
  let new_w = calc.max(4.0, lw("新窗口", "New window", 15pt) + 0.6)
  let h = 7.1
  let top = 2.3
  let bot = top - h
  let gap = 1.5
  let full_x = 0.3
  let card_x = full_x + full_w + gap
  let new_x = card_x + card_w + gap
  let full_cx = full_x + full_w / 2
  let card_cx = card_x + card_w / 2
  let new_cx = new_x + new_w / 2
  let card_h = 2.3
  let top_card_y = 2.3
  let bot_card_y = -2.4

  let panel(x0, y0, x1, y1, fill: none, stroke: 1.4pt + p.overlay1) = rect(
    (x0, y0),
    (x1, y1),
    radius: 0.16cm,
    fill: fill,
    stroke: stroke,
  )
  let send(x0, y0, x1, y1, color: p.overlay1) = line(
    (x0, y0),
    (x1, y1),
    stroke: 1.5pt + color,
    mark: (end: "stealth"),
  )

  // full context: one labelled constraint, then the rest of the transcript
  panel(full_x, bot, full_x + full_w, top, fill: p.overlay0.transparentize(93%))
  panel(
    full_x + 0.22,
    top - 0.95,
    full_x + full_w - 0.22,
    top - 0.2,
    fill: p.red.transparentize(86%),
    stroke: 1.4pt + p.red,
  )
  content(
    (full_cx, top - 0.575),
    t(tr[关键约束][Constraint], size: fs.note, fill: p.red),
  )
  for i in range(10) {
    let y = top - 1.35 - i * 0.56
    let w = full_w - 0.7 - calc.rem(i * 7, 4) * 0.28
    rect(
      (full_x + 0.3, y - 0.11),
      (full_x + 0.3 + w, y + 0.11),
      radius: 0.05cm,
      fill: p.overlay0.transparentize(52%),
      stroke: none,
    )
  }
  content(
    (full_cx, top + 0.22),
    anchor: "south",
    t(tr[完整上下文][Full context], size: fs.label),
  )

  // two lossy routes, each with its own summary
  panel(
    card_x,
    top_card_y - card_h,
    card_x + card_w,
    top_card_y,
    fill: p.mauve.transparentize(94%),
    stroke: 1.4pt + p.mauve,
  )
  panel(
    card_x,
    bot_card_y - card_h,
    card_x + card_w,
    bot_card_y,
    fill: p.mauve.transparentize(94%),
    stroke: 1.4pt + p.mauve,
  )
  content((card_cx, top_card_y - 0.55), t(
    tr[压缩][Compaction],
    size: fs.label,
    weight: "bold",
  ))
  content((card_cx, top_card_y - 1.15), t(
    tr[摘要][Summary],
    size: fs.note,
    fill: p.mauve,
  ))
  content((card_cx, bot_card_y - 0.55), t(
    tr[子代理][Subagent],
    size: fs.label,
    weight: "bold",
  ))
  content((card_cx, bot_card_y - 1.15), t(
    tr[摘要][Summary],
    size: fs.note,
    fill: p.mauve,
  ))
  for i in range(3) {
    let y = top_card_y - 1.65 - i * 0.22
    rect(
      (card_x + 0.45, y - 0.07),
      (card_x + card_w - 0.45 - i * 0.25, y + 0.07),
      radius: 0.04cm,
      fill: p.mauve.transparentize(55%),
      stroke: none,
    )
    let y2 = bot_card_y - 1.65 - i * 0.22
    rect(
      (card_x + 0.45, y2 - 0.07),
      (card_x + card_w - 0.45 - i * 0.25, y2 + 0.07),
      radius: 0.04cm,
      fill: p.mauve.transparentize(55%),
      stroke: none,
    )
  }

  // the fresh window: the summary survives, the constraint does not
  panel(new_x, bot, new_x + new_w, top, fill: p.overlay0.transparentize(93%))
  panel(
    new_x + 0.22,
    top - 0.95,
    new_x + new_w - 0.22,
    top - 0.2,
    fill: p.red.transparentize(95%),
    stroke: (paint: p.red, thickness: 1.4pt, dash: "dashed"),
  )
  content((new_cx, top - 0.575), t(tr[丢失][Lost], size: fs.note, fill: p.red))
  for i in range(3) {
    let y = top - 1.4 - i * 0.34
    rect(
      (new_x + 0.35, y - 0.10),
      (new_x + new_w - 0.35 - i * 0.3, y + 0.10),
      radius: 0.05cm,
      fill: p.mauve.transparentize(55%),
      stroke: none,
    )
    let y2 = bot + 0.75 + i * 0.34
    rect(
      (new_x + 0.35, y2 - 0.10),
      (new_x + new_w - 0.35 - i * 0.3, y2 + 0.10),
      radius: 0.05cm,
      fill: p.mauve.transparentize(55%),
      stroke: none,
    )
  }
  content(
    (new_cx, top + 0.22),
    anchor: "south",
    t(tr[新窗口][New window], size: fs.label),
  )

  // full -> both digests -> the fresh window. Straight lanes, no crossings.
  send(
    full_x + full_w + 0.05,
    top_card_y - card_h / 2,
    card_x - 0.05,
    top_card_y - card_h / 2,
  )
  send(
    full_x + full_w + 0.05,
    bot_card_y - card_h / 2,
    card_x - 0.05,
    bot_card_y - card_h / 2,
  )
  send(
    card_x + card_w + 0.05,
    top_card_y - card_h / 2,
    new_x - 0.05,
    top_card_y - card_h / 2,
  )
  send(
    card_x + card_w + 0.05,
    bot_card_y - card_h / 2,
    new_x - 0.05,
    bot_card_y - card_h / 2,
  )
})
