// Shared setup for the llm-inference figures.
//
// The posts are Chinese-only, so every label is Chinese except proper nouns,
// abbreviations the text itself uses (TP, KV, HBM ...) and units. Maple Mono NF
// is the only font in the build that carries CJK glyphs, so all text uses it.
#import "../config.typ": *
#import "../dependencies.typ": cetz

#let font = "Maple Mono NF"

#let fig = body => {
  set text(font: font, size: 18pt)
  body
}

// Text in the figure font; `t(body)` keeps call sites short.
#let t(body, size: 18pt, fill: auto, weight: "regular") = {
  let palette = get-theme-palette()
  text(font: font, size: size, fill: if fill == auto { palette.text } else { fill }, weight: weight, body)
}
