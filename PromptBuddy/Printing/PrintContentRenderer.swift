//
//  PrintContentRenderer.swift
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

#if os(macOS)
import AppKit

/// Sets the text of a prompt for printing. Markdown is printed like a finished document: headings, lists, quotes and
/// code are formatted and their syntax characters left out. Plain text is printed as written.
@MainActor
enum PrintContentRenderer {
    static func render(_ content: String, format: PromptFormat, options: PrintLayoutOptions) -> NSAttributedString {
        let tokens = MarkdownTokenizer.tokens(
            in: content,
            format: format,
            recognizesAngleBrackets: options.recognizesAngleBrackets
        )
        let inline = PrintInlineRenderer(tokens: tokens, highlightsPlaceholders: options.highlightsPlaceholders)
        let result = NSMutableAttributedString()
        var codeBox: NSTextBlock?

        for line in content.split(separator: "\n", omittingEmptySubsequences: false) {
            guard format == .markdown else {
                result.append(bodyParagraph(inline.render(line, font: PrintStyle.bodyFont)))
                continue
            }

            let indented = line.drop { $0 == " " || $0 == "\t" }
            if indented.hasPrefix("```") || indented.hasPrefix("~~~") {
                codeBox = codeBox == nil ? PrintStyle.codeBox() : nil
                continue
            }
            if let codeBox {
                let font = PrintStyle.codeFont
                let style = PrintStyle.paragraphStyle(spacingAfter: 0, blocks: [codeBox])
                result.append(PrintStyle.paragraph(PrintStyle.text(String(line), font: font), font: font, style: style))
                continue
            }
            result.append(markdownParagraph(line, indented: indented, inline: inline))
        }
        return result
    }

    /// One line of Markdown outside a code block.
    private static func markdownParagraph(
        _ line: Substring,
        indented: Substring,
        inline: PrintInlineRenderer
    ) -> NSAttributedString {
        if line.wholeMatch(of: horizontalRulePattern) != nil {
            return PrintStyle.rule()
        }
        if let heading = line.prefixMatch(of: headingPattern) {
            let level = line.prefix { $0 == "#" }.count
            let font = PrintStyle.headingFont(level: level)
            let text = inline.render(line[heading.range.upperBound...], font: font)
            return PrintStyle.paragraph(text, font: font, style: PrintStyle.paragraphStyle(spacingBefore: 8))
        }
        if indented.hasPrefix(">") {
            var quote = indented.dropFirst()
            if quote.first == " " { quote = quote.dropFirst() }
            let font = PrintStyle.bodyFont
            let text = inline.render(quote, font: font, color: PrintStyle.secondaryColor)
            let style = PrintStyle.paragraphStyle(spacingAfter: 2, blocks: [PrintStyle.quoteBar()])
            return PrintStyle.paragraph(text, font: font, style: style)
        }
        if let marker = line.prefixMatch(of: listMarkerPattern) {
            return listItem(line, marker: marker.output, contentStart: marker.range.upperBound, inline: inline)
        }
        return bodyParagraph(inline.render(line, font: PrintStyle.bodyFont))
    }

    /// A list item with a bullet or its number, indented by its nesting level. Wrapped lines align with the text.
    private static func listItem(
        _ line: Substring,
        marker: Substring,
        contentStart: String.Index,
        inline: PrintInlineRenderer
    ) -> NSAttributedString {
        let indentWidth = marker.prefix { $0 == " " || $0 == "\t" }.reduce(0) { $0 + ($1 == "\t" ? 4 : 1) }
        let level = min(indentWidth / 2, 6)
        let symbol = marker.trimmingCharacters(in: .whitespaces)
        let bullet = ["-", "*", "+"].contains(symbol) ? "•" : symbol

        let font = PrintStyle.bodyFont
        let text = NSMutableAttributedString(attributedString: PrintStyle.text(bullet + "\t", font: font))
        text.append(inline.render(line[contentStart...], font: font))
        let style = PrintStyle.paragraphStyle(spacingAfter: 2, indent: CGFloat(level) * 16, hangingIndent: 18)
        return PrintStyle.paragraph(text, font: font, style: style)
    }

    private static func bodyParagraph(_ text: NSAttributedString) -> NSAttributedString {
        PrintStyle.paragraph(text, font: PrintStyle.bodyFont, style: PrintStyle.paragraphStyle())
    }

    // The same patterns the tokenizer uses for highlighting, so the printout matches the editor.
    private static var headingPattern: Regex<Substring> { #/#{1,6}(?:[ \t]+|$)/# }
    private static var listMarkerPattern: Regex<Substring> { #/[ \t]*(?:[-*+]|\d{1,9}[.)])[ \t]/# }
    private static var horizontalRulePattern: Regex<Substring> {
        #/[ \t]*(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})/#
    }
}
#endif
