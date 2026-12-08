//
//  CodeTokenizer.swift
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

/// A single-pass tokenizer for source code.
///
/// It works on the UTF-8 bytes, since every mark it looks for is ASCII, and never fails on malformed input:
/// an unclosed string or comment simply runs to the end of the line or the text.
nonisolated struct CodeTokenizer {
    private let text: String
    private let bytes: [UInt8]
    private let language: CodeLanguage
    private var tokens: [CodeToken] = []
    private var position = 0
    /// Whether the scanner is between `<` and `>` of an HTML tag.
    private var isInTag = false

    /// All tokens in `text`, in order.
    static func tokens(in text: String, language: CodeLanguage) -> [CodeToken] {
        var tokenizer = CodeTokenizer(text: text, language: language)
        tokenizer.run()
        return tokenizer.tokens
    }

    private init(text: String, language: CodeLanguage) {
        self.text = text
        self.bytes = Array(text.utf8)
        self.language = language
    }

    // MARK: - Scanning

    private mutating func run() {
        while position < bytes.count {
            let lineBreak = lineBreakLength(at: position)
            if lineBreak > 0 {
                position += lineBreak
                continue
            }
            if scanComment() || scanMarkup() { continue }
            if language.isMarkup && !isInTag {
                position += 1
                continue
            }
            if scanString() || scanNumber() || scanPrefixedName() || scanName() { continue }
            position += 1
        }
    }

    private mutating func scanComment() -> Bool {
        if let block = language.blockComment, hasPrefix(block.open, at: position) {
            let end = find(block.close, from: position + block.open.utf8.count).map { $0 + block.close.utf8.count }
            emit(.comment, from: position, to: end ?? bytes.count)
            return true
        }
        for marker in language.lineComments where hasPrefix(marker, at: position) {
            if language.lineCommentNeedsSpaceBefore && position > 0 && !isWhitespace(bytes[position - 1]) {
                continue
            }
            emit(.comment, from: position, to: endOfLine(from: position))
            return true
        }
        return false
    }

    /// HTML tags: `<name`, `</name`, `<!DOCTYPE`, and the closing `>` or `/>`.
    private mutating func scanMarkup() -> Bool {
        guard language.isMarkup else { return false }
        let byte = bytes[position]
        if !isInTag, byte == ascii("<"), position + 1 < bytes.count {
            let next = bytes[position + 1]
            guard next == ascii("/") || next == ascii("!") || isNameStart(next) else { return false }
            let end = endOfName(from: position + 2)
            emit(.tag, from: position, to: end)
            isInTag = true
            return true
        }
        if isInTag, byte == ascii(">") {
            emit(.tag, from: position, to: position + 1)
            isInTag = false
            return true
        }
        if isInTag, byte == ascii("/"), position + 1 < bytes.count, bytes[position + 1] == ascii(">") {
            emit(.tag, from: position, to: position + 2)
            isInTag = false
            return true
        }
        if isInTag, isNameStart(byte) {
            let end = endOfName(from: position)
            emit(.property, from: position, to: end)
            return true
        }
        return false
    }

    private mutating func scanString() -> Bool {
        guard let delimiter = language.stringDelimiters.first(where: { hasPrefix($0, at: position) }) else {
            return false
        }
        let length = delimiter.utf8.count
        let spansLines = length == 3 || delimiter == "`"
        var end = position + length
        while end < bytes.count {
            if bytes[end] == ascii("\\") {
                end += 2
                continue
            }
            if !spansLines && isLineBreak(at: end) { break }
            if hasPrefix(delimiter, at: end) {
                end += length
                break
            }
            end += 1
        }
        end = min(end, bytes.count)
        emit(isKey(endingAt: end) ? .property : .string, from: position, to: end)
        return true
    }

    private mutating func scanNumber() -> Bool {
        let byte = bytes[position]
        let startsNumber = isDigit(byte)
            || (byte == ascii("-") && position + 1 < bytes.count && isDigit(bytes[position + 1])
                && (position == 0 || !isNamePart(bytes[position - 1])))
        guard startsNumber, position == 0 || !isNamePart(bytes[position - 1]) else { return false }
        var end = position + 1
        while end < bytes.count {
            let next = bytes[end]
            if isNamePart(next) && next != ascii("-") {
                end += 1
            } else if next == ascii("."), end + 1 < bytes.count, isDigit(bytes[end + 1]) {
                end += 2
            } else if next == ascii("+") || next == ascii("-"),
                      bytes[end - 1] == ascii("e") || bytes[end - 1] == ascii("E") {
                end += 1
            } else {
                break
            }
        }
        emit(.number, from: position, to: end)
        return true
    }

    /// `@Attribute`, `#if`, `$VARIABLE`, `${VARIABLE}` and CSS `#id` or `#fff`.
    private mutating func scanPrefixedName() -> Bool {
        let byte = bytes[position]
        guard position + 1 < bytes.count else { return false }
        let next = bytes[position + 1]

        if language.highlightsVariables, byte == ascii("$") {
            if next == ascii("{") {
                let end = find("}", from: position + 2).map { $0 + 1 } ?? endOfLine(from: position)
                emit(.variable, from: position, to: end)
            } else if isNamePart(next) || "?#@*!$".utf8.contains(next) {
                let end = isNamePart(next) ? endOfName(from: position + 1) : position + 2
                emit(.variable, from: position, to: end)
            } else {
                return false
            }
            return true
        }

        if language.hashNamesAreLiterals, byte == ascii("#"), isNamePart(next) {
            emit(.literal, from: position, to: endOfName(from: position + 1))
            return true
        }

        guard language.attributePrefixes.contains(byte), isNameStart(next),
              position == 0 || !isNamePart(bytes[position - 1]) else { return false }
        emit(.attribute, from: position, to: endOfName(from: position + 1))
        return true
    }

    private mutating func scanName() -> Bool {
        let byte = bytes[position]
        guard isNameStart(byte) else { return false }
        let end = endOfName(from: position)
        let word = String(bytes: bytes[position..<end], encoding: .utf8) ?? ""
        let lookup = language.isCaseInsensitive ? word.lowercased() : word

        if isKey(endingAt: end) {
            emit(.property, from: position, to: end)
        } else if language.keywords.contains(lookup) {
            emit(.keyword, from: position, to: end)
        } else if language.literals.contains(lookup) {
            emit(.literal, from: position, to: end)
        } else if language.highlightsTypes, byte >= ascii("A"), byte <= ascii("Z") {
            emit(.type, from: position, to: end)
        }
        position = end
        return true
    }

    // MARK: - Helpers

    /// Whether the name or string ending at `end` is followed by `:` and whitespace, which makes it a key.
    private func isKey(endingAt end: Int) -> Bool {
        guard language.highlightsKeys else { return false }
        var index = end
        while index < bytes.count, bytes[index] == ascii(" ") || bytes[index] == ascii("\t") { index += 1 }
        guard index < bytes.count, bytes[index] == ascii(":") else { return false }
        let after = index + 1
        return after >= bytes.count || isWhitespace(bytes[after])
    }

    private mutating func emit(_ kind: CodeToken.Kind, from start: Int, to end: Int) {
        let end = min(end, bytes.count)
        guard end > start else {
            position = max(position + 1, end)
            return
        }
        let utf8 = text.utf8
        let lower = utf8.index(utf8.startIndex, offsetBy: start)
        let upper = utf8.index(utf8.startIndex, offsetBy: end)
        tokens.append(CodeToken(kind: kind, range: lower..<upper))
        position = end
    }

    private func hasPrefix(_ marker: String, at index: Int) -> Bool {
        let markerBytes = Array(marker.utf8)
        guard index + markerBytes.count <= bytes.count else { return false }
        return bytes[index..<(index + markerBytes.count)].elementsEqual(markerBytes)
    }

    private func find(_ marker: String, from index: Int) -> Int? {
        var current = index
        while current < bytes.count {
            if hasPrefix(marker, at: current) { return current }
            current += 1
        }
        return nil
    }

    private func endOfLine(from index: Int) -> Int {
        var end = index
        while end < bytes.count, !isLineBreak(at: end) { end += 1 }
        return end
    }

    private func isLineBreak(at index: Int) -> Bool {
        lineBreakLength(at: index) > 0
    }

    /// The number of bytes of the line break at `index`: 1 for `\n` and `\r`, 3 for the Unicode line and paragraph
    /// separators U+2028 and U+2029, 0 for anything else.
    private func lineBreakLength(at index: Int) -> Int {
        let byte = bytes[index]
        if byte == ascii("\n") || byte == ascii("\r") { return 1 }
        let isSeparator = byte == 0xE2 && index + 2 < bytes.count && bytes[index + 1] == 0x80
            && (bytes[index + 2] == 0xA8 || bytes[index + 2] == 0xA9)
        return isSeparator ? 3 : 0
    }

    private func endOfName(from index: Int) -> Int {
        var end = index
        // Non-ASCII bytes belong to names, except those of the Unicode line separators.
        while end < bytes.count, isNamePart(bytes[end]), !isLineBreak(at: end) { end += 1 }
        return end
    }

    private func isNameStart(_ byte: UInt8) -> Bool {
        (byte >= ascii("a") && byte <= ascii("z")) || (byte >= ascii("A") && byte <= ascii("Z"))
            || byte == ascii("_") || byte >= 0x80
    }

    private func isNamePart(_ byte: UInt8) -> Bool {
        isNameStart(byte) || isDigit(byte) || (language.allowsHyphenInNames && byte == ascii("-"))
    }

    private func isDigit(_ byte: UInt8) -> Bool {
        byte >= ascii("0") && byte <= ascii("9")
    }

    private func isWhitespace(_ byte: UInt8) -> Bool {
        byte == ascii(" ") || byte == ascii("\t") || byte == ascii("\n") || byte == ascii("\r")
    }

    private func ascii(_ scalar: Unicode.Scalar) -> UInt8 {
        UInt8(ascii: scalar)
    }
}
