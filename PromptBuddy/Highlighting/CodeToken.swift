//
//  CodeToken.swift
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

/// A highlighted region in source code.
nonisolated struct CodeToken: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case keyword
        /// `true`, `nil`, `None` and similar constants.
        case literal
        /// A name that starts with a capital letter, in languages where that marks a type.
        case type
        case string
        case number
        case comment
        /// `@MainActor`, `#if`, Python decorators and CSS at-rules.
        case attribute
        /// JSON and YAML keys, CSS properties and HTML attribute names.
        case property
        /// HTML tags.
        case tag
        /// Shell variables such as `$HOME`.
        case variable
    }

    let kind: Kind
    let range: Range<String.Index>
}
