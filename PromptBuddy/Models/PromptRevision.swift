//
//  PromptRevision.swift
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
import SwiftData

/// An earlier version of a prompt: its title, format and text as they were before an editing session changed them.
///
/// CloudKit requirements: every property has a default value or is optional and the relationship is optional.
@Model
final class PromptRevision {
    var title: String = ""
    var content: String = ""
    var formatRawValue: String = PromptFormat.markdown.rawValue
    var createdAt: Date = Date.now
    var prompt: Prompt?

    init(snapshot: PromptSnapshot, createdAt: Date = .now) {
        self.title = snapshot.title
        self.content = snapshot.content
        self.formatRawValue = snapshot.format.rawValue
        self.createdAt = createdAt
    }
}

extension PromptRevision {
    /// Typed access to the stored format.
    var format: PromptFormat {
        PromptFormat(rawValue: formatRawValue) ?? .markdown
    }

    /// The saved state, for comparisons and restoring.
    var snapshot: PromptSnapshot {
        PromptSnapshot(title: title, content: content, format: format)
    }
}
