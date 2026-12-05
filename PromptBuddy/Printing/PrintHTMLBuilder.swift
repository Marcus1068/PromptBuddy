//
//  PrintHTMLBuilder.swift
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

/// Lays out a whole printout as HTML for the print dialog of iPhone and iPad: the title, optional details, and the
/// formatted text of the prompt or of every step. Mirrors the Mac printout.
nonisolated enum PrintHTMLBuilder {
    /// The printout as one HTML document.
    static func html(for document: PrintDocument, options: PrintLayoutOptions) -> String {
        page(sections(for: document, options: options).joined(), title: document.title)
    }

    /// The printout as HTML documents that each start on a new page: one per step when steps start on new pages,
    /// otherwise a single one. CSS page breaks leave an empty page behind in the iOS print formatter, so the pages
    /// are split this way instead.
    static func pages(for document: PrintDocument, options: PrintLayoutOptions) -> [String] {
        sections(for: document, options: options).map { page($0, title: document.title) }
    }

    private static func sections(for document: PrintDocument, options: PrintLayoutOptions) -> [String] {
        switch document {
        case .prompt(let prompt):
            [promptPrintout(prompt, options: options)]
        case .sequence(let name, let notes, let steps):
            sequencePrintout(name: name, notes: notes, steps: steps, options: options)
        }
    }

    private static func page(_ body: String, title: String) -> String {
        """
        <!DOCTYPE html>
        <html><head><meta charset="utf-8"><title>\(PrintHTMLStyle.escape(title))</title>
        <style>\(PrintHTMLStyle.styleSheet)</style></head>
        <body>\(body)</body></html>
        """
    }

    private static func promptPrintout(_ prompt: PrintablePrompt, options: PrintLayoutOptions) -> String {
        var html = title(prompt.title)
        if options.includesDetails {
            html += detailLine(prompt.details)
        }
        html += "<hr>"
        html += PrintHTMLContentRenderer.render(prompt.content, format: prompt.format, options: options)
        return html
    }

    private static func sequencePrintout(
        name: String,
        notes: String,
        steps: [PrintableStep],
        options: PrintLayoutOptions
    ) -> [String] {
        var html = title(name)
        if options.includesDetails {
            html += detailLine(String(localized: "\(steps.count) Schritte"))
        }
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedNotes.isEmpty {
            html += "<p class=\"notes\">\(PrintHTMLStyle.escape(trimmedNotes))</p>"
        }
        html += "<hr>"
        var sections: [String] = []
        for (index, step) in steps.enumerated() {
            let startsNewPage = options.startsStepsOnNewPage && index > 0
            if startsNewPage {
                sections.append(html)
                html = ""
            }
            html += stepPrintout(step, isFirst: index == 0 || startsNewPage, options: options)
        }
        sections.append(html)
        return sections
    }

    private static func stepPrintout(
        _ step: PrintableStep,
        isFirst: Bool,
        options: PrintLayoutOptions
    ) -> String {
        let stepTitle = step.prompt?.title ?? String(localized: "Gelöschter Prompt")
        let heading = PrintHTMLStyle.escape(String(localized: "Schritt \(step.number) – \(stepTitle)"))
        var html = "<p class=\"step\(isFirst ? " first" : "")\">\(heading)</p>"

        let note = step.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !note.isEmpty {
            html += "<p class=\"note\">\(PrintHTMLStyle.escape(note))</p>"
        }

        guard let prompt = step.prompt else {
            return html + detailLine(String(localized: "Dieser Prompt wurde auf einem anderen Gerät gelöscht."))
        }
        if options.includesDetails {
            html += detailLine(prompt.details)
        }
        html += PrintHTMLContentRenderer.render(prompt.content, format: prompt.format, options: options)
        return html
    }

    private static func title(_ string: String) -> String {
        "<p class=\"title\">\(PrintHTMLStyle.escape(string))</p>"
    }

    private static func detailLine(_ string: String) -> String {
        "<p class=\"details\">\(PrintHTMLStyle.escape(string))</p>"
    }
}
