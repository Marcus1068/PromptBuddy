//
//  PlaceholderOptionsTests.swift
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

/// Default values, choices and snippets in placeholders.
@MainActor
struct PlaceholderOptionsTests {
    private let container = PersistenceController.makeInMemoryContainer()

    @Test func parsesDefaultValuesAndChoices() {
        #expect(PlaceholderDefinition(braceContent: "Sprache = Swift") == .init(name: "Sprache", defaultValue: "Swift"))
        #expect(PlaceholderDefinition(braceContent: "Ton: förmlich | locker |förmlich")
                == .init(name: "Ton", options: ["förmlich", "locker"]))
        #expect(PlaceholderDefinition(braceContent: "Name=") == .init(name: "Name"))
        #expect(PlaceholderDefinition(braceContent: "Zeit: morgen") == .init(name: "Zeit: morgen"))
        #expect(PlaceholderDefinition(braceContent: "Formel: a=b|c") == .init(name: "Formel", options: ["a=b", "c"]))
        #expect(PlaceholderDefinition(braceContent: ">Rolle") == nil)
    }

    @Test func sameNameIsOnePlaceholderWithTheDeclaredDefault() {
        let text = "{{Sprache}} und {{Sprache=Swift}} und {{Ton:a|b}}"
        #expect(PlaceholderParser.placeholders(in: text) == ["Sprache", "Ton"])
        #expect(PlaceholderParser.definitions(in: text) == [
            .init(name: "Sprache", defaultValue: "Swift"),
            .init(name: "Ton", options: ["a", "b"])
        ])
    }

    @Test func fillUsesDefaultsWhenNothingIsEntered() {
        let text = "{{Sprache=Swift}}, {{Ton:knapp|lang}}, {{Offen}}"
        #expect(PlaceholderParser.fill(text, with: [:]) == "Swift, knapp, {{Offen}}")
        #expect(PlaceholderParser.fill(text, with: ["Sprache": "Go", "Ton": "lang"]) == "Go, lang, {{Offen}}")
    }

    @Test func formStartsWithDefaultsAndValidRememberedChoices() {
        let definitions: [PlaceholderDefinition] = [
            .init(name: "Sprache", defaultValue: "Swift"),
            .init(name: "Ton", options: ["knapp", "lang"]),
            .init(name: "Stil", options: ["a", "b"]),
            .init(name: "Projekt")
        ]
        let remembered = ["Sprache": "Go", "Ton": "lang", "Stil": "c", "Projekt": "Buddy"]
        #expect(PlaceholderDefinition.initialValues(for: definitions, remembered: remembered) == [
            "Sprache": "Swift", "Ton": "lang", "Stil": "a", "Projekt": "Buddy"
        ])
    }

    @Test func fillModelCountsDefaultsAsFilled() {
        let model = PlaceholderFillModel(text: "{{Sprache=Swift}} {{Ton:a|b}}")
        #expect(model.isComplete)
        #expect(model.filledText == "Swift a")
        model.values["Sprache"] = ""
        #expect(model.filledText == "Swift a")
    }

    @Test func expandsNestedSnippets() {
        let contents = ["rolle": "Du bist {{>Stil}} Experte.", "stil": "ein knapper"]
        let text = "{{> Rolle }} Prüfe {{Code}}. {{>Fehlt}}"
        let expanded = SnippetExpander.expand(text) { contents[$0] }
        #expect(expanded == "Du bist ein knapper Experte. Prüfe {{Code}}. {{>Fehlt}}")
    }

    @Test func snippetLoopsStayAsWritten() {
        let contents = ["a": "A({{>B}})", "b": "B({{>A}})"]
        #expect(SnippetExpander.expand("{{>A}}", ownTitle: "A") { contents[$0] } == "{{>A}}")
        #expect(SnippetExpander.expand("{{>A}}") { contents[$0] } == "A(B({{>A}}))")
    }

    @Test func promptExpandsSnippetsFromTheLibrary() throws {
        let context = container.mainContext
        let role = Prompt(title: "Rolle Experte", content: "Du bist {{Fach=Swift}}-Experte.")
        let review = Prompt(title: "Review", content: "{{>rolle experte}}\nPrüfe den Code.")
        context.insert(role)
        context.insert(review)
        try context.save()

        #expect(review.expandedContent == "Du bist {{Fach=Swift}}-Experte.\nPrüfe den Code.")
        #expect(review.placeholders == ["Fach"])
        #expect(review.placeholderDefinitions.first?.defaultValue == "Swift")
        #expect(role.expandedContent == role.content)
    }

    @Test func snippetsAreHighlighted() {
        let tokens = MarkdownTokenizer.placeholderTokens(in: "{{>Rolle}} {{Name}}")
        #expect(tokens.count == 2)
    }
}
