//
//  SamplePrompt.swift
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

/// A prompt the app adds to an empty library on first launch, so new users can try placeholders, Markdown,
/// tags, favorites and widgets right away. Users can edit or delete them like any other prompt.
struct SamplePrompt {
    /// Fixed for every device, so copies that two devices created before they synced can be found and merged.
    let id: UUID
    let title: String
    let content: String
    let format: PromptFormat
    let tagName: String
    let tagColor: TagColor
    let isFavorite: Bool
}

extension SamplePrompt {
    /// The identifiers of all sample prompts.
    static var identifiers: Set<UUID> {
        Set(all.map(\.id))
    }

    /// The sample prompts in the order they appear in the list, newest first.
    static var all: [SamplePrompt] {
        [emailRewrite, codeReview, proofreading, articleSummary, imageIdea]
    }

    private static var emailRewrite: SamplePrompt {
        SamplePrompt(
            id: uuid("EC3F6DB7-CAD0-4B62-A8EB-7B226ADE148F"),
            title: String(localized: "E-Mail umformulieren", comment: "Title of a sample prompt."),
            content: String(localized: """
                Formuliere die folgende E-Mail {{Tonfall}} um. Behalte alle Fakten, Termine und Namen bei \
                und fasse dich kürzer, wo es geht.

                {{E-Mail}}
                """, comment: "Sample prompt. Keep both {{placeholders}}, they may be translated."),
            format: .markdown,
            tagName: String(localized: "Schreiben", comment: "Tag of the sample prompts about writing."),
            tagColor: .orange,
            isFavorite: true
        )
    }

    private static var codeReview: SamplePrompt {
        SamplePrompt(
            id: uuid("9A3B6FF2-462C-45AD-84A1-B138DEB758FA"),
            title: String(localized: "Code-Review", comment: "Title of a sample prompt."),
            content: String(localized: """
                # Code-Review

                Du bist ein erfahrener **{{Sprache}}**-Entwickler. Prüfe den folgenden Code auf:

                - Fehler und *Randfälle*
                - Lesbarkeit und Benennung
                - Performance und Sicherheit

                > Nenne zu jedem Punkt die Stelle im Code und einen konkreten Verbesserungsvorschlag.

                ```
                {{Code}}
                ```
                """, comment: "Sample prompt. Keep the Markdown syntax and both {{placeholders}}."),
            format: .markdown,
            tagName: String(localized: "Entwicklung", comment: "Tag of the sample prompt about code."),
            tagColor: .indigo,
            isFavorite: false
        )
    }

    private static var proofreading: SamplePrompt {
        SamplePrompt(
            id: uuid("80012A31-4F02-4355-833C-3408721B198F"),
            title: String(localized: "Korrekturlesen", comment: "Title of a sample prompt."),
            content: String(localized: """
                Korrigiere Rechtschreibung, Grammatik und Zeichensetzung im folgenden Text. \
                Ändere weder Stil noch Inhalt. Liste deine Änderungen danach kurz auf.

                Text:
                """, comment: "Sample prompt without placeholders. The user pastes their text after it."),
            format: .plainText,
            tagName: String(localized: "Schreiben", comment: "Tag of the sample prompts about writing."),
            tagColor: .orange,
            isFavorite: true
        )
    }

    private static var articleSummary: SamplePrompt {
        SamplePrompt(
            id: uuid("47EFBE3D-3E8C-4496-B387-2FCA55DB183A"),
            title: String(localized: "Artikel zusammenfassen", comment: "Title of a sample prompt."),
            content: String(localized: """
                Lies den Artikel unter {{Link}} und fasse ihn in {{Anzahl}} Stichpunkten zusammen.

                Schließe mit:
                - der **Kernaussage** in einem Satz
                - **offenen Fragen**, die der Artikel nicht beantwortet
                """, comment: "Sample prompt. Keep the Markdown and both {{placeholders}}; {{Link}} asks for a URL."),
            format: .markdown,
            tagName: String(localized: "Recherche", comment: "Tag of the sample prompt about research."),
            tagColor: .teal,
            isFavorite: false
        )
    }

    private static var imageIdea: SamplePrompt {
        SamplePrompt(
            id: uuid("1B875924-6CAC-4E80-9D25-A4409F062635"),
            title: String(localized: "Bildidee", comment: "Title of a sample prompt."),
            content: String(localized: """
                Schreibe einen detaillierten Prompt für einen Bildgenerator.

                - **Motiv:** {{Motiv}}
                - **Stil:** {{Stil}}
                - **Stimmung:** {{Stimmung}}

                Beschreibe Licht, Perspektive und Farben in einem Absatz, auf Englisch.
                """, comment: "Sample prompt. Keep the Markdown syntax and the three {{placeholders}}."),
            format: .markdown,
            tagName: String(localized: "Kreativ", comment: "Tag of the sample prompt about images."),
            tagColor: .pink,
            isFavorite: false
        )
    }

    /// Reads one of the fixed identifiers above.
    private static func uuid(_ string: String) -> UUID {
        guard let id = UUID(uuidString: string) else {
            preconditionFailure("Invalid sample prompt identifier \(string)")
        }
        return id
    }
}
