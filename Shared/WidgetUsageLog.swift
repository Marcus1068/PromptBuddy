//
//  WidgetUsageLog.swift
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

/// The copies made in widgets, waiting for the app to count them. Widgets can't write to the library, so each copy
/// becomes a small file in the App Group. One file per copy means a widget and the app never write the same file.
nonisolated struct WidgetUsageLog: Sendable {
    let directory: URL

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "WidgetUsage")

    /// The log in the App Group, or `nil` if the binary isn't signed with the App Group entitlement.
    static var shared: WidgetUsageLog? {
        AppGroup.containerURL.map { WidgetUsageLog(directory: $0.appending(path: "WidgetUsage")) }
    }

    /// Notes a copy of the prompt.
    func record(promptID: String, at date: Date = .now) {
        let event = WidgetUsageEvent(promptID: promptID, date: date)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(event)
            try data.write(to: directory.appending(path: "\(UUID().uuidString).json"), options: .atomic)
        } catch {
            Self.logger.error("Could not record widget copy: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// The copies not counted yet, with the file each one is stored in.
    func pendingEvents() -> [(file: URL, event: WidgetUsageEvent)] {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { $0.pathExtension == "json" }
            .compactMap { file in
                guard let data = try? Data(contentsOf: file),
                      let event = try? JSONDecoder().decode(WidgetUsageEvent.self, from: data) else { return nil }
                return (file, event)
            }
    }

    /// Deletes copies that have been counted.
    func remove(_ files: [URL]) {
        for file in files {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
