import SwiftUI

// MARK: - Visual theme for "Press and Page"
// Clandestine 19th-century basement printing press: warm candlelit paper, ink-black, brass.
// Theme-independent: all custom RGB, app forces .dark color scheme.

enum PressTheme {
    // Deep ink-black backgrounds
    static let bgDeep = Color(red: 0.07, green: 0.06, blue: 0.05)
    static let bgPanel = Color(red: 0.12, green: 0.10, blue: 0.08)
    static let bgCard = Color(red: 0.16, green: 0.13, blue: 0.10)
    static let bgCardHi = Color(red: 0.21, green: 0.17, blue: 0.13)

    // Warm candlelit paper
    static let paper = Color(red: 0.93, green: 0.87, blue: 0.74)
    static let paperDim = Color(red: 0.72, green: 0.66, blue: 0.54)

    // Brass / candle accent
    static let brass = Color(red: 0.83, green: 0.64, blue: 0.32)
    static let brassDim = Color(red: 0.58, green: 0.44, blue: 0.22)
    static let candle = Color(red: 1.0, green: 0.78, blue: 0.42)

    // Ink for type
    static let ink = Color(red: 0.06, green: 0.05, blue: 0.04)

    // Heat / censorship (rises ink-red)
    static let heatLow = Color(red: 0.40, green: 0.55, blue: 0.35)
    static let heatMid = Color(red: 0.82, green: 0.62, blue: 0.25)
    static let heatHigh = Color(red: 0.78, green: 0.24, blue: 0.18)
    static let danger = Color(red: 0.80, green: 0.26, blue: 0.20)

    // Text
    static let textMain = Color(red: 0.91, green: 0.85, blue: 0.72)
    static let textDim = Color(red: 0.66, green: 0.60, blue: 0.50)
    static let textFaint = Color(red: 0.46, green: 0.42, blue: 0.36)

    static let positive = Color(red: 0.55, green: 0.72, blue: 0.46)
}

// MARK: - Number abbreviation
enum PressFormat {
    static func abbrev(_ value: Double) -> String {
        let v = value
        if v < 1000 {
            if v < 10 && v != floor(v) { return String(format: "%.1f", v) }
            return String(Int(v.rounded(.down)))
        }
        let units = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
                     "UDc", "DDc", "TDc", "QaD", "QiD", "SxD", "SpD", "OcD", "NoD", "Vg"]
        var idx = 0
        var n = v
        while n >= 1000 && idx < units.count - 1 {
            n /= 1000
            idx += 1
        }
        if n >= 100 { return String(format: "%.0f%@", n, units[idx]) }
        if n >= 10 { return String(format: "%.1f%@", n, units[idx]) }
        return String(format: "%.2f%@", n, units[idx])
    }

    static func abbrevInt(_ value: Double) -> String { abbrev(value) }

    static func multiplier(_ value: Double) -> String {
        if value >= 100 { return String(format: "%.0fx", value) }
        if value >= 10 { return String(format: "%.1fx", value) }
        return String(format: "%.2fx", value)
    }

    static func percent(_ frac: Double) -> String {
        return String(format: "%.0f%%", frac * 100)
    }

    static func time(_ seconds: Double) -> String {
        let s = max(0, Int(seconds))
        if s < 60 { return "\(s)s" }
        if s < 3600 { return "\(s / 60)m \(s % 60)s" }
        let h = s / 3600
        let m = (s % 3600) / 60
        return "\(h)h \(m)m"
    }
}
