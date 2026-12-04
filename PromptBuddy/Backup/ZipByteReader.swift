//
//  ZipByteReader.swift
//  PromptBuddy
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
