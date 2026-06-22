import SwiftUI
import Combine

// MARK: - Static definitions

struct PressDef {
    let id: Int
    let name: String
    let blurb: String
    let baseCost: Double
    let baseRate: Double   // folios/sec at level 1, one unit
}

let pressDefs: [PressDef] = [
    PressDef(id: 0, name: "Hand Press",      blurb: "A worn wooden screw press worked by candlelight.",      baseCost: 15,        baseRate: 0.12),
    PressDef(id: 1, name: "Flatbed Press",   blurb: "Iron frame, even impression, twice the pages.",         baseCost: 110,       baseRate: 1.0),
    PressDef(id: 2, name: "Cylinder Press",  blurb: "A rolling drum feeds sheets without pause.",             baseCost: 1300,      baseRate: 8.0),
    PressDef(id: 3, name: "Rotary Press",    blurb: "Curved plates spin a continuous web of paper.",          baseCost: 14000,     baseRate: 47.0),
    PressDef(id: 4, name: "Linotype Caster", blurb: "Molten slugs cast whole lines of forbidden type.",       baseCost: 200000,    baseRate: 260.0),
    PressDef(id: 5, name: "Web Press",       blurb: "Reels thunder through the night beneath the street.",    baseCost: 3300000,   baseRate: 1400.0),
    PressDef(id: 6, name: "Stereotype Bank", blurb: "A vault of duplicate plates prints a city's worth.",     baseCost: 60000000,  baseRate: 8200.0)
]

struct GlobalUpgradeDef {
    let id: Int
    let name: String
    let blurb: String
    let cost: Double
    let yieldBonus: Double   // additive fraction added to global yield multiplier (0.25 = +25%)
}

// Ink & type upgrades — ADDITIVE to a global yield multiplier (bounded growth).
let globalUpgradeDefs: [GlobalUpgradeDef] = [
    GlobalUpgradeDef(id: 0, name: "Lampblack Ink",     blurb: "Richer ink, crisper pages. +20% all output.",   cost: 600,        yieldBonus: 0.20),
    GlobalUpgradeDef(id: 1, name: "Quality Rag Paper", blurb: "Stronger stock prints faster. +30% all output.", cost: 9000,       yieldBonus: 0.30),
    GlobalUpgradeDef(id: 2, name: "Steel Type Faces",  blurb: "Sharper letters, fewer resets. +40% all output.", cost: 130000,    yieldBonus: 0.40),
    GlobalUpgradeDef(id: 3, name: "Trained Compositors", blurb: "Skilled hands set type swiftly. +55% all output.", cost: 2000000, yieldBonus: 0.55),
    GlobalUpgradeDef(id: 4, name: "Oil Drive Belts",   blurb: "Smooth power across every press. +70% all output.", cost: 32000000, yieldBonus: 0.70),
    GlobalUpgradeDef(id: 5, name: "Master Pressman",   blurb: "A legend runs the floor. +90% all output.",      cost: 500000000,  yieldBonus: 0.90)
]

// Per-press multiplier upgrades (x3 each, ADDITIVE into that press's local multiplier).
struct PressUpgradeDef {
    let pressId: Int
    let tier: Int        // 0,1,2
    let name: String
    let cost: Double
    let bonus: Double    // additive to press local multiplier (1.0 = +100%)
}

func pressUpgradeDefs(for pressId: Int) -> [PressUpgradeDef] {
    let base = pressDefs[pressId].baseCost
    let names = ["Oiled Gears", "Reinforced Frame", "Night Crew"]
    return (0..<3).map { tier in
        PressUpgradeDef(
            pressId: pressId,
            tier: tier,
            name: names[tier],
            cost: base * 12 * pow(9.0, Double(tier)),
            bonus: 1.0   // each adds +100% to this press's local multiplier
        )
    }
}

// Concealment (reduce raid loss %) — additive reductions, capped.
struct MitigationDef {
    let id: Int
    let name: String
    let blurb: String
    let cost: Double
    let value: Double   // meaning depends on kind
}

let concealmentDefs: [MitigationDef] = [
    MitigationDef(id: 0, name: "False Floorboards", blurb: "Hide a portion of the stock. -8% raid loss.",  cost: 2500,     value: 0.08),
    MitigationDef(id: 1, name: "Coded Ledgers",     blurb: "Confuse the inspectors. -8% raid loss.",        cost: 40000,    value: 0.08),
    MitigationDef(id: 2, name: "Hidden Cellar",     blurb: "A second room they never find. -10% raid loss.", cost: 700000,  value: 0.10),
    MitigationDef(id: 3, name: "Bribed Clerk",      blurb: "Records vanish before the raid. -10% raid loss.", cost: 11000000, value: 0.10)
]

let lookoutDefs: [MitigationDef] = [
    MitigationDef(id: 0, name: "Street Urchin",  blurb: "A whistle when the watch turns the corner. Slower raids.", cost: 5000,     value: 0.10),
    MitigationDef(id: 1, name: "Tavern Friend",  blurb: "Word travels faster than the constables. Slower raids.",   cost: 80000,    value: 0.10),
    MitigationDef(id: 2, name: "Rooftop Watcher",blurb: "Eyes on every approach. Slower raids.",                    cost: 1400000,  value: 0.12),
    MitigationDef(id: 3, name: "Inside Informant",blurb: "You hear of raids before they are ordered. Slower raids.", cost: 22000000, value: 0.12)
]

struct BannedBook {
    let id: Int
    let title: String
    let author: String
    let blurb: String
    let requirement: String
    // unlock predicate handled in model
}

let bannedBooks: [BannedBook] = [
    BannedBook(id: 0, title: "The Candle Almanac", author: "A. Quill",
               blurb: "A farmer's calendar that hides a labor manifesto between the planting dates.",
               requirement: "Print your first page"),
    BannedBook(id: 1, title: "On the Folly of Kings", author: "Marit Vedr",
               blurb: "A pamphlet so plain-spoken it was burned in seven squares.",
               requirement: "Earn 1K Folios total"),
    BannedBook(id: 2, title: "Letters from the Cellar", author: "Unsigned",
               blurb: "Correspondence between printers who were never caught.",
               requirement: "Own 10 presses"),
    BannedBook(id: 3, title: "A Dictionary of Forbidden Words", author: "The Compositors' Guild",
               blurb: "Every term the censors struck, set proudly in steel type.",
               requirement: "Earn 100K Folios total"),
    BannedBook(id: 4, title: "The Raid That Failed", author: "Penny Halloran",
               blurb: "An account of the night the watch found only an empty room.",
               requirement: "Survive 5 raids"),
    BannedBook(id: 5, title: "Songs for the Print Floor", author: "Various Hands",
               blurb: "Work songs collected from a hundred secret presses.",
               requirement: "Earn 10M Folios total"),
    BannedBook(id: 6, title: "The New Imprint Manifesto", author: "You",
               blurb: "Written the first time you packed up and began again under a new name.",
               requirement: "Relocate once (New Imprint)"),
    BannedBook(id: 7, title: "Ash and Type", author: "Corvin Ledd",
               blurb: "A memoir of presses lost and rebuilt across three cities.",
               requirement: "Relocate three times"),
    BannedBook(id: 8, title: "The Stereotype Conspiracy", author: "Anonymous",
               blurb: "They said one plate could print a revolution. They were right.",
               requirement: "Own a Stereotype Bank"),
    BannedBook(id: 9, title: "Quiet as Ink", author: "M. Wren",
               blurb: "A treatise on staying unseen while saying everything.",
               requirement: "Reach Reputation x2.0")
]

// MARK: - Floating number model (value-type for redraw safety)
struct FloatingFolio: Identifiable {
    let id = UUID()
    var text: String
    var position: CGPoint
    var born: Date
}

// MARK: - The game model

final class PressGame: ObservableObject {
    // Core resources
    @Published var folios: Double = 0
    @Published var totalEarned: Double = 0     // lifetime, this imprint (drives books/prestige)
    @Published var lifetimeEarnedAllTime: Double = 0

    // Presses: counts and per-press upgrade purchases
    @Published var pressCounts: [Int] = Array(repeating: 0, count: pressDefs.count)
    @Published var pressUpgrades: [[Bool]] = pressDefs.map { _ in [false, false, false] }

    // Global upgrades
    @Published var globalUpgrades: [Bool] = globalUpgradeDefs.map { _ in false }

    // Mitigations
    @Published var concealment: [Bool] = concealmentDefs.map { _ in false }
    @Published var lookouts: [Bool] = lookoutDefs.map { _ in false }

    // Heat / censorship
    @Published var heat: Double = 0            // 0...100
    @Published var raidCountdown: Double = 90  // seconds to next raid
    @Published var raidsSurvived: Int = 0
    @Published var lastRaidLoss: Double = 0
    @Published var goToGroundCooldown: Double = 0   // seconds remaining
    @Published var productionPausedUntil: Date? = nil

    // Prestige
    @Published var reputationMult: Double = 1.0   // additive-built multiplier
    @Published var imprintsFounded: Int = 0

    // Books unlocked
    @Published var booksUnlocked: [Bool] = bannedBooks.map { _ in false }

    // UI ephemera
    @Published var floaters: [FloatingFolio] = []
    @Published var raidFlash: Bool = false
    @Published var offlineSummary: OfflineSummary? = nil

    // Tap power
    var tapBaseFraction: Double = 0.10   // a tap gives this fraction of a second of production (min 1)

    // Timing
    private var lastTick = Date()
    private var lastActive = Date()
    private var saveThrottle = Date()
    private var timer: AnyCancellable?

    // Tunables for Heat
    private let heatPerProdUnit = 0.0   // computed dynamically
    private let baseRaidInterval: Double = 95

    struct OfflineSummary {
        var seconds: Double
        var earned: Double
    }

    // MARK: Lifecycle
    init() {
        load()
        creditOfflineEarnings()
        lastTick = Date()
        start()
    }

    func start() {
        timer?.cancel()
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    // MARK: Derived economy

    // Global yield multiplier = 1 + sum(global upgrade bonuses) ... all ADDITIVE, then * reputation.
    var globalYieldMult: Double {
        var bonus = 0.0
        for (i, owned) in globalUpgrades.enumerated() where owned {
            bonus += globalUpgradeDefs[i].yieldBonus
        }
        return (1.0 + bonus) * reputationMult
    }

    // Local multiplier for a press = 1 + sum(owned per-press upgrade bonuses). ADDITIVE.
    func pressLocalMult(_ pressId: Int) -> Double {
        var bonus = 0.0
        let defs = pressUpgradeDefs(for: pressId)
        for (t, owned) in pressUpgrades[pressId].enumerated() where owned {
            bonus += defs[t].bonus
        }
        return 1.0 + bonus
    }

    func pressRate(_ pressId: Int) -> Double {
        let count = Double(pressCounts[pressId])
        if count == 0 { return 0 }
        return pressDefs[pressId].baseRate * count * pressLocalMult(pressId)
    }

    var foliosPerSecond: Double {
        var sum = 0.0
        for d in pressDefs { sum += pressRate(d.id) }
        return sum * globalYieldMult
    }

    var tapValue: Double {
        let perSec = foliosPerSecond
        return max(1.0, perSec * tapBaseFraction)
    }

    // Cost of next unit of a press (×1.15 growth)
    func pressCost(_ pressId: Int) -> Double {
        let n = Double(pressCounts[pressId])
        return pressDefs[pressId].baseCost * pow(1.15, n)
    }

    // Raid interval scales up with lookouts (additive reductions to frequency)
    var raidInterval: Double {
        var slow = 0.0
        for (i, owned) in lookouts.enumerated() where owned {
            slow += lookoutDefs[i].value
        }
        // each lookout adds time; cap to keep it from being trivial
        return baseRaidInterval * (1.0 + min(slow, 0.6))
    }

    // Raid loss fraction = heat-scaled, reduced by concealment, hard-capped.
    var concealmentReduction: Double {
        var r = 0.0
        for (i, owned) in concealment.enumerated() where owned {
            r += concealmentDefs[i].value
        }
        return min(r, 0.62)
    }

    // The fraction of on-hand folios a raid would take RIGHT NOW.
    var projectedRaidLossFraction: Double {
        // At heat 0 -> ~3%, at heat 100 -> ~45% before concealment.
        let base = 0.03 + (heat / 100.0) * 0.42
        let after = base * (1.0 - concealmentReduction)
        return max(0, min(after, 0.55))
    }

    // Heat gain per second scales (gently) with production rate; bounded approach to 100.
    var heatGainPerSecond: Double {
        let perSec = foliosPerSecond
        if perSec <= 0 { return 0 }
        // logarithmic so it never explodes
        let pressure = log10(perSec + 10) / 6.0   // ~0.16 early, grows slowly
        return max(0.18, pressure * 1.6)
    }

    var isProductionPaused: Bool {
        if let until = productionPausedUntil { return Date() < until }
        return false
    }

    // MARK: Tick
    private func tick() {
        let now = Date()
        var dt = now.timeIntervalSince(lastTick)
        lastTick = now
        if dt <= 0 { return }
        if dt > 1.0 { dt = 1.0 }   // clamp (timer hiccups)

        let paused = isProductionPaused

        if !paused {
            let gain = foliosPerSecond * dt
            if gain > 0 {
                folios += gain
                totalEarned += gain
                lifetimeEarnedAllTime += gain
            }
            // Heat rises with production
            heat = min(100, heat + heatGainPerSecond * dt)
        } else {
            // While grounded, heat keeps falling, production halted
            heat = max(0, heat - 22 * dt)
        }

        // Go to Ground cooldown
        if goToGroundCooldown > 0 {
            goToGroundCooldown = max(0, goToGroundCooldown - dt)
        }

        // Raid timer
        raidCountdown -= dt
        if raidCountdown <= 0 {
            triggerRaid()
            raidCountdown = raidInterval
        }

        // Floaters cleanup
        if !floaters.isEmpty {
            let cutoff = now.addingTimeInterval(-1.1)
            floaters.removeAll { $0.born < cutoff }
        }

        checkBooks()

        // Throttled autosave (every ~6s)
        if now.timeIntervalSince(saveThrottle) > 6 {
            saveThrottle = now
            save()
        }
    }

    // MARK: Raid
    private func triggerRaid() {
        // No raid if nothing on hand or production has never started
        let frac = projectedRaidLossFraction
        let loss = folios * frac
        lastRaidLoss = loss
        if loss > 0 {
            folios = max(0, folios - loss)
        }
        raidsSurvived += 1
        // raid relieves some heat (they searched, moved on)
        heat = max(0, heat - 30)
        raidFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            self?.raidFlash = false
        }
        checkBooks()
    }

    // MARK: Actions
    func tap(at point: CGPoint) {
        guard !isProductionPaused else { return }
        let v = tapValue
        folios += v
        totalEarned += v
        lifetimeEarnedAllTime += v
        // tapping adds a touch of heat
        heat = min(100, heat + 0.15)
        let f = FloatingFolio(text: "+\(PressFormat.abbrev(v))", position: point, born: Date())
        floaters.append(f)
        if floaters.count > 14 { floaters.removeFirst(floaters.count - 14) }
        checkBooks()
    }

    func buyPress(_ pressId: Int) {
        let cost = pressCost(pressId)
        guard folios >= cost else { return }
        folios -= cost
        pressCounts[pressId] += 1
        checkBooks()
        save()
    }

    func buyMaxPress(_ pressId: Int) {
        var bought = 0
        while folios >= pressCost(pressId) && bought < 1000 {
            folios -= pressCost(pressId)
            pressCounts[pressId] += 1
            bought += 1
        }
        if bought > 0 { checkBooks(); save() }
    }

    func buyGlobalUpgrade(_ id: Int) {
        guard !globalUpgrades[id], folios >= globalUpgradeDefs[id].cost else { return }
        folios -= globalUpgradeDefs[id].cost
        globalUpgrades[id] = true
        save()
    }

    func buyPressUpgrade(_ pressId: Int, _ tier: Int) {
        guard !pressUpgrades[pressId][tier] else { return }
        let defs = pressUpgradeDefs(for: pressId)
        guard folios >= defs[tier].cost else { return }
        folios -= defs[tier].cost
        pressUpgrades[pressId][tier] = true
        save()
    }

    func buyConcealment(_ id: Int) {
        guard !concealment[id], folios >= concealmentDefs[id].cost else { return }
        folios -= concealmentDefs[id].cost
        concealment[id] = true
        save()
    }

    func buyLookout(_ id: Int) {
        guard !lookouts[id], folios >= lookoutDefs[id].cost else { return }
        folios -= lookoutDefs[id].cost
        lookouts[id] = true
        save()
    }

    func goToGround() {
        guard goToGroundCooldown <= 0 else { return }
        heat = max(0, heat * 0.05)
        productionPausedUntil = Date().addingTimeInterval(5)   // pause 5s
        goToGroundCooldown = 60
        save()
    }

    // MARK: Prestige
    // Reputation gained from this imprint's lifetime earnings (additive, smooth).
    var pendingReputationGain: Double {
        // sqrt curve, scaled; needs ~1M to gain first meaningful chunk
        let t = totalEarned
        if t < 100000 { return 0 }
        return floor(sqrt(t / 100000.0) * 0.5 * 100) / 100
    }

    var canPrestige: Bool { pendingReputationGain >= 0.10 }

    func prestige() {
        guard canPrestige else { return }
        let gain = pendingReputationGain
        reputationMult += gain          // ADDITIVE growth
        imprintsFounded += 1
        // reset this imprint
        folios = 0
        totalEarned = 0
        pressCounts = Array(repeating: 0, count: pressDefs.count)
        pressUpgrades = pressDefs.map { _ in [false, false, false] }
        globalUpgrades = globalUpgradeDefs.map { _ in false }
        concealment = concealmentDefs.map { _ in false }
        lookouts = lookoutDefs.map { _ in false }
        heat = 0
        raidCountdown = raidInterval
        goToGroundCooldown = 0
        productionPausedUntil = nil
        checkBooks()
        save()
    }

    // MARK: Books
    private func checkBooks() {
        func unlock(_ i: Int, _ cond: Bool) {
            if cond && !booksUnlocked[i] { booksUnlocked[i] = true }
        }
        let totalPresses = pressCounts.reduce(0, +)
        unlock(0, lifetimeEarnedAllTime >= 1 || totalPresses > 0)
        unlock(1, lifetimeEarnedAllTime >= 1000)
        unlock(2, totalPresses >= 10)
        unlock(3, lifetimeEarnedAllTime >= 100000)
        unlock(4, raidsSurvived >= 5)
        unlock(5, lifetimeEarnedAllTime >= 10000000)
        unlock(6, imprintsFounded >= 1)
        unlock(7, imprintsFounded >= 3)
        unlock(8, pressCounts[6] >= 1)
        unlock(9, reputationMult >= 2.0)
    }

    // MARK: Offline
    func creditOfflineEarnings() {
        let now = Date()
        let elapsed = now.timeIntervalSince(lastActive)
        guard elapsed > 5 else { return }
        let capped = min(elapsed, 8 * 3600)   // 8h cap
        let rate = foliosPerSecond
        // Heat FROZEN while away — no offline raids.
        let earned = rate * capped
        if earned > 0 {
            folios += earned
            totalEarned += earned
            lifetimeEarnedAllTime += earned
            offlineSummary = OfflineSummary(seconds: capped, earned: earned)
        }
        lastActive = now
    }

    func dismissOfflineSummary() { offlineSummary = nil }

    // MARK: Scene phase handling
    // Per pitfall: stamp lastActive ONLY on .background; .active credits; .inactive is no-op.
    func handleBackground() {
        lastActive = Date()
        save()
    }

    func handleActive() {
        lastTick = Date()
        creditOfflineEarnings()
        save()
    }

    // MARK: Reset
    func fullReset() {
        folios = 0
        totalEarned = 0
        lifetimeEarnedAllTime = 0
        pressCounts = Array(repeating: 0, count: pressDefs.count)
        pressUpgrades = pressDefs.map { _ in [false, false, false] }
        globalUpgrades = globalUpgradeDefs.map { _ in false }
        concealment = concealmentDefs.map { _ in false }
        lookouts = lookoutDefs.map { _ in false }
        heat = 0
        raidCountdown = baseRaidInterval
        raidsSurvived = 0
        lastRaidLoss = 0
        goToGroundCooldown = 0
        productionPausedUntil = nil
        reputationMult = 1.0
        imprintsFounded = 0
        booksUnlocked = bannedBooks.map { _ in false }
        floaters = []
        offlineSummary = nil
        save()
    }

    // MARK: Persistence
    private let key = "press_and_page_save_v1"

    func save() {
        let s = SaveState(
            folios: folios, totalEarned: totalEarned, lifetimeEarnedAllTime: lifetimeEarnedAllTime,
            pressCounts: pressCounts, pressUpgrades: pressUpgrades, globalUpgrades: globalUpgrades,
            concealment: concealment, lookouts: lookouts, heat: heat,
            raidCountdown: raidCountdown, raidsSurvived: raidsSurvived,
            goToGroundCooldown: goToGroundCooldown, reputationMult: reputationMult,
            imprintsFounded: imprintsFounded, booksUnlocked: booksUnlocked,
            lastActive: lastActive
        )
        if let data = try? JSONEncoder().encode(s) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let s = try? JSONDecoder().decode(SaveState.self, from: data) else {
            lastActive = Date()
            raidCountdown = baseRaidInterval
            return
        }
        folios = s.folios
        totalEarned = s.totalEarned
        lifetimeEarnedAllTime = s.lifetimeEarnedAllTime
        if s.pressCounts.count == pressDefs.count { pressCounts = s.pressCounts }
        if s.pressUpgrades.count == pressDefs.count { pressUpgrades = s.pressUpgrades }
        if s.globalUpgrades.count == globalUpgradeDefs.count { globalUpgrades = s.globalUpgrades }
        if s.concealment.count == concealmentDefs.count { concealment = s.concealment }
        if s.lookouts.count == lookoutDefs.count { lookouts = s.lookouts }
        heat = min(100, max(0, s.heat))
        raidCountdown = s.raidCountdown > 0 ? s.raidCountdown : baseRaidInterval
        raidsSurvived = s.raidsSurvived
        goToGroundCooldown = s.goToGroundCooldown
        reputationMult = max(1.0, s.reputationMult)
        imprintsFounded = s.imprintsFounded
        if s.booksUnlocked.count == bannedBooks.count { booksUnlocked = s.booksUnlocked }
        lastActive = s.lastActive
    }
}

struct SaveState: Codable {
    var folios: Double
    var totalEarned: Double
    var lifetimeEarnedAllTime: Double
    var pressCounts: [Int]
    var pressUpgrades: [[Bool]]
    var globalUpgrades: [Bool]
    var concealment: [Bool]
    var lookouts: [Bool]
    var heat: Double
    var raidCountdown: Double
    var raidsSurvived: Int
    var goToGroundCooldown: Double
    var reputationMult: Double
    var imprintsFounded: Int
    var booksUnlocked: [Bool]
    var lastActive: Date
}
