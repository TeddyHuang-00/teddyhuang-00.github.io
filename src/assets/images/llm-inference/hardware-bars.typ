#import "common.typ": *

#let p = get-theme-palette()

// Vendor identity colours: NVIDIA / AMD / Google / Huawei.
#let vendor-colors = (
  rgb("#76b900"),
  rgb("#ed402d"),
  rgb("#4285f4"),
  rgb("#cb1755"),
)

// ---- geometry (article column width) ---------------------------------------
#let max-label-w = 150pt
#let label-gap = 12pt
#let bar-w = 270pt
#let fig-w = 530pt
#let value-gap = 6pt
#let bar-h = 18pt
#let group-gap = 40pt

// Fixed-decimal string; `str` drops trailing zeros, so pad them back.
#let fixed(n, digits) = {
  let s = str(calc.round(n, digits: digits))
  let parts = s.split(".")
  let int = parts.at(0)
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  if digits == 0 {
    int
  } else {
    int + "." + frac + "0" * calc.max(0, digits - frac.len())
  }
}

#let grouped(n) = {
  let s = str(int(calc.round(n)))
  let out = ""
  for i in range(s.len()) {
    if i > 0 and calc.rem(s.len() - i, 3) == 0 { out += "," }
    out += s.at(i)
  }
  out
}

// >=100 integer, >=10 one decimal, <10 three significant digits.
#let fmt(n) = {
  if n >= 100 {
    grouped(n)
  } else if n >= 10 {
    fixed(n, 1)
  } else if n >= 1 {
    fixed(n, 2)
  } else if n >= 0.1 {
    fixed(n, 3)
  } else {
    fixed(n, 4)
  }
}

#let max-of(values) = (
  values.filter(v => v != none).map(v => v.at(0)).fold(0, calc.max)
)

// One width rule for every bar: value / row maximum, same floor everywhere.
#let bar-width(n, max) = calc.max(1.5pt, n / max * bar-w)

// The one bar style every figure draws: outline + 78% transparent fill.
// Diagonal hatch is drawn per bar because Typst's `tiling` leaves seams on
// 45-degree fills. Colour keeps device identity; texture marks derived values.
// `open` leaves the tail unsealed: the body stops 8pt short, keeps only its
// top/bottom/left edges, and a solid 7pt-wide arrowhead in the bar colour
// sits in the reserve (1pt clear of the body), so the bar reads as "still
// extending right" (a lower bound).
#let plot-bar(w, color, hatch: false, height: bar-h, open: false) = {
  let inset = 0.7pt
  let arrow-w = calc.min(7pt, w)
  let body-w = if open { calc.max(0pt, w - 8pt) } else { w }
  box(width: w, height: height, {
    place(block(
      width: body-w,
      height: height,
      fill: color.transparentize(78%),
      stroke: if open { none } else { (paint: color, thickness: 1.4pt) },
      clip: true,
      {
        if hatch {
          let n = int(body-w.pt() / 6) + 8
          for i in range(n) {
            let x = i * 6pt - 24pt
            place(line(
              start: (x, height),
              end: (x + height, 0pt),
              stroke: 1.2pt + color,
            ))
          }
        }
      },
    ))
    if open {
      let y-top = inset
      let y-bot = height - inset
      // No right edge: the arrowhead caps the body instead.
      place(line(
        start: (inset, y-top),
        end: (body-w, y-top),
        stroke: 1.4pt + color,
      ))
      place(line(
        start: (inset, y-bot),
        end: (body-w, y-bot),
        stroke: 1.4pt + color,
      ))
      place(line(
        start: (inset, y-top),
        end: (inset, y-bot),
        stroke: 1.4pt + color,
      ))
      place(
        // 1pt break so the solid head does not melt into the hatch texture.
        dx: calc.min(body-w + 1pt, calc.max(0pt, w - arrow-w)),
        polygon(
          fill: color,
          (0pt, 0pt),
          (arrow-w, height / 2),
          (0pt, height),
        ),
      )
    }
  })
}

// Plain text of a label, so it can be measured and split at the `·` separator.
#let plain(c) = {
  if c.has("text") {
    c.text
  } else if c.has("children") {
    c.children.map(plain).join("")
  } else {
    " "
  }
}

// One line if it fits; otherwise split at `·`, else at the word boundary that
// keeps the two lines narrowest. Never more than two lines.
#let title-lines(title, width) = {
  let s = plain(title).trim()
  let fits(line) = measure(t(line, size: fs.label)).width <= width
  if fits(s) {
    (s,)
  } else {
    let parts = s.split("·").map(part => part.trim())
    if parts.len() == 2 and fits(parts.at(0)) and fits(parts.at(1)) {
      parts
    } else {
      let words = s.split(" ").filter(word => word != "")
      let best = none
      for i in range(1, words.len()) {
        let first = words.slice(0, i).join(" ")
        let second = words.slice(i).join(" ")
        if fits(first) and fits(second) {
          let score = calc.max(
            measure(t(first, size: fs.label)).width,
            measure(t(second, size: fs.label)).width,
          )
          if best == none or score < best.at(0) {
            best = (score, (first, second))
          }
        }
      }
      if best == none {
        // Fallback for a single over-long word: hard split in half.
        let mid = calc.floor(s.len() / 2)
        (s.slice(0, mid), s.slice(mid))
      } else {
        best.at(1)
      }
    }
  }
}

// Bar plus its value, value sitting 6pt past the bar's tail.
#let bar-row(item, max, color) = {
  if item == none {
    block(
      width: bar-w,
      height: bar-h,
      align(left + horizon, box(width: 16pt, height: 1.4pt, fill: p.overlay1)),
    )
  } else {
    let (n, est) = item.slice(0, 2)
    let label = if item.len() > 2 { item.at(2) } else { fmt(n) }
    let open = item.len() > 3 and item.at(3)
    let w = bar-width(n, max)
    block(
      width: bar-w,
      height: bar-h,
      align(left + horizon, grid(
        columns: (w, auto),
        column-gutter: value-gap,
        align: left + horizon,
        plot-bar(w, color, hatch: est, open: open), t(label, size: fs.label),
      )),
    )
  }
}

#let metric(title, values, label-w) = {
  let lines = title-lines(title, label-w)
  let max = max-of(values)
  grid(
    columns: (label-w, bar-w),
    column-gutter: label-gap,
    align: left + top,
    block(
      width: label-w,
      height: if lines.len() == 1 { bar-h } else { auto },
      align(left + horizon, stack(
        spacing: 2pt,
        ..lines.map(line => t(line, size: fs.label)),
      )),
    ),
    stack(
      spacing: 4pt,
      ..values
        .enumerate()
        .map(((i, item)) => bar-row(item, max, vendor-colors.at(i))),
    ),
  )
}

// Equal values must draw equal bars. Runs on every compile; the widths are
// exposed as metadata as well, for `typst query`.
#let bar-checks(specs) = {
  let checks = ()
  for (title, _cap, values) in specs {
    let max = max-of(values)
    let items = values.filter(v => v != none)
    for i in range(items.len()) {
      for j in range(i + 1, items.len()) {
        let a = items.at(i).at(0)
        let b = items.at(j).at(0)
        if a == b {
          let wa = bar-width(a, max)
          let wb = bar-width(b, max)
          assert(
            wa == wb,
            message: "equal values drew unequal bars: "
              + str(wa.pt())
              + "pt vs "
              + str(wb.pt())
              + "pt",
          )
          checks.push((
            row: plain(title),
            value: a,
            first: wa.pt(),
            second: wb.pt(),
          ))
        }
      }
    }
  }
  checks
}

#let hardware-grid(devices, legend, specs) = context {
  let label-w = calc.min(
    max-label-w,
    specs
      .map(((title, _cap, _values)) => measure(t(title, size: fs.label)).width)
      .fold(0pt, calc.max),
  )

  let legend-item(swatch, label) = grid(
    columns: (auto, auto),
    column-gutter: 5pt,
    align: left + horizon,
    swatch, t(label, size: fs.note, fill: p.subtext0),
  )

  block(width: fig-w, {
    [#metadata(bar-checks(specs)) <hardware-bars-check>]
    // One device legend: swatch plus plain name, never coloured outline text.
    grid(
      columns: (1fr,) * devices.len(),
      column-gutter: 12pt,
      align: left + horizon,
      ..devices
        .zip(vendor-colors)
        .map(((name, color)) => box[#box(
            baseline: 1.5pt,
            plot-bar(11pt, color, height: 11pt),
          )#h(5pt)#t(name, size: fs.note, fill: p.subtext0)]),
    )
    v(6pt)
    // Style legend, all three items on one row.
    grid(
      columns: (auto, auto, auto),
      column-gutter: 18pt,
      align: left + horizon,
      legend-item(plot-bar(16pt, p.subtext0), legend.at(0)),
      legend-item(plot-bar(16pt, p.subtext0, hatch: true), legend.at(1)),
      legend-item(
        box(width: 16pt, height: 1.4pt, fill: p.overlay1),
        tr[短横：来源未给][Dash: not given],
      ),
    )
    // A figure that uses open bars adds its own third legend entry.
    if legend.len() > 2 {
      v(5pt)
      legend-item(
        plot-bar(24pt, p.subtext0, hatch: true, open: true),
        legend.at(2),
      )
    }
    v(22pt)
    for (i, (title, _cap, values)) in specs.enumerate() {
      // `_cap` is unused: every row normalises to its own maximum.
      metric(title, values, label-w)
      if i < specs.len() - 1 { v(group-gap) }
    }
  })
}
