//
//  AppInfo.swift
//  PromptBuddy
//

import Foundation

/// Name, version, author and links shown in the About window.
nonisolated struct AppInfo: Sendable {
    var name: String
    var version: String
    var build: String

    static let author = "Marcus Deuß"
    static let firstReleaseYear = 2026
    // Force unwraps are safe: the URLs are compile-time constants.
    static let projectURL = URL(string: "https://github.com/Marcus1068/PromptBuddy")!
    static let issuesURL = URL(string: "https://github.com/Marcus1068/PromptBuddy/issues")!

    /// Reads name, version and build number from an Info.plist dictionary.
    /// The display name wins over the bundle name, so the iOS target shows "PromptBuddy", not its target name.
    init(infoDictionary: [String: Any]) {
        name = infoDictionary["CFBundleDisplayName"] as? String
            ?? infoDictionary["CFBundleName"] as? String
            ?? "PromptBuddy"
        version = infoDictionary["CFBundleShortVersionString"] as? String ?? "1.0"
        build = infoDictionary["CFBundleVersion"] as? String ?? "1"
    }

    /// The running app.
    static var current: AppInfo {
        AppInfo(infoDictionary: Bundle.main.infoDictionary ?? [:])
    }

    /// For example "Version 1.2 (34)".
    var versionDescription: String {
        String(localized: "Version \(version) (\(build))")
    }

    /// For example "© 2026 Marcus Deuß" or "© 2026–2028 Marcus Deuß".
    static func copyright(currentYear: Int) -> String {
        let years = currentYear > firstReleaseYear
            ? "\(firstReleaseYear)–\(currentYear)"
            : "\(firstReleaseYear)"
        return "© \(years) \(author)"
    }
}
