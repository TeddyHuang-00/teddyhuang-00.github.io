#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// The three limits of one card, with the H100 figure for each, and under
// each limit the techniques from this post that work against it.
// Quantization appears twice: it shrinks what is stored and what is moved.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  let hsz = fs.title
  let nsz = fs.note
  let csz = fs.label
  let gap = 0.6
  let chip-pad = 0.4
  let chip-g = 0.22

  let cols = (
    (
      tr[容量][Capacity],
      [80 GB HBM],
      palette.blue,
      (
        tr[GQA / MLA][GQA / MLA],
        tr[分页注意力][PagedAttention],
        tr[滑动窗口][Sliding\ window],
        tr[量化][Quantization],
      ),
    ),
    (
      tr[带宽][Bandwidth],
      [3.35 TB/s],
      palette.peach,
      (
        tr[量化][Quantization],
        tr[批处理][Batching],
        tr[推测解码][Speculative\ decoding],
        [MoE],
      ),
    ),
    (
      tr[片上存储][On-chip\ storage],
      tr[每个 SM 228 KiB][228 KiB per SM],
      palette.green,
      (
        tr[内核融合][Kernel\ fusion],
        [FlashAttention],
      ),
    ),
  )
  // each column as wide as its widest text
  let widths = cols.map(((h, n, _, chips)) => (
    calc.max(tw(h, size: hsz), tw(n, size: nsz), ..chips.map(c => tw(
      c,
      size: csz,
    )))
      + 0.8
  ))
  let xs = lay-out-row(widths, gap: gap)
  // heights follow the text, so a two-line English label still fits
  let chip-h(c) = th(align(center, c), size: csz) + chip-pad
  let column-h(chips) = chips.map(chip-h).sum() + (chips.len() - 1) * chip-g
  let head-h = calc.max(..cols.map(c => th(align(center, c.at(0)), size: hsz)))
  let num-h = th(cols.at(0).at(1), size: nsz)
  let hh = head-h + num-h + 0.75 // header height
  let bottom = -hh - 0.3 - calc.max(..cols.map(c => column-h(c.at(3)))) - 0.2

  for (i, (head, num, col, chips)) in cols.enumerate() {
    let x = xs.at(i)
    let w = widths.at(i)
    // the limit itself
    rect(
      (x, -hh),
      (x + w, 0),
      radius: 0.15cm,
      fill: col.transparentize(70%),
      stroke: (paint: col, thickness: 2pt),
    )
    content((x + w / 2, -0.3 - head-h / 2), t(align(center, head), size: hsz))
    content((x + w / 2, -hh + 0.3 + num-h / 2), t(
      num,
      size: nsz,
      fill: col.darken(20%),
    ))
    // a light column frame holds the techniques
    rect(
      (x, bottom),
      (x + w, -hh - 0.15),
      radius: 0.15cm,
      fill: col.transparentize(93%),
      stroke: (paint: col.transparentize(50%), thickness: 1.2pt),
    )
    let top = -hh - 0.3
    for c in chips {
      let h = chip-h(c)
      rect(
        (x + 0.2, top - h),
        (x + w - 0.2, top),
        radius: 0.1cm,
        fill: palette.background,
        stroke: (paint: col, thickness: 1.4pt),
      )
      content((x + w / 2, top - h / 2), t(align(center, c), size: csz))
      top -= h + chip-g
    }
  }
})
