#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// The same 32 four-bit values in both formats. MXFP4 gives them one E8M0
// scale; NVFP4 gives each 16 an E4M3 scale and adds one FP32 scale for the
// whole tensor. Bits per value count the block scales only.
#context cetz.canvas({
  import cetz.draw: *
  let cell = 0.27
  let pitch = cell + 0.04
  let n = 32
  let names = ([MXFP4], [NVFP4])
  let name-w = calc.max(..names.map(b => tw(b, size: fs.label))) + 0.5
  let x0 = name-w
  let row-w = n * pitch - 0.04
  let scale-h = 0.6
  let cells(y) = for i in range(n) {
    rect(
      (x0 + i * pitch, y),
      (x0 + i * pitch + cell, y - 0.46),
      radius: 0.03cm,
      fill: p.blue.transparentize(77%),
      stroke: 0.6pt + p.blue,
    )
  }
  let scale(xa, xb, y, body, color) = {
    rect(
      (xa, y),
      (xb, y - scale-h),
      radius: 0.1cm,
      fill: color.transparentize(86%),
      stroke: 0.8pt + color,
    )
    content(((xa + xb) / 2, y - scale-h / 2), t(body, size: fs.note))
  }
  let bits(y, body) = content(
    (x0 + row-w + 0.4, y),
    t(body, size: fs.label),
    anchor: "west",
  )

  // MXFP4: one scale over all 32
  let y = 0
  content((0, y - 0.85), t(names.at(0), size: fs.label), anchor: "west")
  scale(x0, x0 + row-w, y, [E8M0], p.peach)
  cells(y - scale-h - 0.12)
  bits(y - 0.85, tr[每值 4.25 位][4.25 bits/value])

  // NVFP4: tensor scale, then one scale per 16
  let y = -2.1
  content((0, y - 1.55), t(names.at(1), size: fs.label), anchor: "west")
  scale(x0, x0 + row-w, y, tr[FP32 张量缩放][FP32 per tensor], p.mauve)
  let half = 16 * pitch
  scale(x0, x0 + half - 0.04, y - scale-h - 0.12, [E4M3], p.peach)
  scale(x0 + half, x0 + row-w, y - scale-h - 0.12, [E4M3], p.peach)
  cells(y - 2 * scale-h - 0.24)
  bits(y - 1.55, tr[每值 4.5 位][4.5 bits/value])

  content(
    (x0 + row-w / 2, -5.15),
    t(tr[32 个 E2M1 四位值][32 four-bit E2M1 values], size: fs.note),
  )
})
