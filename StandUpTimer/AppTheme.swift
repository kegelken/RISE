import SwiftUI

enum AppTheme: String, CaseIterable {
    case r2d2
    case enterprise
    case yoda
    case pikachu

    var displayName: String {
        switch self {
        case .r2d2:       return "R2D2"
        case .enterprise: return "Enterprise"
        case .yoda:       return "Yoda"
        case .pikachu:    return "Pikachu"
        }
    }

    var colors: ThemeColors {
        switch self {
        case .r2d2:
            return ThemeColors(
                backgroundStart: Color(hex: "#eff6ff"),
                backgroundEnd:   Color(hex: "#dbeafe"),
                timerColor:      Color(hex: "#1d4ed8"),
                progressTrack:   Color(hex: "#bfdbfe"),
                progressStart:   Color(hex: "#3b82f6"),
                progressEnd:     Color(hex: "#93c5fd"),
                secondaryText:   Color(hex: "#6b7280"),
                buttonTint:      Color(hex: "#1d4ed8").opacity(0.10),
                isDark:          false
            )
        case .enterprise:
            return ThemeColors(
                backgroundStart: Color(hex: "#f8fafc"),
                backgroundEnd:   Color(hex: "#f1f5f9"),
                timerColor:      Color(hex: "#0f172a"),
                progressTrack:   Color(hex: "#e2e8f0"),
                progressStart:   Color(hex: "#334155"),
                progressEnd:     Color(hex: "#64748b"),
                secondaryText:   Color(hex: "#94a3b8"),
                buttonTint:      Color(hex: "#0f172a").opacity(0.06),
                isDark:          false
            )
        case .yoda:
            return ThemeColors(
                backgroundStart: Color(hex: "#f0fdf4"),
                backgroundEnd:   Color(hex: "#dcfce7"),
                timerColor:      Color(hex: "#15803d"),
                progressTrack:   Color(hex: "#bbf7d0"),
                progressStart:   Color(hex: "#16a34a"),
                progressEnd:     Color(hex: "#86efac"),
                secondaryText:   Color(hex: "#6b7280"),
                buttonTint:      Color(hex: "#16a34a").opacity(0.10),
                isDark:          false
            )
        case .pikachu:
            return ThemeColors(
                backgroundStart: Color(hex: "#1c1917"),
                backgroundEnd:   Color(hex: "#292524"),
                timerColor:      Color(hex: "#fde047"),
                progressTrack:   Color(hex: "#fde047").opacity(0.12),
                progressStart:   Color(hex: "#fde047"),
                progressEnd:     Color(hex: "#fef08a"),
                secondaryText:   Color.white.opacity(0.35),
                buttonTint:      Color(hex: "#fde047").opacity(0.12),
                isDark:          true
            )
        }
    }

    /// Gradient colours for the theme picker swatch.
    var swatchColors: [Color] {
        switch self {
        case .r2d2:       return [Color(hex: "#eff6ff"), Color(hex: "#1d4ed8")]
        case .enterprise: return [Color(hex: "#f8fafc"), Color(hex: "#0f172a")]
        case .yoda:       return [Color(hex: "#f0fdf4"), Color(hex: "#15803d")]
        case .pikachu:    return [Color(hex: "#1c1917"), Color(hex: "#fde047")]
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        assert(hex.count == 6, "Color(hex:) expects a 6-character hex string, got: '\(hex)'")
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xff) / 255
        let g = Double((int >> 8) & 0xff) / 255
        let b = Double(int & 0xff) / 255
        self.init(red: r, green: g, blue: b)
    }
}
