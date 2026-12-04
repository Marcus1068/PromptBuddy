//
//  SpotlightIndexUpdater.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Keeps Spotlight up to date. It has no visible content; place it in the background of the main view.
/// Changes are collected for a moment, so typing in the editor doesn't reindex on every key press.
struct SpotlightIndexUpdater: View {
    @Environment(LibraryModel.self) private var library
    @Query private var prompts: [Prompt]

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
