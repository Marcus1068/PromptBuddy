//
//  WidgetPromptItem.swift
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

/// A prompt as the widgets see it: everything needed to show and copy it without opening the library.
nonisolated struct WidgetPromptItem: Codable, Hashable, Identifiable, Sendable {
    /// The prompt's `uuid`, the identifier that is the same on every device.
    let id: String
    let title: String
    let content: String
    let hasPlaceholders: Bool
    let isFavorite: Bool
    let lastUsedAt: Date?
    var tags: [String] = []
}
