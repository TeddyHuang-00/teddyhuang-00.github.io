#import "../config.typ": *
#import "../dependencies.typ": cetz

#show: typst-image
#let palette = get-theme-palette()

#cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.2pt))

  let lab(x, y, body, anchor: "center") = content((x, y), text(size: 14pt, body), anchor: anchor)
  let R(x, y, w, h, fill: palette.surface0, paint: palette.overlay0, th: 1pt) = rect(
    (x, y), (x + w, y + h), fill: fill, stroke: (paint: paint, thickness: th), radius: 3pt,
  )

  // ---------- left: rack power on a log axis ----------
  let xa = 5.1
  let xp(kw) = xa + 2.35 * calc.log(kw, base: 10)

  // air-cooled envelope
  R(xa, 4.0, xp(30) - xa, 4.9, fill: palette.green.transparentize(86%), paint: palette.green.transparentize(60%), th: 0.8pt)
  lab(6.7, 8.62, [air-cooled zone])

  line((xa, 4.0), (11.2, 4.0), mark: (end: ">"))
  for (v, name) in ((1, "1"), (10, "10"), (100, "100")) {
    line((xp(v), 3.93), (xp(v), 4.0), stroke: (paint: palette.overlay0, thickness: 0.6pt))
    lab(xp(v), 3.8, name, anchor: "north")
    line((xp(v), 4.0), (xp(v), 8.7), stroke: (paint: palette.overlay0, thickness: 0.5pt, dash: "dotted"))
  }
  lab(8.3, 3.25, [rack power (kW, log)])

  let rows = (
    (8.2, 8, "industry avg < 8 kW"),
    (7.3, 10.2, "DGX H100 10.2 kW"),
    (6.4, 14.3, "DGX B200 14.3 kW"),
    (5.5, 30, "facility limit 30 kW"),
    (4.6, 264, "NVL72 264 kW installed"),
  )
  for (y, kw, name) in rows {
    lab(4.95, y, name, anchor: "east")
    line((5.05, y), (xp(kw) - 0.12, y), stroke: (paint: palette.overlay0, thickness: 0.6pt, dash: "dotted"))
    circle((xp(kw), y), radius: 0.1, fill: palette.blue, stroke: none)
  }

  // ---------- right: power path and coolant loop ----------
  lab(13.4, 8.9, [power path], anchor: "south-west")
  lab(17.5, 8.9, [cold plate loop], anchor: "south-west")

  let ps = ("transformer", "UPS", "PDU", "rPDU", "PSU")
  for (i, name) in ps.enumerate() {
    let y = 8.0 - i * 0.9
    R(13.4, y - 0.28, 2.8, 0.56, fill: palette.surface0)
    lab(14.8, y, name)
    if i < 4 { line((14.8, y - 0.28), (14.8, y - 0.62), mark: (end: ">")) }
  }

  let cs = ("cold plate", "CDU", "dry cooler")
  for (i, name) in cs.enumerate() {
    let y = 8.0 - i * 0.9
    R(17.5, y - 0.28, 2.7, 0.56, fill: palette.blue.transparentize(80%), paint: palette.blue)
    lab(18.85, y, name)
    if i < 2 { line((18.85, y - 0.28), (18.85, y - 0.62), mark: (end: ">")) }
  }

  // warm return: dry cooler -> back to the cold plate
  line((20.2, 6.2), (20.42, 6.2), (20.42, 8.0), (20.22, 8.0),
    mark: (end: ">"), stroke: (paint: palette.red, thickness: 1pt, dash: "dashed"))

  lab(13.4, 3.95, [2 feeds, N+1], anchor: "west")
  lab(17.5, 3.95, [closed water loop], anchor: "west")
})
