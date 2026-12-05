//
//  SchemaV1+SequenceStep.swift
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
    /// `SequenceStep` as version 1 stored it. Frozen: never change it, it describes stores that already exist.
    @Model
    final class SequenceStep {
        var position: Int = 0
        var note: String = ""
        var createdAt: Date = Date.now
        var prompt: Prompt?
        var sequence: PromptSequence?

        init(position: Int) {
            self.position = position
        }
    }
}
