//
//  Prompt.swift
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

import Foundation
import SwiftData

/// A single prompt stored in the user's library and synced through CloudKit.
///
/// CloudKit requirements: every property has a default value or is optional,
/// all relationships are optional and nothing is marked `.unique`.
@Model
final class Prompt {
    var title: String = ""
    var content: String = ""
    var formatRawValue: String = PromptFormat.markdown.rawValue
    var isFavorite: Bool = false
    var useCount: Int = 0
    var createdAt: Date = Date.now
    var updatedAt: Date = Date.now
    var lastUsedAt: Date?
    /// An identifier that is the same on every device, for Shortcuts, Siri and Spotlight. SwiftData's own identifier
    /// differs per device. Optional so existing prompts migrate; `LibraryModel.assignMissingIdentifiers()` fills it in.
    var uuid: UUID?
    /// When the prompt was moved to the trash, or `nil` while it's in the library. Prompts stay in the trash for
    /// `PromptTrash.retentionPeriod` and are then deleted for good.
    var deletedAt: Date?

    @Relationship(deleteRule: .nullify, inverse: \PromptTag.prompts)
    var tags: [PromptTag]? = []

    /// The steps that reference this prompt. Deleting the prompt removes it from every sequence.
    @Relationship(deleteRule: .cascade, inverse: \SequenceStep.prompt)
    var sequenceSteps: [SequenceStep]? = []

    /// Earlier versions of the prompt. Deleting the prompt deletes them too.
    @Relationship(deleteRule: .cascade, inverse: \PromptRevision.prompt)
    var revisions: [PromptRevision]? = []

    init(title: String = "", content: String = "", format: PromptFormat = .markdown) {
        self.title = title
        self.content = content
        self.formatRawValue = format.rawValue
        self.uuid = UUID()
        self.createdAt = .now
        self.updatedAt = .now
    }
}

extension Prompt {
    /// Typed access to the stored format.
    var format: PromptFormat {
        get { PromptFormat(rawValue: formatRawValue) ?? .markdown }
        set { formatRawValue = newValue.rawValue }
    }

    /// Whether the prompt lies in the trash.
    var isTrashed: Bool {
        deletedAt != nil
    }

    /// The title, format and text, as the version history keeps them.
    var snapshot: PromptSnapshot {
        PromptSnapshot(title: title, content: content, format: format)
    }

    /// Earlier versions, newest first.
    var sortedRevisions: [PromptRevision] {
        (revisions ?? []).sorted { $0.createdAt > $1.createdAt }
    }

    /// Prompts that aren't in the trash, for queries and fetches.
    static var inLibrary: Predicate<Prompt> {
        #Predicate { $0.deletedAt == nil }
    }

    /// The title to show in lists. Falls back to the first line of the content.
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        return PromptTitleSuggester.title(for: content, format: format) ?? String(localized: "Neuer Prompt")
    }

    /// A single-line preview of the content for list rows. Markdown formatting is left out.
    var previewText: String {
        String(plainPreview().prefix(200))
    }

    /// Like `previewText`, but during a search it starts shortly before the first match of `query`,
    /// so a match far into the content shows up in the row.
    func previewText(around query: String) -> String {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return previewText }
        let excerpt = SearchMatch.excerpt(of: plainPreview(limit: .max), around: query)
        return String(excerpt.prefix(200))
    }

    /// The content as plain text on one line, without Markdown formatting.
    private func plainPreview(limit: Int = 400) -> String {
        let text = format == .markdown ? MarkdownPlainText.preview(of: content, limit: limit) : content
        return text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Tags sorted alphabetically.
    var sortedTags: [PromptTag] {
        (tags ?? []).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The `{{placeholder}}` names in the content, including those of inserted snippets, in order of appearance.
    /// Always empty for source code, which is copied exactly as written.
    var placeholders: [String] {
        guard !format.isCode else { return [] }
        return PlaceholderParser.placeholders(in: expandedContent)
    }

    /// The sequences this prompt belongs to, with its 1-based step number in each.
    var sequenceMemberships: [(sequence: PromptSequence, stepNumber: Int)] {
        (sequenceSteps ?? []).compactMap { step in
            guard let sequence = step.sequence,
                  let index = sequence.orderedSteps.firstIndex(of: step) else { return nil }
            return (sequence, index + 1)
        }
        .sorted { $0.sequence.name.localizedStandardCompare($1.sequence.name) == .orderedAscending }
    }

    /// Marks the prompt as edited.
    func touch() {
        updatedAt = .now
    }

    /// Records that the prompt was copied for use.
    func markUsed() {
        useCount += 1
        lastUsedAt = .now
    }
}
