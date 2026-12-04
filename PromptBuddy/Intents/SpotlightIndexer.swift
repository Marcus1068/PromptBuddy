//
//  SpotlightIndexer.swift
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
