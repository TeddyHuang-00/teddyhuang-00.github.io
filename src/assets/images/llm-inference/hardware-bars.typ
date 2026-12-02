#import "common.typ": *
#let p = get-theme-palette()
#let vendor-colors = (
  rgb("#76b900"),
  rgb("#ed402d"),
  rgb("#4285f4"),
  rgb("#cb1755"),
)

#let metric(title, cap, values, colors) = context cetz.canvas({
  import cetz.draw: *
  content((0, 0.68), t(title, size: 17pt), anchor: "west")
  line((0, 0.29), (0, -2.50), stroke: 0.8pt + p.overlay0)
  for (i, item) in values.enumerate() {
    let color = colors.at(i)
    let y = -i * 0.70
    if item == none {
      content((0.15, y), t([—], size: 15pt, fill: p.overlay1), anchor: "west")
    } else {
      let (n, est) = item.slice(0, 2)
      let label = if item.len() > 2 { item.at(2) } else { [#str(n)] }
      let end = n / cap * 4.75
      rect(
        (0, y - 0.19),
        (end, y + 0.19),
        fill: if est { color.transparentize(95%) } else {
          color.transparentize(33%)
        },
        stroke: (
          paint: color,
          thickness: 1.35pt,
          dash: if est { "dashed" } else { "solid" },
        ),
      )
      content((end + 0.13, y), t(label, size: 14pt), anchor: "west")
    }
  }
  content((6.02, -2.48), [])
})
\n#let hardware-grid(names, legend, specs) = {
  align(center, grid(
    columns: (auto,) * names.len(), column-gutter: 12pt, align: center
      + horizon,
    ..names
      .zip(vendor-colors)
      .map(((name, color)) => box(
        inset: (x: 5pt, y: 4pt),
        stroke: 1.1pt + color,
        radius: 3pt,
        fill: color.transparentize(86%),
        t(name, size: 15pt),
      )),
  ))
  v(6pt)
  align(center, t(legend, size: 13pt))
  v(12pt)
  grid(
    columns: (auto, auto), column-gutter: 15pt, row-gutter: 12pt,
    align: left + top,
    ..specs.map(((title, cap, values)) => metric(
      title,
      cap,
      values,
      vendor-colors,
    )),
  )
}
