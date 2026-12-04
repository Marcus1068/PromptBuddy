//
//  PromptReference.swift
//  PromptBuddy
//

import Foundation
import SwiftData

/// Turns a prompt's SwiftData identifier into a string and back, for widgets, shortcuts and links.
enum PromptReference {
    static func string(for prompt: Prompt) -> String? {
        guard let data = try? JSONEncoder().encode(prompt.persistentModelID) else { return nil }
        return data.base64EncodedString()
    }

    static func identifier(from string: String) -> PersistentIdentifier? {
        guard let data = Data(base64Encoded: string) else { return nil }
        return try? JSONDecoder().decode(PersistentIdentifier.self, from: data)
    }
}
