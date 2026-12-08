//
//  Prompt+Snippets.swift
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

extension Prompt {
    /// The content with `{{>Titel}}` snippets replaced by the texts of those prompts. This is what gets copied,
    /// shared and filled in; the editor keeps showing the references. Source code stays exactly as written.
    var expandedContent: String {
        guard !format.isCode, SnippetExpander.containsSnippets(content), let modelContext else { return content }
        let prompts = (try? modelContext.fetch(FetchDescriptor<Prompt>(predicate: Prompt.inLibrary))) ?? []
        var contents: [String: String] = [:]
        for prompt in prompts.sorted(by: { $0.createdAt < $1.createdAt }) {
            let key = SnippetExpander.key(for: prompt.title)
            if contents[key] == nil {
                contents[key] = prompt.content
            }
        }
        return SnippetExpander.expand(content, ownTitle: title) { contents[$0] }
    }

    /// The placeholders of the expanded content with their default values and options.
    var placeholderDefinitions: [PlaceholderDefinition] {
        guard !format.isCode else { return [] }
        return PlaceholderParser.definitions(in: expandedContent)
    }
}
