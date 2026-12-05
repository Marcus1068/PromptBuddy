//
//  PromptTrash.swift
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

/// The rules of the trash: how long deleted prompts stay, and which of them are due to go.
nonisolated enum PromptTrash {
    /// How long a prompt stays in the trash before it is deleted for good.
    static let retentionDays = 30

    /// The prompts among `deletionDates` whose time in the trash is over at `now`.
    /// - Parameter deletionDates: The `deletedAt` of each prompt; `nil` for prompts in the library.
    /// - Returns: The indices of the expired prompts.
    static func expiredIndices(of deletionDates: [Date?], now: Date = .now, calendar: Calendar = .current) -> [Int] {
        deletionDates.indices.filter { index in
            guard let deletedAt = deletionDates[index] else { return false }
            return now >= expiryDate(forDeletionAt: deletedAt, calendar: calendar)
        }
    }

    /// When a prompt deleted at `deletedAt` leaves the trash for good.
    static func expiryDate(forDeletionAt deletedAt: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: retentionDays, to: deletedAt) ?? deletedAt
    }

    /// The days left until a prompt deleted at `deletedAt` is deleted for good, rounded up so a prompt deleted a
    /// moment ago still has the full period. At least 0.
    static func daysRemaining(forDeletionAt deletedAt: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        let expiry = expiryDate(forDeletionAt: deletedAt, calendar: calendar)
        let days = (expiry.timeIntervalSince(now) / 86_400).rounded(.up)
        return max(Int(days), 0)
    }
}
