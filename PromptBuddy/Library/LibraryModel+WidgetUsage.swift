//
//  LibraryModel+WidgetUsage.swift
//  PromptBuddy
//

import Foundation

/// Counting the copies made in widgets, which can't change the library themselves.
extension LibraryModel {
    /// Counts the copies the widgets noted since the app was last active, then deletes the notes.
    /// Notes for prompts that no longer exist are dropped.
    func applyWidgetUsage(from log: WidgetUsageLog? = .shared) {
        guard let log else { return }
        let pending = log.pendingEvents()
        guard !pending.isEmpty else { return }

        for (_, event) in pending {
            guard let id = UUID(uuidString: event.promptID), let prompt = prompt(withUUID: id) else { continue }
            prompt.useCount += 1
            prompt.lastUsedAt = max(prompt.lastUsedAt ?? .distantPast, event.date)
        }
        save()
        log.remove(pending.map(\.file))
    }
}
