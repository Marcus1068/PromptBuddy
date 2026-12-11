//
//  PromptAssistantTests.swift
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

/// A stand-in for the on-device model with fixed answers.
private struct StubAssistant: PromptAssisting {
    var isAvailable = true
    var improvement = PromptImprovement(text: "Verbessert", changes: ["Klarer formuliert"])
    var metadata = PromptMetadataSuggestion(rawTitle: "Vorschlag", rawTags: ["Swift"], existingTags: [])
    var error: PromptAssistantError?

    func improve(_ text: String, format: PromptFormat) async throws -> PromptImprovement {
        if let error { throw error }
        return improvement
    }

    func suggestMetadata(for text: String, existingTags: [String]) async throws -> PromptMetadataSuggestion {
        if let error { throw error }
        return metadata
    }
}

@MainActor
struct PromptAssistantTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let defaults = UserDefaults(suiteName: "PromptAssistantTests-\(UUID().uuidString)") ?? .standard
    private let library: LibraryModel

    init() {
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    // MARK: Suggestions

    @Test func metadataSuggestionUsesExistingTagSpellingAndDropsDuplicates() {
        let suggestion = PromptMetadataSuggestion(
            rawTitle: "  „Code prüfen“ ",
            rawTags: ["#swift", "Swift", "Code Review", "Testen", "Extra"],
            existingTags: ["Swift", "code review"]
        )
        #expect(suggestion.title == "Code prüfen")
        #expect(suggestion.tags == ["Swift", "code review", "Testen"])
    }

    @Test func metadataSuggestionShortensLongTitles() {
        let suggestion = PromptMetadataSuggestion(
            rawTitle: String(repeating: "Wort ", count: 40),
            rawTags: [],
            existingTags: []
        )
        #expect(suggestion.title.count == PromptTitleSuggester.maximumLength)
        #expect(suggestion.title.hasSuffix("…"))
    }

    // MARK: Lost placeholders

    @Test func reportsPlaceholdersAndSnippetsTheRewriteLost() {
        let original = "Schreibe an {{Name}} im Ton {{Ton:locker|förmlich}}. {{>Signatur}}"
        let rewritten = "Schreibe eine Nachricht an {{Name}}."
        #expect(PromptReferenceCheck.missingReferences(in: rewritten, comparedTo: original)
            == ["{{Ton:locker|förmlich}}", "{{>Signatur}}"])
    }

    @Test func keptPlaceholdersAreNotReported() {
        let original = "Fasse {{Text}} zusammen. {{>Rolle Experte}}"
        let rewritten = "{{>rolle experte}}\nFasse den folgenden Text knapp zusammen:\n{{Text}}"
        #expect(PromptReferenceCheck.missingReferences(in: rewritten, comparedTo: original).isEmpty)
    }

    // MARK: Improving

    @Test func improvementModelShowsTheSuggestionAndItsDiff() async {
        let model = PromptImprovementModel(original: "Alt", format: .markdown, assistant: StubAssistant())
        await model.generate()
        #expect(model.improvement?.text == "Verbessert")
        #expect(model.hasChanges)
        #expect(model.diffLines.contains { $0.kind == .removed })
        #expect(model.diffLines.contains { $0.kind == .added })
    }

    @Test func improvementModelShowsTheError() async {
        let model = PromptImprovementModel(
            original: "Alt",
            format: .markdown,
            assistant: StubAssistant(error: .tooLong)
        )
        await model.generate()
        #expect(model.state == .failed(PromptAssistantError.tooLong.localizedDescription))
        #expect(!model.hasChanges)
    }

    @Test func applyingAnImprovementKeepsTheOriginalAsVersion() {
        let prompt = library.createPrompt(title: "Prompt", content: "Original")
        library.applyImprovement("Besser", to: prompt)
        #expect(prompt.content == "Besser")
        #expect(prompt.sortedRevisions.first?.snapshot.content == "Original")
    }

    // MARK: Import

    @Test func importedPromptsGetSuggestionsWhenTurnedOn() async {
        defaults.set(true, forKey: AssistantSettings.suggestsMetadataOnImportKey)
        library.assistant = StubAssistant()
        let prompt = library.createPrompt(title: "datei", content: "Inhalt")

        await library.suggestMetadataForImported([prompt])?.value

        #expect(prompt.title == "Vorschlag")
        #expect(prompt.sortedTags.map(\.name) == ["Swift"])
        #expect(library.pendingMetadataSuggestions == nil)
    }

    @Test func importedPromptsKeepTheirTitleWhenTurnedOff() {
        library.assistant = StubAssistant()
        let prompt = library.createPrompt(title: "datei", content: "Inhalt")
        #expect(library.suggestMetadataForImported([prompt]) == nil)
        #expect(prompt.title == "datei")
    }

    @Test func noSuggestionsWithoutTheModel() {
        defaults.set(true, forKey: AssistantSettings.suggestsMetadataOnImportKey)
        library.assistant = StubAssistant(isAvailable: false)
        let prompt = library.createPrompt(title: "datei", content: "Inhalt")
        #expect(library.suggestMetadataForImported([prompt]) == nil)
    }
}
