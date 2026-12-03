//
//  LibraryModel.swift
//  PromptBuddy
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
    var fillRequest: PlaceholderFillRequest?
    var runningSequence: PromptSequence?
    var promptPendingDeletion: Prompt?
    var alertMessage: String?

    init(modelContext: ModelContext, defaults: UserDefaults = .standard) {
        self.modelContext = modelContext
        self.defaults = defaults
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
            requiredTags: searchTokens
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
        case .recentlyUsed:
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
        createPrompt(
            title: PromptTitleSuggester.title(for: trimmed) ?? "",
            content: trimmed,
            format: PromptTitleSuggester.format(for: trimmed)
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

    func delete(_ prompt: Prompt) {
        forgetRememberedPrompt(prompt)
        if selectedPrompt == prompt { selectedPrompt = nil }
        if selectedStep?.prompt == prompt { selectedStep = nil }
        let affectedSequences = (prompt.sequenceSteps ?? []).compactMap(\.sequence)
        modelContext.delete(prompt)
        for sequence in affectedSequences {
            renumber(sequence)
        }
        save()
    }

    func toggleFavorite(_ prompt: Prompt) {
        prompt.isFavorite.toggle()
        save()
    }

    // MARK: - Copying

    /// Copies a prompt. Prompts with placeholders first ask for the values.
    func copy(_ prompt: Prompt) {
        if prompt.placeholders.isEmpty {
            Clipboard.copy(prompt.content)
            prompt.markUsed()
            save()
        } else {
            fillRequest = PlaceholderFillRequest(prompt: prompt)
        }
    }

    /// Copies a prompt with its placeholders replaced and remembers the values for next time.
    func copy(_ prompt: Prompt, filledWith values: [String: String]) {
        Clipboard.copy(PlaceholderParser.fill(prompt.content, with: values))
        rememberPlaceholderValues(values)
        prompt.markUsed()
        save()
    }

    /// The values last entered for these placeholder names.
    func rememberedPlaceholderValues(for names: [String]) -> [String: String] {
        let stored = defaults.dictionary(forKey: Keys.placeholderValues) as? [String: String] ?? [:]
        return stored.filter { names.contains($0.key) }
    }

    func rememberPlaceholderValues(_ values: [String: String]) {
        var stored = defaults.dictionary(forKey: Keys.placeholderValues) as? [String: String] ?? [:]
        stored.merge(values.filter { !$0.value.isEmpty }) { _, new in new }
        defaults.set(stored, forKey: Keys.placeholderValues)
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
        let result = tagStore.rename(tag, to: name)
        save()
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
        static let placeholderValues = "placeholders.lastValues"
    }
}
