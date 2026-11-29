import CoreText
import SwiftUI

@main
struct TunaApp: App {
    @State private var settings: Settings
    @State private var app: AppState

    init() {
        if let url = Bundle.main.url(forResource: "Fredoka-Bold", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        let settings = Settings()
        _settings = State(initialValue: settings)
        _app = State(initialValue: AppState(onboarded: settings.onboarded))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(settings)
                .environment(app)
        }
    }
}
