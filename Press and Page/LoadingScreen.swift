import SwiftUI

struct PressLoadingScreen: View {
    @State private var glow = false
    @State private var spin = false

    var body: some View {
        ZStack {
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.18, green: 0.14, blue: 0.09),
                    PressTheme.bgDeep
                ]),
                center: .center, startRadius: 10, endRadius: 480
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                ZStack {
                    Circle()
                        .fill(PressTheme.candle.opacity(glow ? 0.20 : 0.08))
                        .frame(width: 180, height: 180)
                        .blur(radius: 30)
                    PressTypeBlockIcon(size: 96, color: PressTheme.brass)
                        .rotationEffect(.degrees(spin ? 6 : -6))
                }

                Text("PRESS AND PAGE")
                    .font(.system(size: 24, weight: .heavy, design: .serif))
                    .tracking(4)
                    .foregroundColor(PressTheme.paper)

                Text("setting the type…")
                    .font(.system(size: 14, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(PressTheme.paperDim)

                PressLoadingBar()
                    .frame(width: 160, height: 5)
                    .padding(.top, 6)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                glow = true
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                spin = true
            }
        }
    }
}

private struct PressLoadingBar: View {
    @State private var phase: CGFloat = -1
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(PressTheme.bgCard)
                Capsule()
                    .fill(PressTheme.brass)
                    .frame(width: geo.size.width * 0.4)
                    .offset(x: phase * geo.size.width)
            }
            .clipShape(Capsule())
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 1.1
                }
            }
        }
    }
}
