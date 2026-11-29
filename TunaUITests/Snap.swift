import XCTest

/// Copy this file into your UI test target. `simshots` passes the current combination in through
/// `TEST_RUNNER_SIMSHOTS_*` (Xcode strips the prefix) and collects every `snap` by its name.
enum Simshots {
    private static let env = ProcessInfo.processInfo.environment

    /// False in normal test runs; skip screenshot tests then.
    static var isRunning: Bool { env["SIMSHOTS_LOCALE"] != nil }
    /// "en-US", "de-DE", …: use it for launch arguments like `-AppleLanguages`.
    static var locale: String { env["SIMSHOTS_LOCALE"] ?? "en-US" }
    /// "light" or "dark".
    static var appearance: String { env["SIMSHOTS_APPEARANCE"] ?? "light" }
    /// The current pass's fold posture on foldables, nil otherwise.
    static var posture: Posture? { env["SIMSHOTS_POSTURE"].flatMap(Posture.init) }

    enum Orientation: String { case portrait, landscape }
    enum Posture: String { case closed, open }
}

extension XCTestCase {
    /// One screenshot per given orientation (portrait if none). `name`: lowercase letters, digits and dashes.
    /// On foldables, simshots runs the test once per posture; `postures` limits the shot to those (all if none).
    @MainActor
    func snap(_ name: String, _ orientations: Simshots.Orientation..., postures: Simshots.Posture...,
              settle: TimeInterval = 1.5) {
        if let posture = Simshots.posture, !postures.isEmpty, !postures.contains(posture) { return }
        let previous = XCUIDevice.shared.orientation
        for orientation in orientations.isEmpty ? [.portrait] : orientations {
            print("simshots: snap \(name) \(orientation.rawValue)")   // progress line for the simshots CLI
            XCUIDevice.shared.orientation = orientation == .landscape ? .landscapeLeft : .portrait
            Thread.sleep(forTimeInterval: settle)
            let attachment = XCTAttachment(screenshot: activeScreenshot())
            attachment.name = "simshots_\(name)__\(orientation.rawValue)"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
        XCUIDevice.shared.orientation = previous
    }

    /// Open foldables have two displays and `XCUIScreen.main` is the outer one, black while open
    /// (iPhone Duo, Xcode 27.1); the inner display is the larger one.
    private func activeScreenshot() -> XCUIScreenshot {
        guard Simshots.posture == .open else { return XCUIScreen.main.screenshot() }
        return XCUIScreen.screens.map { $0.screenshot() }
            .max { $0.image.size.width * $0.image.size.height < $1.image.size.width * $1.image.size.height }
            ?? XCUIScreen.main.screenshot()
    }
}
