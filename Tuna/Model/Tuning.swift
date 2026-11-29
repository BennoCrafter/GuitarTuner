import SwiftUI

enum Tuning: String, CaseIterable, Identifiable {
    case standard, halfStepDown, fullStepDown, dropD, dropCSharp, dropC, dropB
    case dadgad, openD, openE, openG, openA, openC
    var id: Self { self }

    var title: String {
        switch self {
        case .standard: String(localized: "Standard")
        case .halfStepDown: String(localized: "Half-step down")
        case .fullStepDown: String(localized: "Full-step down")
        case .dropD: String(localized: "Drop D")
        case .dropCSharp: String(localized: "Drop C♯")
        case .dropC: String(localized: "Drop C")
        case .dropB: String(localized: "Drop B")
        case .dadgad: "DADGAD"
        case .openD: String(localized: "Open D")
        case .openE: String(localized: "Open E")
        case .openG: String(localized: "Open G")
        case .openA: String(localized: "Open A")
        case .openC: String(localized: "Open C")
        }
    }

    /// MIDI notes, low string to high.
    var strings: [Int] {
        switch self {
        case .standard: [40, 45, 50, 55, 59, 64]
        case .halfStepDown: [39, 44, 49, 54, 58, 63]
        case .fullStepDown: [38, 43, 48, 53, 57, 62]
        case .dropD: [38, 45, 50, 55, 59, 64]
        case .dropCSharp: [37, 44, 49, 54, 58, 63]
        case .dropC: [36, 43, 48, 53, 57, 62]
        case .dropB: [35, 42, 47, 52, 56, 61]
        case .dadgad: [38, 45, 50, 55, 57, 62]
        case .openD: [38, 45, 50, 54, 57, 62]
        case .openE: [40, 47, 52, 56, 59, 64]
        case .openG: [38, 43, 50, 55, 59, 62]
        case .openA: [40, 45, 52, 57, 61, 64]
        case .openC: [36, 43, 48, 55, 60, 64]
        }
    }
}
