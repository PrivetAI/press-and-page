import SwiftUI

struct PressRoomView: View {
    @ObservedObject var game: PressGame

    var body: some View {
        ZStack {
            PressTheme.bgDeep.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    folioHeader
                    heatPanel
                    pressStage
                    actionRow
                    shopHeader
                    ForEach(pressDefs, id: \.id) { def in
                        PressShopRow(game: game, pressId: def.id)
                    }
                    Color.clear.frame(height: 10)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: Folio counter
    private var folioHeader: some View {
        VStack(spacing: 2) {
            Text("FOLIOS")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .tracking(3)
                .foregroundColor(PressTheme.textDim)
            Text(PressFormat.abbrev(game.folios))
                .font(.system(size: 44, weight: .heavy, design: .serif))
                .foregroundColor(PressTheme.paper)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text("\(PressFormat.abbrev(game.foliosPerSecond)) / sec  ·  Rep \(PressFormat.multiplier(game.reputationMult))")
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundColor(PressTheme.candle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .pressCard()
    }

    // MARK: Heat meter + raid warning
    private var heatPanel: some View {
        VStack(spacing: 9) {
            HStack {
                PressFlameIcon(size: 18, color: heatColor)
                Text("HEAT")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundColor(PressTheme.textDim)
                Spacer()
                Text("\(Int(game.heat))%")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .foregroundColor(heatColor)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(PressTheme.bgDeep)
                    Capsule()
                        .fill(LinearGradient(colors: [PressTheme.heatLow, heatColor],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(6, geo.size.width * CGFloat(game.heat / 100)))
                }
            }
            .frame(height: 10)

            HStack(spacing: 6) {
                raidWarning
            }
        }
        .padding(14)
        .pressCard(highlight: game.heat > 70)
    }

    private var raidWarning: some View {
        let secs = game.raidCountdown
        let imminent = secs < 12
        return HStack(spacing: 8) {
            if imminent {
                PressShieldIcon(size: 16, color: PressTheme.danger)
                Text("RAID IMMINENT — \(Int(secs))s")
                    .font(.system(size: 12.5, weight: .bold, design: .serif))
                    .foregroundColor(PressTheme.danger)
            } else {
                PressEyeIcon(size: 16, color: PressTheme.textDim)
                Text("Next raid in \(PressFormat.time(secs))")
                    .font(.system(size: 12.5, weight: .medium, design: .serif))
                    .foregroundColor(PressTheme.textDim)
            }
            Spacer()
            Text("would take \(PressFormat.percent(game.projectedRaidLossFraction)) on hand")
                .font(.system(size: 11, design: .serif))
                .foregroundColor(imminent ? PressTheme.heatMid : PressTheme.textFaint)
        }
    }

    private var heatColor: Color {
        if game.heat > 70 { return PressTheme.heatHigh }
        if game.heat > 40 { return PressTheme.heatMid }
        return PressTheme.heatLow
    }

    // MARK: Press stage (Canvas + tap)
    private var pressStage: some View {
        GeometryReader { geo in
            let screenSize = geo.size
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(RadialGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.20, green: 0.15, blue: 0.10),
                            PressTheme.bgPanel
                        ]),
                        center: .center, startRadius: 8, endRadius: 240))

                PressMachineView(working: !game.isProductionPaused,
                                 heat: game.heat,
                                 screenSize: screenSize)
                    .allowsHitTesting(false)

                // Floaters
                ForEach(game.floaters) { f in
                    PressFloaterLabel(text: f.text)
                        .position(f.position)
                        .allowsHitTesting(false)
                }

                if game.isProductionPaused {
                    VStack(spacing: 4) {
                        Text("LYING LOW")
                            .font(.system(size: 18, weight: .heavy, design: .serif))
                            .tracking(3)
                            .foregroundColor(PressTheme.paperDim)
                        Text("presses paused")
                            .font(.system(size: 12, design: .serif)).italic()
                            .foregroundColor(PressTheme.textFaint)
                    }
                }

                // Tap hint
                if game.pressCounts.reduce(0, +) == 0 && game.folios < 30 {
                    VStack {
                        Spacer()
                        Text("Tap the press to set a page")
                            .font(.system(size: 12, weight: .medium, design: .serif))
                            .foregroundColor(PressTheme.candle.opacity(0.9))
                            .padding(.bottom, 12)
                    }
                }
            }
            .contentShape(Rectangle())
            // iOS 15.6: use DragGesture(minimumDistance:0), NOT onTapGesture { location }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { v in game.tap(at: v.location) }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(game.raidFlash ? PressTheme.danger : PressTheme.brassDim.opacity(0.4),
                            lineWidth: game.raidFlash ? 3 : 1)
            )
        }
        .frame(height: 230)
    }

    // MARK: Action row (Go to Ground)
    private var actionRow: some View {
        HStack(spacing: 12) {
            // Tap value chip
            VStack(spacing: 2) {
                Text("PER TAP")
                    .font(.system(size: 9.5, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundColor(PressTheme.textFaint)
                Text("+\(PressFormat.abbrev(game.tapValue))")
                    .font(.system(size: 18, weight: .heavy, design: .serif))
                    .foregroundColor(PressTheme.paper)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .pressCard()

            // Go to Ground
            Button(action: { game.goToGround() }) {
                VStack(spacing: 3) {
                    Text("GO TO GROUND")
                        .font(.system(size: 13, weight: .heavy, design: .serif))
                        .foregroundColor(game.goToGroundCooldown > 0 ? PressTheme.textFaint : PressTheme.ink)
                    if game.goToGroundCooldown > 0 {
                        Text("ready in \(Int(game.goToGroundCooldown))s")
                            .font(.system(size: 10.5, design: .serif))
                            .foregroundColor(PressTheme.textFaint)
                    } else {
                        Text("drop Heat · pause 5s")
                            .font(.system(size: 10.5, design: .serif))
                            .foregroundColor(PressTheme.ink.opacity(0.7))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(game.goToGroundCooldown > 0 ? PressTheme.bgCard : PressTheme.brass)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(PressTheme.brassDim.opacity(0.4), lineWidth: 1)
                )
            }
            .buttonStyle(PlainButtonStyle())
            .frame(maxWidth: .infinity)
        }
    }

    private var shopHeader: some View {
        HStack {
            Text("THE PRESSES")
                .font(.system(size: 13, weight: .heavy, design: .serif))
                .tracking(2)
                .foregroundColor(PressTheme.brass)
            Spacer()
            Text("hold to buy ×10")
                .font(.system(size: 10.5, design: .serif))
                .foregroundColor(PressTheme.textFaint)
        }
        .padding(.top, 6)
    }
}

// MARK: - Floater label
struct PressFloaterLabel: View {
    let text: String
    @State private var rise: CGFloat = 0
    @State private var fade: Double = 1
    var body: some View {
        Text(text)
            .font(.system(size: 17, weight: .heavy, design: .serif))
            .foregroundColor(PressTheme.candle)
            .shadow(color: .black.opacity(0.6), radius: 2, x: 0, y: 1)
            .offset(y: rise)
            .opacity(fade)
            .onAppear {
                withAnimation(.easeOut(duration: 1.0)) {
                    rise = -46
                    fade = 0
                }
            }
    }
}

// MARK: - Shop row
struct PressShopRow: View {
    @ObservedObject var game: PressGame
    let pressId: Int

    var body: some View {
        let def = pressDefs[pressId]
        let count = game.pressCounts[pressId]
        let cost = game.pressCost(pressId)
        let affordable = game.folios >= cost
        let unlocked = isUnlocked

        return Button(action: { game.buyPress(pressId) }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(PressTheme.bgDeep)
                        .frame(width: 50, height: 50)
                    PressTypeBlockIcon(size: 36, color: unlocked ? PressTheme.brass : PressTheme.textFaint)
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(unlocked ? def.name : "Locked")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .foregroundColor(unlocked ? PressTheme.paper : PressTheme.textFaint)
                        if count > 0 {
                            Text("×\(count)")
                                .font(.system(size: 13, weight: .heavy, design: .serif))
                                .foregroundColor(PressTheme.candle)
                        }
                    }
                    if unlocked {
                        Text("\(PressFormat.abbrev(game.pressRate(pressId) * game.globalYieldMult))/sec")
                            .font(.system(size: 11.5, design: .serif))
                            .foregroundColor(PressTheme.textDim)
                    } else {
                        Text("reach \(PressFormat.abbrev(unlockCost)) Folios")
                            .font(.system(size: 11.5, design: .serif))
                            .foregroundColor(PressTheme.textFaint)
                    }
                }
                Spacer()
                if unlocked {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(PressFormat.abbrev(cost))
                            .font(.system(size: 14, weight: .heavy, design: .serif))
                            .foregroundColor(affordable ? PressTheme.positive : PressTheme.textFaint)
                        Text("Folios")
                            .font(.system(size: 9.5, design: .serif))
                            .foregroundColor(PressTheme.textFaint)
                    }
                }
            }
            .padding(12)
            .pressCard(highlight: affordable && unlocked)
            .opacity(unlocked ? 1 : 0.6)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!unlocked)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.45).onEnded { _ in
                if unlocked { game.buyMaxPress(pressId) }
            }
        )
    }

    // A tier unlocks once you've earned ~40% of its base cost lifetime, or own the previous tier.
    private var unlockCost: Double { pressDefs[pressId].baseCost * 0.4 }
    private var isUnlocked: Bool {
        if pressId == 0 { return true }
        if game.pressCounts[pressId] > 0 { return true }
        if game.pressCounts[pressId - 1] > 0 { return true }
        return game.lifetimeEarnedAllTime >= unlockCost
    }
}
