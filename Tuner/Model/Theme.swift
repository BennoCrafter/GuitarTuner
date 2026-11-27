import SwiftUI

enum Theme: String, CaseIterable, Identifiable {
    case midnight, paper, wood, system
    var id: Self { self }

    var title: String {
        switch self {
        case .midnight: String(localized: "Midnight")
        case .paper: String(localized: "Paper")
        case .wood: String(localized: "Wood")
        case .system: String(localized: "System")
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .midnight, .wood: .dark
        case .paper: .light
        case .system: nil
        }
    }

    var background: Color {
        switch self {
        case .midnight: Color(hex: 0x0B0E14)
        case .paper: Color(hex: 0xF5F3EE)
        case .wood: Color(hex: 0x2A1B12)
        case .system: Color(.systemBackground)
        }
    }

    var primary: Color {
        switch self {
        case .midnight: Color(hex: 0xF2F4F8)
        case .paper: Color(hex: 0x1C1C1E)
        case .wood: Color(hex: 0xF5E6D3)
        case .system: .primary
        }
    }

    var secondary: Color {
        switch self {
        case .midnight: Color(hex: 0x6B7280)
        case .paper: Color(hex: 0x8E8A82)
        case .wood: Color(hex: 0xA88B70)
        case .system: .secondary
        }
    }

    var accent: Color {
        switch self {
        case .midnight: Color(hex: 0xFF9F43)
        case .paper: Color(hex: 0xE8590C)
        case .wood: Color(hex: 0xE0A458)
        case .system: .orange
        }
    }

    var inTune: Color {
        switch self {
        case .midnight: Color(hex: 0x34D399)
        case .paper: Color(hex: 0x2F9E44)
        case .wood: Color(hex: 0x9BCB6B)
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
