#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// Singhal et al. 2023, Table 2: win rate against the SFT model (simulated
// preferences). Standard PPO with a learned reward model vs PPO whose reward
// is nothing but the answer's length (with the KL penalty, "lppo").
//            PPO   length only
//   WebGPT   58%   56%
//   Stack    58%   59%
//   RLCD     63%   64%
// 50% means "no better than SFT".
#context cetz.canvas({
  import cetz.draw: *

  let ppo = palette.mauve
  let len = palette.peach
  let axis = (paint: palette.subtext0, thickness: 1.8pt)
  let groups = (
    ([WebGPT], 58, 56),
    ([Stack], 58, 59),
    ([RLCD], 63, 64),
  )
  let h = 6.0
  let vmax = 80
  let py(v) = v / vmax * h
  let bw = 1.0
  let ggap = 1.3
  let gw = 2 * bw + ggap
  let x0 = 0.6
  let w = x0 + groups.len() * gw - ggap + 0.6

  // axes and ticks
  line((0, 0), (w, 0), stroke: axis)
  line((0, 0), (0, h + 0.3), mark: (end: "stealth"), stroke: axis)
  for v in (0, 20, 40, 60, 80) {
    line((0, py(v)), (-0.15, py(v)), stroke: axis)
    content((-0.25, py(v)), anchor: "east", t(
      [#v%],
      size: fs.note,
      fill: palette.subtext0,
    ))
  }
  content((-1.75, h / 2), anchor: "south", angle: 90deg, t(
    tr[对 SFT 模型的胜率][Win rate against SFT],
    size: fs.note,
    fill: palette.subtext0,
  ))

  // 50%: no better than the model before RL
  line((0, py(50)), (w, py(50)), stroke: (
    paint: palette.overlay1,
    thickness: 1.6pt,
    dash: "dashed",
  ))
  content((w + 0.15, py(50)), anchor: "west", t(
    tr[与 SFT 打平][Same as SFT],
    size: fs.note,
    fill: palette.overlay2,
  ))

  for (i, (name, a, b)) in groups.enumerate() {
    let gx = x0 + i * gw
    for (j, (v, col)) in ((a, ppo), (b, len)).enumerate() {
      let x = gx + j * bw
      rect((x + 0.06, 0), (x + bw - 0.06, py(v)), fill: col, stroke: none)
      content((x + bw / 2, py(v) + 0.12), anchor: "south", t(
        [#v],
        size: fs.note,
        fill: col,
      ))
    }
    content((gx + bw, -0.25), anchor: "north", t(name, size: fs.note))
  }

  // legend, centred under the bars
  let labels = (
    tr[PPO + 奖励模型][PPO + reward model],
    tr[PPO + 只数长度][PPO + length only],
  )
  let xs = legend-xs(labels, size: fs.note)
  let total = xs.last() + 0.6 + tw(labels.last(), size: fs.note)
  let off = (w - total) / 2
  for (i, col) in (ppo, len).enumerate() {
    let lx = off + xs.at(i)
    rect((lx, -1.65), (lx + 0.45, -1.25), fill: col, stroke: none)
    content((lx + 0.6, -1.45), anchor: "west", t(labels.at(i), size: fs.note))
  }
})
