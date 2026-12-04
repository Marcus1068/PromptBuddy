//
//  PromptListProvider.swift
//  PromptBuddyWidgets
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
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
