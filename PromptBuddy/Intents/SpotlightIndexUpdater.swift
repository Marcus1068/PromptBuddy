//
//  SpotlightIndexUpdater.swift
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

import SwiftData
import SwiftUI

/// Keeps Spotlight up to date. It has no visible content; place it in the background of the main view.
/// Changes are collected for a moment, so typing in the editor doesn't reindex on every key press.
struct SpotlightIndexUpdater: View {
    @Environment(LibraryModel.self) private var library
    @Query(filter: Prompt.inLibrary) private var prompts: [Prompt]

    var body: some View {
        let fingerprint = prompts.map(Self.fingerprint)
        Color.clear
            .accessibilityHidden(true)
            .task(id: fingerprint) {
                do {
                    try await Task.sleep(for: .seconds(2))
                } catch {
                    return
                }
                // Prompts synced from an older app version may arrive without an identifier.
                library.assignMissingIdentifiers()
                await SpotlightIndexer.update(with: prompts.compactMap(PromptEntity.init(prompt:)))
            }
    }

    /// Everything Spotlight shows of a prompt, so a change to any of it reindexes.
    private static func fingerprint(of prompt: Prompt) -> String {
        let tags = prompt.sortedTags.map(\.name).joined(separator: ",")
        return [
            prompt.uuid?.uuidString ?? "",
            prompt.displayTitle,
            prompt.content,
            tags,
            prompt.isFavorite ? "1" : "0"
        ].joined(separator: "\u{1F}")
    }
}
