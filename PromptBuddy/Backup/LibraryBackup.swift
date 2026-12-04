//
//  LibraryBackup.swift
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

/// The complete library as stored in `backup.json` inside a backup archive.
///
/// The format is independent of SwiftData so that backups stay readable when the models change.
nonisolated struct LibraryBackup: Codable, Equatable, Sendable {
    /// Increased when the format changes in a way older app versions can't read.
    static let currentFormatVersion = 1

    var formatVersion = Self.currentFormatVersion
    var createdAt: Date
    var appVersion: String
    var tags: [BackupTag] = []
    var prompts: [BackupPrompt] = []
    var sequences: [BackupSequence] = []
}
