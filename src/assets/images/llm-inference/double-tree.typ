#import "common.typ": *

#show: typst-image
#show: fig
#let palette = get-theme-palette()

// NCCL's double binary tree over 8 ranks. Tree 1 has the odd ranks as its
// internal nodes and the even ranks as leaves; tree 2 is tree 1 shifted by one
// rank, so the roles swap. Every rank is an internal node in at most one tree,
// and each tree carries half of the data.
#context cetz.canvas({
  import cetz.draw: *

  set-style(stroke: (
    paint: palette.text,
    cap: "round",
    join: "round",
    thickness: 2pt,
  ))

  // (parent, child) edges; tree 2 is tree 1 with every rank + 1 (mod 8)
  let t1 = ((3, 1), (3, 5), (1, 0), (1, 2), (5, 4), (5, 7), (7, 6))
  let shift(r) = calc.rem(r + 1, 8)
  let t2 = t1.map(((p, c)) => (shift(p), shift(c)))
  let r = 0.42
  let dx = 1.05
  let dy = 1.35
  let lsz = fs.label

  // depth of every node from the edge list; x from an in-order walk
  let layout(edges, root) = {
    let kids(n) = edges.filter(((p, _)) => p == n).map(((_, c)) => c)
    let order = ()
    let depth = (:)
    let stack = ((root, 0, false),)
    // iterative in-order walk: left child, node, right child
    while stack.len() > 0 {
      let (n, d, seen) = stack.pop()
      let ks = kids(n)
      if seen or ks.len() == 0 {
        order.push(n)
        depth.insert(str(n), d)
        // children were sorted so that a lone child sits on the left
        if seen and ks.len() == 2 { stack.push((ks.at(1), d + 1, false)) }
      } else {
        stack.push((n, d, true))
        stack.push((ks.at(0), d + 1, false))
      }
    }
    (order, depth)
  }

  let draw-tree(x0, edges, root, col, title) = {
    let (order, depth) = layout(edges, root)
    let pos(n) = (x0 + order.position(m => m == n) * dx, -depth.at(str(n)) * dy)
    let internal = edges.map(((p, _)) => p).dedup()
    for (p, c) in edges {
      line(pos(p), pos(c), stroke: (
        paint: col.transparentize(30%),
        thickness: 1.8pt,
      ))
    }
    for n in order {
      let inner = internal.contains(n)
      circle(
        pos(n),
        radius: r,
        fill: if inner { col.transparentize(45%) } else { palette.background },
        stroke: (paint: col, thickness: 1.8pt),
      )
      content(pos(n), t(str(n), size: lsz))
    }
    let w = (order.len() - 1) * dx
    content((x0 + w / 2, r + 0.45), anchor: "south", t(
      title,
      size: fs.title,
      fill: col.darken(10%),
    ))
  }

  let w1 = 7 * dx
  draw-tree(0, t1, 3, palette.blue, tr[树 1][Tree 1])
  draw-tree(w1 + 1.6, t2, shift(3), palette.peach, tr[树 2][Tree 2])

  // legend
  let ly = -3 * dy - 0.9
  let items = (tr[中间节点][internal node], tr[叶子][leaf])
  let lx = legend-xs(items, size: fs.note, swatch: 0.6, gap: 1.0)
  let total = lx.last() + 0.6 + tw(items.last(), size: fs.note)
  let shift-x = (2 * w1 + 1.6 - total) / 2
  for (k, body) in items.enumerate() {
    let x = lx.at(k) + shift-x
    circle(
      (x + 0.25, ly),
      radius: 0.22,
      fill: if k == 0 {
        palette.overlay1.transparentize(45%)
      } else {
        palette.background
      },
      stroke: (paint: palette.overlay1, thickness: 1.6pt),
    )
    content((x + 0.65, ly), anchor: "west", t(body, size: fs.note))
  }
})
