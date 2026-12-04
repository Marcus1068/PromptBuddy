//
//  CopyConfirmationTimeline.swift
//  PromptBuddyWidgets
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

/// When the checkmark after a copy in a widget goes away again.
enum CopyConfirmationTimeline {
    /// The time the checkmark of the most recent copy ends, or `nil` if no copy is shown.
    static func checkmarkEnd(now: Date) -> Date? {
        CopyConfirmation.recent(now: now).map {
            $0.date.addingTimeInterval(TimeInterval(CopyConfirmation.duration.components.seconds))
        }
    }
}
