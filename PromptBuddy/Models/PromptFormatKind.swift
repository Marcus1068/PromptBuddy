//
//  PromptFormatKind.swift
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

/// The three choices of the format picker: prose in Markdown or plain text, or source code in some language.
nonisolated enum PromptFormatKind: String, CaseIterable, Identifiable, Sendable {
    case markdown
    case plainText
    case code

    var id: Self { self }

    init(_ format: PromptFormat) {
        switch format {
        case .markdown: self = .markdown
        case .plainText: self = .plainText
        default: self = .code
        }
    }

    /// Short, user-facing name.
    var displayName: String {
        switch self {
        case .markdown: "Markdown"
        case .plainText: "Text"
        case .code: String(localized: "Code")
        }
    }

    /// The format to switch to when this kind is chosen. Code uses the language picked last.
    func format(lastCodeFormat: PromptFormat) -> PromptFormat {
        switch self {
        case .markdown: .markdown
        case .plainText: .plainText
        case .code: lastCodeFormat.isCode ? lastCodeFormat : .swift
        }
    }
}
