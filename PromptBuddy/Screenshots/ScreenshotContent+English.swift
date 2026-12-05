//
//  ScreenshotContent+English.swift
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

#if DEBUG
import Foundation

extension ScreenshotContent {
    static let english = ScreenshotContent(
        prompts: [
            ScreenshotPrompt(
                title: "Code Review",
                content: """
                # Code Review
                You are an experienced **{{Language:Swift|Python|TypeScript}}** developer. \
                Review the following code for:

                - Bugs and missed edge cases
                - Readability and naming
                - Problems with `async`/`await`

                Reply with a list of concrete improvements, most important first. \
                Show a short code suggestion for each point.

                > Don't explain anything the code already makes obvious.

                {{Code}}
                """,
                tags: ["Development"],
                isFavorite: true,
                useCount: 42,
                hoursAgo: 3
            ),
            ScreenshotPrompt(
                title: "Rewrite Email",
                content: """
                Rewrite the following email so it sounds {{Tone=friendly but firm}}.
                Keep all facts, dates and names.
                Keep it short and end with a clear request.

                {{Email}}

                {{>Signature}}
                """,
                tags: ["Writing"],
                isFavorite: true,
                useCount: 31,
                hoursAgo: 5
            ),
            ScreenshotPrompt(
                title: "Summarize Article",
                content: """
                Read the article at {{Link}} and summarize it in {{Count=5}} bullet points.
                End with one sentence on who the article is worth reading for.
                """,
                tags: ["Research"],
                useCount: 18,
                hoursAgo: 26
            ),
            ScreenshotPrompt(
                title: "Outline Blog Post",
                content: """
                Create an outline for a blog post about **{{Topic}}**.
                Audience: {{Audience=beginners}}

                - An introduction with a question that sparks curiosity
                - Three to five sections with subheadings
                - A conclusion with one concrete next step
                """,
                tags: ["Writing"],
                useCount: 9,
                hoursAgo: 50
            ),
            ScreenshotPrompt(
                title: "Write First Draft",
                content: """
                Turn this outline into a first draft of about {{Words=800}} words. \
                Keep the tone casual and the paragraphs short.
                """,
                tags: ["Writing"],
                useCount: 7,
                hoursAgo: 52
            ),
            ScreenshotPrompt(
                title: "Proofread",
                content: """
                Fix spelling, grammar and punctuation in the following text. \
                Change neither style nor content, and mark every change in **bold**.

                {{Text}}
                """,
                tags: ["Writing"],
                isFavorite: true,
                useCount: 27,
                hoursAgo: 8
            ),
            ScreenshotPrompt(
                title: "Meeting Minutes",
                content: """
                Turn these notes into minutes with three sections: \
                decisions, action items with owners, and open questions.

                {{Notes}}
                """,
                tags: ["Work"],
                useCount: 14,
                hoursAgo: 75
            ),
            ScreenshotPrompt(
                title: "Translate",
                content: """
                Translate the following text into {{Language:German|French|Spanish}}. \
                Aim for a natural tone rather than a literal translation.

                {{Text}}
                """,
                tags: ["Language"],
                useCount: 22,
                hoursAgo: 30
            ),
            ScreenshotPrompt(
                title: "Write Unit Tests",
                content: """
                Write unit tests with **{{Framework=Swift Testing}}** for the following function. \
                Cover the normal case, boundary values and error cases.

                {{Code}}
                """,
                tags: ["Development"],
                useCount: 11,
                hoursAgo: 98
            ),
            ScreenshotPrompt(
                title: "Signature",
                content: "Best regards,\nAlex Berger\nProject Lead",
                format: .plainText,
                useCount: 4,
                hoursAgo: 240
            )
        ],
        tagColors: [
            "Development": .indigo, "Writing": .orange, "Research": .teal, "Work": .green, "Language": .pink
        ],
        sequenceName: "Write a Blog Post",
        sequenceSteps: ["Outline Blog Post", "Write First Draft", "Proofread"],
        featuredTitle: "Code Review",
        fillTitle: "Rewrite Email",
        filledValues: [
            "Email": """
            Hi Ms. Lindner,
            the delivery won't arrive on Friday as planned, but on December 12. \
            Please let us know by Wednesday whether that works for you.
            """,
            "Topic": "Habits that stick",
            "Text": "Yesterday's results are in, we'll go through them as a team tomorrow."
        ],
        historyTitle: "Rewrite Email",
        earlierVersions: [
            """
            Rewrite the following email to sound friendlier.

            {{Email}}
            """,
            """
            Rewrite the following email so it sounds {{Tone}}.
            Keep all facts.

            {{Email}}
            """
        ],
        searchText: "text"
    )
}
#endif
