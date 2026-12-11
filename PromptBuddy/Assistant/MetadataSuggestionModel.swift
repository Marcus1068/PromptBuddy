//
//  MetadataSuggestionModel.swift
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
import Observation

/// Asks the writing help for a title and tags for the prompt in the editor. Nothing is set until the person
/// taps a suggestion.
@MainActor
@Observable
final class MetadataSuggestionModel {
    enum State: Equatable {
        case hidden
        case loading
        case ready(PromptMetadataSuggestion)
        case failed(String)
    }

    private(set) var state = State.hidden

    /// The suggestion, once there is one.
    var suggestion: PromptMetadataSuggestion? {
        if case .ready(let suggestion) = state { suggestion } else { nil }
    }

    func suggest(for text: String, existingTags: [String], assistant: any PromptAssisting) async {
        state = .loading
        do {
            state = .ready(try await assistant.suggestMetadata(for: text, existingTags: existingTags))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func dismiss() {
        state = .hidden
    }

    /// The suggested tags the prompt doesn't have yet.
    static func openTags(of suggestion: PromptMetadataSuggestion, for prompt: Prompt) -> [String] {
        let present = Set((prompt.tags ?? []).map(\.normalizedKey))
        return suggestion.tags.filter { !present.contains(TagNameNormalizer.key(for: $0)) }
    }

    /// Whether the suggested title differs from the prompt's.
    static func isOpenTitle(of suggestion: PromptMetadataSuggestion, for prompt: Prompt) -> Bool {
        !suggestion.title.isEmpty && suggestion.title != prompt.title
    }
}
