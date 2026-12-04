//
//  ChosenWidgetPrompt.swift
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

/// What became of the prompt chosen in a widget or control, according to the widget snapshot.
nonisolated enum ChosenWidgetPrompt: Hashable, Sendable {
    /// No prompt is chosen yet.
    case notChosen
    /// The prompt as it is in the snapshot now.
    case found(WidgetPromptItem)
    /// The snapshot no longer has the prompt, so it was deleted.
    case deleted
    /// The app hasn't written a snapshot on this device yet, so nothing is known about the prompt.
    case unknown

    /// Looks up the chosen prompt.
    /// - Parameters:
    ///   - id: The chosen prompt's `uuid`, `nil` while none is chosen.
    ///   - items: The snapshot's prompts, `nil` if there is no snapshot.
    static func lookUp(_ id: String?, in items: [WidgetPromptItem]?) -> Self {
        guard let id else { return .notChosen }
        guard let items else { return .unknown }
        if let item = items.first(where: { $0.id == id }) {
            return .found(item)
        }
        return .deleted
    }
}
