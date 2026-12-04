//
//  PrintLayoutOptions.swift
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

/// The choices that change how a printout looks.
nonisolated struct PrintLayoutOptions: Equatable, Sendable {
    /// Tags, format and date of change below the title.
    var includesDetails = true
    /// Placeholders printed bold on a light background, so they stand out on paper.
    var highlightsPlaceholders = true
    /// Every step of a sequence after the first starts on a new page.
    var startsStepsOnNewPage = false
    /// Whether `<Name>` counts as a placeholder, as set in the editor settings.
    var recognizesAngleBrackets = true
}
