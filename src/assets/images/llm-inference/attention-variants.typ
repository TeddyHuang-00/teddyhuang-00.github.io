#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Eight query heads on top; below them, what each scheme keeps per token.
// MHA: one K/V set per head. GQA: four heads share a set. MLA: one compressed
// latent for all heads, consumed through head-specific projections.
// The MHA/GQA numbers are Llama 3 8B; the MLA number is DeepSeek-V3.
#let draw-variants(with-mqa: false) = context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let qs = 0.5
  let qg = 0.12
  let pw = 8 * qs + 7 * qg
  let qy = 0
  let ky = -2.0
  let kh = 1.8
  let panels = (
    (
      [MHA],
      tr[每个头一套][one set per head],
      tr[每词元 512 KiB][512 KiB per token],
      tr[Llama 3 8B 若不分组][Llama 3 8B, if ungrouped],
      "per-head",
    ),
    (
      [GQA],
      tr[四个头共用一套][four heads share a set],
      tr[每词元 128 KiB][128 KiB per token],
      [Llama 3 8B],
      "shared",
    ),
    (
      [MLA],
      tr[只存一条压缩摘要][one compressed latent],
      tr[每词元 68.6 KiB][68.6 KiB per token],
      [DeepSeek-V3],
      "latent",
    ),
  )
  if with-mqa {
    panels.insert(2, (
      [MQA],
      tr[所有头共用一套][one set for all heads],
      tr[每词元 16 KiB][16 KiB per token],
      tr[Llama 3 8B 若全部共享][Llama 3 8B, if fully shared],
      "all-shared",
    ))
  }
  // panels sit far enough apart that their widest label never touches the next
  let widest = calc.max(..panels.map(((n, s, b, m, k)) => calc.max(
    tw(s, size: fs.note),
    tw(b, size: fs.label),
    tw(m, size: fs.tick),
  )))
  let pitch = calc.max(pw, widest) + 1.2

  let head-x(ox, i) = ox + i * (qs + qg)

  let panel(ox, offset, name, sub, bytes, model, kind) = {
    let qy = qy + offset
    let ky = ky + offset
    for i in range(8) {
      rect(
        (head-x(ox, i), qy - qs / 2),
        (head-x(ox, i) + qs, qy + qs / 2),
        radius: 0.06,
        fill: palette.blue.transparentize(80%),
        stroke: (paint: palette.blue, thickness: 1.6pt),
      )
    }
    let kv(a, b, y0, y1) = rect(
      (a, y0),
      (b, y1),
      radius: 0.06,
      fill: palette.peach.transparentize(78%),
      stroke: (paint: palette.peach, thickness: 1.6pt),
    )
    let link(x, y) = line((x, qy - qs / 2 - 0.05), (x, y), stroke: (
      paint: palette.overlay1,
      thickness: 1.2pt,
    ))
    if kind == "per-head" {
      for i in range(8) {
        let cx = head-x(ox, i) + qs / 2
        link(cx, ky + kh / 2)
        kv(head-x(ox, i), head-x(ox, i) + qs, ky - kh / 2, ky + kh / 2)
      }
    } else if kind == "shared" {
      for j in range(2) {
        let a = head-x(ox, 4 * j)
        let b = head-x(ox, 4 * j + 3) + qs
        for i in range(4) {
          link(head-x(ox, 4 * j + i) + qs / 2, ky + kh / 2)
        }
        kv(a, b, ky - kh / 2, ky + kh / 2)
      }
    } else if kind == "all-shared" {
      for i in range(8) {
        link(head-x(ox, i) + qs / 2, ky + kh / 2)
      }
      kv(ox, ox + pw, ky - kh / 2, ky + kh / 2)
    } else {
      // all heads read from the same compressed latent
      for i in range(8) {
        line(
          (ox + pw / 2, ky + 0.3),
          (head-x(ox, i) + qs / 2, qy - qs / 2 - 0.05),
          stroke: (paint: palette.overlay1, thickness: 1.2pt, dash: "dashed"),
        )
      }
      kv(ox, ox + pw, ky - 0.3, ky + 0.3)
    }
    content((ox + pw / 2, qy + 1.25), anchor: "south", t(name, size: fs.title))
    content((ox + pw / 2, qy + 0.5), anchor: "south", t(
      sub,
      size: fs.note,
      fill: palette.subtext0,
    ))
    content((ox + pw / 2, ky - kh / 2 - 0.3), anchor: "north", t(
      bytes,
      size: fs.label,
      fill: palette.peach.darken(10%),
    ))
    content((ox + pw / 2, ky - kh / 2 - 1.0), anchor: "north", t(
      model,
      size: fs.tick,
      fill: palette.subtext0,
    ))
  }

  for (i, args) in panels.enumerate() {
    let column = if with-mqa { calc.rem(i, 2) } else { i }
    let row = if with-mqa { calc.floor(i / 2) } else { 0 }
    panel(column * pitch, -7.0 * row, ..args)
  }

  // row legend on the left
  content((-0.35, qy), anchor: "east", t(
    tr[头][Heads],
    size: fs.note,
    fill: palette.blue,
  ))
  content((-0.35, ky), anchor: "east", t(
    tr[存下的\ $K$ 和 $V$][Stored\ $K$ and $V$],
    size: fs.note,
    fill: palette.peach.darken(10%),
  ))
})

#draw-variants()
