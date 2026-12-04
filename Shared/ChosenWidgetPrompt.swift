//
//  ChosenWidgetPrompt.swift
//  PromptBuddy
//

import Foundation

/// What became of the prompt chosen in a widget or control, according to the widget snapshot.
nonisolated enum ChosenWidgetPrompt: Hashable, Sendable {
    /// No prompt is chosen yet.
    case notChosen
    /// The prompt as it is in the snapshot now.
    case found(WidgetPromptItem)
    /// The snapshot no longer has the prompt, so it was deleted.
    case deleted
    /// The app hasn't written a snapshot on this device yet, so nothing is known about the prompt.
    case unknown

    /// Looks up the chosen prompt.
    /// - Parameters:
    ///   - id: The chosen prompt's `uuid`, `nil` while none is chosen.
    ///   - items: The snapshot's prompts, `nil` if there is no snapshot.
    static func lookUp(_ id: String?, in items: [WidgetPromptItem]?) -> Self {
        guard let id else { return .notChosen }
        guard let items else { return .unknown }
        if let item = items.first(where: { $0.id == id }) {
            return .found(item)
        }
        return .deleted
    }
}
