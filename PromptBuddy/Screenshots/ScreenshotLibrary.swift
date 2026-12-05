//
//  ScreenshotLibrary.swift
//  PromptBuddy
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

#if DEBUG
import Foundation
import SwiftData

/// Fills an in-memory store with the demo library for App Store screenshots.
@MainActor
enum ScreenshotLibrary {
    /// A container holding the demo library of the app's language. Never touches the user's data or iCloud.
    static func makeContainer() -> ModelContainer {
        let container = PersistenceController.makeInMemoryContainer()
        seed(container.mainContext, with: .current)
        return container
    }

    static func seed(_ context: ModelContext, with content: ScreenshotContent) {
        var tags: [String: PromptTag] = [:]
        for (name, color) in content.tagColors {
            let tag = PromptTag(name: name, color: color)
            context.insert(tag)
            tags[name] = tag
        }

        var prompts: [String: Prompt] = [:]
        for demo in content.prompts {
            let prompt = Prompt(title: demo.title, content: demo.content, format: demo.format)
            let changed = Date.now.addingTimeInterval(-demo.hoursAgo * 3600)
            prompt.uuid = UUID()
            prompt.isFavorite = demo.isFavorite
            prompt.useCount = demo.useCount
            prompt.createdAt = changed.addingTimeInterval(-30 * 86_400)
            prompt.updatedAt = changed
            prompt.lastUsedAt = changed
            context.insert(prompt)
            prompt.tags = demo.tags.compactMap { tags[$0] }
            prompts[demo.title] = prompt
        }

        if let prompt = prompts[content.historyTitle] {
            addRevisions(content.earlierVersions, to: prompt, in: context)
        }

        let sequence = PromptSequence(name: content.sequenceName)
        context.insert(sequence)
        for (position, title) in content.sequenceSteps.enumerated() {
            let step = SequenceStep(position: position)
            context.insert(step)
            step.prompt = prompts[title]
            step.sequence = sequence
        }

        try? context.save()
    }

    /// Earlier versions, oldest first, a few days apart.
    private static func addRevisions(_ versions: [String], to prompt: Prompt, in context: ModelContext) {
        for (index, text) in versions.enumerated() {
            let daysAgo = Double(versions.count - index) * 3
            let snapshot = PromptSnapshot(title: prompt.title, content: text, format: prompt.format)
            let revision = PromptRevision(snapshot: snapshot, createdAt: .now.addingTimeInterval(-daysAgo * 86_400))
            context.insert(revision)
            revision.prompt = prompt
        }
    }
}
#endif
