import SwiftUI

struct NetworkView: View {
    @ObservedObject var game: PressGame
    @State private var showPrestigeConfirm = false

    var body: some View {
        ZStack {
            PressTheme.bgDeep.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    PressScreenHeader(title: "The Network",
                                      subtitle: "Improve the work · hide it · grow your name")
                        .padding(.top, 8)

                    folioBar

                    sectionTitle("INK & TYPE", PressTheme.brass)
                    Text("Global upgrades — each one adds to your output, forever.")
                        .sectionNote()
                    ForEach(globalUpgradeDefs, id: \.id) { def in
                        globalUpgradeRow(def)
                    }

                    sectionTitle("PRESS REFINEMENTS", PressTheme.brass)
                    Text("Boost a single press line. Three refinements each.")
                        .sectionNote()
                    ForEach(pressDefs, id: \.id) { def in
                        if game.pressCounts[def.id] > 0 {
                            pressUpgradeBlock(def.id)
                        }
                    }
                    if game.pressCounts.allSatisfy({ $0 == 0 }) {
                        Text("Buy a press to unlock its refinements.")
                            .sectionNote()
                    }

                    sectionTitle("CONCEALMENT", PressTheme.heatMid)
                    Text("Lower how much a raid can seize from your hoard.")
                        .sectionNote()
                    HStack {
                        Text("Current protection")
                            .font(.system(size: 12, design: .serif)).foregroundColor(PressTheme.textDim)
                        Spacer()
                        Text("-\(PressFormat.percent(game.concealmentReduction)) raid loss")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundColor(PressTheme.positive)
                    }
                    .padding(.horizontal, 4)
                    ForEach(concealmentDefs, id: \.id) { def in
                        mitigationRow(def, owned: game.concealment[def.id],
                                      icon: AnyView(PressShieldIcon(size: 30, color: game.concealment[def.id] ? PressTheme.positive : PressTheme.heatMid))) {
                            game.buyConcealment(def.id)
                        }
                    }

                    sectionTitle("LOOKOUTS", PressTheme.heatMid)
                    Text("Slow the watch — raids come less often.")
                        .sectionNote()
                    HStack {
                        Text("Raid interval")
                            .font(.system(size: 12, design: .serif)).foregroundColor(PressTheme.textDim)
                        Spacer()
                        Text("every \(PressFormat.time(game.raidInterval))")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundColor(PressTheme.positive)
                    }
                    .padding(.horizontal, 4)
                    ForEach(lookoutDefs, id: \.id) { def in
                        mitigationRow(def, owned: game.lookouts[def.id],
                                      icon: AnyView(PressEyeIcon(size: 30, color: game.lookouts[def.id] ? PressTheme.positive : PressTheme.heatMid))) {
                            game.buyLookout(def.id)
                        }
                    }

                    sectionTitle("NEW IMPRINT", PressTheme.candle)
                    prestigePanel

                    Color.clear.frame(height: 16)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationBarHidden(true)
        .overlay(prestigeConfirmOverlay)
    }

    private var folioBar: some View {
        HStack {
            Text("\(PressFormat.abbrev(game.folios)) Folios")
                .font(.system(size: 18, weight: .heavy, design: .serif))
                .foregroundColor(PressTheme.paper)
            Spacer()
            Text("\(PressFormat.abbrev(game.foliosPerSecond))/sec")
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundColor(PressTheme.candle)
        }
        .padding(14)
        .pressCard()
    }

    private func sectionTitle(_ t: String, _ color: Color) -> some View {
        HStack {
            Text(t)
                .font(.system(size: 13, weight: .heavy, design: .serif))
                .tracking(2)
                .foregroundColor(color)
            Spacer()
        }
        .padding(.top, 8)
    }

    // MARK: Global upgrade row
    private func globalUpgradeRow(_ def: GlobalUpgradeDef) -> some View {
        let owned = game.globalUpgrades[def.id]
        let affordable = game.folios >= def.cost
        return Button(action: { game.buyGlobalUpgrade(def.id) }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(PressTheme.bgDeep).frame(width: 46, height: 46)
                    PressFlameIcon(size: 26, color: owned ? PressTheme.positive : PressTheme.brass)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(def.name)
                        .font(.system(size: 15, weight: .bold, design: .serif))
                        .foregroundColor(PressTheme.paper)
                    Text(def.blurb)
                        .font(.system(size: 11.5, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                rightStatus(owned: owned, affordable: affordable, cost: def.cost)
            }
            .padding(12)
            .pressCard(highlight: affordable && !owned)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(owned)
    }

    // MARK: Per-press upgrade block
    private func pressUpgradeBlock(_ pressId: Int) -> some View {
        let defs = pressUpgradeDefs(for: pressId)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(pressDefs[pressId].name)
                    .font(.system(size: 14, weight: .heavy, design: .serif))
                    .foregroundColor(PressTheme.paper)
                Spacer()
                Text(PressFormat.multiplier(game.pressLocalMult(pressId)))
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .foregroundColor(PressTheme.candle)
            }
            ForEach(0..<3, id: \.self) { tier in
                let d = defs[tier]
                let owned = game.pressUpgrades[pressId][tier]
                let affordable = game.folios >= d.cost
                Button(action: { game.buyPressUpgrade(pressId, tier) }) {
                    HStack {
                        Text(d.name)
                            .font(.system(size: 13, weight: .medium, design: .serif))
                            .foregroundColor(owned ? PressTheme.positive : PressTheme.textMain)
                        Text("+100% line")
                            .font(.system(size: 10.5, design: .serif))
                            .foregroundColor(PressTheme.textFaint)
                        Spacer()
                        if owned {
                            Text("installed")
                                .font(.system(size: 11, weight: .bold, design: .serif))
                                .foregroundColor(PressTheme.positive)
                        } else {
                            Text(PressFormat.abbrev(d.cost))
                                .font(.system(size: 12.5, weight: .heavy, design: .serif))
                                .foregroundColor(affordable ? PressTheme.positive : PressTheme.textFaint)
                        }
                    }
                    .padding(.vertical, 7).padding(.horizontal, 10)
                    .background(RoundedRectangle(cornerRadius: 9).fill(PressTheme.bgDeep.opacity(0.6)))
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(owned)
            }
        }
        .padding(12)
        .pressCard()
    }

    // MARK: Mitigation row
    private func mitigationRow(_ def: MitigationDef, owned: Bool, icon: AnyView, action: @escaping () -> Void) -> some View {
        let affordable = game.folios >= def.cost
        return Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(PressTheme.bgDeep).frame(width: 46, height: 46)
                    icon
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(def.name)
                        .font(.system(size: 14.5, weight: .bold, design: .serif))
                        .foregroundColor(PressTheme.paper)
                    Text(def.blurb)
                        .font(.system(size: 11.5, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                rightStatus(owned: owned, affordable: affordable, cost: def.cost)
            }
            .padding(12)
            .pressCard(highlight: affordable && !owned)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(owned)
    }

    private func rightStatus(owned: Bool, affordable: Bool, cost: Double) -> some View {
        Group {
            if owned {
                Text("owned")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .foregroundColor(PressTheme.positive)
            } else {
                VStack(alignment: .trailing, spacing: 1) {
                    Text(PressFormat.abbrev(cost))
                        .font(.system(size: 14, weight: .heavy, design: .serif))
                        .foregroundColor(affordable ? PressTheme.positive : PressTheme.textFaint)
                    Text("Folios").font(.system(size: 9, design: .serif)).foregroundColor(PressTheme.textFaint)
                }
            }
        }
    }

    // MARK: Prestige panel
    private var prestigePanel: some View {
        VStack(spacing: 12) {
            Text("Relocate the press to a new cellar under a new name. You lose your Folios, presses, and upgrades — but keep your Reputation and the Banned Library, and gain a permanent output boost.")
                .font(.system(size: 12.5, design: .serif))
                .foregroundColor(PressTheme.textDim)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                statBlock("REPUTATION", PressFormat.multiplier(game.reputationMult), PressTheme.candle)
                statBlock("IMPRINTS", "\(game.imprintsFounded)", PressTheme.paper)
                statBlock("ON RELOCATE", "+\(String(format: "%.2f", game.pendingReputationGain))x", PressTheme.positive)
            }

            Button(action: {
                if game.canPrestige { showPrestigeConfirm = true }
            }) {
                Text(game.canPrestige ? "FOUND A NEW IMPRINT" : "Earn more before relocating")
                    .font(.system(size: 15, weight: .heavy, design: .serif))
                    .foregroundColor(game.canPrestige ? PressTheme.ink : PressTheme.textFaint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 12)
                        .fill(game.canPrestige ? PressTheme.candle : PressTheme.bgCard))
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(!game.canPrestige)

            if !game.canPrestige {
                Text("Needs at least +0.10x (≈100K Folios earned this imprint).")
                    .font(.system(size: 10.5, design: .serif))
                    .foregroundColor(PressTheme.textFaint)
            }
        }
        .padding(14)
        .pressCard(highlight: game.canPrestige)
    }

    private func statBlock(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label).font(.system(size: 9, weight: .bold, design: .serif)).tracking(1)
                .foregroundColor(PressTheme.textFaint)
            Text(value).font(.system(size: 17, weight: .heavy, design: .serif)).foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 9).fill(PressTheme.bgDeep.opacity(0.6)))
    }

    @ViewBuilder private var prestigeConfirmOverlay: some View {
        if showPrestigeConfirm {
            ZStack {
                Color.black.opacity(0.78).ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("Found a New Imprint?")
                        .font(.system(size: 20, weight: .heavy, design: .serif))
                        .foregroundColor(PressTheme.paper)
                    Text("You will gain +\(String(format: "%.2f", game.pendingReputationGain))x Reputation (now \(PressFormat.multiplier(game.reputationMult + game.pendingReputationGain))). All presses, Folios, and upgrades reset.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 12) {
                        Button(action: { showPrestigeConfirm = false }) {
                            Text("Stay").font(.system(size: 15, weight: .bold, design: .serif))
                                .foregroundColor(PressTheme.textMain)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 11).fill(PressTheme.bgCard))
                        }.buttonStyle(PlainButtonStyle())
                        Button(action: {
                            game.prestige(); showPrestigeConfirm = false
                        }) {
                            Text("Relocate").font(.system(size: 15, weight: .heavy, design: .serif))
                                .foregroundColor(PressTheme.ink)
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 11).fill(PressTheme.candle))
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

private extension Text {
    func sectionNote() -> some View {
        self.font(.system(size: 11.5, design: .serif))
            .italic()
            .foregroundColor(PressTheme.textFaint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}
