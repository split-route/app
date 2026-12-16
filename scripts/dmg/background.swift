// Draws the DMG window's background: a light field with a faint network of nodes and two globe wireframes, a glow behind the icons,
// a gradient arrow from the app to Applications with a shield-and-lock badge over it, a slate pill under each label, and a hint line. Pure CoreGraphics: no assets,
// no tools beyond the Swift that Xcode ships.
//
//   swift scripts/dmg/background.swift <out-dir>     writes background.png (660x420) and background@2x.png
//
// The layout must match make_dmg.sh: window 660x420, icons (128 pt) centered at (170, 200) and (490, 200).

import AppKit

let W: CGFloat = 660, H: CGFloat = 420
let appAt = CGPoint(x: 170, y: 200), appsAt = CGPoint(x: 490, y: 200)

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
  CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

let blue: UInt32 = 0x2F7BF0, cyan: UInt32 = 0x16A6D9, green: UInt32 = 0x1FBF86, teal: UInt32 = 0x1FB5A8
let space = CGColorSpace(name: CGColorSpace.sRGB)!

func gradient(_ stops: [(UInt32, CGFloat, CGFloat)]) -> CGGradient {
  CGGradient(colorsSpace: space, colors: stops.map { rgb($0.0, $0.1) } as CFArray, locations: stops.map { $0.2 })!
}

/// 0 near the icons, 1 away from them: the pattern fades where the icons and their labels sit.
func clearOfIcons(_ p: CGPoint) -> CGFloat {
  let d = min(hypot(p.x - appAt.x, p.y - appAt.y - 14), hypot(p.x - appsAt.x, p.y - appsAt.y - 14))
  let t = max(0, min(1, (d - 70) / 70))
  return t * t * (3 - 2 * t)
}

func draw(_ cg: CGContext) {
  // The field: near-white, a breath of blue toward the bottom right.
  cg.drawLinearGradient(gradient([(0xFBFCFF, 1, 0), (0xEEF3FF, 1, 1)]), start: .zero, end: CGPoint(x: W, y: H), options: [])
  cg.drawRadialGradient(gradient([(blue, 0.13, 0), (cyan, 0.05, 0.55), (cyan, 0, 1)]), startCenter: CGPoint(x: 330, y: 205), startRadius: 0,
                        endCenter: CGPoint(x: 330, y: 205), endRadius: 300, options: [])

  // Two globes, mostly off the window: the internet, as a wireframe.
  func globe(_ c: CGPoint, _ r: CGFloat, _ a: CGFloat) {
    cg.saveGState()
    cg.setStrokeColor(rgb(blue, a))
    cg.setLineWidth(1)
    cg.strokeEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    for k in 1...4 {  // meridians
      let w = r * CGFloat(k) / 4.5
      cg.strokeEllipse(in: CGRect(x: c.x - w, y: c.y - r, width: 2 * w, height: 2 * r))
    }
    for k in -3...3 where k != 0 {  // parallels
      let y = c.y + r * CGFloat(k) / 4, half = sqrt(max(0, r * r - pow(y - c.y, 2)))
      cg.move(to: CGPoint(x: c.x - half, y: y))
      cg.addLine(to: CGPoint(x: c.x + half, y: y))
    }
    cg.move(to: CGPoint(x: c.x - r, y: c.y))
    cg.addLine(to: CGPoint(x: c.x + r, y: c.y))
    cg.strokePath()
    cg.restoreGState()
  }
  globe(CGPoint(x: 600, y: 60), 150, 0.13)
  globe(CGPoint(x: 40, y: 410), 120, 0.10)

  // The network: fixed pseudo-random nodes (the same picture every build), linked to their near neighbors.
  var seed: UInt64 = 0x5EED_2026
  func next() -> CGFloat {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    return CGFloat((seed >> 33) % 10_000) / 10_000
  }
  let nodes = (0..<46).map { _ in CGPoint(x: next() * W, y: next() * H) }
  cg.setLineWidth(1)
  for i in nodes.indices {
    for j in nodes.indices where j > i {
      let a = nodes[i], b = nodes[j], d = hypot(a.x - b.x, a.y - b.y)
      guard d < 118 else { continue }
      let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
      cg.setStrokeColor(rgb(blue, 0.16 * (1 - d / 118) * clearOfIcons(mid)))
      cg.move(to: a)
      cg.addLine(to: b)
      cg.strokePath()
    }
  }
  for (i, p) in nodes.enumerated() {
    let fade = clearOfIcons(p)
    guard fade > 0.02 else { continue }
    if i % 7 == 0 {  // a few lit nodes, with a soft halo
      cg.drawRadialGradient(gradient([(teal, 0.30 * fade, 0), (teal, 0, 1)]), startCenter: p, startRadius: 0, endCenter: p, endRadius: 10, options: [])
      cg.setFillColor(rgb(teal, 0.75 * fade))
      cg.fillEllipse(in: CGRect(x: p.x - 2.2, y: p.y - 2.2, width: 4.4, height: 4.4))
    } else {
      cg.setFillColor(rgb(blue, 0.32 * fade))
      cg.fillEllipse(in: CGRect(x: p.x - 1.6, y: p.y - 1.6, width: 3.2, height: 3.2))
    }
  }

  // A soft glow behind each icon, so they sit on light, not on the pattern.
  for c in [appAt, appsAt] {
    cg.drawRadialGradient(gradient([(0xFFFFFF, 0.95, 0), (0xFFFFFF, 0.6, 0.55), (0xFFFFFF, 0, 1)]), startCenter: c, startRadius: 0,
                          endCenter: c, endRadius: 115, options: [])
  }

  // The arrow: a gentle wave from the app to Applications, blue to cyan to green along its length.
  let start = CGPoint(x: 258, y: 206), end = CGPoint(x: 398, y: 200)
  let c1 = CGPoint(x: 300, y: 160), c2 = CGPoint(x: 350, y: 250)
  let curve = CGMutablePath()
  curve.move(to: start)
  curve.addCurve(to: end, control1: c1, control2: c2)
  // The head: a chevron along the curve's last tangent.
  let angle = atan2(end.y - c2.y, end.x - c2.x), len: CGFloat = 15, spread: CGFloat = 0.62
  let head = CGMutablePath()
  head.move(to: CGPoint(x: end.x - len * cos(angle - spread), y: end.y - len * sin(angle - spread)))
  head.addLine(to: end)
  head.addLine(to: CGPoint(x: end.x - len * cos(angle + spread), y: end.y - len * sin(angle + spread)))
  let stroke = CGMutablePath()
  stroke.addPath(curve.copy(strokingWithWidth: 6, lineCap: .round, lineJoin: .round, miterLimit: 10))
  stroke.addPath(head.copy(strokingWithWidth: 6, lineCap: .round, lineJoin: .round, miterLimit: 10))
  cg.saveGState()
  cg.setShadow(offset: CGSize(width: 0, height: 3), blur: 8, color: rgb(cyan, 0.25))
  cg.addPath(stroke)
  cg.clip()
  cg.drawLinearGradient(gradient([(blue, 1, 0), (cyan, 1, 0.5), (green, 1, 1)]), start: CGPoint(x: start.x, y: 0), end: CGPoint(x: end.x + 4, y: 0),
                        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
  cg.restoreGState()

  // The badge over the arrow: a shield with a padlock, in the arrow's gradient. Drawn at 34x40 and scaled up around its center.
  let s = CGPoint(x: 328, y: 118), sw: CGFloat = 34, sh: CGFloat = 40, badgeScale: CGFloat = 1.6
  cg.saveGState()
  cg.translateBy(x: s.x, y: s.y)
  cg.scaleBy(x: badgeScale, y: badgeScale)
  cg.translateBy(x: -s.x, y: -s.y)
  let shield = CGMutablePath()
  shield.move(to: CGPoint(x: s.x, y: s.y - sh / 2))
  shield.addCurve(to: CGPoint(x: s.x + sw / 2, y: s.y - sh / 2 + 7), control1: CGPoint(x: s.x + 6, y: s.y - sh / 2 + 4), control2: CGPoint(x: s.x + 12, y: s.y - sh / 2 + 6))
  shield.addCurve(to: CGPoint(x: s.x, y: s.y + sh / 2), control1: CGPoint(x: s.x + sw / 2, y: s.y + 6), control2: CGPoint(x: s.x + 10, y: s.y + sh / 2 - 6))
  shield.addCurve(to: CGPoint(x: s.x - sw / 2, y: s.y - sh / 2 + 7), control1: CGPoint(x: s.x - 10, y: s.y + sh / 2 - 6), control2: CGPoint(x: s.x - sw / 2, y: s.y + 6))
  shield.addCurve(to: CGPoint(x: s.x, y: s.y - sh / 2), control1: CGPoint(x: s.x - 12, y: s.y - sh / 2 + 6), control2: CGPoint(x: s.x - 6, y: s.y - sh / 2 + 4))
  shield.closeSubpath()
  cg.saveGState()
  cg.setShadow(offset: CGSize(width: 0, height: 4), blur: 12, color: rgb(blue, 0.35))
  cg.addPath(shield)
  cg.setFillColor(rgb(blue))
  cg.fillPath()
  cg.restoreGState()
  cg.saveGState()
  cg.addPath(shield)
  cg.clip()
  cg.drawLinearGradient(gradient([(blue, 1, 0), (cyan, 1, 0.55), (green, 1, 1)]), start: CGPoint(x: s.x - sw / 2, y: s.y - sh / 2),
                        end: CGPoint(x: s.x + sw / 2, y: s.y + sh / 2), options: [])
  cg.restoreGState()
  // The padlock: a small white outline (body, shackle, keyhole), thin lines in the shield's own scale.
  cg.setStrokeColor(rgb(0xFFFFFF))
  cg.setLineWidth(1.3)
  cg.setLineCap(.round)
  cg.setLineJoin(.round)
  cg.addPath(CGPath(roundedRect: CGRect(x: s.x - 5.5, y: s.y - 0.5, width: 11, height: 8.5), cornerWidth: 2, cornerHeight: 2, transform: nil))
  cg.strokePath()
  cg.move(to: CGPoint(x: s.x - 3.3, y: s.y - 0.5))
  cg.addLine(to: CGPoint(x: s.x - 3.3, y: s.y - 2.8))
  cg.addArc(center: CGPoint(x: s.x, y: s.y - 2.8), radius: 3.3, startAngle: .pi, endAngle: 0, clockwise: false)
  cg.addLine(to: CGPoint(x: s.x + 3.3, y: s.y - 0.5))
  cg.strokePath()
  cg.move(to: CGPoint(x: s.x, y: s.y + 3))
  cg.addLine(to: CGPoint(x: s.x, y: s.y + 4.6))
  cg.strokePath()
  cg.restoreGState()

  // A frosted near-white pill under each icon's label, with a hairline edge so it shows on the light field. Made for light mode:
  // Finder draws the label white in dark mode, and white on this pill is hard to read. Sized from the label at Finder's 13 pt system
  // font; centered where Finder draws it, 83 pt under the icon's center (measured on screen).
  for (c, label) in [(appAt, "Splitroute"), (appsAt, "Applications")] {
    let width = NSAttributedString(string: label, attributes: [.font: NSFont.systemFont(ofSize: 13)]).size().width + 22
    let pill = CGPath(roundedRect: CGRect(x: c.x - width / 2, y: c.y + 83 - 11, width: width, height: 22), cornerWidth: 11, cornerHeight: 11, transform: nil)
    cg.saveGState()
    cg.setShadow(offset: CGSize(width: 0, height: 1), blur: 5, color: rgb(0x1B2233, 0.10))
    cg.addPath(pill)
    cg.setFillColor(rgb(0xFAFBFF, 0.72))
    cg.fillPath()
    cg.restoreGState()
    cg.addPath(pill)
    cg.setStrokeColor(rgb(0x8A93A8, 0.25))
    cg.setLineWidth(1)
    cg.strokePath()
  }

  // The hint.
  let text = NSAttributedString(string: "Drag Splitroute into Applications to install", attributes: [
    .font: NSFont.systemFont(ofSize: 13, weight: .medium),
    .foregroundColor: NSColor(srgbRed: 0.36, green: 0.40, blue: 0.50, alpha: 1),
    .kern: 0.2,
  ])
  let size = text.size()
  text.draw(at: CGPoint(x: (W - size.width) / 2, y: 362))
}

func render(scale: CGFloat, to url: URL) {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale), bitsPerSample: 8,
                             samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  rep.size = NSSize(width: W, height: H)  // 72 dpi at 1x, 144 at 2x: Finder picks the right one from the combined TIFF
  let ns = NSGraphicsContext(bitmapImageRep: rep)!
  let cg = ns.cgContext
  // The context is in points already (rep.size). Top-left origin, like the layout in make_dmg.sh; AppKit text is told it is flipped.
  cg.translateBy(x: 0, y: H)
  cg.scaleBy(x: 1, y: -1)
  NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
  draw(cg)
  NSGraphicsContext.current = nil
  try! rep.representation(using: .png, properties: [:])!.write(to: url)
}

let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
render(scale: 1, to: out.appendingPathComponent("background.png"))
render(scale: 2, to: out.appendingPathComponent("background@2x.png"))
