//
//  CopyConfirmation.swift
//  PromptBuddy
//

import Foundation

/// Remembers which prompt a widget copied last, so the widget can briefly show a checkmark.
nonisolated enum CopyConfirmation {
    /// How long the checkmark stays.
    static let duration: Duration = .seconds(2)

    private static let idKey = "widget.lastCopiedPromptID"
    private static let dateKey = "widget.lastCopiedDate"

    static func record(_ promptID: String, at date: Date = .now) {
        AppGroup.defaults?.set(promptID, forKey: idKey)
        AppGroup.defaults?.set(date, forKey: dateKey)
    }

    /// The prompt copied within the last ``duration``, with the time it was copied.
    static func recent(now: Date = .now) -> (promptID: String, date: Date)? {
        guard let defaults = AppGroup.defaults,
              let id = defaults.string(forKey: idKey),
              let date = defaults.object(forKey: dateKey) as? Date,
              now.timeIntervalSince(date) < TimeInterval(duration.components.seconds) else { return nil }
        return (id, date)
    }
}
