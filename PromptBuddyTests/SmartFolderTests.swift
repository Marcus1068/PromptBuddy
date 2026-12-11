//
//  SmartFolderTests.swift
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
struct SmartFolderTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let defaults = UserDefaults(suiteName: "SmartFolderTests-\(UUID().uuidString)") ?? .standard
    private let library: LibraryModel
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    init() {
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    private func prompt(_ title: String, content: String = "", format: PromptFormat = .markdown) -> Prompt {
        let prompt = library.createPrompt(title: title, content: content, format: format)
        prompt.createdAt = now.addingTimeInterval(-100 * 86_400)
        prompt.updatedAt = prompt.createdAt
        return prompt
    }

    private func daysAgo(_ days: Double) -> Date {
        now.addingTimeInterval(-days * 86_400)
    }

    // MARK: Conditions

    @Test func tagConditionIgnoresCaseAndAccents() {
        let tagged = prompt("Mit Tag")
        library.addTag(named: "Café", to: tagged)
        let other = prompt("Ohne")
        let condition = SmartFolderCondition(kind: .tag, text: "cafe")
        #expect(condition.matches(tagged, now: now))
        #expect(!condition.matches(other, now: now))
        #expect(!SmartFolderCondition(kind: .tag, text: " ").matches(tagged, now: now))
    }

    @Test func formatConditionMatchesAnyCodeOrOneFormat() {
        let swift = prompt("Swift", format: .swift)
        let text = prompt("Text", format: .plainText)
        let anyCode = SmartFolderCondition(kind: .format)
        let onlyText = SmartFolderCondition(kind: .format, format: PromptFormat.plainText.rawValue)
        #expect(anyCode.matches(swift, now: now))
        #expect(!anyCode.matches(text, now: now))
        #expect(onlyText.matches(text, now: now))
        #expect(!onlyText.matches(swift, now: now))
    }

    @Test func usageConditions() {
        let recent = prompt("Neu benutzt")
        recent.lastUsedAt = daysAgo(3)
        recent.useCount = 5
        let old = prompt("Alt benutzt")
        old.lastUsedAt = daysAgo(60)
        let never = prompt("Nie benutzt")

        let usedWithin = SmartFolderCondition(kind: .usedWithinDays, number: 30)
        #expect(usedWithin.matches(recent, now: now))
        #expect(!usedWithin.matches(old, now: now))
        #expect(!usedWithin.matches(never, now: now))

        let notUsed = SmartFolderCondition(kind: .notUsedWithinDays, number: 30)
        #expect(!notUsed.matches(recent, now: now))
        #expect(notUsed.matches(old, now: now))
        #expect(notUsed.matches(never, now: now))

        let often = SmartFolderCondition(kind: .usedAtLeast, number: 5)
        #expect(often.matches(recent, now: now))
        #expect(!often.matches(old, now: now))
    }

    @Test func dateAndTextConditions() {
        let fresh = prompt("Frisch", content: "Prüfe den Code")
        fresh.createdAt = daysAgo(2)
        fresh.updatedAt = daysAgo(1)
        let stale = prompt("Alt", content: "Schreibe einen Text")

        #expect(SmartFolderCondition(kind: .createdWithinDays, number: 7).matches(fresh, now: now))
        #expect(!SmartFolderCondition(kind: .createdWithinDays, number: 7).matches(stale, now: now))
        #expect(SmartFolderCondition(kind: .modifiedWithinDays, number: 7).matches(fresh, now: now))
        #expect(SmartFolderCondition(kind: .containsText, text: "prufe").matches(fresh, now: now))
        #expect(!SmartFolderCondition(kind: .containsText, text: "prufe").matches(stale, now: now))
    }

    // MARK: Folders

    @Test func folderCombinesConditionsWithAllOrAny() {
        let favoriteCode = prompt("Code", format: .python)
        favoriteCode.isFavorite = true
        let favoriteText = prompt("Text")
        favoriteText.isFavorite = true
        let conditions = [SmartFolderCondition(kind: .favorite), SmartFolderCondition(kind: .format)]

        let all = SmartFolder(name: "Alle", matchesAll: true, conditions: conditions)
        let any = SmartFolder(name: "Eine", matchesAll: false, conditions: conditions)
        #expect(all.matches(favoriteCode, now: now))
        #expect(!all.matches(favoriteText, now: now))
        #expect(any.matches(favoriteText, now: now))
    }

    @Test func trashedPromptsNeverMatch() {
        let trashed = prompt("Weg")
        trashed.deletedAt = now
        #expect(!SmartFolder(name: "Alles").matches(trashed, now: now))
    }

    @Test func listShowsThePromptsOfTheSelectedFolder() {
        let code = prompt("Code", format: .swift)
        let text = prompt("Text")
        let folder = SmartFolder(name: "Code", conditions: [SmartFolderCondition(kind: .format)])
        library.save(folder)

        #expect(library.sidebarSelection == .smartFolder(folder.id))
        #expect(library.visiblePrompts(from: [code, text]) == [code])
    }

    @Test func deletingTheSelectedFolderShowsAllPrompts() {
        let folder = SmartFolder(name: "Weg")
        library.save(folder)
        library.delete(folder)
        #expect(library.sidebarSelection == .all)
        #expect(library.smartFolders.folders.isEmpty)
    }

    @Test func renamingATagUpdatesTheFolders() throws {
        let tagged = prompt("Mit Tag")
        library.addTag(named: "Swift", to: tagged)
        library.save(SmartFolder(name: "Swift", conditions: [SmartFolderCondition(kind: .tag, text: "swift")]))
        let tag = try #require(library.tagStore.allTags().first)

        library.rename(tag, to: "SwiftUI")

        #expect(library.smartFolders.folders.first?.conditions.first?.text == "SwiftUI")
    }

    // MARK: Storage

    @Test func foldersSurviveARestart() {
        let folder = SmartFolder(name: "Gespeichert", symbolName: "star", conditions: [
            SmartFolderCondition(kind: .usedWithinDays, number: 14)
        ])
        library.smartFolders.save(folder)

        let reloaded = SmartFolderStore(defaults: defaults)
        #expect(reloaded.folders == [folder])
    }

    @Test func unreadableFoldersAreSkipped() throws {
        let readable = SmartFolder(name: "Lesbar")
        var json = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode([readable, readable])) as? [[String: Any]]
        )
        var future = json[1]
        future["conditions"] = [["id": UUID().uuidString, "kind": "kommtSpäter", "text": "", "number": 1,
                                 "format": "anyCode"]]
        json[1] = future
        defaults.set(try JSONSerialization.data(withJSONObject: json), forKey: SmartFolderStore.storageKey)

        #expect(SmartFolderStore(defaults: defaults).folders == [readable])
    }
}
