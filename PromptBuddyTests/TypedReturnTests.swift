//
//  TypedReturnTests.swift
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

@testable import PromptBuddy
import Testing

struct TypedReturnTests {
    @Test func returnAtTheEndIsRemoved() {
        #expect(TypedReturn.removing(from: "kurz\n", previous: "kurz") == "kurz")
    }

    @Test func returnInTheMiddleIsRemoved() {
        #expect(TypedReturn.removing(from: "ku\nrz", previous: "kurz") == "kurz")
    }

    @Test func returnInAnEmptyFieldIsRemoved() {
        #expect(TypedReturn.removing(from: "\n", previous: "") == "")
    }

    @Test func otherEditsAreKept() {
        #expect(TypedReturn.removing(from: "kurz!", previous: "kurz") == nil)
        #expect(TypedReturn.removing(from: "kur", previous: "kurz") == nil)
        #expect(TypedReturn.removing(from: "kurz", previous: "kurz") == nil)
    }

    @Test func pastedLineBreaksAreKept() {
        #expect(TypedReturn.removing(from: "Hallo\nWelt", previous: "") == nil)
        #expect(TypedReturn.removing(from: "a\nb\n", previous: "a\nb") == "a\nb")
        #expect(TypedReturn.removing(from: "Zeile 1\nZeile 2", previous: "Zeile 1") == nil)
    }

    @Test func returnMovesToTheNextPlaceholder() {
        let names = ["Tonfall", "E-Mail"]
        #expect(PlaceholderFocus.name(after: "Tonfall", in: names) == "E-Mail")
        #expect(PlaceholderFocus.name(after: "E-Mail", in: names) == nil)
        #expect(PlaceholderFocus.name(after: "Unbekannt", in: names) == nil)
    }
}
