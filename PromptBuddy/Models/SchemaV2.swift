//
//  SchemaV2.swift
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

import SwiftData

/// The second version of the data model: prompts can lie in the trash (`Prompt.deletedAt`) and keep their earlier
/// versions (`PromptRevision`). Both are lightweight additions that CloudKit accepts.
///
/// The models are the current top-level types. When a later version changes one of them, copy the model as it is
/// now into this enum, as `SchemaV1` does, and list the copies here.
enum SchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Prompt.self, PromptTag.self, PromptSequence.self, SequenceStep.self, PromptRevision.self]
    }
}
