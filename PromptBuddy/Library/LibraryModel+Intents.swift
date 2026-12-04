//
//  LibraryModel+Intents.swift
//  PromptBuddy
//

import Foundation
import SwiftData

/// Lookups and actions for Shortcuts, Siri and Spotlight.
extension LibraryModel {
    /// How many prompts the Shortcuts picker suggests before the user types.
    static let suggestedPromptLimit = 20
    /// How many prompts a search returns at most.
    static let searchResultLimit = 50

    // MARK: Identifiers

    /// Gives every prompt without a `uuid` one, for example prompts created before shortcuts existed
    /// or synced from an older app version. The new values sync to the other devices.
    func assignMissingIdentifiers() {
        let prompts = allPrompts()
        var changed = false
        for prompt in prompts where prompt.uuid == nil {
            prompt.uuid = UUID()
            changed = true
        }
        if changed { save() }
    }

    /// The prompt with this device-independent identifier.
    func prompt(withUUID id: UUID) -> Prompt? {
        allPrompts().first { $0.uuid == id }
    }

    // MARK: Entities

    func promptEntities(for identifiers: [UUID]) -> [PromptEntity] {
        let wanted = Set(identifiers)
        return allPrompts()
            .filter { $0.uuid.map(wanted.contains) ?? false }
            .compactMap(PromptEntity.init(prompt:))
    }

    /// Prompts whose title, text or tags contain the search text.
    func promptEntities(matching searchText: String) -> [PromptEntity] {
        let filtered = PromptFilter.filter(allPrompts(), scope: .all, searchText: searchText, requiredTags: [])
        return PromptFilter.sorted(filtered, by: .title, ascending: true)
            .prefix(Self.searchResultLimit)
            .compactMap(PromptEntity.init(prompt:))
    }

    /// Favorites by title, then the most recently used prompts.
    func suggestedPromptEntities() -> [PromptEntity] {
        let prompts = allPrompts()
        let favorites = PromptFilter.sorted(prompts.filter(\.isFavorite), by: .title, ascending: true)
        let recent = prompts
            .filter { !$0.isFavorite && $0.lastUsedAt != nil }
            .sorted { ($0.lastUsedAt ?? .distantPast) > ($1.lastUsedAt ?? .distantPast) }
        return (favorites + recent)
            .prefix(Self.suggestedPromptLimit)
            .compactMap(PromptEntity.init(prompt:))
    }

    // MARK: Actions

    /// Creates a prompt from text that came from outside the app, without changing what the window shows.
    @discardableResult
    func createPrompt(fromIntentText text: String, title: String?) -> Prompt? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let givenTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let prompt = Prompt(
            title: givenTitle.isEmpty ? (PromptTitleSuggester.title(for: trimmed) ?? "") : givenTitle,
            content: trimmed,
            format: PromptTitleSuggester.format(for: trimmed)
        )
        modelContext.insert(prompt)
        save()
        return prompt
    }

    /// Shows a prompt in the library: all prompts, no search, the prompt selected.
    func reveal(_ prompt: Prompt) {
        sidebarSelection = .all
        searchText = ""
        searchTokens = []
        selectedPrompt = prompt
    }

    private func allPrompts() -> [Prompt] {
        (try? modelContext.fetch(FetchDescriptor<Prompt>())) ?? []
    }
}
