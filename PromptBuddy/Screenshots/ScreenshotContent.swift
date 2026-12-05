//
//  ScreenshotContent.swift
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

#if DEBUG
import Foundation

/// The demo library for App Store screenshots in one language.
struct ScreenshotContent {
    var prompts: [ScreenshotPrompt]
    var tagColors: [String: TagColor]
    var sequenceName: String
    /// The titles of the sequence's prompts, in order.
    var sequenceSteps: [String]
    /// The prompt in the editor of the library scene.
    var featuredTitle: String
    /// The prompt in the fill-in dialog.
    var fillTitle: String
    /// The values already entered in the fill-in dialog and the sequence.
    var filledValues: [String: String]
    /// The prompt whose version history is shown, with its earlier texts, oldest first.
    var historyTitle: String
    var earlierVersions: [String]
    var searchText: String

    /// The content for the language the app runs in.
    static var current: ScreenshotContent {
        ScreenshotMode.usesGerman ? .german : .english
    }
}
#endif
