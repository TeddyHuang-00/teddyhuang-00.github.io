#import "common.typ": *
#import "hardware-bars.typ": hardware-grid
#show: typst-image
#show: fig

#hardware-grid(
  ([Rubin], [Helios], [TPU 8], [Atlas 950]),
  tr[实色：公开规格或展出配置 · 虚线：设计值或折算][Solid: specified or exhibited · Dashed: design or derived],
  (
    (
      tr[本地互联 · 设备数][Local fabric · devices],
      1200,
      (
        (72, false),
        (72, false),
        (1152, false, [1,152]),
        (1024, false, [1,024]),
      ),
    ),
    (
      tr[跨域规模 · 千设备][Multi-domain · 1,000 chips],
      1000,
      (
        (40, true),
        (31.104, true, [31.1]),
        (1000, true, [>1,000]),
        (520, true, [>520]),
      ),
    ),
    (
      tr[本地 FP4 · EFLOPS][Local FP4 · EFLOPS],
      13,
      ((2.52, false), (2.9, false), (11.6, true), (2, false)),
    ),
    (
      tr[单柜供电 · kW][Rack power envelope · kW],
      260,
      ((227, false), (246, true), none, none),
    ),
  ),
)
