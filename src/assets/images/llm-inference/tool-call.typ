#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// One tool call as a round trip, with the four places it can go wrong.
// The model only writes the request (blue). The runtime (orange) checks it
// against the schema, runs it, and hands back the (possibly truncated) output.
//   1 format error    at the schema check
//   2 execution error at the run
//   3 misread result  on the way back
//   4 wrong next step when the model decides what to do next
#context cetz.canvas({
  import cetz.draw: *

  let blue = palette.blue
  let orange = palette.peach
  let red = palette.red
  let size = fs.label
  let small = fs.note
  let code(body) = t(raw(body), size: small, fill: palette.subtext1)

  let call = tr(
    "read_file(path=\"合同_v2.pdf\")",
    "read_file(path=\"lease_v2.pdf\")",
  )
  let reply = tr(
    "\"…第 7 条：提前退租须付两个月…\"",
    "\"…Clause 7: leaving early costs two months…\"",
  )
  let call-w = tw(raw(call), size: small)
  let reply-w = tw(raw(reply), size: small)

  // boxes
  let bh = 1.4
  let bw-m = tw(tr[模型][Model], size: size) + 0.7
  let bw-r = (
    calc.max(
      tw(tr[按模式校验][Validate], size: size),
      tw(tr[执行][Run], size: size),
    )
      + 0.8
  )
  let arrow-w = call-w + 1.0
  let xm = 0
  let xv = xm + bw-m + arrow-w
  let xe = xv + bw-r + 0.7
  let y = 0

  let node(x, w, body, col) = {
    rect(
      (x, y),
      (x + w, y + bh),
      radius: 0.15,
      fill: col.transparentize(85%),
      stroke: (
        paint: col,
        thickness: 1.6pt,
      ),
    )
    content((x + w / 2, y + bh / 2), t(body, size: size))
  }
  // runtime frame around check + run
  let pad = 0.4
  rect(
    (xv - pad, y - pad),
    (xe + bw-r + pad, y + bh + 1.55),
    radius: 0.2,
    fill: orange.transparentize(94%),
    stroke: (paint: orange, thickness: 1.2pt, dash: "dashed"),
  )
  content(((xv + xe + bw-r) / 2, y + bh + 1.12), t(
    tr[运行时][Runtime],
    size: fs.note,
    fill: orange,
  ))
  node(xm, bw-m, tr[模型][Model], blue)
  node(xv, bw-r, tr[按模式校验][Validate], orange)
  node(xe, bw-r, tr[执行][Run], orange)

  let arr(a, b, col) = line(
    a,
    b,
    mark: (end: "stealth"),
    stroke: (
      paint: col,
      thickness: 1.8pt,
    ),
  )
  // request: model -> check -> run
  arr((xm + bw-m + 0.1, y + bh / 2), (xv - 0.1, y + bh / 2), blue)
  content(((xm + bw-m + xv) / 2, y + bh / 2 + 0.2), anchor: "south", code(call))
  arr((xv + bw-r + 0.1, y + bh / 2), (xe - 0.1, y + bh / 2), orange)
  // result: run -> model, underneath
  let yb = y - 1.2
  line(
    (xe + bw-r / 2, y - 0.1),
    (xe + bw-r / 2, yb),
    (xm + bw-m / 2, yb),
    (xm + bw-m / 2, y - 0.1),
    mark: (end: "stealth"),
    stroke: (paint: orange, thickness: 1.8pt),
  )
  content(
    ((xm + bw-m / 2 + xe + bw-r / 2) / 2, yb - 0.4),
    anchor: "north",
    code(reply),
  )

  // the four failure points
  let mark(p, n, body, anchor) = {
    circle(p, radius: 0.28, fill: red, stroke: none)
    content(p, t(str(n), size: fs.note, fill: palette.base, weight: "bold"))
    let off = if anchor == "west" {
      (0.4, 0)
    } else if anchor == "east" {
      (-0.4, 0)
    } else if anchor == "south" {
      (0, 0.4)
    } else {
      (0, -0.4)
    }
    content((p.at(0) + off.at(0), p.at(1) + off.at(1)), anchor: anchor, t(
      body,
      size: small,
      fill: red,
    ))
  }
  let my = y + bh + 0.45
  mark((xv + 0.35, my), 1, tr[格式错][Bad format], "west")
  mark((xe + 0.35, my), 2, tr[执行失败][Run fails], "west")
  mark(
    ((xm + bw-m / 2 + xe + bw-r / 2) / 2, yb),
    3,
    tr[读错结果][Misread result],
    "south",
  )
  mark((xm + 0.35, my), 4, tr[下一步走错][Wrong next step], "west")
})
