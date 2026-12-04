//
//  WidgetPromptEntity.swift
//  PromptBuddy
//

import AppIntents

/// A prompt to choose in the widget settings. Read from the widget snapshot, so the widget extension can offer it
/// without the library. The app's own `PromptEntity` needs the library and serves Shortcuts and Siri.
nonisolated struct WidgetPromptEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Prompt"
    static let defaultQuery = WidgetPromptQuery()

    /// The prompt's `uuid`.
    let id: String
    let title: String
    let hasPlaceholders: Bool

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            image: .init(systemName: hasPlaceholders ? "curlybraces" : "text.bubble")
        )
    }

    init(item: WidgetPromptItem) {
        id = item.id
        title = item.title
        hasPlaceholders = item.hasPlaceholders
    }
}

/// Finds prompts in the widget snapshot by identifier or by title.
nonisolated struct WidgetPromptQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [WidgetPromptEntity] {
        let items = WidgetSnapshot.load()?.items ?? []
        return items.filter { identifiers.contains($0.id) }.map(WidgetPromptEntity.init(item:))
    }

    func entities(matching string: String) async throws -> [WidgetPromptEntity] {
        let items = WidgetSnapshot.load()?.items ?? []
        return items
            .filter { $0.title.localizedStandardContains(string) }
            .map(WidgetPromptEntity.init(item:))
    }

    func suggestedEntities() async throws -> [WidgetPromptEntity] {
        (WidgetSnapshot.load()?.items ?? []).map(WidgetPromptEntity.init(item:))
    }
}
