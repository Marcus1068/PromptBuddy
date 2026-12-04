//
//  ZipArchive.swift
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

/// Writes and reads simple ZIP archives without third-party code.
///
/// Entries are compressed with DEFLATE, which Foundation provides as `.zlib` (raw DEFLATE without header,
/// exactly what ZIP expects). Reading supports stored and deflated entries, so archives repacked with
/// Finder can be read as well. ZIP64 and encryption aren't supported; a prompt library never needs them.
nonisolated enum ZipArchive {
    private enum Signature {
        static let localFile: UInt32 = 0x0403_4B50
        static let centralDirectory: UInt32 = 0x0201_4B50
        static let endOfCentralDirectory: UInt32 = 0x0605_4B50
    }

    private enum Method {
        static let stored: UInt16 = 0
        static let deflated: UInt16 = 8
    }

    /// Version 2.0: needed for DEFLATE.
    private static let version: UInt16 = 20
    /// General purpose flag bit 11: file names are UTF-8.
    private static let utf8Flag: UInt16 = 1 << 11

    // MARK: - Writing

    /// Packs the entries into ZIP data. `date` becomes the modification date of every entry.
    static func archive(_ entries: [ZipEntry], date: Date = .now) throws -> Data {
        let timestamp = dosTimestamp(for: date)
        var output = Data()
        var centralDirectory = Data()

        for entry in entries {
            let (payload, method) = compressed(entry.contents)
            guard let offset = UInt32(exactly: output.count),
                  let compressedSize = UInt32(exactly: payload.count),
                  let size = UInt32(exactly: entry.contents.count),
                  let nameLength = UInt16(exactly: entry.path.utf8.count) else {
                throw ZipArchiveError.tooLarge
            }

            // The fields from "version needed" to the name length are the same in both headers.
            var common = Data()
            common.append(littleEndian: version)
            common.append(littleEndian: utf8Flag)
            common.append(littleEndian: method)
            common.append(littleEndian: timestamp.time)
            common.append(littleEndian: timestamp.date)
            common.append(littleEndian: CRC32.checksum(entry.contents))
            common.append(littleEndian: compressedSize)
            common.append(littleEndian: size)
            common.append(littleEndian: nameLength)

            output.append(littleEndian: Signature.localFile)
            output.append(common)
            output.append(littleEndian: UInt16(0)) // extra field length
            output.append(Data(entry.path.utf8))
            output.append(payload)

            centralDirectory.append(littleEndian: Signature.centralDirectory)
            centralDirectory.append(littleEndian: UInt16(3 << 8) | version) // made by Unix
            centralDirectory.append(common)
            centralDirectory.append(littleEndian: UInt16(0)) // extra field length
            centralDirectory.append(littleEndian: UInt16(0)) // comment length
            centralDirectory.append(littleEndian: UInt16(0)) // disk number
            centralDirectory.append(littleEndian: UInt16(0)) // internal attributes
            centralDirectory.append(littleEndian: UInt32(0o100644) << 16) // -rw-r--r--
            centralDirectory.append(littleEndian: offset)
            centralDirectory.append(Data(entry.path.utf8))
        }

        guard let entryCount = UInt16(exactly: entries.count),
              let directoryOffset = UInt32(exactly: output.count),
              let directorySize = UInt32(exactly: centralDirectory.count) else {
            throw ZipArchiveError.tooLarge
        }

        output.append(centralDirectory)
        output.append(endRecord(entryCount: entryCount, directorySize: directorySize, directoryOffset: directoryOffset))
        return output
    }

    /// The end-of-central-directory record that closes the archive.
    private static func endRecord(entryCount: UInt16, directorySize: UInt32, directoryOffset: UInt32) -> Data {
        var record = Data()
        record.append(littleEndian: Signature.endOfCentralDirectory)
        record.append(littleEndian: UInt16(0)) // this disk
        record.append(littleEndian: UInt16(0)) // disk with central directory
        record.append(littleEndian: entryCount)
        record.append(littleEndian: entryCount)
        record.append(littleEndian: directorySize)
        record.append(littleEndian: directoryOffset)
        record.append(littleEndian: UInt16(0)) // comment length
        return record
    }

    /// DEFLATE-compressed contents, or the contents as they are if compressing doesn't make them smaller.
    private static func compressed(_ contents: Data) -> (payload: Data, method: UInt16) {
        if let deflated = try? (contents as NSData).compressed(using: .zlib) as Data, deflated.count < contents.count {
            return (deflated, Method.deflated)
        }
        return (contents, Method.stored)
    }

    // MARK: - Reading

    /// Unpacks every file in the archive. Folders and macOS resource forks (`__MACOSX/`) are skipped.
    static func entries(in data: Data) throws -> [ZipEntry] {
        let bytes = ZipByteReader(bytes: [UInt8](data))
        let endRecord = try endOfCentralDirectoryOffset(in: bytes)
        let entryCount = Int(try bytes.uInt16(at: endRecord + 10))
        var position = Int(try bytes.uInt32(at: endRecord + 16))

        var entries: [ZipEntry] = []
        for _ in 0..<entryCount {
            guard try bytes.uInt32(at: position) == Signature.centralDirectory else {
                throw ZipArchiveError.damaged
            }
            let method = try bytes.uInt16(at: position + 10)
            let crc = try bytes.uInt32(at: position + 16)
            let compressedSize = Int(try bytes.uInt32(at: position + 20))
            let size = Int(try bytes.uInt32(at: position + 24))
            let nameLength = Int(try bytes.uInt16(at: position + 28))
            let extraLength = Int(try bytes.uInt16(at: position + 30))
            let commentLength = Int(try bytes.uInt16(at: position + 32))
            let localOffset = Int(try bytes.uInt32(at: position + 42))
            let nameBytes = try bytes.slice(at: position + 46, count: nameLength)
            position += 46 + nameLength + extraLength + commentLength

            // Many tools write UTF-8 names without setting the flag, so UTF-8 is tried first.
            let path = String(bytes: nameBytes, encoding: .utf8)
                ?? String(bytes: nameBytes, encoding: .isoLatin1)
                ?? ""
            guard !path.hasSuffix("/"), !path.hasPrefix("__MACOSX/") else { continue }

            guard try bytes.uInt32(at: localOffset) == Signature.localFile else {
                throw ZipArchiveError.damaged
            }
            let localNameLength = Int(try bytes.uInt16(at: localOffset + 26))
            let localExtraLength = Int(try bytes.uInt16(at: localOffset + 28))
            let payload = Data(try bytes.slice(at: localOffset + 30 + localNameLength + localExtraLength,
                                               count: compressedSize))

            let contents: Data
            switch method {
            case Method.stored:
                contents = payload
            case Method.deflated:
                contents = size == 0 ? Data() : try inflate(payload)
            default:
                throw ZipArchiveError.unsupportedCompression(method)
            }
            guard contents.count == size, CRC32.checksum(contents) == crc else {
                throw ZipArchiveError.checksumMismatch(path: path)
            }
            entries.append(ZipEntry(path: path, contents: contents))
        }
        return entries
    }

    // MARK: - Helpers

    private static func inflate(_ data: Data) throws -> Data {
        do {
            return try (data as NSData).decompressed(using: .zlib) as Data
        } catch {
            throw ZipArchiveError.damaged
        }
    }

    /// Finds the end-of-central-directory record, which sits at the end, followed by an optional comment.
    private static func endOfCentralDirectoryOffset(in bytes: ZipByteReader) throws -> Int {
        let minimumSize = 22
        guard bytes.count >= minimumSize else { throw ZipArchiveError.notAZipArchive }
        let lowestStart = max(0, bytes.count - minimumSize - Int(UInt16.max))
        let offsets = stride(from: bytes.count - minimumSize, through: lowestStart, by: -1)
        let match = try offsets.first { try bytes.uInt32(at: $0) == Signature.endOfCentralDirectory }
        guard let offset = match else {
            throw ZipArchiveError.notAZipArchive
        }
        return offset
    }

    /// The MS-DOS time and date fields ZIP uses. Dates before 1980 can't be represented and are clamped.
    static func dosTimestamp(for date: Date) -> (time: UInt16, date: UInt16) {
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let year = min(max((parts.year ?? 1980) - 1980, 0), 127)
        let time = (parts.hour ?? 0) << 11 | (parts.minute ?? 0) << 5 | (parts.second ?? 0) / 2
        let day = year << 9 | (parts.month ?? 1) << 5 | (parts.day ?? 1)
        return (UInt16(truncatingIfNeeded: time), UInt16(truncatingIfNeeded: day))
    }
}
