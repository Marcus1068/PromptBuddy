//
//  MarkdownTokenizer.swift
//  PromptBuddy
//

import Foundation

/// A line-based Markdown tokenizer for syntax highlighting.
///
/// It doesn't build a full Markdown tree. It only finds the regions that
/// matter for coloring prompt text and never fails on malformed input.
nonisolated enum MarkdownTokenizer {
    /// All tokens in `text`. Placeholders are found in both formats, Markdown syntax only for `.markdown`.
    static func tokens(
        in text: String,
        format: PromptFormat,
        recognizesAngleBrackets: Bool = true
    ) -> [MarkdownToken] {
        var tokens: [MarkdownToken] = []
        if format == .markdown {
            tokens += markdownTokens(in: text)
        }
        tokens += placeholderTokens(in: text, recognizesAngleBrackets: recognizesAngleBrackets)
        return tokens
    }

    /// Tokens for every `{{placeholder}}` and, if enabled, `<placeholder>`.
    static func placeholderTokens(in text: String, recognizesAngleBrackets: Bool = true) -> [MarkdownToken] {
        PlaceholderParser.matches(in: text, recognizesAngleBrackets: recognizesAngleBrackets).map {
            MarkdownToken(kind: .placeholder, range: $0.range)
        }
    }

    // MARK: - Block level

    private static func markdownTokens(in text: String) -> [MarkdownToken] {
        var tokens: [MarkdownToken] = []
        var isInCodeBlock = false

        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let lineRange = line.startIndex..<line.endIndex
            let indented = line.drop { $0 == " " || $0 == "\t" }

            if indented.hasPrefix("```") || indented.hasPrefix("~~~") {
                tokens.append(MarkdownToken(kind: .codeFence, range: lineRange))
                isInCodeBlock.toggle()
                continue
            }

            if isInCodeBlock {
                if !line.isEmpty {
                    tokens.append(MarkdownToken(kind: .codeBlock, range: lineRange))
                }
                continue
            }

            if line.wholeMatch(of: horizontalRulePattern) != nil {
                tokens.append(MarkdownToken(kind: .horizontalRule, range: lineRange))
                continue
            }

            if line.prefixMatch(of: headingPattern) != nil {
                tokens.append(MarkdownToken(kind: .heading, range: lineRange))
            } else if indented.hasPrefix(">") {
                tokens.append(MarkdownToken(kind: .blockquote, range: lineRange))
            } else if let marker = line.prefixMatch(of: listMarkerPattern) {
                tokens.append(MarkdownToken(kind: .listMarker, range: marker.range))
            }

            tokens += inlineTokens(in: line)
        }
        return tokens
    }

    // MARK: - Inline

    private static func inlineTokens(in line: Substring) -> [MarkdownToken] {
        let codeRanges = line.matches(of: inlineCodePattern).map(\.range)
        var tokens = codeRanges.map { MarkdownToken(kind: .inlineCode, range: $0) }

        func isOutsideCode(_ range: Range<String.Index>) -> Bool {
            !codeRanges.contains { $0.overlaps(range) }
        }

        for match in line.matches(of: linkPattern) where isOutsideCode(match.range) {
            tokens.append(MarkdownToken(kind: .link, range: match.range))
        }

        var boldRanges: [Range<String.Index>] = []
        for match in line.matches(of: boldPattern)
        where isOutsideCode(match.range) && hasWordBoundaries(match.range, in: line) {
            boldRanges.append(match.range)
            tokens.append(MarkdownToken(kind: .bold, range: match.range))
        }

        for match in line.matches(of: italicPattern)
        where isOutsideCode(match.range)
            && !boldRanges.contains(where: { $0.overlaps(match.range) })
            && hasWordBoundaries(match.range, in: line) {
            tokens.append(MarkdownToken(kind: .italic, range: match.range))
        }

        return tokens
    }

    /// Emphasis with `_` must not be inside a word, so `snake_case_names` aren't treated as italic.
    private static func hasWordBoundaries(_ range: Range<String.Index>, in line: Substring) -> Bool {
        guard line[range.lowerBound] == "_" else { return true }
        if range.lowerBound > line.startIndex {
            let before = line[line.index(before: range.lowerBound)]
            if before.isLetter || before.isNumber { return false }
        }
        if range.upperBound < line.endIndex {
            let after = line[range.upperBound]
            if after.isLetter || after.isNumber { return false }
        }
        return true
    }

    // MARK: - Patterns

    private static var headingPattern: Regex<Substring> { #/#{1,6}(?:[ \t]|$)/# }
    private static var listMarkerPattern: Regex<Substring> { #/[ \t]*(?:[-*+]|\d{1,9}[.)])[ \t]/# }
    private static var horizontalRulePattern: Regex<Substring> {
        #/[ \t]*(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})/#
    }
    private static var inlineCodePattern: Regex<Substring> { #/`[^`\n]+`/# }
    private static var linkPattern: Regex<Substring> { #/\[[^\]\n]+\]\([^)\n]+\)/# }
    private static var boldPattern: Regex<Substring> { #/\*\*[^*\n]+\*\*|__[^_\n]+__/# }
    private static var italicPattern: Regex<Substring> { #/\*[^*\s][^*\n]*\*|_[^_\s][^_\n]*_/# }
}
