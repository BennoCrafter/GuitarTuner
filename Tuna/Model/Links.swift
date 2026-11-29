import Foundation

enum Links {
    static let website = URL(string: "https://bennowo.de/apps/tuna")!
    static var feedback: URL {
        URL(string: "https://bennowo.de/feedback?app=tuna&lang=\(Locale.current.language.languageCode?.identifier ?? "en")")!
    }

    static let appStoreID = "6840193992"
    static let review = URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")!
}
