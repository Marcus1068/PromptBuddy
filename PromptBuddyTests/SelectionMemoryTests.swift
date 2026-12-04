//
//  SelectionMemoryTests.swift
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
struct SelectionMemoryTests {
    private let container = PersistenceController.makeInMemoryContainer()
    private let defaults: UserDefaults
    private let library: LibraryModel

    init() {
        defaults = UserDefaults(suiteName: "SelectionMemoryTests-\(UUID().uuidString)") ?? .standard
        library = LibraryModel(modelContext: container.mainContext, defaults: defaults)
    }

    /// Inserts and saves prompts so they have permanent identifiers.
    private func makePrompts(_ titles: [String]) throws -> [Prompt] {
        let prompts = titles.map { Prompt(title: $0) }
        prompts.forEach(container.mainContext.insert)
        try container.mainContext.save()
        return prompts
    }

    @Test func restoresLastSelectionAfterRelaunch() throws {
        let prompts = try makePrompts(["A", "B", "C"])
        library.selectedPrompt = prompts[1]

        let relaunched = LibraryModel(modelContext: container.mainContext, defaults: defaults)
        relaunched.restoreSelection(from: prompts)
        #expect(relaunched.selectedPrompt == prompts[1])
    }

    @Test func comesBackAfterSwitchingSidebar() throws {
        let prompts = try makePrompts(["A", "B"])
        library.selectedPrompt = prompts[0]

        library.sidebarSelection = .favorites
        #expect(library.selectedPrompt == nil)
        library.restoreSelection(from: [])
        #expect(library.selectedPrompt == nil)

        library.sidebarSelection = .all
        library.restoreSelection(from: prompts)
        #expect(library.selectedPrompt == prompts[0])
    }

    @Test func keepsCurrentSelection() throws {
        let prompts = try makePrompts(["A", "B"])
        library.selectedPrompt = prompts[0]
        library.selectedPrompt = prompts[1]
        library.restoreSelection(from: prompts)
        #expect(library.selectedPrompt == prompts[1])
        #expect(library.rememberedPromptID == prompts[1].persistentModelID)
    }

    @Test func forgetsDeletedPrompt() throws {
        let prompts = try makePrompts(["A", "B"])
        library.selectedPrompt = prompts[0]
        library.delete(prompts[0])

        #expect(library.rememberedPromptID == nil)
        library.restoreSelection(from: [prompts[1]])
        #expect(library.selectedPrompt == nil)
    }
}
