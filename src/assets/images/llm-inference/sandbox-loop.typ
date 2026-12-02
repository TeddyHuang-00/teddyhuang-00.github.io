#import "common.typ": *
#show: typst-image
#show: fig
#let p = get-theme-palette()

// The environment is the data source: repos build it, it emits tasks, and the
// policy loops through rollout -> filter -> update and back. The two red
// stages, verifier and parallel rollout, are where the loop actually stalls.
#context cetz.canvas({
  import cetz.draw: *
  let lw(zh, en, size) = calc.max(tw(zh, size: size), tw(en, size: size))
  let h = 2.4
  let top = 3.7
  let bot = -0.5
  let repo_w = calc.max(3.0, lw("仓库", "Repo", 14pt) + 1.0)
  let env_w = calc.max(4.6, lw("环境", "Environment", 15pt) + 0.9)
  let ver_w = calc.max(4.4, lw("验证器", "Verifier", 14pt) + 1.1)
  let update_w = calc.max(4.8, lw("更新策略", "Update policy", 14pt) + 0.9)
  let filter_w = calc.max(3.2, lw("过滤", "Filter", 14pt) + 1.0)
  let rollout_w = calc.max(4.4, lw("并行采样", "Rollouts ×N", 13.5pt) + 0.9)
  let gap = 0.9
  let repo_x = 0.3
  let env_x = repo_x + repo_w + 1.0
  let ver_x = env_x + env_w + 1.6
  let update_x = repo_x + 0.4
  let filter_x = update_x + update_w + gap
  let rollout_x = ver_x
  let mid_top = top - h / 2
  let mid_bot = bot - h / 2

  let cell(x, y, w, name, color, size: 14pt, lines: 1) = {
    rect(
      (x, y - h / 2),
      (x + w, y + h / 2),
      radius: 0.16cm,
      fill: color.transparentize(88%),
      stroke: 1.6pt + color,
    )
    if lines == 2 {
      content(
        (x + w / 2, y + 0.28),
        t(tr[任务][Task], size: size),
      )
      content(
        (x + w / 2, y - 0.32),
        t(tr[验证器][Verifier], size: size),
      )
    } else if name != none {
      content((x + w / 2, y), t(name, size: size))
    }
  }
  let send(x0, y0, x1, y1) = line(
    (x0, y0),
    (x1, y1),
    stroke: (paint: p.overlay1, thickness: 1.5pt, cap: "round"),
    mark: (end: "stealth"),
  )

  // data source: repos build the environment, the environment emits tasks
  cell(repo_x, mid_top, repo_w, tr[仓库][Repo], p.peach, size: 14pt)
  cell(env_x, mid_top, env_w, none, p.peach, size: 15pt)
  content(
    (env_x + env_w / 2, mid_top + 0.3),
    t(tr[环境][Environment], size: 15pt),
  )
  content(
    (env_x + env_w / 2, mid_top - 0.4),
    t(tr[数据源][Data source], size: 12pt, fill: p.subtext0),
  )
  send(repo_x + repo_w + 0.05, mid_top, env_x - 0.05, mid_top)
  send(env_x + env_w + 0.05, mid_top, ver_x - 0.05, mid_top)

  // the two bottleneck stages: verification and parallel rollouts
  cell(ver_x, mid_top, ver_w, none, p.red, size: 14pt, lines: 2)
  cell(rollout_x, mid_bot, rollout_w, none, p.red, size: 13.5pt)
  content(
    (rollout_x + rollout_w / 2, mid_bot + 0.62),
    t(tr[并行采样][Rollouts ×N], size: 13.5pt),
  )
  let box = 0.6
  let step = box + 0.2
  let left = rollout_x + rollout_w / 2 - (4 * step - 0.2) / 2
  for i in range(4) {
    rect(
      (left + i * step, mid_bot - 0.55),
      (left + i * step + box, mid_bot - 0.55 + box),
      radius: 0.07cm,
      fill: p.red.transparentize(82%),
      stroke: 1.1pt + p.red,
    )
  }

  // filter -> update policy -> back into the environment
  cell(filter_x, mid_bot, filter_w, tr[过滤][Filter], p.green, size: 14pt)
  cell(
    update_x,
    mid_bot,
    update_w,
    tr[更新策略][Update policy],
    p.blue,
    size: 14pt,
  )
  send(rollout_x - 0.05, mid_bot, filter_x + filter_w + 0.05, mid_bot)
  send(filter_x - 0.05, mid_bot, update_x + update_w + 0.05, mid_bot)
  send(env_x + 0.5, mid_bot + h / 2 + 0.05, env_x + 0.5, mid_top - h / 2 - 0.05)
  send(ver_x + ver_w / 2, top - h - 0.05, rollout_x + rollout_w / 2, bot + 0.05)

  // one label for the pair that stalls
  content(
    (ver_x + ver_w / 2 - 0.38, (mid_top + mid_bot) / 2),
    anchor: "east",
    t(tr[瓶颈][Bottleneck], size: 15pt, fill: p.red),
  )
})
