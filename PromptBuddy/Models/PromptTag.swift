//
//  PromptTag.swift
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

/// A keyword used to group and filter prompts.
///
/// Uniqueness cannot be enforced with CloudKit, so duplicate names are merged
/// by `TagStore.mergeDuplicates()` instead.
@Model
final class PromptTag {
    var name: String = ""
    var colorRawValue: String = TagColor.blue.rawValue
    var createdAt: Date = Date.now
    var prompts: [Prompt]? = []

    init(name: String, color: TagColor = .blue) {
        self.name = name
        self.colorRawValue = color.rawValue
        self.createdAt = .now
    }
}

extension PromptTag {
    /// Typed access to the stored color.
    var color: TagColor {
        get { TagColor(rawValue: colorRawValue) ?? .blue }
        set { colorRawValue = newValue.rawValue }
    }

    /// Number of prompts with this tag, not counting those in the trash.
    var promptCount: Int {
        (prompts ?? []).count { !$0.isTrashed }
    }

    /// Case-insensitive key used to detect duplicate tags.
    var normalizedKey: String {
        TagNameNormalizer.key(for: name)
    }
}
