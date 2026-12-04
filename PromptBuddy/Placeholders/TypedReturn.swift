//
//  TypedReturn.swift
//  PromptBuddy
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
