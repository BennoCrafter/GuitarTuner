import Observation

@Observable final class AppState {
    enum Screen: Hashable {
        case onboarding(page: Int)
        case main, settings, diagnostics
    }

    var screen: Screen

    init(onboarded: Bool) {
        screen = onboarded ? .main : .onboarding(page: 0)
    }

    var showsSettings: Bool {
        get { screen == .settings || screen == .diagnostics }
        set { if !newValue && showsSettings { screen = .main } }
    }

    var showsDiagnostics: Bool {
        get { screen == .diagnostics }
        set {
            if newValue { screen = .diagnostics } else if screen == .diagnostics { screen = .settings }
        }
    }
}
