//
//  SinglePromptProvider.swift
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
