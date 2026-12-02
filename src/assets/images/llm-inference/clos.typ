#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// One leaf switch, seven servers below it, uplinks to the spine above.
// Left 1:1: seven downlinks, seven uplinks. Right 1:7: seven downlinks share
// one uplink; when all-to-all makes every server send out at once (incast),
// that uplink's queue fills.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 1.4pt,
  ))

  let leaf(ox, ups, title) = {
    let sp = 0.86 // server pitch
    let w = 7 * sp
    content((ox + w / 2, 6.3), anchor: "south", t(title, size: fs.title))
    // spine
    rect(
      (ox, 4.9),
      (ox + w, 5.6),
      radius: 0.08,
      fill: palette.mauve.transparentize(82%),
      stroke: (paint: palette.mauve, thickness: 1.6pt),
    )
    content((ox + w / 2, 5.25), t(tr[上层交换机][Spine], size: fs.label))
    // leaf
    rect(
      (ox, 2.3),
      (ox + w, 3.0),
      radius: 0.08,
      fill: palette.teal.transparentize(82%),
      stroke: (paint: palette.teal, thickness: 1.6pt),
    )
    content((ox + w / 2, 2.65), t(tr[叶子交换机][Leaf switch], size: fs.label))
    // servers + downlinks
    for i in range(7) {
      let x = ox + sp / 2 + i * sp
      rect(
        (x - 0.3, 0),
        (x + 0.3, 0.6),
        radius: 0.06,
        fill: palette.blue.transparentize(80%),
        stroke: (paint: palette.blue, thickness: 1.2pt),
      )
      line(
        (x, 0.6),
        (x, 2.3),
        mark: (end: "stealth"),
        stroke: (paint: palette.blue, thickness: 1.6pt),
      )
    }
    content((ox + w / 2, -0.15), anchor: "north", t(
      tr[7 台服务器同时往外发][7 servers sending at once],
      size: fs.note,
      fill: palette.subtext0,
    ))
    // uplinks
    if ups == 7 {
      for i in range(7) {
        let x = ox + sp / 2 + i * sp
        line(
          (x, 3.0),
          (x, 4.9),
          mark: (end: "stealth"),
          stroke: (paint: palette.green, thickness: 1.6pt),
        )
      }
      content((ox + w + 0.2, 3.95), anchor: "west", t(
        tr[7 条上行\ 各走各的][7 uplinks,\ one each],
        size: fs.note,
        fill: palette.green.darken(10%),
      ))
    } else {
      let x = ox + w / 2
      line(
        (x, 3.0),
        (x, 4.9),
        mark: (end: "stealth"),
        stroke: (paint: palette.red, thickness: 3pt),
      )
      // the queue in front of the single uplink
      for k in range(6) {
        let qx = x - 0.73 - k * 0.36
        rect(
          (qx, 3.2),
          (qx + 0.28, 3.6),
          fill: palette.red.transparentize(30%),
          stroke: none,
        )
      }
      content((x - 0.45, 3.75), anchor: "south-east", t(
        tr[队列堆满\ （incast）][Queue fills\ (incast)],
        size: fs.note,
        fill: palette.red,
      ))
      content((ox + w + 0.2, 3.95), anchor: "west", t(
        tr[7 条挤\ 1 条上行][7 share\ 1 uplink],
        size: fs.note,
        fill: palette.red,
      ))
    }
  }

  // the second panel starts after the first panel's side note, and far
  // enough right that its queue label (which hangs left of the uplink) clears it
  let note1 = tw(tr[7 条上行\ 各走各的][7 uplinks,\ one each], size: fs.note)
  let qlab = tw(tr[队列堆满\ （incast）][Queue fills\ (incast)], size: fs.note)
  let overhang = calc.max(0, qlab - (7 * 0.86 / 2 - 0.45))
  let ox2 = 7 * 0.86 + 0.2 + note1 + 0.4 + overhang
  leaf(0, 7, tr[收敛比 1:1][Non-blocking 1:1])
  leaf(ox2, 1, tr[收敛比 1:7][Oversubscribed 1:7])
})
