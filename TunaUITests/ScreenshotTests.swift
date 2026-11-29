import XCTest

/// App Store screenshots, taken by simshots (see simshots.conf). Skipped in normal test runs.
final class ScreenshotTests: XCTestCase {
    @MainActor
    func testScreenshots() throws {
        try XCTSkipUnless(Simshots.isRunning, "Screenshots run through simshots")
        continueAfterFailure = false

        // Simulators have no guitar, so `-demoFrequency` feeds the detector a fixed pitch.
        shoot("needle", ["-style", "needle", "-theme", "paper", "-demoFrequency", "110.2"])  // A2, in tune
        shoot("dial", ["-style", "strip", "-theme", "wood", "-demoFrequency", "108.9"])      // A2, a bit flat
        shoot("color", ["-style", "wash", "-theme", "midnight", "-demoFrequency", "196.0"])  // G3, in tune
        shoot("welcome", ["-theme", "system", "-onboarded", "<false/>"])
    }

    @MainActor
    private func shoot(_ name: String, _ arguments: [String]) {
        let app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(\(Simshots.locale.prefix(2)))",
            "-AppleLocale", Simshots.locale.replacingOccurrences(of: "-", with: "_"),
            "-onboarded", "<true/>",  // a plist bool; a plain YES arrives as a string
        ] + arguments  // a later `-onboarded` wins
        app.launch()
        snap(name)
        app.terminate()
    }
}
