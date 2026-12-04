//
//  SpotlightIndexer.swift
//  PromptBuddy
//

import AppIntents
import CoreSpotlight
import Foundation
import OSLog

/// Keeps the prompts in Spotlight in step with the library and removes deleted ones.
enum SpotlightIndexer {
    private static let indexedIdentifiersKey = "spotlight.indexedPromptIDs"
    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "Spotlight")

    /// The identifiers that were indexed before but are gone now.
    static func removedIdentifiers(previous: Set<UUID>, current: Set<UUID>) -> Set<UUID> {
        previous.subtracting(current)
    }

    /// Indexes all prompts, deletes the ones that no longer exist and refreshes the prompt names
    /// Siri accepts in the ready-made shortcuts.
    static func update(with entities: [PromptEntity], defaults: UserDefaults = .standard) async {
        let current = Set(entities.map(\.id))
        let stored = defaults.stringArray(forKey: indexedIdentifiersKey) ?? []
        let previous = Set(stored.compactMap(UUID.init(uuidString:)))
        let removed = removedIdentifiers(previous: previous, current: current)

        let index = CSSearchableIndex.default()
        do {
            if !removed.isEmpty {
                try await index.deleteAppEntities(identifiedBy: Array(removed), ofType: PromptEntity.self)
            }
            if !entities.isEmpty {
                try await index.indexAppEntities(entities)
            }
            defaults.set(current.map(\.uuidString), forKey: indexedIdentifiersKey)
            logger.debug("Indexed \(entities.count) prompts, removed \(removed.count).")
        } catch {
            logger.error("Spotlight indexing failed: \(error.localizedDescription, privacy: .public)")
        }

        PromptBuddyShortcuts.updateAppShortcutParameters()
    }
}
