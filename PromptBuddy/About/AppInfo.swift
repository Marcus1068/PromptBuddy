//
//  AppInfo.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
    static let licenseURL = URL(string: "https://www.gnu.org/licenses/gpl-3.0.html")!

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
