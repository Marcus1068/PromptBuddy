//
//  PromptFile.swift
//  PromptBuddy
//

import Foundation

/// A prompt as stored in a `.md` or `.txt` file, independent of SwiftData.
nonisolated struct PromptFile: Equatable, Sendable {
    var title: String
    var content: String
    var format: PromptFormat
    var tags: [String] = []
    var isFavorite = false
}
