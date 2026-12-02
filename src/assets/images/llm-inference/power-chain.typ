#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The power chain from the grid to the GPU, in the order the text gives:
// grid, transformer, MV distribution, UPS (backed by a generator); then, on a
// second row, two independent paths A and B through floor PDUs and rack rPDUs, into the
// server's power supplies (4+2) and the GPUs. Brackets underneath mark the
// three redundancy layers and the failure each one covers.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let lsz = fs.label
  let bh = 1.0
  let gap = 0.75
  let lanes = 1.0 // half the distance between the A and B rows

  let bw(body) = tw(body, size: lsz) + 0.6
  let node(x, y, body, col) = {
    let w = bw(body)
    rect(
      (x, y - bh / 2),
      (x + w, y + bh / 2),
      radius: 0.12cm,
      fill: col.transparentize(82%),
      stroke: (paint: col, thickness: 1.8pt),
    )
    content((x + w / 2, y), t(body, size: lsz))
  }
  let arrow(a, b) = line(
    a,
    b,
    mark: (end: "stealth", scale: 0.7),
    stroke: (paint: palette.overlay1, thickness: 1.6pt),
  )

  // ---- shared trunk
  let trunk = (
    (tr[市电][Grid], palette.overlay1),
    (tr[变压器][Transformer], palette.yellow),
    (tr[中压配电][MV distribution], palette.yellow),
    (tr[UPS][UPS], palette.green),
  )
  let tws = trunk.map(((b, _)) => bw(b))
  let txs = lay-out-row(tws, gap: gap)
  for (i, (b, col)) in trunk.enumerate() {
    node(txs.at(i), 0, b, col)
    if i > 0 {
      arrow((txs.at(i - 1) + tws.at(i - 1) + 0.08, 0), (txs.at(i) - 0.08, 0))
    }
  }
  let ux = txs.at(3)
  let uw = tws.at(3)
  // the generator backs the UPS from above
  let gen = tr[柴发][Generator]
  let gw = bw(gen)
  let gy = 1.7
  node(ux + uw / 2 - gw / 2, gy, gen, palette.green)
  arrow((ux + uw / 2, gy - bh / 2 - 0.08), (ux + uw / 2, bh / 2 + 0.08))
  // the generator is itself the first redundancy layer, so its label sits beside it
  content((ux + uw / 2 - gw / 2 - 0.3, gy), anchor: "east", t(
    tr[防市电中断][for grid outages],
    size: fs.note,
    fill: palette.green.darken(10%),
  ))

  // ---- two independent paths A and B, on a second row that starts at the left
  let y2 = -3.4
  let pdu = (tr[PDU A][PDU A], tr[PDU B][PDU B])
  let rpdu = (tr[rPDU A][rPDU A], tr[rPDU B][rPDU B])
  let pw = calc.max(..pdu.map(bw))
  let rw = calc.max(..rpdu.map(bw))
  let px = 0.5
  let rx = px + pw + gap
  let ys = (y2 + lanes, y2 - lanes)
  // the UPS output returns to the start of the second row
  let yc = (-bh / 2 + y2 + lanes + bh / 2) / 2
  line(
    (ux + uw / 2, -bh / 2 - 0.08),
    (ux + uw / 2, yc),
    (0, yc),
    (0, y2),
    stroke: (paint: palette.overlay1, thickness: 1.6pt),
  )
  for (i, y) in ys.enumerate() {
    // the UPS feeds both paths
    line(
      (0, y2),
      (0, y),
      (px - 0.08, y),
      mark: (end: "stealth", scale: 0.7),
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
    node(px, y, pdu.at(i), palette.blue)
    arrow((px + pw + 0.08, y), (rx - 0.08, y))
    node(rx, y, rpdu.at(i), palette.teal)
  }

  // ---- server power supplies and the GPUs
  let psu = tr[服务器电源 4+2][Server PSUs 4+2]
  let sw = bw(psu)
  let sx = rx + rw + gap + 0.4
  for y in ys {
    line(
      (rx + rw + 0.08, y),
      (sx - 0.4, y),
      (sx - 0.4, y2),
      (sx - 0.08, y2),
      mark: (end: "stealth", scale: 0.7),
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
  }
  node(sx, y2, psu, palette.peach)
  let gpu = [GPU]
  let gx = sx + sw + gap
  arrow((sx + sw + 0.08, y2), (gx - 0.08, y2))
  node(gx, y2, gpu, palette.red)

  // ---- what the other two redundancy layers cover
  let by = y2 - lanes - bh / 2 - 0.35
  let br(a, b, body, col) = {
    line((a, by + 0.2), (a, by), (b, by), (b, by + 0.2), stroke: (
      paint: col,
      thickness: 1.6pt,
    ))
    content(((a + b) / 2, by - 0.15), anchor: "north", t(
      body,
      size: fs.note,
      fill: col,
    ))
  }
  br(px, rx + rw, tr[防配电单点][for a failed feed], palette.blue)
  br(
    sx,
    sx + sw,
    tr[防电源模块失效][for a failed PSU],
    palette.peach.darken(15%),
  )
})
