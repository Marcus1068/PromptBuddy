//
//  MarkdownPlainText.swift
//  PromptBuddy
//

import Foundation

/// Turns the start of a Markdown text into plain text for one-line previews, such as list rows and widgets.
///
/// Removes heading marks, quote marks, bullets, code fences and inline formatting like `**bold**`, `` `code` `` and
/// links, and keeps placeholders such as `{{Name}}` and `<path>` as they are.
nonisolated enum MarkdownPlainText {
    /// Plain text for the first `limit` characters or so of `markdown`, with line breaks kept.
    static func preview(of markdown: String, limit: Int = 400) -> String {
        var lines: [String] = []
        var length = 0
        var isInCodeBlock = false

        for line in markdown.split(separator: "\n", omittingEmptySubsequences: false) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                isInCodeBlock.toggle()
                continue
            }
            let plain = isInCodeBlock ? String(line) : plainLine(trimmed)
            lines.append(plain)
            length += plain.count + 1
            if length >= limit { break }
        }
        return lines.joined(separator: "\n")
    }

    /// One line without its block marks and inline formatting.
    private static func plainLine(_ line: String) -> String {
        inlinePlainText(withoutBlockMarks(line))
    }

    /// Removes a heading, quote or bullet mark at the start of the line. Numbered list items keep their number.
    private static func withoutBlockMarks(_ line: String) -> String {
        var rest = Substring(line)
        while rest.hasPrefix(">") {
            rest = rest.dropFirst().drop { $0 == " " }
        }
        if let match = rest.prefixMatch(of: /#{1,6} +/) {
            rest = rest[match.range.upperBound...]
        } else if let match = rest.prefixMatch(of: /[-*+] +(\[[ xX]\] +)?/) {
            rest = rest[match.range.upperBound...]
        }
        return String(rest)
    }

    /// Removes emphasis, code marks and link targets. Text the Markdown parser can't read stays as it is.
    private static func inlinePlainText(_ line: String) -> String {
        // Protect placeholders: the parser would read `<path>` as HTML and `{{a_b}}` could contain emphasis marks.
        var protected: [String] = []
        let masked = line.replacing(/\{\{[^{}\n]+\}\}|<[^<>\n]+>/) { match in
            protected.append(String(match.output))
            return "\u{FFFC}\(protected.count - 1)\u{FFFC}"
        }
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        guard let attributed = try? AttributedString(markdown: masked, options: options) else { return line }
        var plain = String(attributed.characters)
        for (index, original) in protected.enumerated() {
            plain = plain.replacing("\u{FFFC}\(index)\u{FFFC}", with: original)
        }
        return plain
    }
}
