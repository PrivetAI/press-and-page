import SwiftUI

// MARK: - Custom Canvas/Shape icons (no SF Symbols, no emoji)

// A type block (printing press hook icon): a small inked metal slug with a letter face.
struct PressTypeBlockIcon: View {
    var size: CGFloat
    var color: Color = PressTheme.brass
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            // body of the slug (perspective block)
            var body = Path()
            body.move(to: CGPoint(x: w * 0.30, y: h * 0.30))
            body.addLine(to: CGPoint(x: w * 0.78, y: h * 0.22))
            body.addLine(to: CGPoint(x: w * 0.78, y: h * 0.74))
            body.addLine(to: CGPoint(x: w * 0.30, y: h * 0.82))
            body.closeSubpath()
            ctx.fill(body, with: .color(color.opacity(0.85)))
            // left face (darker)
            var side = Path()
            side.move(to: CGPoint(x: w * 0.30, y: h * 0.30))
            side.addLine(to: CGPoint(x: w * 0.30, y: h * 0.82))
            side.addLine(to: CGPoint(x: w * 0.18, y: h * 0.74))
            side.addLine(to: CGPoint(x: w * 0.18, y: h * 0.22))
            side.closeSubpath()
            ctx.fill(side, with: .color(color.opacity(0.5)))
            // top face
            var top = Path()
            top.move(to: CGPoint(x: w * 0.30, y: h * 0.30))
            top.addLine(to: CGPoint(x: w * 0.18, y: h * 0.22))
            top.addLine(to: CGPoint(x: w * 0.66, y: h * 0.14))
            top.addLine(to: CGPoint(x: w * 0.78, y: h * 0.22))
            top.closeSubpath()
            ctx.fill(top, with: .color(color.opacity(0.65)))
            // letter "P" face cut
            var letter = Path()
            let lx = w * 0.42, ly = h * 0.36
            letter.addRect(CGRect(x: lx, y: ly, width: w * 0.07, height: h * 0.30))
            letter.addEllipse(in: CGRect(x: lx + w * 0.05, y: ly, width: w * 0.18, height: h * 0.16))
            ctx.fill(letter, with: .color(PressTheme.ink.opacity(0.9)))
            var inner = Path()
            inner.addEllipse(in: CGRect(x: lx + w * 0.09, y: ly + h * 0.035, width: w * 0.10, height: h * 0.09))
            ctx.fill(inner, with: .color(color.opacity(0.85)))
        }
        .frame(width: size, height: size)
    }
}

// Press room tab: a lever press
struct PressLeverIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var base = Path()
            base.addRect(CGRect(x: w * 0.18, y: h * 0.70, width: w * 0.64, height: h * 0.12))
            ctx.fill(base, with: .color(color))
            var post = Path()
            post.addRect(CGRect(x: w * 0.28, y: h * 0.30, width: w * 0.10, height: h * 0.42))
            post.addRect(CGRect(x: w * 0.62, y: h * 0.30, width: w * 0.10, height: h * 0.42))
            ctx.fill(post, with: .color(color))
            var bar = Path()
            bar.addRect(CGRect(x: w * 0.24, y: h * 0.28, width: w * 0.52, height: h * 0.10))
            ctx.fill(bar, with: .color(color))
            var lever = Path()
            lever.move(to: CGPoint(x: w * 0.50, y: h * 0.33))
            lever.addLine(to: CGPoint(x: w * 0.82, y: h * 0.16))
            ctx.stroke(lever, with: .color(color), lineWidth: max(2, w * 0.06))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.78, y: h * 0.10, width: w * 0.14, height: h * 0.14)),
                     with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

// Network tab: connected nodes
struct PressNetworkIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let pts = [CGPoint(x: w * 0.5, y: h * 0.18),
                       CGPoint(x: w * 0.20, y: h * 0.62),
                       CGPoint(x: w * 0.80, y: h * 0.62),
                       CGPoint(x: w * 0.5, y: h * 0.85)]
            var lines = Path()
            lines.move(to: pts[0]); lines.addLine(to: pts[1])
            lines.move(to: pts[0]); lines.addLine(to: pts[2])
            lines.move(to: pts[1]); lines.addLine(to: pts[3])
            lines.move(to: pts[2]); lines.addLine(to: pts[3])
            lines.move(to: pts[1]); lines.addLine(to: pts[2])
            ctx.stroke(lines, with: .color(color.opacity(0.7)), lineWidth: max(1.5, w * 0.03))
            for p in pts {
                let r = w * 0.10
                ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)),
                         with: .color(color))
            }
        }
        .frame(width: size, height: size)
    }
}

// Library tab: a book
struct PressBookIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var cover = Path(roundedRect: CGRect(x: w * 0.22, y: h * 0.20, width: w * 0.56, height: h * 0.60),
                             cornerRadius: w * 0.04)
            ctx.fill(cover, with: .color(color))
            var spine = Path()
            spine.addRect(CGRect(x: w * 0.30, y: h * 0.20, width: w * 0.04, height: h * 0.60))
            ctx.fill(spine, with: .color(PressTheme.bgDeep.opacity(0.5)))
            var lines = Path()
            for i in 0..<3 {
                let y = h * (0.34 + Double(i) * 0.13)
                lines.move(to: CGPoint(x: w * 0.40, y: y))
                lines.addLine(to: CGPoint(x: w * 0.70, y: y))
            }
            ctx.stroke(lines, with: .color(PressTheme.bgDeep.opacity(0.45)), lineWidth: max(1, w * 0.025))
        }
        .frame(width: size, height: size)
    }
}

// Settings tab: a gear
struct PressGearIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            let cx = w / 2, cy = h / 2
            let rOuter = w * 0.40, rInner = w * 0.30
            let teeth = 8
            var gear = Path()
            for i in 0..<(teeth * 2) {
                let ang = Double(i) / Double(teeth * 2) * .pi * 2
                let r = i % 2 == 0 ? rOuter : rInner
                let pt = CGPoint(x: cx + cos(ang) * r, y: cy + sin(ang) * r)
                if i == 0 { gear.move(to: pt) } else { gear.addLine(to: pt) }
            }
            gear.closeSubpath()
            ctx.fill(gear, with: .color(color))
            let hr = w * 0.13
            ctx.fill(Path(ellipseIn: CGRect(x: cx - hr, y: cy - hr, width: hr * 2, height: hr * 2)),
                     with: .color(PressTheme.bgDeep))
        }
        .frame(width: size, height: size)
    }
}

// A small flame/candle accent
struct PressFlameIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var flame = Path()
            flame.move(to: CGPoint(x: w * 0.5, y: h * 0.12))
            flame.addQuadCurve(to: CGPoint(x: w * 0.78, y: h * 0.60),
                               control: CGPoint(x: w * 0.85, y: h * 0.30))
            flame.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.90),
                               control: CGPoint(x: w * 0.74, y: h * 0.88))
            flame.addQuadCurve(to: CGPoint(x: w * 0.22, y: h * 0.60),
                               control: CGPoint(x: w * 0.26, y: h * 0.88))
            flame.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.12),
                               control: CGPoint(x: w * 0.15, y: h * 0.30))
            ctx.fill(flame, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

// Shield / concealment icon
struct PressShieldIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var sh = Path()
            sh.move(to: CGPoint(x: w * 0.5, y: h * 0.12))
            sh.addLine(to: CGPoint(x: w * 0.84, y: h * 0.26))
            sh.addLine(to: CGPoint(x: w * 0.84, y: h * 0.54))
            sh.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.90),
                            control: CGPoint(x: w * 0.82, y: h * 0.80))
            sh.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.54),
                            control: CGPoint(x: w * 0.18, y: h * 0.80))
            sh.addLine(to: CGPoint(x: w * 0.16, y: h * 0.26))
            sh.closeSubpath()
            ctx.fill(sh, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

// Eye / lookout icon
struct PressEyeIcon: View {
    var size: CGFloat
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width, h = sz.height
            var eye = Path()
            eye.move(to: CGPoint(x: w * 0.12, y: h * 0.5))
            eye.addQuadCurve(to: CGPoint(x: w * 0.88, y: h * 0.5),
                             control: CGPoint(x: w * 0.5, y: h * 0.16))
            eye.addQuadCurve(to: CGPoint(x: w * 0.12, y: h * 0.5),
                             control: CGPoint(x: w * 0.5, y: h * 0.84))
            ctx.stroke(eye, with: .color(color), lineWidth: max(1.5, w * 0.04))
            let r = w * 0.16
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.5 - r, y: h * 0.5 - r, width: r * 2, height: r * 2)),
                     with: .color(color))
        }
        .frame(width: size, height: size)
    }
}
