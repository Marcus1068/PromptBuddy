//
//  WidgetSnapshot.swift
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

/// The prompts the widgets show. The app writes it to the App Group whenever its prompts change,
/// and the widgets only ever read it, so they never touch the SwiftData store or iCloud.
nonisolated struct WidgetSnapshot: Codable, Hashable, Sendable {
    var items: [WidgetPromptItem]

    private static let fileName = "WidgetSnapshot.json"
    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "WidgetSnapshot")

    private static var fileURL: URL? {
        AppGroup.containerURL?.appending(path: fileName)
    }

    /// The last snapshot the app wrote, or `nil` if there is none yet.
    static func load() -> WidgetSnapshot? {
        guard let fileURL, let data = try? Data(contentsOf: fileURL) else { return nil }
        do {
            return try JSONDecoder().decode(WidgetSnapshot.self, from: data)
        } catch {
            logger.error("Could not read widget snapshot: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    /// Saves the snapshot for the widgets.
    func save() throws {
        guard let fileURL = Self.fileURL else {
            Self.logger.warning("No App Group container, widget snapshot not saved.")
            return
        }
        let data = try JSONEncoder().encode(self)
        try data.write(to: fileURL, options: .atomic)
    }
}
