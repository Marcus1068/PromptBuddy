//
//  PlaceholderParserTests.swift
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

@testable import PromptBuddy
import Testing

@MainActor
struct PlaceholderParserTests {
    private func names(_ text: String) -> [String] {
        PlaceholderParser.placeholders(in: text, recognizesAngleBrackets: true)
    }

    // MARK: {{Name}}

    @Test func findsDistinctPlaceholdersInOrder() {
        let text = "Schreibe über {{Thema}} für {{ Zielgruppe }}. Nochmal {{Thema}}."
        #expect(names(text) == ["Thema", "Zielgruppe"])
    }

    @Test func ignoresEmptyAndMultilineBraces() {
        #expect(names("{{}} und {{\n}} und {single}").isEmpty)
    }

    @Test func fillsKnownValuesAndKeepsMissingOnes() {
        let text = "Hallo {{Name}}, willkommen bei {{ Firma }} in {{Stadt}}."
        let filled = PlaceholderParser.fill(text, with: ["Name": "Marcus", "Firma": "Acme", "Stadt": ""])
        #expect(filled == "Hallo Marcus, willkommen bei Acme in {{Stadt}}.")
    }

    @Test func supportsSpacesAndUmlautsInNames() {
        let text = "{{Länge des Textes}}"
        #expect(names(text) == ["Länge des Textes"])
        #expect(PlaceholderParser.fill(text, with: ["Länge des Textes": "kurz"]) == "kurz")
    }

    // MARK: <Name>

    @Test func findsAngleBracketPlaceholders() {
        let text = "My ISO is at <path>. Use <file name> and <Projekt-Ordner> or <build_dir2>."
        #expect(names(text) == ["path", "file name", "Projekt-Ordner", "build_dir2"])
        let filled = PlaceholderParser.fill(text, with: ["path": "/tmp/ubuntu.iso", "file name": "a.txt"])
        #expect(filled == "My ISO is at /tmp/ubuntu.iso. Use a.txt and <Projekt-Ordner> or <build_dir2>.")
    }

    @Test func fileNamesWithDotsArePlaceholders() {
        let text = "Unzip <datei.zip> into <Projekt.Ordner v2>."
        #expect(names(text) == ["datei.zip", "Projekt.Ordner v2"])
        let filled = PlaceholderParser.fill(text, with: ["datei.zip": "game.zip"])
        #expect(filled == "Unzip game.zip into <Projekt.Ordner v2>.")
    }

    @Test func numbersAndVersionsArePlaceholders() {
        let text = "Upgrade from <0.11.0> to <0.12.0> for <11> and <11>."
        #expect(names(text) == ["0.11.0", "0.12.0", "11"])
        let filled = PlaceholderParser.fill(text, with: ["11": "NBA Jam"])
        #expect(filled == "Upgrade from <0.11.0> to <0.12.0> for NBA Jam and NBA Jam.")
    }

    @Test func bothSyntaxesShareOneValue() {
        let text = "<path> und {{path}}"
        #expect(names(text) == ["path"])
        #expect(PlaceholderParser.fill(text, with: ["path": "/x"]) == "/x und /x")
    }

    @Test func angleBracketsCanBeTurnedOff() {
        let text = "<path> und {{Name}}"
        #expect(PlaceholderParser.placeholders(in: text, recognizesAngleBrackets: false) == ["Name"])
        #expect(PlaceholderParser.fill(text, with: ["path": "/x"], recognizesAngleBrackets: false) == text)
    }

    @Test func keepsXMLSectionsWithClosingTags() {
        let text = """
            <instructions>
            Summarize <document>.
            </instructions>
            <Context>Some text</context>
            """
        #expect(names(text) == ["document"])
    }

    @Test(arguments: [
        "Line<br>break and <hr> and <details> and <summary>",
        "Generics like Array<String> and Optional<Int>",
        "Tags with attributes <a href=\"x\"> and self-closing <img/> or <br />",
        "Links <https://example.com> and mail <me@example.com>",
        "Math a < b > c and arrows <- -> <=> and <3",
        "Spaced < spaced > and <trailing > and <-1>",
        "Dots at the end <etc.> or start <.hidden> and paths <C:\\Project\\Game>",
        "Inline code `<path>` stays literal",
        "```\nlet x = <path>\n```"
    ])
    func ignoresAngleBracketsThatAreNoPlaceholders(text: String) {
        #expect(names(text).isEmpty)
    }

    @Test func angleBracketsInsideBracesBelongToTheBraces() {
        #expect(names("{{<path>}}") == ["<path>"])
    }

    @Test func segmentsSplitTextAndPlaceholders() {
        let segments = PlaceholderParser.segments(of: "A <path> B {{x}}", recognizesAngleBrackets: true)
        #expect(segments == [
            .text("A "),
            .placeholder(name: "path", original: "<path>"),
            .text(" B "),
            .placeholder(name: "x", original: "{{x}}")
        ])
    }

    @Test func codeAfterAFenceIsOutsideTheCodeBlock() {
        #expect(names("```\n<a1>\n```\nNow <path>") == ["path"])
    }

    // MARK: Kinds

    @Test(arguments: [
        ("path", PlaceholderKind.path), ("ISO path", .path), ("Projekt-Ordner", .path), ("Dateipfad", .path),
        ("file_name", .path), ("URL", .url), ("website link", .url), ("Anzahl", .number), ("Seitenzahl", .number),
        ("number of items", .number), ("Name", .text), ("Version", .text)
    ])
    func guessesKindFromName(name: String, kind: PlaceholderKind) {
        #expect(PlaceholderKind(name: name) == kind)
    }

    @Test func validatesURLs() {
        #expect(PlaceholderKind.isValidURL(""))
        #expect(PlaceholderKind.isValidURL("https://example.com/a"))
        #expect(PlaceholderKind.isValidURL("mailto:me@example.com"))
        #expect(!PlaceholderKind.isValidURL("example.com"))
        #expect(!PlaceholderKind.isValidURL("https://"))
    }
}
