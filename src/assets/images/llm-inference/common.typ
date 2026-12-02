// Shared setup for the llm-inference figures.
//
// The posts are Chinese-only, so every label is Chinese except proper nouns,
// abbreviations the text itself uses (TP, KV, HBM ...) and units. Maple Mono NF
// is the only font in the build that carries CJK glyphs, so all text uses it.
#import "../config.typ": *
#import "../dependencies.typ": cetz

#let font = "Maple Mono NF"

// Type scale shared by every figure in the series. Pick the size by what the
// text does, never by what fits:
//   title    panel or column headings inside a figure
//   label    text in boxes and nodes, row/column headers, formulas
//   note     legends, annotations, sub-labels, axis titles, value callouts
//   tick     axis tick values and small indices
//   callout  the one number or word a figure points at, operator glyphs
// Figures should fit the 736px column (552pt incl. margins) so these sizes
// show as written; wider ones are scaled down with their text.
#let fs = (title: 18pt, label: 15pt, note: 13pt, tick: 12pt, callout: 20pt)

// Text metrics for centring labels in boxes:
// - Maple Mono gives CJK glyphs a 1.2em advance with the ink centred in it,
//   but Typst's automatic CJK-Latin spacing trims 0.2em off a trailing CJK
//   glyph, so a centred box sat 0.1em left of the ink. Labels already carry
//   explicit spaces between CJK and Latin, so the automatic spacing goes.
// - The box spans baseline to 0.75em, centred at 0.375em: Latin capitals
//   centre at 0.365em and CJK ink at about 0.38em, so both land within 0.01em
//   of the box centre.
#let text-metrics = (
  cjk-latin-spacing: none,
  top-edge: 0.75em,
  bottom-edge: "baseline",
)

#let fig = body => {
  set text(font: font, size: fs.label, ..text-metrics)
  body
}

// Text in the figure font; `t(body)` keeps call sites short.
#let t(body, size: fs.label, fill: auto, weight: "regular") = {
  let palette = get-theme-palette()
  text(
    font: font,
    size: size,
    fill: if fill == auto { palette.text } else { fill },
    weight: weight,
    ..text-metrics,
    body,
  )
}


// ---- layout helpers: size things from their text instead of hard-coding.
// All of them need `context` (wrap the canvas in `#context cetz.canvas(...)`).

// Width / height of a label in canvas units (cm).
#let tw(body, size: fs.label) = measure(t(body, size: size)).width.cm()
#let th(body, size: fs.label) = measure(t(body, size: size)).height.cm()

// A label wrapped to at most `w` cm. Short labels keep their natural width,
// long ones (usually the English version) break at spaces.
#let wrap(body, w, size: fs.note, fill: auto, align: left) = {
  let natural = tw(body, size: size)
  let width = calc.min(natural, w) * 1cm + 0.5pt
  block(width: width, std.align(align, t(body, size: size, fill: fill)))
}

// Running x positions for a row of items whose widths are known:
// lay-out-row((2.1, 3.4, 1.0), gap: 0.6) -> (0, 2.7, 6.7)
#let lay-out-row(widths, gap: 0.6, start: 0) = {
  let xs = ()
  let x = start
  for w in widths {
    xs.push(x)
    x += w + gap
  }
  xs
}

// x positions for a one-line legend: each item is a swatch plus its label.
#let legend-xs(
  labels,
  size: fs.note,
  swatch: 0.6,
  gap: 0.8,
  start: 0,
) = lay-out-row(
  labels.map(l => swatch + tw(l, size: size)),
  gap: gap,
  start: start,
)

// A label for a constrained cell. It keeps the series type scale: cells are
// sized to their text, so text is never shrunk to fit. `width` and `padding`
// stay in the signature for the call sites.
#let fit-label(body, width, size: fs.label, padding: 8pt, fill: auto) = t(
  body,
  size: size,
  fill: fill,
)
