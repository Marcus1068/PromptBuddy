//
//  RevisionPolicy.swift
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

/// When the version history keeps a new version, and how many it keeps.
nonisolated enum RevisionPolicy {
    /// The most versions kept per prompt. Older ones are deleted.
    static let limit = 25

    /// Whether the state before an editing session is worth keeping: only once the session really changed something,
    /// and not if the newest kept version is the same already.
    static func shouldRecord(baseline: PromptSnapshot, current: PromptSnapshot, latest: PromptSnapshot?) -> Bool {
        baseline != current && baseline != latest
    }

    /// How many of `count` versions must go so that at most `limit` remain.
    static func excessCount(_ count: Int) -> Int {
        max(count - limit, 0)
    }
}
