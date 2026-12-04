//
//  PrintStyle.swift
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

/// Fonts, colors and paragraph styles of a printout. Paper has a fixed size, so the fonts have fixed point sizes,
/// and the colors are always dark on white, whatever the appearance and theme of the app.
@MainActor
enum PrintStyle {
    static var bodyFont: NSFont { .systemFont(ofSize: 11) }
    static var titleFont: NSFont { .boldSystemFont(ofSize: 20) }
    static var stepFont: NSFont { .boldSystemFont(ofSize: 15) }
    static var detailFont: NSFont { .systemFont(ofSize: 9) }
    static var codeFont: NSFont { codeFont(matching: bodyFont) }

    static var textColor: NSColor { .black }
    static var secondaryColor: NSColor { NSColor(white: 0.4, alpha: 1) }
    static var ruleColor: NSColor { NSColor(white: 0.75, alpha: 1) }
    static var codeBackground: NSColor { NSColor(white: 0.95, alpha: 1) }
    static var placeholderBackground: NSColor { NSColor(srgbRed: 1, green: 0.93, blue: 0.7, alpha: 1) }

    /// Markdown headings, from `#` to `######`.
    static func headingFont(level: Int) -> NSFont {
        let sizes: [CGFloat] = [17, 15, 13, 12, 11, 11]
        return .boldSystemFont(ofSize: sizes[min(max(level, 1), sizes.count) - 1])
    }

    /// A monospaced font a little smaller than `font`, so code doesn't look larger than the text around it.
    static func codeFont(matching font: NSFont) -> NSFont {
        .monospacedSystemFont(ofSize: (font.pointSize * 0.9).rounded(), weight: .regular)
    }

    /// `font` made bold or italic as well.
    static func font(_ font: NSFont, adding traits: NSFontDescriptor.SymbolicTraits) -> NSFont {
        guard !traits.isEmpty else { return font }
        let descriptor = font.fontDescriptor.withSymbolicTraits(font.fontDescriptor.symbolicTraits.union(traits))
        return NSFont(descriptor: descriptor, size: font.pointSize) ?? font
    }

    /// A paragraph style with the usual spacing.
    static func paragraphStyle(
        spacingBefore: CGFloat = 0,
        spacingAfter: CGFloat = 4,
        indent: CGFloat = 0,
        hangingIndent: CGFloat = 0,
        blocks: [NSTextBlock] = []
    ) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.paragraphSpacingBefore = spacingBefore
        style.paragraphSpacing = spacingAfter
        style.firstLineHeadIndent = indent
        style.headIndent = indent + hangingIndent
        if hangingIndent > 0 {
            style.tabStops = [NSTextTab(textAlignment: .natural, location: indent + hangingIndent)]
        }
        style.textBlocks = blocks
        return style
    }

    /// `text` as a paragraph of its own: a line break is added and the paragraph style applies to all of it.
    static func paragraph(
        _ text: NSAttributedString,
        font: NSFont,
        style: NSParagraphStyle,
        attributes: [NSAttributedString.Key: Any] = [:]
    ) -> NSAttributedString {
        let paragraph = NSMutableAttributedString(attributedString: text)
        paragraph.append(NSAttributedString(string: "\n", attributes: [.font: font]))
        let range = NSRange(location: 0, length: paragraph.length)
        paragraph.addAttribute(.paragraphStyle, value: style, range: range)
        paragraph.addAttributes(attributes, range: range)
        return paragraph
    }

    /// Plain text in one font and color.
    static func text(_ string: String, font: NSFont, color: NSColor = textColor) -> NSAttributedString {
        NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color])
    }

    /// A thin line across the page, as an empty paragraph with a bottom border.
    static func rule() -> NSAttributedString {
        let block = fullWidthBlock()
        block.setWidth(0.5, type: .absoluteValueType, for: .border, edge: .maxY)
        block.setBorderColor(ruleColor, for: .maxY)
        let style = paragraphStyle(spacingAfter: 10, blocks: [block])
        return paragraph(text("", font: detailFont), font: detailFont, style: style)
    }

    /// The gray box around a code block. Consecutive lines that share it are drawn in one box.
    static func codeBox() -> NSTextBlock {
        let block = fullWidthBlock()
        block.backgroundColor = codeBackground
        block.setWidth(6, type: .absoluteValueType, for: .padding)
        block.setWidth(0.5, type: .absoluteValueType, for: .border)
        block.setBorderColor(ruleColor)
        block.setWidth(4, type: .absoluteValueType, for: .margin, edge: .minY)
        block.setWidth(6, type: .absoluteValueType, for: .margin, edge: .maxY)
        return block
    }

    /// A text block as wide as the page. Without a width, the block only holds its first line and isn't drawn.
    private static func fullWidthBlock() -> NSTextBlock {
        let block = NSTextBlock()
        block.setValue(100, type: .percentageValueType, for: .width)
        return block
    }

    /// The line at the left of a quote.
    static func quoteBar() -> NSTextBlock {
        let block = fullWidthBlock()
        block.setWidth(2, type: .absoluteValueType, for: .border, edge: .minX)
        block.setBorderColor(ruleColor, for: .minX)
        block.setWidth(8, type: .absoluteValueType, for: .padding, edge: .minX)
        return block
    }
}
#endif
