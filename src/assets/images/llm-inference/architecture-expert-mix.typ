#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

#context cetz.canvas({
  import cetz.draw: *
  let label(x, y, body, size: 15pt) = content(
    (x, y),
    t(body, size: size),
    anchor: "west",
  )
  let tile(x, y, size, active: false, shared: false, zero: false) = {
    let color = if shared { p.green } else if active { p.blue } else {
      p.overlay0
    }
    rect(
      (x, y),
      (x + size, y - size),
      radius: 0.035cm,
      fill: if zero { none } else {
        color.transparentize(if active or shared { 35% } else { 91% })
      },
      stroke: (
        paint: color,
        thickness: if active or shared { 1.12pt } else { 0.57pt },
        dash: if zero { "dashed" } else { "solid" },
      ),
    )
  }
  let draw(x, y, n, cols, size, picked, shared: (), zero: ()) = {
    let pitch = size + 0.085
    for i in range(n) {
      tile(
        x + calc.rem(i, cols) * pitch,
        y - calc.floor(i / cols) * pitch,
        size,
        active: i in picked,
        shared: i in shared,
        zero: i in zero,
      )
    }
  }
  let mix = 0.86
  let ds = mix * calc.sqrt(44 / 176)
  let mix-sub = tr[$8$ 选 $2$ · 每位 $176$ M][$2$ of $8$ · $176$ M each]
  let ds-x = calc.max(
    5.48,
    tw([Mixtral 8×7B], size: 19pt) + 0.54,
    tw(mix-sub, size: 15pt) + 0.6,
  )
  let lc = mix * calc.sqrt(38 / 176)
  label(0, 0.74, [Mixtral 8×7B], size: 19pt)
  draw(0, 0.22, 8, 4, mix, (1, 6))
  label(0, -1.98, mix-sub, size: 15pt)

  label(ds-x, 0.74, [DeepSeek-V3], size: 19pt)
  draw(
    ds-x,
    0.22,
    257,
    24,
    ds,
    (8, 19, 41, 82, 109, 163, 208, 250),
    shared: (116,),
  )
  label(
    ds-x,
    -5.76,
    tr[$256$ 选 $8$ + $1$ 位共享 · 每位 $44$ M][$8$ of $256$ + $1$ shared · $44$ M each],
    size: 15pt,
  )

  label(0, -6.75, [LongCat-Flash], size: 19pt)
  let zero = range(256).map(i => 3 * i + 2)
  // Two routed slots followed by one zero slot; row wrap staggers the pattern.
  let weighted = (0, 43, 99, 154, 225, 306, 391, 483)
  let picked-zero = (20, 260, 485, 710)
  draw(0, -8.06, 768, 37, lc, weighted + picked-zero, zero: zero)
  label(
    0,
    -7.38,
    tr[$512$ 位带权重专家（每位 $38$ M）+ $256$ 位零专家][$512$ weighted ($38$ M each) + $256$ zero experts],
    size: 15pt,
  )
  label(
    0,
    -18.63,
    tr[示例路由 $8 + 4 = 12$][Example routing $8 + 4 = 12$],
    size: 16pt,
  )
  let keys = (
    tr[已选中][Selected],
    tr[始终运行][Always on],
    tr[零专家][Zero expert],
  )
  let xs = legend-xs(keys, size: 14pt, swatch: 0.63, gap: 0.8)
  for (i, x) in xs.enumerate() {
    tile(x, -19.54, 0.39, active: i == 0, shared: i == 1, zero: i == 2)
    label(x + 0.61, -19.73, keys.at(i), size: 14pt)
  }
})
