#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// A TPU v4 cube of 4×4×4 chips. The links leaving its left face and the links
// leaving its right face go to the same OCS, which closes them into a ring
// (the torus wrap-around). One OCS is drawn; the other face pairs do the same.
// 6 faces × 16 links = 96 links; paired up, that is 48 OCS per cube.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.4pt))

  // ---------- cube ----------
  let s = 4.0
  let ox = 3.2
  let oy = 0
  let off = (1.5, 1.2)
  let A = (ox, oy)
  let B = (ox + s, oy)
  let C = (ox + s, oy + s)
  let D = (ox, oy + s)
  let sh(p) = (p.at(0) + off.at(0), p.at(1) + off.at(1))

  line(D, C, sh(C), sh(D), close: true, fill: palette.blue.transparentize(88%), stroke: (paint: palette.blue, thickness: 1.4pt))
  line(B, sh(B), sh(C), C, close: true, fill: palette.blue.transparentize(80%), stroke: (paint: palette.blue, thickness: 1.4pt))
  line(A, B, C, D, close: true, fill: palette.blue.transparentize(72%), stroke: (paint: palette.blue, thickness: 1.6pt))
  // 4×4 chips on the front face
  for i in range(4) {
    for j in range(4) {
      let x = ox + (i + 0.5) * s / 4
      let y = oy + (j + 0.5) * s / 4
      rect((x - 0.32, y - 0.32), (x + 0.32, y + 0.32), radius: 0.05, fill: palette.surface1, stroke: (paint: palette.blue, thickness: 0.8pt))
    }
  }
  content((ox + s / 2 + off.at(0) / 2, oy - 0.3), anchor: "north", t(tr[4×4×4 = 64 颗芯片][4×4×4 = 64 chips], size: 14pt))

  // ---------- links from the left and right faces ----------
  let ocs-x = ox + s / 2 + off.at(0) / 2
  let ocs-y = oy + s + off.at(1) + 2.0
  let ow = calc.max(7.2, tw(tr[16 台 OCS（微镜转向）][16 OCSes (steering mirrors)], size: 14pt) + 0.8)
  let oh = 1.1
  let fib = (paint: palette.sapphire, thickness: 1.2pt)
  let bundle = (paint: palette.sapphire, thickness: 4pt)
  // left face: four rows fan into one bundle
  let lb = (ox - 1.0, oy + s / 2)
  for j in range(4) {
    line((ox, oy + (j + 0.5) * s / 4), lb, stroke: fib)
  }
  // the bundle runs up outside the OCS box, however wide the box has become
  let lvx = calc.min(lb.at(0) - 0.6, ocs-x - ow / 2 - 0.5)
  line(lb, (lvx, lb.at(1)), (lvx, ocs-y), (ocs-x - ow / 2, ocs-y), stroke: bundle)
  content((lvx - 0.2, (lb.at(1) + ocs-y) / 2), anchor: "east", t(tr[16 条][16 links], size: 13pt, fill: palette.sapphire))
  // right face: same
  let rc = (ox + s + off.at(0) / 2, oy + s / 2 + off.at(1) / 2)
  let rb = (ox + s + off.at(0) + 1.0, rc.at(1))
  for j in range(4) {
    line((rc.at(0), oy + (j + 0.5) * s / 4 + off.at(1) / 2), rb, stroke: fib)
  }
  let rvx = calc.max(rb.at(0) + 0.6, ocs-x + ow / 2 + 0.5)
  line(rb, (rvx, rb.at(1)), (rvx, ocs-y), (ocs-x + ow / 2, ocs-y), stroke: bundle)
  content((rvx + 0.2, (rb.at(1) + ocs-y) / 2), anchor: "west", t(tr[16 条][16 links], size: 13pt, fill: palette.sapphire))

  // a stack of 16 OCS: link k of the left face and link k of the right face
  // meet in OCS k, closing ring k
  for d in (2, 1) {
    rect((ocs-x - ow / 2 + d * 0.2, ocs-y - oh / 2 + d * 0.2), (ocs-x + ow / 2 + d * 0.2, ocs-y + oh / 2 + d * 0.2), radius: 0.1, fill: palette.mauve.transparentize(88%), stroke: (paint: palette.mauve.transparentize(40%), thickness: 1.2pt))
  }
  rect((ocs-x - ow / 2, ocs-y - oh / 2), (ocs-x + ow / 2, ocs-y + oh / 2), radius: 0.1, fill: palette.mauve.transparentize(78%), stroke: (paint: palette.mauve, thickness: 2pt))
  content((ocs-x, ocs-y), t(tr[16 台 OCS（微镜转向）][16 OCSes (steering mirrors)], size: 14pt))
  content((ocs-x, ocs-y + oh / 2 + 0.6), anchor: "south", t(tr[左面第 k 条和右面第 k 条进同一台，第 k 个环闭合][Link k on the left and link k on the right share an OCS, closing ring k], size: 13pt, fill: palette.mauve.darken(10%)))

  // ---------- the arithmetic ----------
  let nx = rvx + 0.4 + tw(tr[16 条][16 links], size: 13pt) + 0.6
  content((nx, oy + 3.4), anchor: "north-west", t(tr[图里只画了左右这一对面。\ 上下、前后两对面同理：\ 3 对 × 16 台 = 48 台 OCS\ （96 条链路两两配对）\ \ 单台 OCS：136×136 端口\ 切一次光路：毫秒级][Only the left–right pair is drawn.\ Top–bottom and front–back match:\ 3 pairs × 16 = 48 OCSes\ (96 links, paired up)\ \ One OCS: 136×136 ports\ Reconfiguring: milliseconds], size: 13pt))
})
