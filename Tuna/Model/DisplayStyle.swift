import SwiftUI

enum DisplayStyle: String, CaseIterable, Identifiable {
    case needle, strip, wash
    var id: Self { self }

    static var preferred: DisplayStyle = .needle

    var title: String {
        switch self {
        case .needle: String(localized: "Needle")
        case .strip: String(localized: "Dial")
        case .wash: String(localized: "Color")
        }
    }
}
