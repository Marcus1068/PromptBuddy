//
//  CodeLanguageDetectorTests.swift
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

struct CodeLanguageDetectorTests {
    @Test(arguments: [
        (PromptFormat.swift, """
        import SwiftUI

        struct Greeting: View {
            let name = "Welt"
            var body: some View {
                Text("Hallo \\(name)")
            }
        }
        """),
        (.python, """
        from pathlib import Path

        def count_lines(path: Path) -> int:
            with path.open() as file:
                return len(file.readlines())
        """),
        (.javascript, """
        const button = document.querySelector("#send");
        button.addEventListener("click", () => {
            console.log("sent");
        });
        """),
        (.typescript, """
        interface User {
            name: string;
            age: number;
        }
        export const greet = (user: User): string => `Hi ${user.name}`;
        """),
        (.json, #"{"name": "PromptBuddy", "tags": ["Swift", "KI"], "stars": 5}"#),
        (.yaml, """
        name: CI
        on:
          push:
            branches: [main]
        jobs:
          build:
            runs-on: macos-latest
        """),
        (.shell, """
        #!/bin/zsh
        set -e
        echo "Building $PROJECT"
        xcodebuild -scheme PromptBuddy build
        """),
        (.html, """
        <!DOCTYPE html>
        <html>
        <body><div class="card">Hallo</div></body>
        </html>
        """),
        (.css, """
        @media (prefers-color-scheme: dark) {
            .card {
                color: white;
                padding: 8px;
            }
        }
        """),
        (.sql, """
        SELECT name, count(*)
        FROM prompts
        WHERE deleted_at IS NULL
        GROUP BY name
        """)
    ])
    func detectsLanguage(expected: PromptFormat, code: String) {
        #expect(CodeLanguageDetector.detect(code) == expected)
    }

    @Test(arguments: [
        "Fasse den folgenden Text in drei Sätzen zusammen.",
        "Rolle: Experte für Swift\nAufgabe: Prüfe den Code\nTon: freundlich",
        "# Code Review\n\nPrüfe diesen Code:\n\n```swift\nlet a = 1\n```",
        "Write a function that sorts a list. Use the following steps:\n- Read the input\n- Sort it",
        "If you can, answer in English:\nWhat does the select statement from the last example do?"
    ])
    func leavesProseAlone(text: String) {
        #expect(CodeLanguageDetector.detect(text) == nil)
    }

    @Test func pasteIntoEmptyEntrySwitchesFormat() {
        let code = "import SwiftUI\n\nstruct A: View {\n    var body: some View { Text(\"a\") }\n}"
        #expect(CodeLanguageDetector.formatAfterPaste(previous: "", new: code, current: .markdown) == .swift)
        #expect(CodeLanguageDetector.formatAfterPaste(previous: "x", new: code, current: .markdown) == nil)
        #expect(CodeLanguageDetector.formatAfterPaste(previous: "", new: code, current: .python) == nil)
        #expect(CodeLanguageDetector.formatAfterPaste(previous: "", new: "import SwiftUI", current: .markdown) == nil)
    }

    @Test func pastedCodeGetsDeclarationAsTitle() {
        let code = "import SwiftUI\n\nstruct Greeting: View {\n    let name = \"Welt\"\n}"
        let format = PromptTitleSuggester.format(for: code)
        #expect(format == .swift)
        #expect(PromptTitleSuggester.title(for: code, format: format) == "Greeting")
        #expect(PromptTitleSuggester.title(for: "Hallo\nWelt", format: .markdown) == "Hallo")
        #expect(PromptTitleSuggester.format(for: "# Titel\n- Punkt") == .markdown)
    }

    @Test func plainTextFilesWithCodeGetTheirLanguage() {
        let file = PromptFileCodec.decode("def main():\n    print(\"hi\")\n\nif __name__ == \"__main__\":\n    main()",
                                          fileName: "skript.txt")
        #expect(file.format == .python)
        #expect(PromptFileCodec.decode("Nur Text", fileName: "a.txt").format == .plainText)
        let python = "def a():\n    pass\n\nclass B:\n    pass"
        #expect(PromptFileCodec.decode(python, fileName: "a.md").format == .markdown)
    }
}
