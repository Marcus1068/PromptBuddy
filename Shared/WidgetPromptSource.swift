//
//  WidgetPromptSource.swift
//  PromptBuddy
//

import AppIntents

/// Which prompts a list widget shows. The raw values are stored in the widget configuration: never change them.
nonisolated enum WidgetPromptSource: String, AppEnum {
    case favorites
    case recentlyUsed
    case tag

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Quelle"

    static let caseDisplayRepresentations: [WidgetPromptSource: DisplayRepresentation] = [
        .favorites: DisplayRepresentation(title: "Favoriten", image: .init(systemName: "star")),
        .recentlyUsed: DisplayRepresentation(title: "Zuletzt verwendet", image: .init(systemName: "clock")),
        .tag: DisplayRepresentation(title: "Tag", image: .init(systemName: "tag"))
    ]
}
