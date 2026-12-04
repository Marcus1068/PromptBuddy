//
//  PromptIntentError.swift
//  PromptBuddy
//

import Foundation

/// Errors that Shortcuts and Siri show with their own message.
enum PromptIntentError: Error, CustomLocalizedStringResourceConvertible {
    case promptNotFound
    case emptyText

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .promptNotFound:
            "Der Prompt wurde nicht gefunden. Vielleicht wurde er gelöscht."
        case .emptyText:
            "Der Text ist leer."
        }
    }
}
