//
//  PromptListProvider.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// Reads the prompts from the snapshot the app wrote and picks those the widget settings ask for.
/// After a copy it shows a checkmark for a moment.
struct PromptListProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> PromptListEntry {
        .preview
    }

    func snapshot(for configuration: PromptListConfigurationIntent, in context: Context) async -> PromptListEntry {
        context.isPreview ? .preview : entry(for: configuration, now: .now)
    }

    func timeline(
        for configuration: PromptListConfigurationIntent,
        in context: Context
    ) async -> Timeline<PromptListEntry> {
        let now = Date.now
        let entry = entry(for: configuration, now: now)
        guard let end = CopyConfirmationTimeline.checkmarkEnd(now: now) else {
            return Timeline(entries: [entry], policy: .never)
        }
        return Timeline(entries: [entry, entry.clearingCheckmark(at: end)], policy: .never)
    }

    private func entry(for configuration: PromptListConfigurationIntent, now: Date) -> PromptListEntry {
        let tagName = configuration.source == .tag ? configuration.tag?.id : nil
        let items = WidgetPromptSelection.items(
            from: WidgetSnapshot.load()?.items ?? [],
            source: configuration.source,
            tag: tagName
        )
        return PromptListEntry(
            date: now,
            source: configuration.source,
            tagName: tagName,
            items: items,
            copiedPromptID: CopyConfirmation.recent(now: now)?.promptID
        )
    }
}
