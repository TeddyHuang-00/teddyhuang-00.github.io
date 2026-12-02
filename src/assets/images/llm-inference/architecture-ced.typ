#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  // towers are as wide as their widest cell; titles may overhang into the gap
  let w = calc.max(
    4.65,
    tw(tr[因果自注意力][Causal attention], size: fs.label) + 0.4,
  )
  let title-w = tw(tr[因果编码器][Causal encoder], size: fs.title)
  let global-kv = tr[全局 KV][Global\ KV]
  let gap = calc.max(3.75, 2 * tw(global-kv, size: fs.note) + 0.75)
  let left = calc.max(w, title-w) / 2 + 0.1
  let right = left + w + gap
  let edge = w / 2
  let wire = (paint: p.overlay1, thickness: 1.1pt, cap: "round", join: "round")
  let send(..pts, paint: p.overlay1) = line(
    ..pts.pos(),
    stroke: 1.25pt + paint,
    mark: (end: "stealth"),
  )
  let cell(x, y, name, color, half: edge) = {
    rect(
      (x - half, y - 0.32),
      (x + half, y + 0.32),
      radius: 0.10cm,
      stroke: 1pt + color,
      fill: color.transparentize(89%),
    )
    content((x, y), fit-label(name, 2 * half * 1cm, size: fs.label))
  }
  let tokens(x, y, count, col) = {
    for i in range(count) {
      let a = x + (i - (count - 1) / 2) * 0.48
      rect(
        (a - 0.20, y - 0.19),
        (a + 0.20, y + 0.19),
        radius: 0.05cm,
        stroke: 0.75pt + col,
        fill: col.transparentize(75%),
      )
    }
  }
  let output-y = -3.57
  let tower(x, title, phase, input, count, color) = {
    content((x, 4.90), t(title, size: fs.title))
    content((x, 4.28), t(phase, size: fs.note, fill: p.subtext0))
    tokens(x, 3.58, count, color)
    content((x, 3.02), fit-label(input, (w + 0.5) * 1cm, size: fs.label))
    send((x, 2.76), (x, 2.29))
    content(
      (x + edge, -2.78),
      t([×20], size: fs.note, fill: p.subtext0),
      anchor: "east",
    )
    let update(norm, block, title, tint) = {
      let merge = block - 0.75
      cell(x, norm, tr[归一化][Normalize], p.mauve)
      send((x, norm - 0.32), (x, block + 0.32))
      cell(x, block, title, tint)
      line((x, block - 0.32), (x, merge + 0.16), stroke: wire)
      circle((x, merge), radius: 0.16, stroke: wire)
      line((x - 0.07, merge), (x + 0.07, merge), stroke: wire)
      line((x, merge - 0.07), (x, merge + 0.07), stroke: wire)
      let bypass = x - edge - 0.20
      line(
        (x, norm + 0.44),
        (bypass, norm + 0.44),
        (bypass, merge),
        (x - 0.16, merge),
        stroke: wire,
      )
    }
    update(
      1.78,
      0.78,
      tr[因果自注意力][Causal attention],
      p.blue,
    )
    line((x, -0.13), (x, -0.59), stroke: wire)
    update(-0.91, -1.88, tr[前馈网络][Feed-forward], p.peach)
    send((x, -2.81), (x, output-y + 0.34))
  }

  tower(
    left,
    tr[因果编码器][Causal encoder],
    tr[预填充][Prefill],
    tr[全部输入词元][All prompt tokens],
    8,
    p.green,
  )
  tower(
    right,
    tr[因果解码器][Causal decoder],
    tr[预热后解码][Warm-up, then decode],
    tr[输入尾部的编码结果][Encoded prompt tail],
    2,
    p.peach,
  )

  let hidden = tr[隐藏表示 $H$][Hidden states $H$]
  let half-hidden = 0.5 * (tw(hidden, size: fs.label) + 0.45)
  cell(left, output-y, hidden, p.blue, half: half-hidden)
  cell(right, output-y, tr[词表打分与输出][Score and emit], p.green)

  let mid = (left + right) / 2
  let stop = right - edge - 0.08
  let split-y = 0.78
  line(
    (left + half-hidden, output-y),
    (mid, output-y),
    (mid, split-y),
    stroke: 1.25pt + p.blue,
  )
  circle((mid, split-y), radius: 0.055, fill: p.blue, stroke: none)
  send((mid, split-y), (stop, split-y), paint: p.blue)
  content(
    (mid - 0.18, 0.37),
    t(
      global-kv,
      size: fs.note,
      fill: p.blue,
    ),
    anchor: "east",
  )
  send((mid, split-y), (mid, 3.58), (right - 0.53, 3.58), paint: p.peach)

  let local = right + edge + 1.45
  cell(local, split-y, [KV], p.peach, half: 0.40)
  send((local - 0.41, split-y), (right + edge + 0.08, split-y), paint: p.peach)
  content((local + 0.12, 2.18), t(
    tr[本层近期][Layer-local],
    size: fs.note,
    fill: p.peach,
  ))
  // Warm-up and subsequent decoding fill each layer's own window.
  circle((right, 1.31), radius: 0.05, fill: p.peach, stroke: none)
  send((right, 1.31), (local, 1.31), (local, 1.12), paint: p.peach)
})
