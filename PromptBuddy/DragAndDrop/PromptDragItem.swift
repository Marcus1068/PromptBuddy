//
//  PromptDragItem.swift
//  PromptBuddy
//

import CoreTransferable
import UniformTypeIdentifiers

/// A prompt being dragged. Inside PromptBuddy it is dropped on a sequence, tag or Favorites; dropped in another
/// app it becomes the prompt's text.
nonisolated struct PromptDragItem: Codable, Hashable, Sendable, Transferable {
    /// The prompt's `uuid`.
    let promptID: UUID
    let content: String

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .promptBuddyPrompt)
        ProxyRepresentation(exporting: \.content)
    }
}

extension UTType {
    /// A PromptBuddy prompt. Declared in the apps' Info.plist.
    nonisolated static let promptBuddyPrompt = UTType(
        exportedAs: "de.marcus-deuss.promptbuddy.prompt",
        conformingTo: .data
    )
}
