import SwiftUI

// The animated printing press in the center of the Press Room.
// Canvas math anchored to parent-passed `screenSize` (per Canvas size pitfall).
struct PressMachineView: View {
    var working: Bool
    var heat: Double
    var screenSize: CGSize

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !working)) { timeline in
            Canvas { ctx, _ in
                let w = screenSize.width
                let h = screenSize.height
                let cx = w / 2
                let cy = h / 2

                let t = timeline.date.timeIntervalSinceReferenceDate
                // platen oscillation
                let cycle = working ? (sin(t * 3.2) * 0.5 + 0.5) : 0.5
                let platenY = cy - h * 0.02 + CGFloat(cycle) * h * 0.10

                // Candle glow behind
                let glowR = w * 0.34
                ctx.fill(
                    Path(ellipseIn: CGRect(x: cx - glowR, y: cy - glowR, width: glowR * 2, height: glowR * 2)),
                    with: .radialGradient(
                        Gradient(colors: [PressTheme.candle.opacity(0.16), .clear]),
                        center: CGPoint(x: cx, y: cy),
                        startRadius: 4, endRadius: glowR))

                // Base plate
                let baseW = w * 0.50
                let baseRect = CGRect(x: cx - baseW / 2, y: cy + h * 0.14, width: baseW, height: h * 0.10)
                ctx.fill(Path(roundedRect: baseRect, cornerRadius: 6),
                         with: .color(PressTheme.brassDim))

                // Side frames
                let frameW = w * 0.05
                for sx in [cx - baseW / 2 + frameW * 0.4, cx + baseW / 2 - frameW * 1.4] {
                    let r = CGRect(x: sx, y: cy - h * 0.20, width: frameW, height: h * 0.36)
                    ctx.fill(Path(roundedRect: r, cornerRadius: 4),
                             with: .color(PressTheme.brass.opacity(0.85)))
                }

                // Top beam
                let beam = CGRect(x: cx - baseW / 2, y: cy - h * 0.22, width: baseW, height: h * 0.05)
                ctx.fill(Path(roundedRect: beam, cornerRadius: 5),
                         with: .color(PressTheme.brass))

                // Platen (moving block that presses the paper)
                let platenW = baseW * 0.62
                let platenRect = CGRect(x: cx - platenW / 2, y: platenY, width: platenW, height: h * 0.085)
                ctx.fill(Path(roundedRect: platenRect, cornerRadius: 5),
                         with: .color(PressTheme.bgCardHi))
                ctx.stroke(Path(roundedRect: platenRect, cornerRadius: 5),
                           with: .color(PressTheme.brass.opacity(0.6)), lineWidth: 1.5)

                // Paper sheet under platen
                let paperW = platenW * 0.7
                let paperRect = CGRect(x: cx - paperW / 2, y: cy + h * 0.06,
                                       width: paperW, height: h * 0.10)
                ctx.fill(Path(roundedRect: paperRect, cornerRadius: 2),
                         with: .color(PressTheme.paper))
                // ink lines on paper
                var lines = Path()
                for i in 0..<3 {
                    let ly = paperRect.minY + paperRect.height * (0.28 + Double(i) * 0.22)
                    lines.move(to: CGPoint(x: paperRect.minX + 6, y: ly))
                    lines.addLine(to: CGPoint(x: paperRect.maxX - 6, y: ly))
                }
                ctx.stroke(lines, with: .color(PressTheme.ink.opacity(0.5)), lineWidth: 1.2)

                // Connecting rod from beam to platen
                var rod = Path()
                rod.move(to: CGPoint(x: cx, y: beam.maxY))
                rod.addLine(to: CGPoint(x: cx, y: platenRect.minY))
                ctx.stroke(rod, with: .color(PressTheme.brassDim), lineWidth: w * 0.025)

                // Flywheel (spins when working)
                let wheelR = w * 0.10
                let wcx = cx + baseW / 2 + w * 0.02
                let wcy = cy - h * 0.02
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: wcx - wheelR, y: wcy - wheelR, width: wheelR * 2, height: wheelR * 2)),
                    with: .color(PressTheme.brass), lineWidth: w * 0.018)
                let spin = working ? t * 4.0 : 0
                for i in 0..<6 {
                    let a = spin + Double(i) / 6.0 * .pi * 2
                    var spoke = Path()
                    spoke.move(to: CGPoint(x: wcx, y: wcy))
                    spoke.addLine(to: CGPoint(x: wcx + cos(a) * wheelR, y: wcy + sin(a) * wheelR))
                    ctx.stroke(spoke, with: .color(PressTheme.brass.opacity(0.7)), lineWidth: 1.5)
                }

                // Heat shimmer (red haze when hot)
                if heat > 50 {
                    let intensity = (heat - 50) / 50.0 * 0.18
                    ctx.fill(
                        Path(CGRect(x: 0, y: 0, width: w, height: h)),
                        with: .color(PressTheme.heatHigh.opacity(intensity)))
                }
            }
        }
    }
}
