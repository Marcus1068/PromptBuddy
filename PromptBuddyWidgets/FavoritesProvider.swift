//
//  FavoritesProvider.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// Reads the prompts from the snapshot the app wrote. After a copy it shows a checkmark for a moment.
struct FavoritesProvider: TimelineProvider {
    func placeholder(in context: Context) -> FavoritesEntry {
        .preview
    }

    func getSnapshot(in context: Context, completion: @escaping (FavoritesEntry) -> Void) {
        completion(context.isPreview ? .preview : currentEntry(now: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FavoritesEntry>) -> Void) {
        let now = Date.now
        let entry = currentEntry(now: now)
        guard let copied = CopyConfirmation.recent(now: now) else {
            completion(Timeline(entries: [entry], policy: .never))
            return
        }
        // Take the checkmark away again once it has been shown long enough.
        let end = copied.date.addingTimeInterval(TimeInterval(CopyConfirmation.duration.components.seconds))
        let cleared = FavoritesEntry(date: end, items: entry.items, copiedPromptID: nil)
        completion(Timeline(entries: [entry, cleared], policy: .never))
    }

    private func currentEntry(now: Date) -> FavoritesEntry {
        FavoritesEntry(
            date: now,
            items: WidgetSnapshot.load()?.items ?? [],
            copiedPromptID: CopyConfirmation.recent(now: now)?.promptID
        )
    }
}
