//
//  PromptEntity.swift
//  PromptBuddy
//

import AppIntents
import CoreSpotlight

/// A prompt as Shortcuts, Siri and Spotlight see it. The system stores only `id` and fetches the rest again
/// through `PromptEntityQuery`, so `id` is the prompt's device-independent `uuid`.
struct PromptEntity: AppEntity, IndexedEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: "Prompt",
        numericFormat: "\(placeholder: .int) Prompts"
    )
    static let defaultQuery = PromptEntityQuery()

    let id: UUID

    @Property(title: "Titel", indexingKey: \.title)
    var title: String

    @Property(title: "Text", indexingKey: \.textContent)
    var content: String

    @Property(title: "Tags", indexingKey: \.keywords)
    var tags: [String]

    @Property(title: "Favorit")
    var isFavorite: Bool

    @Property(title: "Hat Platzhalter")
    var hasPlaceholders: Bool

    /// A single-line preview for the subtitle.
    let preview: String

    init(
        id: UUID,
        title: String,
        content: String,
        preview: String,
        tags: [String],
        isFavorite: Bool,
        hasPlaceholders: Bool
    ) {
        self.id = id
        self.preview = preview
        self.title = title
        self.content = content
        self.tags = tags
        self.isFavorite = isFavorite
        self.hasPlaceholders = hasPlaceholders
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(preview)",
            image: DisplayRepresentation.Image(systemName: isFavorite ? "star.fill" : "text.bubble")
        )
    }
}
