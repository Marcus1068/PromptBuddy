//
//  SamplePromptTests.swift
//  PromptBuddyTests
//

import Foundation
@testable import PromptBuddy
import SwiftData
import Testing

@MainActor
struct SamplePromptTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let library: LibraryModel

    init() {
        let defaults = UserDefaults(suiteName: "SamplePromptTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func prompts() throws -> [Prompt] {
        try container.mainContext.fetch(FetchDescriptor<Prompt>())
    }

    @Test func samplesHaveDistinctIdentifiersAndShowTheFeatures() {
        let samples = SamplePrompt.all
        #expect(samples.count == 5)
        #expect(SamplePrompt.identifiers.count == 5)
        #expect(samples.contains { PlaceholderParser.placeholders(in: $0.content).isEmpty })
        #expect(samples.contains { PlaceholderParser.placeholders(in: $0.content).count >= 2 })
        #expect(samples.contains { $0.isFavorite })
        #expect(samples.contains { $0.format == .plainText })
    }

    @Test func emptyLibraryGetsTheSamplesWithTags() throws {
        library.installSamplePromptsIfNeeded()

        let installed = try prompts()
        #expect(installed.count == 5)
        #expect(Set(installed.compactMap(\.uuid)) == SamplePrompt.identifiers)
        #expect(installed.allSatisfy { !($0.tags ?? []).isEmpty })
        #expect(installed.filter(\.isFavorite).count == SamplePrompt.all.filter(\.isFavorite).count)
    }

    @Test func existingLibraryGetsNoSamples() throws {
        container.mainContext.insert(Prompt(title: "Eigener Prompt", content: "Text"))

        library.installSamplePromptsIfNeeded()

        #expect(try prompts().count == 1)
    }

    @Test func deletedSamplesDontComeBack() throws {
        library.installSamplePromptsIfNeeded()
        for prompt in try prompts() {
            library.delete(prompt)
        }

        library.installSamplePromptsIfNeeded()

        #expect(try prompts().isEmpty)
    }

    @Test func copiesFromTwoDevicesKeepTheEditedOne() throws {
        library.installSamplePrompts()
        library.installSamplePrompts()
        let sampleID = try #require(SamplePrompt.all.first?.id)
        let edited = try #require(try prompts().first { $0.uuid == sampleID })
        edited.content = "Mein geänderter Text"
        edited.updatedAt = .now.addingTimeInterval(60)

        library.removeDuplicateSamplePrompts()

        let remaining = try prompts()
        #expect(remaining.count == 5)
        #expect(remaining.first { $0.uuid == sampleID }?.content == "Mein geänderter Text")
    }
}
