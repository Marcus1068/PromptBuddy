//
//  ScreenshotScene.swift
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

/// What the app shows when it is launched for an App Store screenshot.
nonisolated enum ScreenshotScene: String, CaseIterable, Sendable {
    /// The library with a prompt in the editor and the info column.
    case library
    /// The fill-in dialog of a prompt with placeholders.
    case fill
    /// A sequence running step by step.
    case sequence
    /// The version history of a prompt.
    case history
    /// A search with highlighted matches.
    case search
}
