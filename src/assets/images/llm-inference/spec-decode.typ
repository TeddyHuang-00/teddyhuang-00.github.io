#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Speculative decoding, one round. A small model drafts four tokens one after
// another; the big model checks all four in a single pass. The first two are
// accepted, the third is rejected and replaced by the big model's own token,
// and everything after the rejection is thrown away. One big-model pass,
// three tokens out.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let ctx = if lang == "zh" {
    ([今天], [天气])
  } else {
    ([The], [weather], [today])
  }
  let draft = if lang == "zh" {
    ([很], [好], [适合], [跑步])
  } else {
    ([is], [nice], [to], [go])
  }
  let fix = if lang == "zh" { [出门] } else { [for] }
  let ok = 2 // drafts accepted before the first rejection
  let csz = fs.label
  let ch = 0.95
  let gap = 0.14
  let row = 2.0
  let lsz = fs.label

  // one width per draft slot: fits the draft token and, for the rejected slot, its fix
  let cw(tok) = calc.max(1.0, tw(tok, size: csz) + 0.5)
  let ctxw = ctx.map(cw)
  let slotw = range(draft.len()).map(i => calc.max(cw(draft.at(i)), if i == ok {
    cw(fix)
  } else {
    0
  }))

  let labels = (
    tr[小模型起草][Small model\ drafts],
    tr[大模型一次验完][Big model checks,\ one pass],
    tr[这一轮留下][Kept this\ round],
  )
  // long English labels carry explicit line breaks rather than widen the label column
  let lw = calc.max(..labels.map(l => tw(l, size: lsz))) + 0.6
  let x0 = lw
  let cx = lay-out-row(ctxw, gap: gap, start: x0)
  let dstart = cx.last() + ctxw.last() + gap
  let dx = lay-out-row(slotw, gap: gap, start: dstart)
  let right = dx.last() + slotw.last()

  let cell(x, y, w, tok, col, alpha, dash: none, fill: auto) = {
    rect(
      (x, y - ch / 2),
      (x + w, y + ch / 2),
      radius: 0.12cm,
      fill: col.transparentize(alpha),
      stroke: (paint: col, thickness: 1.8pt, dash: dash),
    )
    content((x + w / 2, y), t(tok, size: csz, fill: fill))
  }

  // ---- row 1: context, then four drafts written one after another
  let y1 = 0
  content((0, y1), anchor: "west", t(
    labels.at(0),
    size: lsz,
    fill: palette.mauve.darken(10%),
  ))
  for (i, tok) in ctx.enumerate() {
    cell(cx.at(i), y1, ctxw.at(i), tok, palette.peach, 84%)
  }
  for (i, tok) in draft.enumerate() {
    cell(dx.at(i), y1, slotw.at(i), tok, palette.mauve, 82%, dash: "dashed")
    // the small model writes them in sequence, starting from the context
    {
      let a = if i == 0 {
        cx.last() + ctxw.last() / 2
      } else {
        dx.at(i - 1) + slotw.at(i - 1) / 2
      }
      let b = dx.at(i) + slotw.at(i) / 2
      bezier(
        (a, y1 + ch / 2 + 0.05),
        (b - 0.1, y1 + ch / 2 + 0.05),
        (a + 0.2, y1 + ch / 2 + 0.55),
        (b - 0.3, y1 + ch / 2 + 0.55),
        mark: (end: "stealth", scale: 0.6),
        stroke: (paint: palette.mauve, thickness: 1.2pt),
      )
    }
  }

  // ---- row 2: one bar = one big-model pass over all drafts, then a verdict per draft
  let y2 = -row
  content((0, y2), anchor: "west", t(
    labels.at(1),
    size: lsz,
    fill: palette.blue,
  ))
  rect(
    (dstart, y2 - 0.32),
    (right, y2 + 0.32),
    radius: 0.12cm,
    fill: palette.blue.transparentize(80%),
    stroke: (paint: palette.blue, thickness: 1.8pt),
  )
  for i in range(draft.len()) {
    let m = dx.at(i) + slotw.at(i) / 2
    line(
      (m, y1 - ch / 2 - 0.08),
      (m, y2 + 0.4),
      mark: (end: "stealth", scale: 0.6),
      stroke: (paint: palette.overlay0, thickness: 1.2pt),
    )
    let (mark, col) = if i < ok {
      (sym.checkmark, palette.green)
    } else if (
      i == ok
    ) {
      (sym.crossmark, palette.red)
    } else {
      ([–], palette.overlay0)
    }
    content((m, y2), t(mark, size: fs.label, fill: col))
  }

  // ---- row 3: what survives the round
  let y3 = -2 * row
  content((0, y3), anchor: "west", t(
    labels.at(2),
    size: lsz,
    fill: palette.green.darken(10%),
  ))
  for (i, tok) in ctx.enumerate() {
    cell(cx.at(i), y3, ctxw.at(i), tok, palette.peach, 84%)
  }
  for i in range(draft.len()) {
    let m = dx.at(i) + slotw.at(i) / 2
    line(
      (m, y2 - 0.4),
      (m, y3 + ch / 2 + 0.08),
      mark: (end: "stealth", scale: 0.6),
      stroke: (paint: palette.overlay0, thickness: 1.2pt),
    )
    if i < ok {
      cell(dx.at(i), y3, slotw.at(i), draft.at(i), palette.green, 70%)
    } else if i == ok {
      // the big model's own token replaces the rejected draft
      cell(dx.at(i), y3, slotw.at(i), fix, palette.green, 55%)
    } else {
      cell(
        dx.at(i),
        y3,
        slotw.at(i),
        draft.at(i),
        palette.overlay0,
        85%,
        dash: "dashed",
        fill: palette.overlay0,
      )
    }
  }
})
