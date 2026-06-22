import SwiftUI

struct PressRootView: View {
    @StateObject private var game = PressGame()
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            PressTheme.bgDeep.ignoresSafeArea()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 0:
                        NavigationView { PressRoomView(game: game) }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 1:
                        NavigationView { NetworkView(game: game) }
                            .navigationViewStyle(StackNavigationViewStyle())
                    case 2:
                        NavigationView { LibraryView(game: game) }
                            .navigationViewStyle(StackNavigationViewStyle())
                    default:
                        NavigationView { SettingsView(game: game) }
                            .navigationViewStyle(StackNavigationViewStyle())
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }

            // Offline summary overlay
            if let summary = game.offlineSummary {
                PressOfflineSummaryView(summary: summary) {
                    game.dismissOfflineSummary()
                }
            }
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .background:
                game.handleBackground()
            case .inactive:
                break   // transitional — fires both ways, do nothing (pitfall)
            case .active:
                game.handleActive()
            @unknown default:
                break
            }
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Press Room",
                      AnyView(PressLeverIcon(size: 24, color: tint(0))))
            tabButton(1, "Network",
                      AnyView(PressNetworkIcon(size: 24, color: tint(1))))
            tabButton(2, "Library",
                      AnyView(PressBookIcon(size: 24, color: tint(2))))
            tabButton(3, "Settings",
                      AnyView(PressGearIcon(size: 24, color: tint(3))))
        }
        .padding(.top, 9)
        .padding(.bottom, 6)
        .background(
            PressTheme.bgPanel
                .overlay(Rectangle().fill(PressTheme.brassDim.opacity(0.3)).frame(height: 1), alignment: .top)
                .edgesIgnoringSafeArea(.bottom)
        )
    }

    private func tint(_ i: Int) -> Color {
        selectedTab == i ? PressTheme.brass : PressTheme.textFaint
    }

    private func tabButton(_ index: Int, _ label: String, _ icon: AnyView) -> some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.12)) { selectedTab = index }
        }) {
            VStack(spacing: 4) {
                icon.frame(height: 26)
                Text(label)
                    .font(.system(size: 10.5, weight: selectedTab == index ? .bold : .regular, design: .serif))
                    .foregroundColor(tint(index))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Shared UI bits

struct PressCardBackground: ViewModifier {
    var highlight: Bool = false
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(highlight ? PressTheme.bgCardHi : PressTheme.bgCard)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(PressTheme.brassDim.opacity(0.35), lineWidth: 1)
            )
    }
}

extension View {
    func pressCard(highlight: Bool = false) -> some View {
        modifier(PressCardBackground(highlight: highlight))
    }
}

struct PressScreenHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 26, weight: .heavy, design: .serif))
                .foregroundColor(PressTheme.paper)
            Text(subtitle)
                .font(.system(size: 13, weight: .regular, design: .serif))
                .italic()
                .foregroundColor(PressTheme.textDim)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PressOfflineSummaryView: View {
    let summary: PressGame.OfflineSummary
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()
            VStack(spacing: 18) {
                PressTypeBlockIcon(size: 64, color: PressTheme.brass)
                Text("While You Were Away")
                    .font(.system(size: 22, weight: .heavy, design: .serif))
                    .foregroundColor(PressTheme.paper)
                Text("The presses ran quietly in your absence.")
                    .font(.system(size: 13, design: .serif))
                    .italic()
                    .foregroundColor(PressTheme.textDim)
                    .multilineTextAlignment(.center)

                VStack(spacing: 6) {
                    Text("for \(PressFormat.time(summary.seconds))")
                        .font(.system(size: 14, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                    Text("+\(PressFormat.abbrev(summary.earned)) Folios")
                        .font(.system(size: 28, weight: .heavy, design: .serif))
                        .foregroundColor(PressTheme.candle)
                }
                .padding(.vertical, 6)

                Text("No raids while the cellar was dark.")
                    .font(.system(size: 11, design: .serif))
                    .foregroundColor(PressTheme.textFaint)

                Button(action: onDismiss) {
                    Text("Back to Work")
                        .font(.system(size: 16, weight: .bold, design: .serif))
                        .foregroundColor(PressTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 12).fill(PressTheme.brass))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.top, 4)
            }
            .padding(26)
            .frame(maxWidth: 340)
            .background(RoundedRectangle(cornerRadius: 20).fill(PressTheme.bgPanel))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(PressTheme.brassDim, lineWidth: 1))
            .padding(28)
        }
    }
}
