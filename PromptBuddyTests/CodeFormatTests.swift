//
//  CodeFormatTests.swift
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

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct CodeFormatTests {
    private let container = PersistenceController.makeInMemoryContainer()

    @Test func formatsKnowTheirKind() {
        #expect(PromptFormat.codeFormats.allSatisfy { $0.isCode })
        #expect(PromptFormat.textFormats.allSatisfy { !$0.isCode })
        #expect(Set(PromptFormat.codeFormats + PromptFormat.textFormats) == Set(PromptFormat.allCases))
        #expect(PromptFormatKind(.python) == .code)
        #expect(PromptFormatKind.code.format(lastCodeFormat: .markdown) == .swift)
        #expect(PromptFormatKind.code.format(lastCodeFormat: .sql) == .sql)
    }

    @Test func readsFormatFromFileExtension() {
        #expect(PromptFormat(fileExtension: "SWIFT") == .swift)
        #expect(PromptFormat(fileExtension: "yml") == .yaml)
        #expect(PromptFormat(fileExtension: "tsx") == .typescript)
        #expect(PromptFormat(fileExtension: "md") == .markdown)
        #expect(PromptFormat(fileExtension: "unbekannt") == .plainText)
        for format in PromptFormat.allCases {
            #expect(PromptFormat(fileExtension: format.fileExtension) == format)
        }
    }

    @Test func exportsCodeWithoutFrontMatter() {
        let file = PromptFile(title: "Greeter", content: "struct Greeter {}\n", format: .swift, tags: ["Swift"])
        #expect(PromptFileCodec.encode(file) == "struct Greeter {}\n")
        #expect(PromptFileCodec.fileName(for: file) == "Greeter.swift")
    }

    @Test func importsYAMLThatStartsWithDocumentMarker() {
        let text = "---\ntitle: Kein Prompt-Titel\n---\nname: CI"
        let file = PromptFileCodec.decode(text, fileName: "ci.yml")
        #expect(file.title == "ci")
        #expect(file.format == .yaml)
        #expect(file.content == text)
    }

    @Test func importerOffersCodeExtensions() {
        #expect(PromptImporter.supportedExtensions.isSuperset(of: ["swift", "py", "json", "md", "txt"]))
        #expect(PromptImporter.skippedFolderNames.contains("node_modules"))
    }

    @Test func codeHasNoPlaceholdersOrSnippets() {
        let snippet = Prompt(title: "Gruß", content: "Hallo")
        let code = Prompt(title: "Template", content: "{{Name}} {{>Gruß}}", format: .html)
        container.mainContext.insert(snippet)
        container.mainContext.insert(code)
        #expect(code.placeholders.isEmpty)
        #expect(code.placeholderDefinitions.isEmpty)
        #expect(code.expandedContent == "{{Name}} {{>Gruß}}")

        code.format = .markdown
        #expect(code.placeholders == ["Name"])
        #expect(code.expandedContent == "{{Name}} Hallo")
    }

    @Test func sequenceCopiesCodeStepsLiterally() {
        let runner = SequenceRunner(steps: [
            .init(id: 0, title: "Code", content: "{{ name }}", isLiteral: true),
            .init(id: 1, title: "Prompt", content: "Erkläre {{Thema}}")
        ])
        #expect(runner.allPlaceholders.map(\.name) == ["Thema"])
        #expect(runner.currentPlaceholders.isEmpty)
        #expect(runner.currentSegments == [.text("{{ name }}")])
        #expect(runner.renderedCurrentStep == "{{ name }}")
    }

    @Test func wrapsContentInCodeBlock() {
        #expect(CodeBlockFormatter.codeBlock("let a = 1\n", format: .swift) == "```swift\nlet a = 1\n```")
        #expect(CodeBlockFormatter.codeBlock("x", format: .shell) == "```sh\nx\n```")
        let withFence = "Beispiel:\n```\ncode\n```"
        #expect(CodeBlockFormatter.codeBlock(withFence, format: .markdown) == "````markdown\n\(withFence)\n````")
    }

    @Test func countsLines() {
        #expect(CodeLines.count(in: "") == 1)
        #expect(CodeLines.count(in: "a\nb\n") == 3)
        let text = AttributedString("eins\nzwei\ndrei")
        #expect(CodeLines.lines(of: text).map { String($0.characters) } == ["eins", "zwei", "drei"])
        let index = text.characters.index(text.startIndex, offsetBy: 6)
        #expect(CodeLines.line(at: index, in: text) == 2)

        #expect(CodeLines.count(in: "a\r\nb\u{2028}c") == 3)
        let mixed = AttributedString("a\r\nb\rc")
        #expect(CodeLines.lines(of: mixed).map { String($0.characters) } == ["a", "b", "c"])
    }

    @Test func markdownTokenizerSkipsCode() {
        #expect(MarkdownTokenizer.tokens(in: "# {{Name}}", format: .python).isEmpty)
    }
}
