//
//  ZipByteReader.swift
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

/// Bounds-checked little-endian reads from a byte array, used to parse ZIP structures.
nonisolated struct ZipByteReader {
    let bytes: [UInt8]

    var count: Int { bytes.count }

    func slice(at offset: Int, count length: Int) throws -> ArraySlice<UInt8> {
        guard offset >= 0, length >= 0, offset + length <= bytes.count else { throw ZipArchiveError.damaged }
        return bytes[offset..<(offset + length)]
    }

    func uInt16(at offset: Int) throws -> UInt16 {
        try slice(at: offset, count: 2).reversed().reduce(0) { $0 << 8 | UInt16($1) }
    }

    func uInt32(at offset: Int) throws -> UInt32 {
        try slice(at: offset, count: 4).reversed().reduce(0) { $0 << 8 | UInt32($1) }
    }
}
