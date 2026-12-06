#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Megatron's MLP split across two GPUs. Each lane is one GPU. The first
// weight A is cut by columns, so each GPU gets its own slice of Y and can run
// GeLU on it locally. The second weight B is cut by rows, so each GPU ends up
// with a full-size partial sum; one all-reduce adds the two into Z.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let lanes = (palette.blue, palette.peach)
  let lsz = fs.label
  let hsz = fs.label

  // block sizes: X is bs×h, A is h×4h (cut into t=2 columns), B is 4h×h
  // (cut into 2 rows). A and B are drawn whole, with this GPU's slice filled.
  let xh = 2.2
  let xw = 0.9
  let aw = 0.7 // one column of A = width of Y_i = height of one row of B
  let lane-gap = 1.1
  let gap = 0.6 // room for an operator between items

  let mat(x, y, w, h, col, body, solid: true) = {
    rect(
      (x, y - h / 2),
      (x + w, y + h / 2),
      radius: 0.06cm,
      fill: if solid {
        col.transparentize(70%)
      } else {
        palette.overlay0.transparentize(85%)
      },
      stroke: (
        paint: if solid { col } else { palette.overlay1 },
        thickness: 1.6pt,
      ),
    )
    if body != none { content((x + w / 2, y), t(body, size: lsz)) }
  }
  let ghost(x, y, w, h) = rect(
    (x, y - h / 2),
    (x + w, y + h / 2),
    radius: 0.06cm,
    fill: none,
    stroke: (paint: palette.overlay0, thickness: 1.2pt, dash: "dashed"),
  )
  let op(x, y, s) = content((x, y), t(
    s,
    size: fs.callout,
    fill: palette.subtext0,
  ))

  let names = (tr[卡 1][GPU 1], tr[卡 2][GPU 2])
  let nw = calc.max(..names.map(n => tw(n, size: hsz))) + 0.5
  let gelu = tr[激活][GeLU]
  let gw = tw(gelu, size: lsz) + 0.5

  // items along a lane; headers may be wider than their item, so the gap
  // after each item grows until neighbouring headers clear each other
  let heads = (
    tr[完整输入][full\ input],
    tr[按列切][by\ column],
    none,
    tr[就地算][local],
    none,
    tr[按行切][by row],
    tr[部分和][partial\ sum],
  )
  let widths = (xw, 2 * aw, aw, gw, aw, xw, xw)
  let hws = heads.map(h => if h == none { 0 } else { tw(h, size: fs.note) })
  let slots = widths
  let sx = (nw,)
  for k in range(6) {
    let need = (
      (hws.at(k) + hws.at(k + 1)) / 2
        + 0.3
        - (widths.at(k) + widths.at(k + 1)) / 2
    )
    // gaps holding × or = need a little more room than the arrow gaps
    let g = if k in (0, 1, 4, 5) { gap + 0.2 } else { gap - 0.1 }
    sx.push(sx.at(k) + widths.at(k) + calc.max(g, need))
  }
  let ix = range(7).map(k => sx.at(k) + (slots.at(k) - widths.at(k)) / 2)
  // operator between item k and k+1, centred in the gap
  let between(k) = (sx.at(k) + slots.at(k) + sx.at(k + 1)) / 2

  let ys = (0, -(xh + lane-gap))
  for (i, col) in lanes.enumerate() {
    let y = ys.at(i)
    content((0, y), anchor: "west", t(
      names.at(i),
      size: hsz,
      fill: col.darken(10%),
    ))
    // X: the same full input on every GPU
    mat(ix.at(0), y, xw, xh, col, [$X$], solid: false)
    op(between(0), y, sym.times)
    // A, whole, with column i filled
    ghost(ix.at(1), y, 2 * aw, xh)
    mat(ix.at(1) + i * aw, y, aw, xh, col, [$A_#(i + 1)$])
    op(between(1), y, [$=$])
    mat(ix.at(2), y, aw, xh, col, [$Y_#(i + 1)$])
    line((ix.at(2) + aw + 0.08, y), (ix.at(3) - 0.08, y), mark: (
      end: "stealth",
      scale: 0.7,
    ))
    rect(
      (ix.at(3), y - 0.32),
      (ix.at(3) + gw, y + 0.32),
      radius: 0.32,
      fill: palette.green.transparentize(80%),
      stroke: (paint: palette.green, thickness: 1.6pt),
    )
    content((ix.at(3) + gw / 2, y), t(gelu, size: lsz))
    line((ix.at(3) + gw + 0.08, y), (ix.at(4) - 0.08, y), mark: (
      end: "stealth",
      scale: 0.7,
    ))
    mat(ix.at(4), y, aw, xh, col, [$Y_#(i + 1)$])
    op(between(4), y, sym.times)
    // B, whole, with row i filled
    ghost(ix.at(5), y, xw, 2 * aw)
    mat(ix.at(5), y + aw / 2 - i * aw, xw, aw, col, [$B_#(i + 1)$])
    op(between(5), y, [$=$])
    mat(ix.at(6), y, xw, xh, col, [$Z_#(i + 1)$])
  }

  // column headers: what each cut is
  let hy = xh / 2 + 0.3
  for k in range(7) {
    if heads.at(k) != none {
      content((sx.at(k) + slots.at(k) / 2, hy), anchor: "south", align(
        center,
        t(heads.at(k), size: fs.note, fill: palette.subtext0),
      ))
    }
  }
  let x-z = ix.at(6)
  let x-ar = sx.at(6) + slots.at(6) + 0.45

  // one all-reduce joins the lanes
  let ym = (ys.at(0) + ys.at(1)) / 2
  let arl = [all-\ reduce]
  let arw = tw(arl, size: lsz) + 0.3
  rect(
    (x-ar, ym - 0.7),
    (x-ar + arw, ym + 0.7),
    radius: 0.12cm,
    fill: palette.red.transparentize(82%),
    stroke: (paint: palette.red, thickness: 1.8pt),
  )
  content((x-ar + arw / 2, ym), align(center, t(arl, size: lsz)))
  for (i, col) in lanes.enumerate() {
    let y = ys.at(i)
    line(
      (x-z + xw + 0.08, y),
      (x-ar + 0.3, y),
      (x-ar + 0.3, if i == 0 { ym + 0.75 } else { ym - 0.75 }),
      mark: (end: "stealth", scale: 0.7),
      stroke: (paint: col, thickness: 1.6pt),
    )
  }
  let x-out = x-ar + arw + 0.45
  line((x-ar + arw + 0.08, ym), (x-out - 0.08, ym), mark: (
    end: "stealth",
    scale: 0.7,
  ))
  mat(x-out, ym, xw, xh, palette.green, [$Z$])
  content((x-out + xw / 2, ym + xh / 2 + 0.3), anchor: "south", align(
    center,
    t(tr[每张卡\ 都拿到][on every\ GPU], size: fs.note, fill: palette.subtext0),
  ))
})
