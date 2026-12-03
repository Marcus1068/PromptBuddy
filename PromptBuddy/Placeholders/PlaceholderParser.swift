//
//  PlaceholderParser.swift
//  PromptBuddy
//

import Foundation

/// Finds and fills `{{placeholder}}` variables in prompt text.
nonisolated enum PlaceholderParser {
    /// Matches `{{ name }}`. Capture 1 is the name, possibly with surrounding whitespace.
    static var pattern: Regex<(Substring, Substring)> {
        #/\{\{\s*([^{}\n]+?)\s*\}\}/#
    }

    /// The distinct placeholder names in the text, in order of first appearance.
    static func placeholders(in text: String) -> [String] {
        var seen = Set<String>()
        var names: [String] = []
        for match in text.matches(of: pattern) {
            let name = clean(match.output.1)
            guard !name.isEmpty, seen.insert(name).inserted else { continue }
            names.append(name)
        }
        return names
    }

    /// Replaces each placeholder that has a non-empty value. Placeholders without a value are left as they are.
    static func fill(_ text: String, with values: [String: String]) -> String {
        text.replacing(pattern) { match -> String in
            let name = clean(match.output.1)
            if let value = values[name], !value.isEmpty {
                return value
            }
            return String(match.output.0)
        }
    }

    private static func clean(_ name: Substring) -> String {
        name.trimmingCharacters(in: .whitespaces)
    }
}
