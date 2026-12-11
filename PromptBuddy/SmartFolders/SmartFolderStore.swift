//
//  SmartFolderStore.swift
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
import Observation
import OSLog

/// Keeps the smart folders: on this device in the user defaults and, when given a key-value store, in iCloud, so
/// they appear on every device. The last change wins.
@MainActor
@Observable
final class SmartFolderStore {
    static let storageKey = "smartFolders"

    private(set) var folders: [SmartFolder] = []
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let cloudStore: NSUbiquitousKeyValueStore?
    @ObservationIgnored private var observer: (any NSObjectProtocol)?
    @ObservationIgnored private let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "SmartFolders")

    /// - Parameter cloudStore: `nil` keeps the folders on this device only, as in tests and previews.
    init(defaults: UserDefaults = .standard, cloudStore: NSUbiquitousKeyValueStore? = nil) {
        self.defaults = defaults
        self.cloudStore = cloudStore
        folders = Self.decode(defaults.data(forKey: Self.storageKey))

        guard let cloudStore else { return }
        observer = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: cloudStore,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.loadFromCloud()
            }
        }
        cloudStore.synchronize()
        loadFromCloud()
    }

    func folder(with id: SmartFolder.ID) -> SmartFolder? {
        folders.first { $0.id == id }
    }

    /// Adds a new folder or replaces the one with the same id.
    func save(_ folder: SmartFolder) {
        if let index = folders.firstIndex(where: { $0.id == folder.id }) {
            folders[index] = folder
        } else {
            folders.append(folder)
        }
        persist()
    }

    func delete(_ id: SmartFolder.ID) {
        folders.removeAll { $0.id == id }
        persist()
    }

    /// Follows a renamed or merged tag in every folder that asks for it.
    func renameTag(from oldName: String, to newName: String) {
        var changed = false
        for index in folders.indices where folders[index].renameTag(from: oldName, to: newName) {
            changed = true
        }
        if changed { persist() }
    }

    /// The folders sorted by name, as the sidebar lists them.
    var sortedFolders: [SmartFolder] {
        folders.sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }
    }

    // MARK: - Storage

    private func persist() {
        do {
            let data = try JSONEncoder().encode(folders)
            defaults.set(data, forKey: Self.storageKey)
            cloudStore?.set(data, forKey: Self.storageKey)
        } catch {
            logger.error("Saving the smart folders failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Takes over the folders from iCloud, if it has any.
    private func loadFromCloud() {
        guard let data = cloudStore?.data(forKey: Self.storageKey) else { return }
        folders = Self.decode(data)
        defaults.set(data, forKey: Self.storageKey)
    }

    /// Reads the folders and skips any this version can't read, such as one with a condition from a newer version.
    private static func decode(_ data: Data?) -> [SmartFolder] {
        guard let data,
              let items = try? JSONDecoder().decode([LossyFolder].self, from: data) else { return [] }
        return items.compactMap(\.folder)
    }

    private struct LossyFolder: Decodable {
        let folder: SmartFolder?

        init(from decoder: any Decoder) throws {
            folder = try? SmartFolder(from: decoder)
        }
    }
}
