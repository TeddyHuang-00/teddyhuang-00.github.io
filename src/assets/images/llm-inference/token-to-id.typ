#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (paint: palette.text, cap: "round", join: "round", thickness: 1.6pt))

  let cjk = "Maple Mono NF"
  let mono = "Maple Mono NF"
  let tsz = 21pt
  let nsz = 18pt
  let lsz = 15pt
  let pad = 0.34
  let gap = 0.46
  let bh = 1.15
  // 空格占位：框内左侧留一段空白，␣ 摆在这段空白中间
  let lead = 0.82
  // ␣ 的字形很小且贴着基线，放大之后要上移，才落在方框正中
  let sp = 60pt
  let spo = sp.cm() * 0.336

  // o200k_base 对「今天 我们去公园吧」的真实切分
  let toks = ("今天", "␣我", "们", "去", "公", "园", "吧")
  let ids = ("47256", "30944", "13932", "13817", "5312", "37075", "18208")

  // 空格用 ␣ 画：只有等宽字体带这个字形，汉字回落到 CJK 字体
  let lab(t) = text(font: (mono, cjk), size: tsz, fill: palette.text, t)
  let body(t) = t.replace("␣", "")

  let tw(t) = measure(lab(t)).width.cm()
  let nw(t) = measure(text(size: nsz, font: mono, t)).width.cm()

  // 每列宽 = 方框与编号里更宽的那个；方框本身只按词元宽度画
  let cols = range(toks.len()).map(i => {
    let t = toks.at(i)
    let l = if t.starts-with("␣") { lead } else { 0 }
    let bw = l + tw(body(t)) + 2 * pad
    let w = calc.max(bw, nw(ids.at(i)) + 0.14)
    (bw: bw, w: w, lead: l)
  })

  let xs = ()
  let x = 0
  for c in cols {
    xs.push(x)
    x += c.w + gap
  }

  for (i, t) in toks.enumerate() {
    let c = cols.at(i)
    let bx = xs.at(i) + (c.w - c.bw) / 2
    let cx = xs.at(i) + c.w / 2
    // 字的中心：有空格占位时右移 lead
    let tx = bx + c.lead + pad + tw(body(t)) / 2

    // 原句：同一串字在切点处断开，切口用短竖线标出
    content((tx, 1.5), anchor: "center", text(font: cjk, size: tsz, fill: palette.text, body(t)))

    rect(
      (bx, -bh / 2),
      (bx + c.bw, bh / 2),
      radius: 0.1cm,
      fill: palette.peach.transparentize(86%),
      stroke: (paint: palette.peach, thickness: 2pt),
    )
    if c.lead > 0 {
      content((bx + lead / 2, spo), anchor: "center", text(font: mono, size: sp, fill: palette.subtext0, "␣"))
    }
    content((tx, 0), anchor: "center", lab(body(t)))

    if i < toks.len() - 1 {
      line(
        (xs.at(i) + c.w + gap / 2, 1.0),
        (xs.at(i) + c.w + gap / 2, 0.18),
        stroke: (paint: palette.overlay1, thickness: 1.2pt),
      )
    }

    content((cx, -1.15), anchor: "center", text(size: nsz, font: mono, fill: palette.blue, ids.at(i)))
  }

  // 左侧行标签，右端对齐同一条线，竖着看是三件事
  for (y, t) in ((1.5, tr[原句][Text]), (0, tr[切块][Tokens]), (-1.15, tr[编号][IDs])) {
    content((-0.45, y), anchor: "east", text(font: cjk, size: lsz, fill: palette.subtext0, t))
  }

  // English readers get a gloss of the example sentence
  if lang == "en" {
    content((0, -2.0), anchor: "north-west", text(font: mono, size: lsz, fill: palette.subtext0, [Chinese for "Let's go to the park today"; the IDs come from o200k_base]))
  }
})
