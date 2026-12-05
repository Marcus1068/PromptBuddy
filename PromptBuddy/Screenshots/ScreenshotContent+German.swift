//
//  ScreenshotContent+German.swift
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
    static let german = ScreenshotContent(
        prompts: [
            ScreenshotPrompt(
                title: "Code-Review",
                content: """
                # Code-Review
                Du bist ein erfahrener **{{Sprache:Swift|Python|TypeScript}}**-Entwickler. \
                Prüfe den folgenden Code auf:

                - Fehler und übersehene Randfälle
                - Lesbarkeit und Benennung
                - Probleme mit `async`/`await`

                Antworte mit einer Liste konkreter Verbesserungen, die wichtigsten zuerst. \
                Zeig zu jedem Punkt einen kurzen Codevorschlag.

                > Erkläre nichts, was im Code offensichtlich ist.

                {{Code}}
                """,
                tags: ["Entwicklung"],
                isFavorite: true,
                useCount: 42,
                hoursAgo: 3
            ),
            ScreenshotPrompt(
                title: "E-Mail umformulieren",
                content: """
                Formuliere die folgende E-Mail {{Tonfall=freundlich, aber bestimmt}} um.
                Behalte alle Fakten, Termine und Namen bei.
                Fasse dich kurz und schließe mit einer klaren Bitte.

                {{E-Mail}}

                {{>Signatur}}
                """,
                tags: ["Schreiben"],
                isFavorite: true,
                useCount: 31,
                hoursAgo: 5
            ),
            ScreenshotPrompt(
                title: "Artikel zusammenfassen",
                content: """
                Lies den Artikel unter {{Link}} und fasse ihn in {{Anzahl=5}} Stichpunkten zusammen.
                Schließe mit einem Satz dazu, für wen sich der Artikel lohnt.
                """,
                tags: ["Recherche"],
                useCount: 18,
                hoursAgo: 26
            ),
            ScreenshotPrompt(
                title: "Blogartikel gliedern",
                content: """
                Erstelle eine Gliederung für einen Blogartikel über **{{Thema}}**.
                Zielgruppe: {{Zielgruppe=Einsteiger}}

                - Einleitung mit einer Frage, die neugierig macht
                - Drei bis fünf Abschnitte mit Zwischenüberschriften
                - Fazit mit einem konkreten nächsten Schritt
                """,
                tags: ["Schreiben"],
                useCount: 9,
                hoursAgo: 50
            ),
            ScreenshotPrompt(
                title: "Rohfassung schreiben",
                content: """
                Schreib aus dieser Gliederung eine Rohfassung mit etwa {{Wörter=800}} Wörtern. \
                Halte den Ton locker und verwende kurze Absätze.
                """,
                tags: ["Schreiben"],
                useCount: 7,
                hoursAgo: 52
            ),
            ScreenshotPrompt(
                title: "Korrekturlesen",
                content: """
                Korrigiere Rechtschreibung, Grammatik und Zeichensetzung im folgenden Text. \
                Ändere weder Stil noch Inhalt und markiere jede Änderung **fett**.

                {{Text}}
                """,
                tags: ["Schreiben"],
                isFavorite: true,
                useCount: 27,
                hoursAgo: 8
            ),
            ScreenshotPrompt(
                title: "Meeting-Protokoll",
                content: """
                Mach aus diesen Notizen ein Protokoll mit drei Abschnitten: \
                Entscheidungen, Aufgaben mit Verantwortlichen und offene Fragen.

                {{Notizen}}
                """,
                tags: ["Arbeit"],
                useCount: 14,
                hoursAgo: 75
            ),
            ScreenshotPrompt(
                title: "Übersetzen",
                content: """
                Übersetze den folgenden Text ins {{Zielsprache:Englische|Französische|Spanische}}. \
                Achte auf einen natürlichen Ton statt einer wörtlichen Übersetzung.

                {{Text}}
                """,
                tags: ["Sprache"],
                useCount: 22,
                hoursAgo: 30
            ),
            ScreenshotPrompt(
                title: "Unit-Tests schreiben",
                content: """
                Schreib Unit-Tests mit **{{Framework=Swift Testing}}** für die folgende Funktion. \
                Decke den Normalfall, Grenzwerte und Fehlerfälle ab.

                {{Code}}
                """,
                tags: ["Entwicklung"],
                useCount: 11,
                hoursAgo: 98
            ),
            ScreenshotPrompt(
                title: "Signatur",
                content: "Viele Grüße\nAlex Berger\nProjektleitung",
                format: .plainText,
                useCount: 4,
                hoursAgo: 240
            )
        ],
        tagColors: [
            "Entwicklung": .indigo, "Schreiben": .orange, "Recherche": .teal, "Arbeit": .green, "Sprache": .pink
        ],
        sequenceName: "Blogartikel schreiben",
        sequenceSteps: ["Blogartikel gliedern", "Rohfassung schreiben", "Korrekturlesen"],
        featuredTitle: "Code-Review",
        fillTitle: "E-Mail umformulieren",
        filledValues: [
            "E-Mail": """
            Hallo Frau Lindner,
            die Lieferung kommt nicht wie geplant am Freitag, sondern erst am 12. Dezember. \
            Bitte sagen Sie bis Mittwoch, ob Ihnen das reicht.
            """,
            "Thema": "Gewohnheiten, die bleiben",
            "Text": "Die Ergebnisse von gestern sind da, wir besprechen sie morgen im Team."
        ],
        historyTitle: "E-Mail umformulieren",
        earlierVersions: [
            """
            Formuliere die folgende E-Mail freundlicher um.

            {{E-Mail}}
            """,
            """
            Formuliere die folgende E-Mail {{Tonfall}} um.
            Behalte alle Fakten bei.

            {{E-Mail}}
            """
        ],
        searchText: "Text"
    )
}
#endif
