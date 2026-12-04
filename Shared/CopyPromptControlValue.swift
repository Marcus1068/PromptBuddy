//
//  CopyPromptControlValue.swift
//  PromptBuddy
//

import Foundation

/// What the "Prompt kopieren" control shows and copies: the chosen prompt as it is in the widget snapshot now,
/// so a renamed prompt shows its new title and a deleted one says so.
nonisolated struct CopyPromptControlValue: Hashable, Sendable {
    /// The prompt's `uuid`, empty while no prompt is chosen.
    let promptID: String
    let title: String
    let hasPlaceholders: Bool
    /// Whether the chosen prompt was deleted. A tap then copies nothing.
    var isDeleted = false

    /// No prompt chosen yet.
    static let unconfigured = CopyPromptControlValue(promptID: "", title: "", hasPlaceholders: false)

    var isConfigured: Bool { !promptID.isEmpty }

    /// The SF Symbol for the control: braces for a prompt that opens the fill-in sheet, a warning for a deleted one.
    var systemImage: String {
        if isDeleted {
            "exclamationmark.triangle"
        } else if hasPlaceholders {
            "curlybraces"
        } else {
            "doc.on.doc"
        }
    }

    /// The value for a chosen prompt.
    /// - Parameter items: The snapshot's prompts, `nil` if there is no snapshot. Without one the control keeps
    ///   what was chosen, because the prompt may well still exist.
    static func resolve(_ chosen: WidgetPromptEntity?, in items: [WidgetPromptItem]?) -> Self {
        guard let chosen else { return .unconfigured }
        switch ChosenWidgetPrompt.lookUp(chosen.id, in: items) {
        case .found(let item):
            return CopyPromptControlValue(promptID: item.id, title: item.title, hasPlaceholders: item.hasPlaceholders)
        case .deleted:
            return CopyPromptControlValue(
                promptID: chosen.id, title: chosen.title, hasPlaceholders: false, isDeleted: true
            )
        case .notChosen, .unknown:
            return CopyPromptControlValue(
                promptID: chosen.id, title: chosen.title, hasPlaceholders: chosen.hasPlaceholders
            )
        }
    }
}
