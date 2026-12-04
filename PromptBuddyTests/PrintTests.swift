//
//  PrintTests.swift
//  PromptBuddyTests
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
import Foundation
@testable import PromptBuddy
import Testing

@MainActor
struct PrintLayoutTests {
    private let options = PrintLayoutOptions()

    private func prompt(_ content: String, format: PromptFormat = .markdown, tags: [String] = []) -> PrintablePrompt {
        PrintablePrompt(title: "Titel", content: content, format: format, tagNames: tags, updatedAt: .now)
    }

    private func printout(_ content: String, format: PromptFormat = .markdown, options: PrintLayoutOptions? = nil)
        -> NSAttributedString {
        let document = PrintDocument.prompt(prompt(content, format: format))
        return PrintLayoutBuilder.attributedString(for: document, options: options ?? self.options)
    }

    private func font(of text: String, in printout: NSAttributedString) -> NSFont? {
        let range = (printout.string as NSString).range(of: text)
        guard range.location != NSNotFound else { return nil }
        return printout.attribute(.font, at: range.location, effectiveRange: nil) as? NSFont
    }

    private func traits(of text: String, in printout: NSAttributedString) -> NSFontDescriptor.SymbolicTraits {
        font(of: text, in: printout)?.fontDescriptor.symbolicTraits ?? []
    }

    @Test func markdownIsPrintedWithoutItsSyntax() {
        let text = printout("# Ziel\nEin **fetter** und _kursiver_ Satz mit `code`.").string
        #expect(text.contains("Ziel\n"))
        #expect(text.contains("Ein fetter und kursiver Satz mit code."))
        #expect(!text.contains("#"))
        #expect(!text.contains("**"))
        #expect(!text.contains("`"))
    }

    @Test func formattingIsApplied() {
        let result = printout("# Ziel\nEin **fetter** und _kursiver_ Satz mit `code`.")
        #expect(traits(of: "Ziel", in: result).contains(.bold))
        #expect(traits(of: "fetter", in: result).contains(.bold))
        #expect(traits(of: "kursiver", in: result).contains(.italic))
        #expect(traits(of: "code", in: result).contains(.monoSpace))
        #expect(!traits(of: "Satz", in: result).contains(.bold))
    }

    @Test func listsGetBulletsAndKeepTheirNumbers() {
        let text = printout("- Erstens\n* Zweitens\n3. Drittens").string
        #expect(text.contains("•\tErstens"))
        #expect(text.contains("•\tZweitens"))
        #expect(text.contains("3.\tDrittens"))
    }

    @Test func codeBlocksLeaveOutTheirFences() {
        let result = printout("```swift\nlet **x** = 1\n```\nDanach")
        #expect(!result.string.contains("```"))
        #expect(result.string.contains("let **x** = 1"))
        #expect(traits(of: "let", in: result).contains(.monoSpace))
    }

    @Test func linksPrintTheirAddress() {
        #expect(printout("Siehe [Apple](https://apple.com).").string.contains("Siehe Apple (https://apple.com)."))
    }

    @Test func quotesLeaveOutTheirMarker() {
        let text = printout("> Ein Zitat").string
        #expect(text.contains("Ein Zitat"))
        #expect(!text.contains(">"))
    }

    @Test func plainTextIsPrintedAsWritten() {
        #expect(printout("# Kein **Markdown**", format: .plainText).string.contains("# Kein **Markdown**"))
    }

    @Test func placeholdersAreHighlightedOnlyWhenWanted() {
        let content = "Hallo {{Name}} und <Ort>"
        let highlighted = printout(content)
        #expect(traits(of: "{{Name}}", in: highlighted).contains(.bold))
        #expect(traits(of: "<Ort>", in: highlighted).contains(.bold))

        var plain = options
        plain.highlightsPlaceholders = false
        #expect(!traits(of: "{{Name}}", in: printout(content, options: plain)).contains(.bold))
    }

    @Test func detailsCanBeLeftOut() {
        let document = PrintDocument.prompt(prompt("Text", tags: ["Arbeit", "Blog"]))
        #expect(PrintLayoutBuilder.attributedString(for: document, options: options).string.contains("Arbeit, Blog"))

        var withoutDetails = options
        withoutDetails.includesDetails = false
        #expect(!PrintLayoutBuilder.attributedString(for: document, options: withoutDetails).string.contains("Arbeit"))
    }

    @Test func sequencesPrintEveryStepInOrder() throws {
        let document = PrintDocument.sequence(name: "Blogartikel", notes: "Von der Idee zum Text", steps: [
            PrintableStep(number: 1, note: "Zuerst", prompt: prompt("Gliederung")),
            PrintableStep(number: 2, note: "", prompt: nil),
            PrintableStep(number: 3, note: "", prompt: prompt("Fazit"))
        ])
        let text = PrintLayoutBuilder.attributedString(for: document, options: options).string
        let outline = try #require(text.range(of: "Gliederung"))
        let conclusion = try #require(text.range(of: "Fazit"))
        #expect(text.hasPrefix("Blogartikel\n"))
        #expect(text.contains("Von der Idee zum Text"))
        #expect(text.contains("Zuerst"))
        #expect(text.contains("3 – Titel"))
        #expect(outline.lowerBound < conclusion.lowerBound)
        #expect(document.title == "Blogartikel")
        #expect(document.hasSteps)
    }

    @Test func stepsStartOnANewPageOnlyWhenWanted() {
        let document = PrintDocument.sequence(name: "Ablauf", notes: "", steps: [
            PrintableStep(number: 1, note: "", prompt: prompt("A")),
            PrintableStep(number: 2, note: "", prompt: prompt("B"))
        ])
        func breaks(_ options: PrintLayoutOptions) -> Int {
            let result = PrintLayoutBuilder.attributedString(for: document, options: options)
            var count = 0
            let range = NSRange(location: 0, length: result.length)
            result.enumerateAttribute(.printPageBreakBefore, in: range) { value, _, _ in
                if value as? Bool == true { count += 1 }
            }
            return count
        }
        #expect(breaks(options) == 0)
        var newPages = options
        newPages.startsStepsOnNewPage = true
        #expect(breaks(newPages) == 1)
    }

    @Test func optionsAreStored() {
        let defaults = UserDefaults(suiteName: "PrintTests-\(UUID().uuidString)") ?? .standard
        var changes = 0
        let options = PrintOptions(defaults: defaults)
        options.onChange = { changes += 1 }
        #expect(options.includesDetails)
        #expect(!options.startsStepsOnNewPage)

        options.includesDetails = false
        options.startsStepsOnNewPage = true
        #expect(changes == 2)

        let reloaded = PrintOptions(defaults: defaults)
        #expect(!reloaded.includesDetails)
        #expect(reloaded.layoutOptions.startsStepsOnNewPage)
    }
}

struct PrintPaginatorTests {
    private func lines(_ count: Int, height: CGFloat = 10) -> [PrintLineFragment] {
        (0..<count).map { PrintLineFragment(minY: CGFloat($0) * height, maxY: CGFloat($0 + 1) * height) }
    }

    @Test func shortTextFitsOnOnePage() {
        let pages = PrintPaginator.pages(for: lines(3), pageHeight: 100, width: 200)
        #expect(pages == [CGRect(x: 0, y: 0, width: 200, height: 30)])
    }

    @Test func pagesEndBeforeTheFirstLineThatDoesntFit() {
        // 25 lines of 10 points on pages of 95 points: 9 lines per page.
        let pages = PrintPaginator.pages(for: lines(25), pageHeight: 95, width: 200)
        #expect(pages.map(\.minY) == [0, 90, 180])
        #expect(pages.map(\.height) == [90, 90, 70])
    }

    @Test func aLineCanStartANewPage() {
        var fragments = lines(5)
        fragments[3].startsNewPage = true
        let pages = PrintPaginator.pages(for: fragments, pageHeight: 100, width: 200)
        #expect(pages.map(\.minY) == [0, 30])
    }

    @Test func aBreakOnTheFirstLineAddsNoEmptyPage() {
        var fragments = lines(2)
        fragments[0].startsNewPage = true
        #expect(PrintPaginator.pages(for: fragments, pageHeight: 100, width: 200).count == 1)
    }

    @Test func aLineTallerThanAPageIsCut() {
        let fragments = [PrintLineFragment(minY: 0, maxY: 250)]
        let pages = PrintPaginator.pages(for: fragments, pageHeight: 100, width: 200)
        #expect(pages.map(\.height) == [100, 100, 50])
    }

    @Test func emptyTextHasOnePage() {
        #expect(PrintPaginator.pages(for: [], pageHeight: 100, width: 200).count == 1)
    }
}
#endif
