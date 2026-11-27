import SwiftUI

enum NoteNaming: String, CaseIterable, Identifiable {
    case english, german, french, italian
    var id: Self { self }

    /// The naming people around the device's language expect.
    static var preferred: NoteNaming {
        switch Locale.current.language.languageCode?.identifier {
        case "de": .german
        case "fr": .french
        case "it", "es", "pt": .italian
        default: .english
        }
    }

    var title: String {
        switch self {
        case .english: String(localized: "C D E (English)")
        case .german: String(localized: "C D E … H (German)")
        case .french: String(localized: "Do Ré Mi (French)")
        case .italian: String(localized: "Do Re Mi (Italian, Spanish)")
        }
    }

    private var names: [String] {
        switch self {
        case .english: ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
        case .german: ["C", "Cis", "D", "Dis", "E", "F", "Fis", "G", "Gis", "A", "B", "H"]
        case .french: ["Do", "Do♯", "Ré", "Ré♯", "Mi", "Fa", "Fa♯", "Sol", "Sol♯", "La", "La♯", "Si"]
        case .italian: ["Do", "Do♯", "Re", "Re♯", "Mi", "Fa", "Fa♯", "Sol", "Sol♯", "La", "La♯", "Si"]
        }
    }

    func name(ofMidi midi: Int) -> String { names[midi % 12] }

    /// Solfège countries number octaves one lower: scientific C4 is Do3.
    func octave(ofMidi midi: Int) -> Int {
        Pitch.octave(ofMidi: midi) - (self == .french || self == .italian ? 1 : 0)
    }
}
