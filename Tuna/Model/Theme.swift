import SwiftUI

enum Theme: String, CaseIterable, Identifiable {
    case system, midnight, paper, wood, forest, ocean, mint, rose
    var id: Self { self }

    var title: String {
        switch self {
        case .midnight: String(localized: "Midnight")
        case .paper: String(localized: "Paper")
        case .wood: String(localized: "Wood")
        case .forest: String(localized: "Forest")
        case .ocean: String(localized: "Ocean")
        case .mint: String(localized: "Mint")
        case .rose: String(localized: "Rose")
        case .system: String(localized: "System")
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .midnight, .wood, .forest, .ocean: .dark
        case .paper, .mint, .rose: .light
        case .system: nil
        }
    }

    var background: Color {
        switch self {
        case .midnight: Color(hex: 0x0B0E14)
        case .paper: Color(hex: 0xF5F3EE)
        case .wood: Color(hex: 0x2A1B12)
        case .forest: Color(hex: 0x0F1F17)
        case .ocean: Color(hex: 0x0B1A2E)
        case .mint: Color(hex: 0xE8F4EC)
        case .rose: Color(hex: 0xFAEEF1)
        case .system: Color(.systemBackground)
        }
    }

    var primary: Color {
        switch self {
        case .midnight: Color(hex: 0xF2F4F8)
        case .paper: Color(hex: 0x1C1C1E)
        case .wood: Color(hex: 0xF5E6D3)
        case .forest: Color(hex: 0xE6F2EA)
        case .ocean: Color(hex: 0xE6EFF9)
        case .mint: Color(hex: 0x1A2B21)
        case .rose: Color(hex: 0x2B1B20)
        case .system: .primary
        }
    }

    var secondary: Color {
        switch self {
        case .midnight: Color(hex: 0x6B7280)
        case .paper: Color(hex: 0x8E8A82)
        case .wood: Color(hex: 0xA88B70)
        case .forest: Color(hex: 0x6F8F7C)
        case .ocean: Color(hex: 0x6A82A0)
        case .mint: Color(hex: 0x7A9083)
        case .rose: Color(hex: 0x9B8088)
        case .system: .secondary
        }
    }

    var accent: Color {
        switch self {
        case .midnight: Color(hex: 0xFF9F43)
        case .paper: Color(hex: 0xE8590C)
        case .wood: Color(hex: 0xE0A458)
        case .forest: Color(hex: 0xF2B85B)
        case .ocean: Color(hex: 0xFF7B6B)
        case .mint: Color(hex: 0xE0603F)
        case .rose: Color(hex: 0xD6336C)
        case .system: .orange
        }
    }

    var inTune: Color {
        switch self {
        case .midnight: Color(hex: 0x34D399)
        case .paper: Color(hex: 0x2F9E44)
        case .wood: Color(hex: 0x9BCB6B)
        case .forest: Color(hex: 0x86EFAC)
        case .ocean: Color(hex: 0x4ADE80)
        case .mint: Color(hex: 0x2B8A3E)
        case .rose: Color(hex: 0x2F9E44)
        case .system: .green
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255,
                  blue: Double(hex & 255) / 255)
    }
}
