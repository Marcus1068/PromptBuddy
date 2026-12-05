//
//  SchemaV1+Prompt.swift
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

extension SchemaV1 {
    /// `Prompt` as version 1 stored it. Frozen: never change it, it describes stores that already exist.
    @Model
    final class Prompt {
        var title: String = ""
        var content: String = ""
        var formatRawValue: String = PromptFormat.markdown.rawValue
        var isFavorite: Bool = false
        var useCount: Int = 0
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        var lastUsedAt: Date?
        var uuid: UUID?

        @Relationship(deleteRule: .nullify, inverse: \PromptTag.prompts)
        var tags: [PromptTag]? = []

        @Relationship(deleteRule: .cascade, inverse: \SequenceStep.prompt)
        var sequenceSteps: [SequenceStep]? = []

        init(title: String = "", content: String = "") {
            self.title = title
            self.content = content
            self.uuid = UUID()
        }
    }
}
