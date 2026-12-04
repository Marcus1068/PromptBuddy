//
//  PlaceholderSettings.swift
//  PromptBuddy
//

import Foundation

/// User settings for placeholder detection.
nonisolated enum PlaceholderSettings {
    static let recognizesAngleBracketsKey = "placeholders.recognizesAngleBrackets"

    /// Whether `<Name>` counts as a placeholder in addition to `{{Name}}`. On by default.
    static var recognizesAngleBrackets: Bool {
        UserDefaults.standard.object(forKey: recognizesAngleBracketsKey) as? Bool ?? true
    }
}
