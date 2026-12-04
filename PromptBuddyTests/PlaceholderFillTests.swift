//
//  PlaceholderFillTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct PlaceholderFillTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "PlaceholderFillTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    @Test func modelTracksProgressAndFillsText() {
        let model = PlaceholderFillModel(text: "ISO at <path>, open {{URL}}", recognizesAngleBrackets: true)
        #expect(model.names == ["path", "URL"])
        #expect(model.filledCount == 0)

        model.values["path"] = "  /tmp/a.iso "
        model.values["URL"] = "example.com"
        #expect(model.filledCount == 2)
        #expect(model.isComplete)
        #expect(model.namesWithInvalidURL == ["URL"])
        #expect(model.filledText == "ISO at /tmp/a.iso, open example.com")
    }

    @Test func rememberedValuesBuildAHistory() {
        library.rememberPlaceholderValues(["path": "/a"])
        library.rememberPlaceholderValues(["path": "/b"])
        library.rememberPlaceholderValues(["path": "/a", "Name": " "])

        #expect(library.placeholderHistory(for: "path") == ["/a", "/b"])
        #expect(library.placeholderHistory(for: "Name").isEmpty)
        #expect(library.rememberedPlaceholderValues(for: ["path", "Name"]) == ["path": "/a"])
    }

    @Test func historyIsLimited() {
        for index in 0..<20 {
            library.rememberPlaceholderValues(["x": "\(index)"])
        }
        #expect(library.placeholderHistory(for: "x").count == LibraryModel.placeholderHistoryLimit)
        #expect(library.placeholderHistory(for: "x").first == "19")
    }

    @Test func recordingAUseWithoutRememberingKeepsNoValues() {
        let prompt = Prompt(title: "T", content: "<path>")
        container.mainContext.insert(prompt)
        library.recordUse(of: prompt, values: ["path": "/secret"], remember: false)
        #expect(prompt.useCount == 1)
        #expect(library.placeholderHistory(for: "path").isEmpty)
    }

    @Test func sharingAPromptAsksForValues() {
        let prompt = Prompt(title: "T", content: "<path>")
        container.mainContext.insert(prompt)
        library.share(prompt)
        #expect(library.fillRequest?.action == .share)
    }
}
