//
//  CopyPromptControlValue.swift
//  PromptBuddy
//

import Foundation

/// What the "Prompt kopieren" control shows and copies: the chosen prompt as it is in the widget snapshot now,
/// so a renamed prompt shows its new title.
nonisolated struct CopyPromptControlValue: Hashable, Sendable {
    /// The prompt's `uuid`, empty while no prompt is chosen.
    let promptID: String
    let title: String
    let hasPlaceholders: Bool

    /// No prompt chosen yet.
    static let unconfigured = CopyPromptControlValue(promptID: "", title: "", hasPlaceholders: false)

    var isConfigured: Bool { !promptID.isEmpty }

    /// The SF Symbol for the control: braces for a prompt that opens the fill-in sheet.
    var systemImage: String {
        hasPlaceholders ? "curlybraces" : "doc.on.doc"
    }

    /// The value for a chosen prompt. Uses the snapshot when it has the prompt, otherwise what was chosen.
    static func resolve(_ chosen: WidgetPromptEntity?, in items: [WidgetPromptItem]) -> Self {
        guard let chosen else { return .unconfigured }
        if let item = items.first(where: { $0.id == chosen.id }) {
            return CopyPromptControlValue(promptID: item.id, title: item.title, hasPlaceholders: item.hasPlaceholders)
        }
        return CopyPromptControlValue(promptID: chosen.id, title: chosen.title, hasPlaceholders: chosen.hasPlaceholders)
    }
}
