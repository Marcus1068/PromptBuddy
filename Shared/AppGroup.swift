//
//  AppGroup.swift
//  PromptBuddy
//

import Foundation

/// The App Group shared by the Mac and iOS apps and their widget extensions.
nonisolated enum AppGroup {
    static let identifier = "group.de.marcus-deuss.PromptBuddy"

    /// The shared folder, or `nil` if the binary isn't signed with the App Group entitlement.
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    /// Settings shared between the apps and the widgets.
    static var defaults: UserDefaults? {
        UserDefaults(suiteName: identifier)
    }
}
