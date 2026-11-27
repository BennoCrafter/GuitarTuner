import SwiftUI

enum DisplayStyle: String, CaseIterable, Identifiable {
    case needle, strip, wash
    var id: Self { self }

    /// German players get the dial (Skala) first, everyone else the needle.
    static var preferred: DisplayStyle {
        Locale.current.language.languageCode?.identifier == "de" ? .strip : .needle
    }

    var title: String {
        switch self {
        case .needle: String(localized: "Needle")
        case .strip: String(localized: "Dial")
        case .wash: String(localized: "Color")
        }
    }
}
