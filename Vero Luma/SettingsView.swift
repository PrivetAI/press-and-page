import SwiftUI

struct SettingsView: View {
    @ObservedObject var game: PressGame
    @State private var showPrivacy = false
    @State private var showResetConfirm = false

    var body: some View {
        ZStack {
            PressTheme.bgDeep.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    PressScreenHeader(title: "The Cellar",
                                      subtitle: "Records, secrets, and settings")
                        .padding(.top, 8)

                    statsCard
                    aboutCard
                    privacyButton
                    resetButton
                    Color.clear.frame(height: 16)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showPrivacy) {
            PressWebPanel(urlString: "https://meadowidle.org/click.php")
                .edgesIgnoringSafeArea(.bottom)
                .background(Color.black.ignoresSafeArea())
        }
        .overlay(resetOverlay)
    }

    private var statsCard: some View {
        VStack(spacing: 0) {
            statRow("Folios on hand", PressFormat.abbrev(game.folios))
            divider
            statRow("Output per second", "\(PressFormat.abbrev(game.foliosPerSecond))/sec")
            divider
            statRow("Earned (this imprint)", PressFormat.abbrev(game.totalEarned))
            divider
            statRow("Earned (all time)", PressFormat.abbrev(game.lifetimeEarnedAllTime))
            divider
            statRow("Presses owned", "\(game.pressCounts.reduce(0, +))")
            divider
            statRow("Reputation", PressFormat.multiplier(game.reputationMult))
            divider
            statRow("Imprints founded", "\(game.imprintsFounded)")
            divider
            statRow("Raids survived", "\(game.raidsSurvived)")
            divider
            statRow("Current heat", "\(Int(game.heat))%")
            divider
            statRow("Books recovered", "\(game.booksUnlocked.filter { $0 }.count) / \(bannedBooks.count)")
        }
        .padding(14)
        .pressCard()
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13.5, design: .serif))
                .foregroundColor(PressTheme.textDim)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundColor(PressTheme.paper)
        }
        .padding(.vertical, 7)
    }

    private var divider: some View {
        Rectangle().fill(PressTheme.brassDim.opacity(0.18)).frame(height: 1)
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PressTypeBlockIcon(size: 34, color: PressTheme.brass)
                Text("Vero Luma")
                    .font(.system(size: 17, weight: .heavy, design: .serif))
                    .foregroundColor(PressTheme.paper)
                Spacer()
                Text("v1.0").font(.system(size: 12, design: .serif)).foregroundColor(PressTheme.textFaint)
            }
            Text("Run a clandestine printing press from a candlelit cellar. Print Folios, grow your network, hide from the watch, and keep the forbidden words flowing.")
                .font(.system(size: 12.5, design: .serif))
                .foregroundColor(PressTheme.textDim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .pressCard()
    }

    private var privacyButton: some View {
        Button(action: { showPrivacy = true }) {
            HStack {
                PressShieldIcon(size: 22, color: PressTheme.brass)
                Text("Privacy Policy")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .foregroundColor(PressTheme.paper)
                Spacer()
                Text("open")
                    .font(.system(size: 12, design: .serif))
                    .foregroundColor(PressTheme.textFaint)
            }
            .padding(14)
            .pressCard()
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var resetButton: some View {
        Button(action: { showResetConfirm = true }) {
            HStack {
                Text("Reset All Progress")
                    .font(.system(size: 15, weight: .bold, design: .serif))
                    .foregroundColor(PressTheme.danger)
                Spacer()
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14).fill(PressTheme.bgCard))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(PressTheme.danger.opacity(0.5), lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }

    @ViewBuilder private var resetOverlay: some View {
        if showResetConfirm {
            ZStack {
                Color.black.opacity(0.78).ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("Burn the Records?")
                        .font(.system(size: 20, weight: .heavy, design: .serif))
                        .foregroundColor(PressTheme.paper)
                    Text("This erases everything — Folios, presses, upgrades, Reputation, and the Banned Library. This cannot be undone.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 12) {
                        Button(action: { showResetConfirm = false }) {
                            Text("Keep").font(.system(size: 15, weight: .bold, design: .serif))
                                .foregroundColor(PressTheme.textMain)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 11).fill(PressTheme.bgCard))
                        }.buttonStyle(PlainButtonStyle())
                        Button(action: {
                            game.fullReset(); showResetConfirm = false
                        }) {
                            Text("Erase All").font(.system(size: 15, weight: .heavy, design: .serif))
                                .foregroundColor(PressTheme.paper)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 11).fill(PressTheme.danger))
                        }.buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(24)
                .frame(maxWidth: 340)
                .background(RoundedRectangle(cornerRadius: 18).fill(PressTheme.bgPanel))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(PressTheme.brassDim, lineWidth: 1))
                .padding(28)
            }
        }
    }
}
