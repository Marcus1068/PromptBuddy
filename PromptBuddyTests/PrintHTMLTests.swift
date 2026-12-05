//
//  PrintHTMLTests.swift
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

/// The HTML printout of iPhone and iPad.
struct PrintHTMLTests {
    private let prompt = PrintablePrompt(
        title: "Review <A&B>",
        content: """
            # Aufgabe
            Prüfe **{{Sprache}}**-Code mit `swift test` und [Doku](https://swift.org).
            - Fehler
              - Randfälle
            > Kurz bleiben
            ```
            let a = 1 < 2
            ```
            ---
            """,
        format: .markdown,
        tagNames: ["Swift"],
        updatedAt: .now
    )

    @Test func formatsMarkdownLikeTheMacPrintout() {
        let html = PrintHTMLBuilder.html(for: .prompt(prompt), options: PrintLayoutOptions())
        #expect(html.contains("<p class=\"title\">Review &lt;A&amp;B&gt;</p>"))
        #expect(html.contains("<p class=\"heading h1\">Aufgabe</p>"))
        #expect(html.contains("<b><span class=\"placeholder\">{{Sprache}}</span></b>")
                || html.contains("<span class=\"placeholder\"><b>{{Sprache}}</b></span>"))
        #expect(html.contains("<code>swift test</code>"))
        #expect(html.contains("Doku<span class=\"link-target\"> (https://swift.org)</span>"))
        #expect(html.contains("margin-left: 16pt\"><span class=\"bullet\">•</span>Randfälle"))
        #expect(html.contains("<blockquote>Kurz bleiben</blockquote>"))
        #expect(html.contains("<pre>let a = 1 &lt; 2</pre>"))
        #expect(!html.contains("**"))
        #expect(html.contains("Swift · Markdown"))
    }

    @Test func plainTextIsPrintedAsWritten() {
        var plain = prompt
        plain.format = .plainText
        plain.content = "# Kein Titel\n\n**fett**"
        let html = PrintHTMLBuilder.html(for: .prompt(plain), options: PrintLayoutOptions())
        #expect(html.contains("<p># Kein Titel</p><p><br></p><p>**fett**</p>"))
    }

    @Test func optionsLeaveOutDetailsAndHighlighting() {
        let options = PrintLayoutOptions(includesDetails: false, highlightsPlaceholders: false)
        let html = PrintHTMLBuilder.html(for: .prompt(prompt), options: options)
        #expect(!html.contains("class=\"details\""))
        #expect(!html.contains("class=\"placeholder\""))
    }

    @Test func stepsCanStartOnNewPages() throws {
        let steps = [
            PrintableStep(number: 1, note: "Zuerst", prompt: prompt),
            PrintableStep(number: 2, note: "", prompt: nil)
        ]
        let document = PrintDocument.sequence(name: "Ablauf", notes: "Notiz", steps: steps)
        let pages = PrintHTMLBuilder.pages(for: document, options: PrintLayoutOptions(startsStepsOnNewPage: true))
        try #require(pages.count == 2)
        #expect(pages[0].contains("<p class=\"notes\">Notiz</p>"))
        #expect(pages[0].contains("<p class=\"step first\">Schritt 1 – Review &lt;A&amp;B&gt;</p>"))
        #expect(pages[0].contains("<p class=\"note\">Zuerst</p>"))
        #expect(pages[1].contains("<p class=\"step first\">Schritt 2 – Gelöschter Prompt</p>"))
        #expect(!pages[1].contains("Notiz"))

        let together = PrintHTMLBuilder.pages(for: document, options: PrintLayoutOptions())
        #expect(together.count == 1)
        #expect(together[0].contains("<p class=\"step\">Schritt 2 – Gelöschter Prompt</p>"))
    }
}
