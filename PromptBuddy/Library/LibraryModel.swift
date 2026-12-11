//
//  LibraryModel.swift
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

import Foundation
import OSLog
import SwiftData

/// The shared UI state and actions of the library window, menu bar and menu commands.
@MainActor
@Observable
final class LibraryModel {
    @ObservationIgnored let modelContext: ModelContext
    @ObservationIgnored let defaults: UserDefaults
    /// The saved searches in the sidebar.
    @ObservationIgnored let smartFolders: SmartFolderStore
    /// The prompt open in the editor and its state when it opened, for the version history.
    @ObservationIgnored var revisionSession: RevisionSession?
    @ObservationIgnored private let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "Library")

    // MARK: Navigation

    var sidebarSelection: SidebarItem? = .all {
        didSet {
            guard oldValue != sidebarSelection else { return }
            selectedPrompt = nil
            selectedStep = nil
        }
    }
    var selectedPrompt: Prompt? {
        didSet { rememberSelectedPrompt() }
    }
    var selectedStep: SequenceStep?

    // MARK: Search and sorting

    var searchText = ""
    var searchTokens: [PromptTag] = []
    var sortOrder: PromptSortOrder {
        didSet { defaults.set(sortOrder.rawValue, forKey: Keys.sortOrder) }
    }
    var sortAscending: Bool {
        didSet { defaults.set(sortAscending, forKey: Keys.sortAscending) }
    }

    // MARK: Presentation

    var showsInspector = false
    var isImporterPresented = false
    var exportRequest: ExportRequest?
    var backupRequest: BackupRequest?
    var isBackupRestorePresented = false
    var fillRequest: PlaceholderFillRequest?
    var runningSequence: PromptSequence?
    /// A prompt in the trash waiting for the confirmation to delete it for good.
    var promptPendingDeletion: Prompt?
    var isConfirmingEmptyTrash = false
    /// The prompt whose version history is shown.
    var historyPrompt: Prompt?
    /// The prompt the writing help suggests a better wording for.
    var improvementPrompt: Prompt?
    /// The smart folder being created or edited.
    var smartFolderDraft: SmartFolder?
    /// How many imported prompts still wait for a suggested title and tags, or `nil` when none do.
    var pendingMetadataSuggestions: Int?

    // MARK: Writing help

    /// The on-device language model for improving prompts and suggesting titles and tags. Tests put in a stand-in.
    @ObservationIgnored var assistant: any PromptAssisting = OnDevicePromptAssistant()
    var alertMessage: String?

    /// - Parameter cloudStore: Where smart folders sync through iCloud; `nil` keeps them on this device.
    init(modelContext: ModelContext, defaults: UserDefaults = .standard, cloudStore: NSUbiquitousKeyValueStore? = nil) {
        self.modelContext = modelContext
        self.defaults = defaults
        self.smartFolders = SmartFolderStore(defaults: defaults, cloudStore: cloudStore)
        self.sortOrder = defaults.string(forKey: Keys.sortOrder).flatMap(PromptSortOrder.init(rawValue:)) ?? .updated
        self.sortAscending = defaults.object(forKey: Keys.sortAscending) as? Bool ?? false
    }

    var tagStore: TagStore {
        TagStore(modelContext: modelContext)
    }

    /// The prompt shown in the editor column.
    var detailPrompt: Prompt? {
        let prompt: Prompt? = if case .sequence = sidebarSelection {
            selectedStep?.prompt
        } else {
            selectedPrompt
        }
        // A prompt deleted on another device has no context anymore.
        return prompt?.modelContext == nil ? nil : prompt
    }

    /// The prompts for the list column, filtered and sorted with the current settings.
    func visiblePrompts(from prompts: [Prompt]) -> [Prompt] {
        let filtered = PromptFilter.filter(
            prompts,
            scope: sidebarSelection,
            searchText: searchText,
            requiredTags: searchTokens,
            smartFolders: smartFolders.folders
        )
        return PromptFilter.sorted(filtered, by: sortOrder, ascending: sortAscending)
    }

    // MARK: - Prompts

    /// Creates a prompt in the current context: tagged in a tag view, added to the sequence in a sequence view.
    @discardableResult
    func createPrompt(title: String = "", content: String = "", format: PromptFormat = .markdown) -> Prompt {
        let prompt = Prompt(title: title, content: content, format: format)
        modelContext.insert(prompt)

        switch sidebarSelection {
        case .tag(let id):
            if let tag = tag(with: id) {
                tagStore.add(tag, to: prompt)
            }
        case .favorites:
            prompt.isFavorite = true
        case .sequence(let id):
            if let sequence = sequence(with: id) {
                selectedStep = append(prompt, to: sequence)
                return prompt
            }
        case .recentlyUsed, .trash, .smartFolder:
            sidebarSelection = .all
        case .all, .untagged, nil:
            break
        }

        searchText = ""
        searchTokens = []
        save()
        selectedPrompt = prompt
        return prompt
    }

    /// Creates a prompt from pasted text, with a suggested title and format.
    func createPrompt(fromPastedText text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let format = PromptTitleSuggester.format(for: trimmed)
        createPrompt(
            title: PromptTitleSuggester.title(for: trimmed, format: format) ?? "",
            content: trimmed,
            format: format
        )
    }

    /// Creates a prompt from the current clipboard text.
    func createPromptFromClipboard() {
        guard let text = Clipboard.string(), !text.isEmpty else {
            alertMessage = String(localized: "Die Zwischenablage enthält keinen Text.")
            return
        }
        createPrompt(fromPastedText: text)
    }

    func duplicate(_ prompt: Prompt) {
        let copy = Prompt(
            title: String(localized: "\(prompt.displayTitle) – Kopie"),
            content: prompt.content,
            format: prompt.format
        )
        copy.isFavorite = prompt.isFavorite
        modelContext.insert(copy)
        copy.tags = prompt.tags ?? []
        save()
        if case .sequence = sidebarSelection { return }
        selectedPrompt = copy
    }

    /// Deletes a prompt for good, with its version history. Prompts in the library go to the trash first,
    /// see `moveToTrash(_:)`.
    func delete(_ prompt: Prompt, saving: Bool = true) {
        forgetRememberedPrompt(prompt)
        if selectedPrompt == prompt { selectedPrompt = nil }
        if selectedStep?.prompt == prompt { selectedStep = nil }
        let affectedSequences = (prompt.sequenceSteps ?? []).compactMap(\.sequence)
        modelContext.delete(prompt)
        for sequence in affectedSequences {
            renumber(sequence)
        }
        if saving { save() }
    }

    func toggleFavorite(_ prompt: Prompt) {
        prompt.isFavorite.toggle()
        save()
    }

    // MARK: - Tags

    func addTag(named name: String, to prompt: Prompt) {
        guard let tag = tagStore.tag(named: name) else { return }
        tagStore.add(tag, to: prompt)
        prompt.touch()
        save()
    }

    func removeTag(_ tag: PromptTag, from prompt: Prompt) {
        tagStore.remove(tag, from: prompt)
        prompt.touch()
        save()
    }

    func rename(_ tag: PromptTag, to name: String) {
        let wasSelected = sidebarSelection == .tag(tag.persistentModelID)
        let oldName = tag.name
        let result = tagStore.rename(tag, to: name)
        save()
        smartFolders.renameTag(from: oldName, to: result.name)
        if wasSelected, result != tag {
            sidebarSelection = .tag(result.persistentModelID)
        }
    }

    func delete(_ tag: PromptTag) {
        if sidebarSelection == .tag(tag.persistentModelID) {
            sidebarSelection = .all
        }
        searchTokens.removeAll { $0 == tag }
        modelContext.delete(tag)
        save()
    }

    /// Merges tags that were created twice, for example on two devices at the same time.
    func mergeDuplicateTags() {
        if tagStore.mergeDuplicates() > 0 {
            save()
        }
    }

    // MARK: - Helpers

    func save() {
        guard modelContext.hasChanges else { return }
        do {
            try modelContext.save()
        } catch {
            logger.error("Saving failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func tag(with id: PersistentIdentifier) -> PromptTag? {
        var descriptor = FetchDescriptor<PromptTag>(predicate: #Predicate { $0.persistentModelID == id })
        descriptor.fetchLimit = 1
        return try? modelContext.fetch(descriptor).first
    }

    private enum Keys {
        static let sortOrder = "library.sortOrder"
        static let sortAscending = "library.sortAscending"
    }
}
