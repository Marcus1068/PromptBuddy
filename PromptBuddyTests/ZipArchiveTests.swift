//
//  ZipArchiveTests.swift
//  PromptBuddyTests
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
@testable import PromptBuddy
import Testing

struct ZipArchiveTests {
    /// Created with `zip -X` from Info-ZIP: one deflated entry with a UTF-8 name, one stored entry.
    private let systemZip = """
        UEsDBBQAAAAIALY6hF3UDUd9FQAAABgBAAALAAAAR3LDvMOfZS50eHTzOLwkJydfIfzwtqKcFC6PUR6UBwBQSwMECgAAAAAAtjqE\
        XcJBJDUDAAAAAwAAAAUAAABiLnR4dGFiY1BLAQIeAxQAAAAIALY6hF3UDUd9FQAAABgBAAALAAAAAAAAAAEAAACkgQAAAABHcsO8\
        w59lLnR4dFBLAQIeAwoAAAAAALY6hF3CQSQ1AwAAAAMAAAAFAAAAAAAAAAEAAACkgT4AAABiLnR4dFBLBQYAAAAAAgACAGwAAABk\
        AAAAAAA=
        """

    @Test func crc32MatchesTheStandardCheckValue() {
        #expect(CRC32.checksum(Data("123456789".utf8)) == 0xCBF4_3926)
        #expect(CRC32.checksum(Data()) == 0)
    }

    @Test func roundTripsEntries() throws {
        let entries = [
            ZipEntry(path: "backup.json", contents: Data(String(repeating: "{\"a\": 1}\n", count: 200).utf8)),
            ZipEntry(path: "Prompts/Grüße an „alle“.md", contents: Data("Kurz".utf8)),
            ZipEntry(path: "Prompts/leer.txt", contents: Data())
        ]
        let data = try ZipArchive.archive(entries)
        #expect(try ZipArchive.entries(in: data) == entries)
    }

    @Test func compressesRepetitiveContent() throws {
        let contents = Data(String(repeating: "Prompt ", count: 1000).utf8)
        let data = try ZipArchive.archive([ZipEntry(path: "a.txt", contents: contents)])
        #expect(data.count < contents.count / 10)
    }

    @Test func readsArchivesFromOtherTools() throws {
        let data = try #require(Data(base64Encoded: systemZip))
        let entries = try ZipArchive.entries(in: data)
        #expect(entries.map(\.path) == ["Grüße.txt", "b.txt"])
        #expect(String(bytes: entries[0].contents, encoding: .utf8) == String(repeating: "Hällo Wörld\n", count: 20))
        #expect(String(bytes: entries[1].contents, encoding: .utf8) == "abc")
    }

    @Test func rejectsDataThatIsNotAZipArchive() {
        #expect(throws: ZipArchiveError.notAZipArchive) {
            try ZipArchive.entries(in: Data("Kein Archiv".utf8))
        }
    }

    @Test func detectsDamagedContent() throws {
        var data = try ZipArchive.archive([ZipEntry(path: "a.txt", contents: Data("abcdef".utf8))])
        // Flip a byte of the stored file contents, which follow the 30-byte header and the 5-byte name.
        data[data.startIndex + 35] ^= 0xFF
        #expect(throws: ZipArchiveError.checksumMismatch(path: "a.txt")) {
            try ZipArchive.entries(in: data)
        }
    }
}
