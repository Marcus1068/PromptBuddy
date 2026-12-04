//
//  WidgetTagEntity.swift
//  PromptBuddy
//

import AppIntents

/// A tag to choose in the widget settings. The name is the identifier, because the widgets only know names.
nonisolated struct WidgetTagEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Tag"
    static let defaultQuery = WidgetTagQuery()

    let id: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)", image: .init(systemName: "tag"))
    }
}

/// Offers the tags of the prompts in the widget snapshot.
nonisolated struct WidgetTagQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [WidgetTagEntity] {
        identifiers.map(WidgetTagEntity.init(id:))
    }

    func suggestedEntities() async throws -> [WidgetTagEntity] {
        WidgetPromptSelection.tags(in: WidgetSnapshot.load()?.items ?? []).map(WidgetTagEntity.init(id:))
    }
}
