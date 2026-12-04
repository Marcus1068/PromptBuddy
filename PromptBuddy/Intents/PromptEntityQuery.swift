//
//  PromptEntityQuery.swift
//  PromptBuddy
//

import AppIntents

/// Finds prompts for Shortcuts, Siri and Spotlight: by stored identifier, by typed text, and as suggestions
/// (favorites and recently used) for the picker.
struct PromptEntityQuery: EntityStringQuery {
    @Dependency private var library: LibraryModel

    func entities(for identifiers: [PromptEntity.ID]) async throws -> [PromptEntity] {
        await library.promptEntities(for: identifiers)
    }

    func entities(matching string: String) async throws -> [PromptEntity] {
        await library.promptEntities(matching: string)
    }

    func suggestedEntities() async throws -> [PromptEntity] {
        await library.suggestedPromptEntities()
    }
}
