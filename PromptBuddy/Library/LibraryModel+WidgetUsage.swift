//
//  LibraryModel+WidgetUsage.swift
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

/// Counting the copies made in widgets, which can't change the library themselves.
extension LibraryModel {
    /// Counts the copies the widgets noted since the app was last active, then deletes the notes.
    /// Notes for prompts that no longer exist are dropped.
    func applyWidgetUsage(from log: WidgetUsageLog? = .shared) {
        guard let log else { return }
        let pending = log.pendingEvents()
        guard !pending.isEmpty else { return }

        for (_, event) in pending {
            guard let id = UUID(uuidString: event.promptID), let prompt = prompt(withUUID: id) else { continue }
            prompt.useCount += 1
            prompt.lastUsedAt = max(prompt.lastUsedAt ?? .distantPast, event.date)
        }
        save()
        log.remove(pending.map(\.file))
    }
}
