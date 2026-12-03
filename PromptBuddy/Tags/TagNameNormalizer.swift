//
//  TagNameNormalizer.swift
//  PromptBuddy
//

import Foundation

/// Cleans up tag names that users type, so "#SwiftUI ", "swiftui" and "SwiftUI" end up as the same tag.
nonisolated enum TagNameNormalizer {
    /// Trims whitespace, removes leading `#` characters and collapses inner whitespace.
    static func normalize(_ rawName: String) -> String {
        var name = Substring(rawName.trimmingCharacters(in: .whitespacesAndNewlines))
        while name.first == "#" {
            name = name.dropFirst()
        }
        return name.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Case- and diacritic-insensitive comparison key for a tag name.
    static func key(for name: String) -> String {
        normalize(name).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Splits comma-separated input into normalized, non-empty tag names without duplicates.
    static func split(_ input: String) -> [String] {
        var seenKeys = Set<String>()
        var names: [String] = []
        for part in input.split(separator: ",") {
            let name = normalize(String(part))
            guard !name.isEmpty, seenKeys.insert(key(for: name)).inserted else { continue }
            names.append(name)
        }
        return names
    }
}
