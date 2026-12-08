//
//  PrintHTMLContentRenderer.swift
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

/// Sets the text of a prompt as HTML for printing on iPhone and iPad. Like the Mac printout, Markdown is printed
/// like a finished document: headings, lists, quotes and code are formatted and their syntax characters left out.
/// Plain text is printed as written.
nonisolated enum PrintHTMLContentRenderer {
    static func render(_ content: String, format: PromptFormat, options: PrintLayoutOptions) -> String {
        let tokens = MarkdownTokenizer.tokens(
            in: content,
            format: format,
            recognizesAngleBrackets: options.recognizesAngleBrackets
        )
        let formatter = PrintInlineFormatter(tokens: tokens, highlightsPlaceholders: options.highlightsPlaceholders)
        if format.isCode {
            return codeBlock(content.split(separator: "\n", omittingEmptySubsequences: false))
        }
        var html = ""
        var codeLines: [Substring]?

        for line in content.split(separator: "\n", omittingEmptySubsequences: false) {
            guard format == .markdown else {
                html += paragraph(inline(line, formatter: formatter))
                continue
            }

            let indented = line.drop { $0 == " " || $0 == "\t" }
            if PrintMarkdownPatterns.isCodeFence(indented) {
                if let lines = codeLines {
                    html += codeBlock(lines)
                    codeLines = nil
                } else {
                    codeLines = []
                }
                continue
            }
            if codeLines != nil {
                codeLines?.append(line)
                continue
            }
            html += markdownLine(line, indented: indented, formatter: formatter)
        }
        if let codeLines {
            html += codeBlock(codeLines)
        }
        return html
    }

    /// One line of Markdown outside a code block.
    private static func markdownLine(
        _ line: Substring,
        indented: Substring,
        formatter: PrintInlineFormatter
    ) -> String {
        if line.wholeMatch(of: PrintMarkdownPatterns.horizontalRule) != nil {
            return "<hr>"
        }
        if let heading = line.prefixMatch(of: PrintMarkdownPatterns.heading) {
            let level = min(line.prefix { $0 == "#" }.count, 4)
            let text = inline(line[heading.range.upperBound...], formatter: formatter)
            return "<p class=\"heading h\(level)\">\(text)</p>"
        }
        if indented.hasPrefix(">") {
            var quote = indented.dropFirst()
            if quote.first == " " { quote = quote.dropFirst() }
            return "<blockquote>\(inline(quote, formatter: formatter))</blockquote>"
        }
        if let marker = line.prefixMatch(of: PrintMarkdownPatterns.listMarker) {
            let indent = PrintMarkdownPatterns.listLevel(of: marker.output) * 16
            let symbol = PrintHTMLStyle.escape(PrintMarkdownPatterns.listSymbol(of: marker.output))
            let text = inline(line[marker.range.upperBound...], formatter: formatter)
            let bullet = "<span class=\"bullet\">\(symbol)</span>"
            return "<p class=\"item\" style=\"margin-left: \(indent)pt\">\(bullet)\(text)</p>"
        }
        return paragraph(inline(line, formatter: formatter))
    }

    private static func paragraph(_ html: String) -> String {
        "<p>\(html.isEmpty ? "<br>" : html)</p>"
    }

    private static func codeBlock(_ lines: [Substring]) -> String {
        "<pre>\(PrintHTMLStyle.escape(lines.joined(separator: "\n")))</pre>"
    }

    /// One line with bold, italic, code, links and placeholders as HTML.
    static func inline(_ text: Substring, formatter: PrintInlineFormatter) -> String {
        formatter.runs(of: text).map { run in
            var html = PrintHTMLStyle.escape(run.text)
            if run.styles.contains(.code) { html = "<code>\(html)</code>" }
            if run.styles.contains(.italic) { html = "<i>\(html)</i>" }
            if run.styles.contains(.bold) { html = "<b>\(html)</b>" }
            if run.styles.contains(.linkTarget) { html = "<span class=\"link-target\">\(html)</span>" }
            if run.styles.contains(.placeholder) { html = "<span class=\"placeholder\">\(html)</span>" }
            return html
        }
        .joined()
    }
}
