//
//  PromptFile.swift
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

/// A prompt as stored in a `.md` or `.txt` file, independent of SwiftData.
nonisolated struct PromptFile: Equatable, Sendable {
    var title: String
    var content: String
    var format: PromptFormat
    var tags: [String] = []
    var isFavorite = false
    /// Whether the file had a front matter with metadata. Files without one may get a suggested title and tags.
    var hasFrontMatter = false
}
