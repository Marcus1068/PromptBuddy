//
//  PromptMetadataResponse.swift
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

import FoundationModels

/// The answer of the on-device model when it suggests a title and tags.
@Generable
struct PromptMetadataResponse {
    @Guide(description: "A short title of at most six words that says what the prompt does, without quotes")
    var title: String

    @Guide(description: "One to three short tags, each one or two words, without #", .maximumCount(3))
    var tags: [String]
}
