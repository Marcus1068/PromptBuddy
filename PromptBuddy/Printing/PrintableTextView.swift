//
//  PrintableTextView.swift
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

/// The text view that is printed. It splits the printout into pages without cutting lines, starts steps on a new
/// page if asked to, and prints the title and page number at the bottom of each page.
@MainActor
final class PrintableTextView: NSTextView {
    private let document: PrintDocument
    private var pageRects: [NSRect] = []

    init(document: PrintDocument, options: PrintLayoutOptions) {
        self.document = document
        let storage = NSTextStorage()
        let layoutManager = NSLayoutManager()
        storage.addLayoutManager(layoutManager)
        let container = NSTextContainer(size: NSSize(width: 450, height: CGFloat.greatestFiniteMagnitude))
        container.widthTracksTextView = true
        container.lineFragmentPadding = 0
        layoutManager.addTextContainer(container)
        // TextKit 1, because code boxes and quotes are text blocks, which TextKit 2 doesn't draw.
        super.init(frame: NSRect(x: 0, y: 0, width: 450, height: 100), textContainer: container)

        isEditable = false
        isSelectable = false
        drawsBackground = false
        isVerticallyResizable = true
        isHorizontallyResizable = false
        textContainerInset = .zero
        // Paper is white, so dynamic colors must not turn light in Dark Mode.
        appearance = NSAppearance(named: .aqua)
        update(options: options)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// Lays the printout out again with other options, for example while the user changes them in the Print panel.
    func update(options: PrintLayoutOptions) {
        textStorage?.setAttributedString(PrintLayoutBuilder.attributedString(for: document, options: options))
    }

    // MARK: - Pagination

    override func knowsPageRange(_ range: NSRangePointer) -> Bool {
        let info = NSPrintOperation.current?.printInfo ?? .shared
        let scale = info.scalingFactor > 0 ? info.scalingFactor : 1
        let width = (info.paperSize.width - info.leftMargin - info.rightMargin) / scale
        let height = (info.paperSize.height - info.topMargin - info.bottomMargin) / scale

        let lines = layOut(width: width)
        pageRects = PrintPaginator.pages(for: lines, pageHeight: height, width: width)
        let bottom = pageRects.last?.maxY ?? 1
        setFrameSize(NSSize(width: width, height: max(bottom, frame.height)))
        range.pointee = NSRange(location: 1, length: pageRects.count)
        return true
    }

    override func rectForPage(_ page: Int) -> NSRect {
        pageRects.indices.contains(page - 1) ? pageRects[page - 1] : .zero
    }

    /// Lays the text out at `width` and returns its lines, from top to bottom.
    private func layOut(width: CGFloat) -> [PrintLineFragment] {
        setFrameSize(NSSize(width: width, height: frame.height))
        guard let layoutManager, let textContainer, let textStorage else { return [] }
        textContainer.containerSize = NSSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        layoutManager.ensureLayout(for: textContainer)
        let used = layoutManager.usedRect(for: textContainer)
        setFrameSize(NSSize(width: width, height: max(used.maxY, 1)))

        let string = textStorage.string as NSString
        var lines: [PrintLineFragment] = []
        let glyphs = layoutManager.glyphRange(for: textContainer)
        layoutManager.enumerateLineFragments(forGlyphRange: glyphs) { rect, _, _, glyphRange, _ in
            let index = layoutManager.characterIndexForGlyph(at: glyphRange.location)
            let startsParagraph = index == 0 || string.character(at: index - 1) == 0x0A
            let breaksPage = startsParagraph && index < textStorage.length
                && textStorage.attribute(.printPageBreakBefore, at: index, effectiveRange: nil) as? Bool == true
            lines.append(PrintLineFragment(minY: rect.minY, maxY: rect.maxY, startsNewPage: breaksPage))
        }
        return lines
    }

    // MARK: - Header and footer

    /// No header: the title is already at the top of the first page.
    override var pageHeader: NSAttributedString {
        NSAttributedString()
    }

    /// For example "Blog post – Page 2 of 5". Printed when headers and footers are on in the Print panel.
    override var pageFooter: NSAttributedString {
        let page = NSPrintOperation.current?.currentPage ?? 1
        let total = pageRects.count
        let title = document.title
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        return NSAttributedString(
            string: String(localized: "\(title) – Seite \(page) von \(total)"),
            attributes: [
                .font: PrintStyle.detailFont,
                .foregroundColor: PrintStyle.secondaryColor,
                .paragraphStyle: style
            ]
        )
    }
}
#endif
