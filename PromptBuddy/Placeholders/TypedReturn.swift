//
//  TypedReturn.swift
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

/// Tells a Return typed into a multi-line text field apart from other edits.
///
/// On iPhone and iPad the Return key of a multi-line text field inserts a line break instead of submitting.
/// A placeholder field should move on to the next field instead, but a value pasted with line breaks must keep them.
nonisolated enum TypedReturn {
    /// The text without the typed line break, if the edit from `old` to `new` was a single line break inserted
    /// anywhere; otherwise `nil`, for example when text with line breaks was pasted.
    static func removing(from new: String, previous old: String) -> String? {
        guard new.count == old.count + 1 else { return nil }
        let prefixLength = zip(old, new).prefix { $0 == $1 }.count
        let insertedIndex = new.index(new.startIndex, offsetBy: prefixLength)
        guard new[insertedIndex].isNewline else { return nil }
        var withoutReturn = new
        withoutReturn.remove(at: insertedIndex)
        return withoutReturn == old ? withoutReturn : nil
    }
}
