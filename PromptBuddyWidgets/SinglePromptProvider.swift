//
//  SinglePromptProvider.swift
//  PromptBuddyWidgets
//

import WidgetKit

/// Looks up the chosen prompt in the snapshot the app wrote, so the widget always shows its current text.
struct SinglePromptProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SinglePromptEntry {
        .preview
    }

    func snapshot(for configuration: SinglePromptConfigurationIntent, in context: Context) async -> SinglePromptEntry {
        context.isPreview ? .preview : entry(for: configuration, now: .now)
    }

    func timeline(
        for configuration: SinglePromptConfigurationIntent,
        in context: Context
    ) async -> Timeline<SinglePromptEntry> {
        let now = Date.now
        let entry = entry(for: configuration, now: now)
        guard entry.isCopied, let end = CopyConfirmationTimeline.checkmarkEnd(now: now) else {
            return Timeline(entries: [entry], policy: .never)
        }
        return Timeline(entries: [entry, entry.clearingCheckmark(at: end)], policy: .never)
    }

    private func entry(for configuration: SinglePromptConfigurationIntent, now: Date) -> SinglePromptEntry {
        let id = configuration.prompt?.id
        switch ChosenWidgetPrompt.lookUp(id, in: WidgetSnapshot.load()?.items) {
        case .found(let item):
            let isCopied = CopyConfirmation.recent(now: now)?.promptID == id
            return SinglePromptEntry(date: now, item: item, isCopied: isCopied)
        case .deleted:
            return SinglePromptEntry(date: now, item: nil, isCopied: false, isPromptDeleted: true)
        case .notChosen, .unknown:
            return SinglePromptEntry(date: now, item: nil, isCopied: false)
        }
    }
}
