#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Ring all-reduce time against message size, log-log:
//   T = 2(N-1) (alpha + S / (N B)).
// Small messages sit on the flat floor (fixed round trips, "how many hops");
// large ones on the slope (bytes over bandwidth, "how long to move"). The
// knee is put at 4 MB for illustration; the time axis has no numbers on
// purpose, only the shape matters. Markers: decode's 524 kB message and
// prefill's 64 MiB message from the text.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let knee = 4e6
  let lt(s) = calc.log(1 + s / knee) // log10 of time, floor = 0
  let w = 12.0
  let hgt = 6.0
  let sx(s) = (calc.log(s) - 3) / 6 * w // 1 kB .. 1 GB
  let ymin = -0.7
  let ymax = 2.6
  let sy(v) = (v - ymin) / (ymax - ymin) * hgt
  let lsz = fs.label

  // axes
  line(
    (0, 0),
    (w + 0.4, 0),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.6pt),
  )
  line(
    (0, 0),
    (0, hgt + 0.4),
    mark: (end: "stealth"),
    stroke: (paint: palette.subtext0, thickness: 1.6pt),
  )
  content((w / 2, -0.95), anchor: "north", t(
    tr[消息大小（对数刻度）][Message size (log scale)],
    size: lsz,
    fill: palette.subtext0,
  ))
  content((-0.1, hgt + 0.55), anchor: "south-west", t(
    tr[一次 all-reduce 的时间（对数刻度）][Time per all-reduce (log scale)],
    size: lsz,
    fill: palette.subtext0,
  ))
  for (s, lab) in ((1e3, [1 KB]), (1e6, [1 MB]), (1e9, [1 GB])) {
    line((sx(s), 0), (sx(s), -0.15), stroke: (
      paint: palette.subtext0,
      thickness: 1.4pt,
    ))
    content((sx(s), -0.25), anchor: "north", t(
      lab,
      size: fs.note,
      fill: palette.subtext0,
    ))
  }

  // the two asymptotes
  line((0, sy(0)), (w, sy(0)), stroke: (
    paint: palette.red.transparentize(30%),
    thickness: 1.4pt,
    dash: "dashed",
  ))
  let s0 = knee // the slope asymptote starts where it meets the floor
  line(
    (sx(s0), sy(calc.log(s0 / knee))),
    (w, sy(calc.log(1e9 / knee))),
    stroke: (
      paint: palette.blue.transparentize(30%),
      thickness: 1.4pt,
      dash: "dashed",
    ),
  )

  // the curve
  let pts = range(0, 61).map(i => {
    let s = calc.pow(10, 3 + i / 10)
    (sx(s), sy(lt(s)))
  })
  line(..pts, stroke: (paint: palette.text, thickness: 2.6pt))

  // region names: the floor one sits under its line, the slope one above-left of the curve
  let kx = sx(knee)
  content((0.4, sy(0) - 0.3), anchor: "north-west", t(
    tr[延迟主导：走几轮][Latency-bound: number of rounds],
    size: lsz,
    fill: palette.red,
  ))
  content((sx(2e8) - 0.4, sy(lt(2e8)) + 0.4), anchor: "south-east", t(
    tr[带宽主导：搬多久][Bandwidth-bound: time to move],
    size: lsz,
    fill: palette.blue,
  ))

  // the two messages from the text
  let mark(s, col, body, anchor, dx, dy) = {
    let p = (sx(s), sy(lt(s)))
    circle(p, radius: 0.13, fill: col, stroke: none)
    content((p.at(0) + dx, p.at(1) + dy), anchor: anchor, t(
      body,
      size: fs.note,
      fill: col,
    ))
  }
  mark(
    524e3,
    palette.red,
    tr[解码 524 kB][decode 524 kB],
    "south-east",
    0.3,
    0.3,
  )
  mark(
    64 * calc.pow(2, 20),
    palette.blue,
    tr[预填充 64 MiB][prefill 64 MiB],
    "west",
    0.3,
    -0.1,
  )
})
