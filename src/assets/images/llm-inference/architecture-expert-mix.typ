#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// Expert pools drawn to scale: tile area ~ feed-forward parameters per expert.
//   Mixtral 8x7B   8 experts x 176 M, 2 routed
//   DeepSeek-V3    256 x 44 M, 8 routed + 1 shared (always on)
//   LongCat-Flash  512 weighted x 38 M + 256 zero experts; 12 slots per token,
//                  here 8 weighted + 4 zero
// The legend sits in the space under Mixtral; all positions are computed from
// the grid sizes and measured text.
#context cetz.canvas({
  import cetz.draw: *
  let title = fs.title
  let sub = fs.note
  let gap = 0.085
  let label(x, y, body, size: sub, fill: auto) = content(
    (x, y),
    t(body, size: size, fill: fill),
    anchor: "north-west",
  )
  let tile(x, y, size, active: false, shared: false, zero: false) = {
    let color = if shared {
      p.green
    } else if active {
      p.blue
    } else {
      p.overlay0
    }
    rect(
      (x, y),
      (x + size, y - size),
      radius: 0.035cm,
      fill: if zero {
        none
      } else {
        color.transparentize(if active or shared { 35% } else { 91% })
      },
      stroke: (
        paint: color,
        thickness: if active or shared { 1.12pt } else { 0.57pt },
        dash: if zero { "dashed" } else { "solid" },
      ),
    )
  }
  // draws a grid with its top-left at (x, y); returns nothing, height via rows()
  let draw(x, y, n, cols, size, picked, shared: (), zero: ()) = {
    let pitch = size + gap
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
  let grid-h(n, cols, size) = calc.ceil(n / cols) * (size + gap) - gap

  let mix = 0.78
  let ds = mix * calc.sqrt(44 / 176)
  let lc = mix * calc.sqrt(38 / 176)
  let tth = th([Mixtral], size: title) + 0.25
  let sh = th([8], size: sub) + 0.2

  // Mixtral, top left
  let mix-sub = tr[8 选 2 · 每位 176 M][2 of 8 · 176 M each]
  label(0, 0, [Mixtral 8×7B], size: title)
  let gy = -tth
  draw(0, gy, 8, 4, mix, (1, 6))
  let mix-bottom = gy - grid-h(8, 4, mix)
  label(0, mix-bottom - 0.2, mix-sub)

  // legend under Mixtral
  let keys = (
    tr[本词元选中][Chosen for this token],
    tr[共享，始终参与][Shared, always on],
    tr[零专家，没有权重][Zero expert,\ no weights],
  )
  let ly = mix-bottom - 0.2 - sh - 0.6
  for (i, k) in keys.enumerate() {
    let y = ly - i * (sh + 0.25)
    tile(0, y - 0.05, 0.45, active: i == 0, shared: i == 1, zero: i == 2)
    label(0.7, y, k, size: sub)
  }
  let left-w = calc.max(
    tw([Mixtral 8×7B], size: title),
    tw(mix-sub, size: sub),
    4 * (mix + gap),
    ..keys.map(k => 0.7 + tw(k, size: sub)),
  )

  // DeepSeek-V3, top right
  let ds-x = left-w + 0.7
  let ds-sub = tr[256 选 8，另有 1 位共享 · 每位 44 M][8 of 256 + 1 shared · 44 M each]
  label(ds-x, 0, [DeepSeek-V3], size: title)
  draw(
    ds-x,
    gy,
    257,
    24,
    ds,
    (8, 19, 41, 82, 109, 163, 208, 250),
    shared: (116,),
  )
  let ds-bottom = gy - grid-h(257, 24, ds)
  label(ds-x, ds-bottom - 0.2, ds-sub)
  let top-bottom = calc.min(ds-bottom - 0.2 - sh, ly - 2 * (sh + 0.25) - sh)
  let right = ds-x + calc.max(24 * (ds + gap) - gap, tw(ds-sub, size: sub))

  // LongCat-Flash, full width below
  let y0 = top-bottom - 0.9
  label(0, y0, [LongCat-Flash], size: title)
  label(
    0,
    y0 - tth,
    tr[512 位带权重专家（每位 38 M）+ 256 位零专家][512 weighted (38 M each) + 256 zero experts],
  )
  let cols = calc.floor((right + gap) / (lc + gap))
  let zero = range(256).map(i => 3 * i + 2)
  let weighted = (0, 43, 99, 154, 225, 306, 391, 483)
  let picked-zero = (20, 260, 485, 710)
  draw(
    0,
    y0 - tth - sh - 0.15,
    768,
    cols,
    lc,
    weighted + picked-zero,
    zero: zero,
  )
})
