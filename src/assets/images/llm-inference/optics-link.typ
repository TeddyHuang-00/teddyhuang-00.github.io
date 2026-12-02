#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// An 800G DR8 link, two mirror-image halves. Electrical lanes leave the switch
// chip, a pluggable module converts them to light (DSP + laser/modulator),
// fiber carries it, the far module converts back (detector + DSP). Power and
// added latency sit in the two modules; the fiber itself adds almost nothing.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.6pt,
  ))

  let h = 2.2
  let bsz = fs.label
  // a box is as wide as its label (2 cm at least)
  let bwidth(body) = calc.max(1.9, tw(body, size: bsz) + 0.5)
  let box(x, w, col, body, fill: 82%) = {
    rect(
      (x, -h / 2),
      (x + w, h / 2),
      radius: 0.1,
      fill: col.transparentize(fill),
      stroke: (paint: col, thickness: 2pt),
    )
    content((x + w / 2, 0), t(body, size: bsz))
  }

  let chip = tr[交换\ 芯片][Switch\ ASIC]
  let elec = tr[电][electrical]
  let tx-box = tr[激光\ 调制][laser +\ modulator]
  let rx-box = tr[光电\ 探测][photo-\ detector]
  let module = tr[光模块 约 16 W][module ≈ 16 W]
  let fiber = tr[光纤 500 m][500 m of fiber]
  let fiber-note = tr[每米约 5 ns，\ 几乎不耗电][≈ 5 ns per meter,\ almost no power]

  let wc = bwidth(chip)
  let wd = bwidth([DSP])
  let wt = bwidth(tx-box)
  let wr = bwidth(rx-box)
  let lane = calc.max(1.1, tw(elec, size: fs.note) + 0.3) // electrical lanes, wide enough for their label
  let fl = calc.max(
    4.4,
    tw(fiber, size: fs.label) + 0.8,
    tw(fiber-note, size: fs.note) + 0.8,
  )
  let mpad = 0.15 // module outline around its two boxes
  let mw = wd + 0.25 + wt // module contents, left side

  let lanes(x0, x1) = {
    for k in range(4) {
      let y = -0.6 + k * 0.4
      line((x0, y), (x1, y), stroke: (paint: palette.blue, thickness: 1.4pt))
    }
    content(((x0 + x1) / 2, h / 2 + 0.1), anchor: "south", t(
      elec,
      size: fs.note,
      fill: palette.blue,
    ))
  }
  let outline(x, w) = {
    rect(
      (x - mpad, -h / 2 - 0.35),
      (x + w + mpad, h / 2 + 0.35),
      radius: 0.14,
      fill: none,
      stroke: (paint: palette.peach, thickness: 1.6pt, dash: "dashed"),
    )
    content((x + w / 2, -h / 2 - 0.45), anchor: "north", t(
      module,
      size: fs.note,
      fill: palette.peach.darken(15%),
    ))
  }

  // left chip, lanes, module (DSP + laser)
  box(0, wc, palette.blue, chip)
  let m1 = wc + mpad + lane
  lanes(wc + 0.05, m1 - mpad - 0.05)
  outline(m1, mw)
  box(m1, wd, palette.peach, [DSP], fill: 60%)
  box(m1 + wd + 0.25, wt, palette.peach, tx-box)

  // fiber
  let f0 = m1 + mw + mpad
  let f1 = f0 + fl
  for k in range(3) {
    let y = -0.35 + k * 0.35
    line((f0 + 0.1, y), (f1 - 0.1, y), stroke: (
      paint: palette.sapphire,
      thickness: 2pt,
    ))
  }
  content(((f0 + f1) / 2, 0.75), anchor: "south", t(
    fiber,
    size: fs.label,
    fill: palette.sapphire,
  ))
  content(((f0 + f1) / 2, -0.7), anchor: "north", t(
    fiber-note,
    size: fs.note,
    fill: palette.subtext0,
  ))

  // right module (detector + DSP), lanes, chip: the mirror image
  let m2 = f1 + mpad
  let mw2 = wr + 0.25 + wd
  outline(m2, mw2)
  box(m2, wr, palette.peach, rx-box)
  box(m2 + wr + 0.25, wd, palette.peach, [DSP], fill: 60%)
  let c2 = m2 + mw2 + mpad
  lanes(c2 + 0.05, c2 + lane - 0.05)
  box(c2 + lane, wc, palette.blue, chip)

  // headline numbers
  content(((f0 + f1) / 2, h / 2 + 1.5), anchor: "south", t(
    tr[800G DR8：8 路 100G，每传 1 bit 约 20 pJ][800G DR8: 8 lanes of 100G, ≈ 20 pJ per bit],
    size: fs.label,
  ))
})
