import CoreText
import SwiftUI

@main
struct TunaApp: App {
    init() {
        if let url = Bundle.main.url(forResource: "Fredoka-Bold", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
