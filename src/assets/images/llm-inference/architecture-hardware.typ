#import "common.typ": *
#show: typst-image
#show: fig
#import "hardware-bars.typ": hardware-grid

#let published(n) = (n, false)
#let specs = (
  (
    tr[显存 · GB][Memory · GB],
    460,
    (published(288), published(432), published(288), published(112)),
  ),
  (
    tr[显存带宽 · TB/s][Bandwidth · TB/s],
    25,
    (published(19.2), published(23.3), published(8.601), published(1.4)),
  ),
  (
    [BF16 · PFLOPS],
    5.4,
    (published(4), published(5), (1.1, true), published(0.425)),
  ),
  (
    [FP8 · PFLOPS],
    22,
    (published(17.5), published(20.1), (5.05, true), published(0.804)),
  ),
  (
    [FP4 · PFLOPS],
    43,
    (published(35), published(40.3), published(10.1), published(1.561)),
  ),
  ([INT8 · POPS], 5.4, (published(0.25), published(5), none, published(0.804))),
)
#hardware-grid(
  ([Rubin], [MI455X], [TPU 8i], [Atlas 350]),
  (
    tr[实色：公开规格][Solid: published],
    tr[斜纹：设计值或折算][Hatched: design or derived],
  ),
  specs,
)
