//
//  CopyConfirmation.swift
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

/// Remembers which prompt a widget copied last, so the widget can briefly show a checkmark.
nonisolated enum CopyConfirmation {
    /// How long the checkmark stays.
    static let duration: Duration = .seconds(2)

    private static let idKey = "widget.lastCopiedPromptID"
    private static let dateKey = "widget.lastCopiedDate"

    static func record(_ promptID: String, at date: Date = .now) {
        AppGroup.defaults?.set(promptID, forKey: idKey)
        AppGroup.defaults?.set(date, forKey: dateKey)
    }

    /// The prompt copied within the last ``duration``, with the time it was copied.
    static func recent(now: Date = .now) -> (promptID: String, date: Date)? {
        guard let defaults = AppGroup.defaults,
              let id = defaults.string(forKey: idKey),
              let date = defaults.object(forKey: dateKey) as? Date,
              now.timeIntervalSince(date) < TimeInterval(duration.components.seconds) else { return nil }
        return (id, date)
    }
}
