//
//  PromptAssisting.swift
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

/// Writing help from a language model: better wording for a prompt, and a title and tags for it.
///
/// `OnDevicePromptAssistant` is the real one; tests use a stand-in, since the model isn't available everywhere.
nonisolated protocol PromptAssisting: Sendable {
    /// Whether the model can be used right now. False without Apple Intelligence, or while it's off or loading.
    var isAvailable: Bool { get }

    /// A clearer, better structured version of `text`, with notes on what changed.
    func improve(_ text: String, format: PromptFormat) async throws -> PromptImprovement

    /// A short title and up to three tags for `text`, preferring the names in `existingTags`.
    func suggestMetadata(for text: String, existingTags: [String]) async throws -> PromptMetadataSuggestion
}
