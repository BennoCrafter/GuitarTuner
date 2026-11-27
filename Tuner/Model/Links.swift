import Foundation

enum Links {
    static let website = URL(string: "https://bennowo.de/apps/tuner")!
    static var feedback: URL {
        URL(string: "https://bennowo.de/apps/tuner/feedback?lang=\(Locale.current.language.languageCode?.identifier ?? "en")")!
    }

    static let appStoreID = "0000000000"
    static let review = URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")!
}
