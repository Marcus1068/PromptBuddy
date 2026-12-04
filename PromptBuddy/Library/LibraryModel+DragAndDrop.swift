//
//  LibraryModel+DragAndDrop.swift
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

/// Dropping prompts on sidebar entries.
extension LibraryModel {
    /// Applies dropped prompts to a sidebar entry.
    /// - Returns: Whether any of the prompts was found, which tells the system the drop succeeded.
    @discardableResult
    func drop(_ items: [PromptDragItem], on target: PromptDropTarget) -> Bool {
        let prompts = items.compactMap { prompt(withUUID: $0.promptID) }
        guard !prompts.isEmpty else { return false }

        switch target {
        case .favorites:
            for prompt in prompts {
                prompt.isFavorite = true
            }
        case .sequence(let sequence):
            for prompt in prompts {
                append(prompt, to: sequence)
            }
        case .tag(let tag):
            for prompt in prompts where !(prompt.tags ?? []).contains(tag) {
                tagStore.add(tag, to: prompt)
                prompt.touch()
            }
        }
        save()
        return true
    }
}
