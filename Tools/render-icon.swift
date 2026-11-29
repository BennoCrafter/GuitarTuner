// Renders the app icon variants. Usage: swift Tools/render-icon.swift Tuna/Assets.xcassets/AppIcon.appiconset
// Same glass recipe as HomeControl's icon, so the two sit together on a home screen.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum Variant { case light, dark, tinted }

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 255) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func gradient(_ colors: [CGColor]) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors as CFArray, locations: nil)!
}

/// Draws a frosted "glass" shape: translucent white fill, soft shadow and a bright top edge fading downwards.
func drawGlass(_ ctx: CGContext, _ path: CGPath, fill: CGFloat, edge: CGFloat, shadow: CGFloat) {
    let box = path.boundingBoxOfPath
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 14), blur: 36, color: rgb(0x4D1A00, shadow))
    ctx.addPath(path)
    ctx.setFillColor(rgb(0xFFFFFF, fill))
    ctx.fillPath()
    ctx.restoreGState()

    // Light falls from the top: a subtle sheen inside and a crisp rim along the upper edges.
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    ctx.drawLinearGradient(gradient([rgb(0xFFFFFF, fill * 0.9), rgb(0xFFFFFF, 0)]),
                           start: CGPoint(x: 0, y: box.minY), end: CGPoint(x: 0, y: box.midY), options: [])
    ctx.restoreGState()
    ctx.saveGState()
    ctx.addPath(path.copy(strokingWithWidth: 5, lineCap: .round, lineJoin: .round, miterLimit: 10))
    ctx.clip()
    ctx.drawLinearGradient(gradient([rgb(0xFFFFFF, edge), rgb(0xFFFFFF, edge * 0.15)]),
                           start: CGPoint(x: 0, y: box.minY), end: CGPoint(x: 0, y: box.maxY), options: [])
    ctx.restoreGState()
}

/// Draws the full-bleed icon artwork in a 1024 × 1024, y-down coordinate space.
func drawArtwork(_ ctx: CGContext, _ variant: Variant) {
    let background: [CGColor] = switch variant {
    case .light: [rgb(0xFFB45E), rgb(0xF2661B)]
    case .dark: [rgb(0x2E2620), rgb(0x0F0C0A)]
    case .tinted: [rgb(0x000000), rgb(0x000000)]
    }
    ctx.drawLinearGradient(gradient(background), start: .zero, end: CGPoint(x: 0, y: 1024), options: [])
    let fill: CGFloat = variant == .light ? 0.30 : 0.20
    let edge: CGFloat = variant == .light ? 0.85 : 0.6
    let shadow: CGFloat = variant == .light ? 0.18 : 0.45
    let solid = variant == .dark ? rgb(0xFFF1E6) : rgb(0xFFFFFF)

    // Back layer: the gauge's arc, shaped as a tuna swimming along it (head left, tail fin right).
    let pivot = CGPoint(x: 512, y: 640), radius: CGFloat = 300
    let ring = fish(pivot: pivot, radius: radius, from: .pi * 1.15, to: .pi * 1.78, thickness: 66)
    let eyeAngle = CGFloat.pi * 1.205
    let eye = CGRect(x: pivot.x + (radius + 14) * cos(eyeAngle) - 15, y: pivot.y + (radius + 14) * sin(eyeAngle) - 15,
                     width: 30, height: 30)

    // Front layer: a glass tick marking the in-tune centre.
    let centreTick = CGMutablePath()
    centreTick.move(to: CGPoint(x: pivot.x, y: pivot.y - radius - 30))
    centreTick.addLine(to: CGPoint(x: pivot.x, y: pivot.y - radius + 30))
    let tick = centreTick.copy(strokingWithWidth: 40, lineCap: .round, lineJoin: .round, miterLimit: 10)

    // Focal point: the solid needle, just short of centre, and its pivot.
    let angle = CGFloat.pi * 1.5 + 0.34
    let needleLine = CGMutablePath()
    needleLine.move(to: pivot)
    needleLine.addLine(to: CGPoint(x: pivot.x + (radius + 20) * cos(angle), y: pivot.y + (radius + 20) * sin(angle)))
    let needle = needleLine.copy(strokingWithWidth: 34, lineCap: .round, lineJoin: .round, miterLimit: 10)
    let hub = CGRect(x: pivot.x - 52, y: pivot.y - 52, width: 104, height: 104)

    // Centre the whole group on the canvas by its real bounds.
    let bounds = ring.boundingBoxOfPath.union(needle.boundingBoxOfPath).union(hub)
    ctx.translateBy(x: 512 - bounds.midX, y: 512 - bounds.midY)

    drawGlass(ctx, ring, fill: fill, edge: edge, shadow: shadow)
    drawGlass(ctx, tick, fill: fill + 0.2, edge: edge, shadow: shadow)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 24, color: rgb(0x4D1A00, shadow + 0.1))
    ctx.setFillColor(solid)
    // Filled separately: as one path the overlap would cancel out and punch a hole in the hub.
    ctx.addPath(needle)
    ctx.fillPath()
    ctx.fillEllipse(in: hub)
    ctx.restoreGState()
    ctx.setFillColor(solid)
    ctx.fillEllipse(in: eye)
}

/// A tuna bent along a circle: blunt head at `from`, thickest a third of the way, slim tail with a forked fin past `to`.
func fish(pivot: CGPoint, radius: CGFloat, from: CGFloat, to: CGFloat, thickness: CGFloat) -> CGPath {
    func point(_ angle: CGFloat, _ offset: CGFloat) -> CGPoint {
        CGPoint(x: pivot.x + (radius + offset) * cos(angle), y: pivot.y + (radius + offset) * sin(angle))
    }
    // Half-width along the body: rounded nose, full belly, narrowing to the tail stalk.
    func half(_ t: CGFloat) -> CGFloat { thickness * max(0.2, pow(sin(.pi * pow(t, 0.7)), 0.55)) }
    let steps = 60
    let angles = (0...steps).map { from + (to - from) * CGFloat($0) / CGFloat(steps) }
    let path = CGMutablePath()
    path.move(to: point(from, 0))
    for (i, a) in angles.enumerated().dropFirst() { path.addLine(to: point(a, half(CGFloat(i) / CGFloat(steps)))) }

    // Crescent tail fin: two lobes swept back from the stalk, in the stalk's local tangent/normal frame.
    let end = point(to, 0)
    let along = CGVector(dx: -sin(to), dy: cos(to)), out = CGVector(dx: cos(to), dy: sin(to))
    func fin(_ a: CGFloat, _ o: CGFloat) -> CGPoint {
        CGPoint(x: end.x + along.dx * a + out.dx * o, y: end.y + along.dy * a + out.dy * o)
    }
    let stalk = thickness * 0.2, length = thickness * 1.6, spread = thickness * 1.25
    path.addQuadCurve(to: fin(length, spread), control: fin(length * 0.15, spread * 0.85))
    path.addQuadCurve(to: fin(length * 0.5, 0), control: fin(length * 0.7, spread * 0.2))
    path.addQuadCurve(to: fin(length, -spread), control: fin(length * 0.7, -spread * 0.2))
    path.addQuadCurve(to: point(to, -stalk), control: fin(length * 0.15, -spread * 0.85))

    for (i, a) in angles.enumerated().reversed().dropFirst() { path.addLine(to: point(a, -half(CGFloat(i) / CGFloat(steps)))) }
    path.closeSubpath()
    return path
}

func render(size: Int, mac: Bool = false, variant: Variant, to url: URL) {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        // iOS icons must be opaque; macOS icons carry their own shape and shadow.
                        bitmapInfo: mac ? CGImageAlphaInfo.premultipliedLast.rawValue : CGImageAlphaInfo.noneSkipLast.rawValue)!
    let scale = CGFloat(size) / 1024
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: scale, y: -scale)
    if mac {
        // macOS grid: 824 pt rounded tile centred in the 1024 canvas, with a soft drop shadow.
        let tile = CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824),
                          cornerWidth: 185, cornerHeight: 185, transform: nil)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 28, color: rgb(0x000000, 0.3))
        ctx.addPath(tile)
        ctx.setFillColor(rgb(0xF2661B))
        ctx.fillPath()
        ctx.restoreGState()
        ctx.addPath(tile)
        ctx.clip()
        ctx.translateBy(x: 100, y: 100)
        ctx.scaleBy(x: 824 / 1024, y: 824 / 1024)
    }
    drawArtwork(ctx, variant)
    let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, ctx.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(destination), "failed to write \(url.path)")
}

let dir = URL(fileURLWithPath: CommandLine.arguments[1])
render(size: 1024, variant: .light, to: dir.appendingPathComponent("AppIcon.png"))
// App icons can't be loaded as images at runtime, so the welcome screen gets its own copy.
render(size: 512, variant: .light, to: dir.deletingLastPathComponent().appendingPathComponent("Logo.imageset/Logo.png"))
render(size: 1024, variant: .dark, to: dir.appendingPathComponent("AppIcon-Dark.png"))
render(size: 1024, variant: .tinted, to: dir.appendingPathComponent("AppIcon-Tinted.png"))
for size in [16, 32, 64, 128, 256, 512, 1024] {
    render(size: size, mac: true, variant: .light, to: dir.appendingPathComponent("AppIcon-Mac-\(size).png"))
}
