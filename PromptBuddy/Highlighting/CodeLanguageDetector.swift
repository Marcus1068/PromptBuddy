//
//  CodeLanguageDetector.swift
//  PromptBuddy
//
//  Copyright (C) 2026 Marcus Deuß
//  SPDX-License-Identifier: GPL-3.0-or-later
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.
//

import Foundation

/// Guesses whether text is source code and in which language, from typical lines such as `import SwiftUI`,
/// `def main():` or `SELECT … FROM`. Runs instantly and on every device, without a language model.
///
/// It's deliberately cautious: prose and Markdown stay prose, and a language only wins with a clear lead.
nonisolated enum CodeLanguageDetector {
    /// The smallest score a language needs to count as detected.
    static let minimumScore = 4

    /// The code format of `text`, or `nil` if it reads like prose or Markdown.
    static func detect(_ text: String) -> PromptFormat? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // A Markdown code fence means the text explains code; it stays Markdown.
        guard !trimmed.isEmpty, !trimmed.contains("```") else { return nil }
        if isJSON(trimmed) { return .json }

        let lines = trimmed.split(whereSeparator: \.isNewline).map(String.init)
        var scores = scoreLines(lines)
        if let yaml = yamlScore(lines) { scores[.yaml] = yaml }
        // TypeScript is JavaScript with types: only types decide between them.
        if let typeScript = scores[.typescript], typeScript > 0 {
            scores[.typescript] = typeScript + (scores[.javascript] ?? 0)
            scores[.javascript] = nil
        }

        let ranked = scores.filter { $0.value > 0 }.sorted { $0.value > $1.value }
        guard let best = ranked.first, best.value >= minimumScore else { return nil }
        if let second = ranked.dropFirst().first, Double(best.value) < Double(second.value) * 1.5 { return nil }
        return best.key
    }

    /// Like `detect`, but falls back to the prose format `PromptTitleSuggester` picks.
    static func format(for text: String) -> PromptFormat {
        detect(text) ?? PromptTitleSuggester.proseFormat(for: text)
    }

    /// The language to switch to when code was pasted into an empty entry, or `nil` to keep the format.
    /// Typing never switches: only a change from empty to several lines at once counts as pasting.
    static func formatAfterPaste(previous: String, new: String, current: PromptFormat) -> PromptFormat? {
        guard previous.isEmpty, !current.isCode, new.contains(where: \.isNewline) else { return nil }
        return detect(new)
    }

    // MARK: - Scoring

    /// One typical line shape of a language and how much a match counts. Each signal counts at most three times,
    /// so one repeated line can't outweigh everything else.
    private struct Signal: Sendable {
        let format: PromptFormat
        /// A regular expression. Kept as text, since a compiled `Regex` can't live in a static constant.
        let pattern: String
        let weight: Int
    }

    private static func scoreLines(_ lines: [String]) -> [PromptFormat: Int] {
        var scores: [PromptFormat: Int] = [:]
        for signal in signals {
            guard let pattern = try? Regex(signal.pattern) else { continue }
            let matches = lines.count { $0.firstMatch(of: pattern) != nil }
            scores[signal.format, default: 0] += min(matches, 3) * signal.weight
        }
        return scores
    }

    private static func isJSON(_ text: String) -> Bool {
        guard let first = text.first, let last = text.last,
              (first == "{" && last == "}") || (first == "[" && last == "]"),
              let data = text.data(using: .utf8) else { return false }
        return (try? JSONSerialization.jsonObject(with: data)) != nil
    }

    /// YAML only counts when nearly every line is a `key: value` pair or a list item and some keys are nested,
    /// so prompts with lines like "Rolle: Experte" stay prose.
    private static func yamlScore(_ lines: [String]) -> Int? {
        let content = lines.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty && !$0.hasPrefix("#") }
        guard content.count >= 3 else { return nil }
        let keyLines = content.count { $0.firstMatch(of: #/^\s*(- )?[a-z_][\w.-]*:(\s|$)/#) != nil }
        let listLines = content.count { $0.firstMatch(of: #/^\s*- \S/#) != nil }
        let nested = content.contains { $0.firstMatch(of: #/^\s+[a-z_][\w.-]*:(\s|$)/#) != nil }
        guard nested, Double(keyLines + listLines) >= Double(content.count) * 0.8 else { return nil }
        return min(keyLines, 6)
    }

    // swiftlint:disable line_length
    private static let signals: [Signal] = [
        // Swift
        Signal(format: .swift, pattern: #"^\s*import (SwiftUI|Foundation|UIKit|AppKit|SwiftData|Observation|Testing|Combine)\b"#, weight: 3),
        Signal(format: .swift, pattern: #"\bfunc \w+(<[^>]*>)?\("#, weight: 2),
        Signal(format: .swift, pattern: #"^\s*(private |public |fileprivate |internal |static )*(let|var) \w+\s*(:\s*[\w\[\]?<>, ]+)?\s*="#, weight: 1),
        Signal(format: .swift, pattern: #"\bguard\b.*\belse\b\s*\{"#, weight: 2),
        Signal(format: .swift, pattern: #"@(MainActor|Observable|State|Binding|Model|Environment|Test|Published)\b"#, weight: 2),
        Signal(format: .swift, pattern: #"^\s*(final )?(struct|class|enum|actor|protocol|extension) \w+.*\{\s*$"#, weight: 1),
        Signal(format: .swift, pattern: #"\)\s*(async\s*)?(throws\s*)?->\s*[\w\[\]?]+"#, weight: 1),
        // Python
        Signal(format: .python, pattern: #"^\s*(async )?def \w+\(.*\)\s*(->\s*[\w\[\], .]+)?:\s*$"#, weight: 3),
        Signal(format: .python, pattern: #"^\s*from [\w.]+ import \w+"#, weight: 3),
        Signal(format: .python, pattern: #"^\s*class \w+(\(.*\))?:\s*$"#, weight: 2),
        Signal(format: .python, pattern: #"\bself\.\w+"#, weight: 1),
        Signal(format: .python, pattern: #"^\s*(if|elif|else|for|while|try|except|with)\b.*:\s*$"#, weight: 1),
        Signal(format: .python, pattern: #"__name__|__init__|\bprint\(f?["']"#, weight: 2),
        // JavaScript
        Signal(format: .javascript, pattern: #"^\s*(export )?(const|let|var) \w+\s*="#, weight: 1),
        Signal(format: .javascript, pattern: #"=>\s*[{(]?"#, weight: 1),
        Signal(format: .javascript, pattern: #"\bfunction\s*\w*\s*\("#, weight: 2),
        Signal(format: .javascript, pattern: #"console\.(log|error|warn)\(|document\.|window\.|require\("#, weight: 2),
        Signal(format: .javascript, pattern: #"^\s*(import .* from ['"]|export (default|function|class|const))"#, weight: 2),
        Signal(format: .javascript, pattern: #"===|!=="#, weight: 1),
        // TypeScript: only the types
        Signal(format: .typescript, pattern: #"^\s*(export )?(interface|type) \w+(<[^>]*>)?\s*[={]"#, weight: 3),
        Signal(format: .typescript, pattern: #"\w\??:\s*(string|number|boolean|unknown|any|void|never)\b"#, weight: 2),
        // Shell
        Signal(format: .shell, pattern: #"^#!.*\b(sh|bash|zsh)\b"#, weight: 5),
        Signal(format: .shell, pattern: #"^\s*(sudo |echo |cd |export |brew |git |npm |curl |mkdir |rm |chmod |cp |mv |xcodebuild |swift )"#, weight: 1),
        Signal(format: .shell, pattern: #"^\s*(fi|done|esac)\s*$|;\s*then\s*$|;\s*do\s*$"#, weight: 2),
        Signal(format: .shell, pattern: #"\$\{?[A-Z_][A-Z0-9_]*\}?"#, weight: 1),
        // HTML
        Signal(format: .html, pattern: #"(?i)<!DOCTYPE html"#, weight: 5),
        Signal(format: .html, pattern: #"(?i)<(html|head|body|div|span|section|ul|li|table|script|style|meta|link)[\s>]"#, weight: 2),
        Signal(format: .html, pattern: #"<\/\w+>"#, weight: 1),
        // CSS
        Signal(format: .css, pattern: #"^\s*[\w.#:*\[\]="'>~+, -]+\s*\{\s*$"#, weight: 1),
        Signal(format: .css, pattern: #"^\s*[a-z-]+\s*:\s*[^;{}]+;\s*$"#, weight: 1),
        Signal(format: .css, pattern: #"^\s*@(media|import|keyframes|font-face)\b"#, weight: 3),
        // SQL
        Signal(format: .sql, pattern: #"(?i)\bselect\b.+\bfrom\b"#, weight: 3),
        Signal(format: .sql, pattern: #"(?i)^\s*(insert into|update \w+ set|delete from|create (table|index|view)|alter table|drop table)\b"#, weight: 3),
        Signal(format: .sql, pattern: #"(?i)^\s*(where|group by|order by|inner join|left join|having)\b"#, weight: 1),
        // Upper-case clauses at the start of a line, as SQL is usually written; prose rarely shouts.
        Signal(format: .sql, pattern: #"^\s*(SELECT|FROM|WHERE|GROUP BY|ORDER BY|JOIN|LIMIT|VALUES)\b"#, weight: 2)
    ]
    // swiftlint:enable line_length
}
