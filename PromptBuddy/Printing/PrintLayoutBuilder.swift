//
//  PrintLayoutBuilder.swift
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

#if os(macOS)
import AppKit

/// Lays out a whole printout: the title, optional details, and the formatted text of the prompt or of every step.
@MainActor
enum PrintLayoutBuilder {
    static func attributedString(for document: PrintDocument, options: PrintLayoutOptions) -> NSAttributedString {
        switch document {
        case .prompt(let prompt):
            promptPrintout(prompt, options: options)
        case .sequence(let name, let notes, let steps):
            sequencePrintout(name: name, notes: notes, steps: steps, options: options)
        }
    }

    /// The details printed below a prompt's title: tags, format and date of the last change.
    static func details(of prompt: PrintablePrompt) -> String {
        var parts: [String] = []
        if !prompt.tagNames.isEmpty {
            parts.append(prompt.tagNames.joined(separator: ", "))
        }
        parts.append(prompt.format.displayName)
        let date = prompt.updatedAt.formatted(date: .long, time: .omitted)
        parts.append(String(localized: "Geändert am \(date)"))
        return parts.joined(separator: " · ")
    }

    private static func promptPrintout(_ prompt: PrintablePrompt, options: PrintLayoutOptions) -> NSAttributedString {
        let result = NSMutableAttributedString()
        result.append(title(prompt.title))
        if options.includesDetails {
            result.append(detailLine(details(of: prompt)))
        }
        result.append(PrintStyle.rule())
        result.append(PrintContentRenderer.render(prompt.content, format: prompt.format, options: options))
        return result
    }

    private static func sequencePrintout(
        name: String,
        notes: String,
        steps: [PrintableStep],
        options: PrintLayoutOptions
    ) -> NSAttributedString {
        let result = NSMutableAttributedString()
        result.append(title(name))
        if options.includesDetails {
            result.append(detailLine(String(localized: "\(steps.count) Schritte")))
        }
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedNotes.isEmpty {
            let font = PrintStyle.bodyFont
            result.append(PrintStyle.paragraph(
                PrintStyle.text(trimmedNotes, font: font),
                font: font,
                style: PrintStyle.paragraphStyle(spacingAfter: 6)
            ))
        }
        result.append(PrintStyle.rule())
        for (index, step) in steps.enumerated() {
            let startsNewPage = options.startsStepsOnNewPage && index > 0
            result.append(stepPrintout(step, isFirst: index == 0, startsNewPage: startsNewPage, options: options))
        }
        return result
    }

    private static func stepPrintout(
        _ step: PrintableStep,
        isFirst: Bool,
        startsNewPage: Bool,
        options: PrintLayoutOptions
    ) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let stepTitle = step.prompt?.title ?? String(localized: "Gelöschter Prompt")
        let font = PrintStyle.stepFont
        result.append(PrintStyle.paragraph(
            PrintStyle.text(String(localized: "Schritt \(step.number) – \(stepTitle)"), font: font),
            font: font,
            style: PrintStyle.paragraphStyle(spacingBefore: isFirst || startsNewPage ? 0 : 18, spacingAfter: 4),
            attributes: startsNewPage ? [.printPageBreakBefore: true] : [:]
        ))

        let note = step.note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !note.isEmpty {
            let noteFont = PrintStyle.font(PrintStyle.bodyFont, adding: .italic)
            result.append(PrintStyle.paragraph(
                PrintStyle.text(note, font: noteFont, color: PrintStyle.secondaryColor),
                font: noteFont,
                style: PrintStyle.paragraphStyle(spacingAfter: 6)
            ))
        }

        guard let prompt = step.prompt else {
            let text = String(localized: "Dieser Prompt wurde auf einem anderen Gerät gelöscht.")
            result.append(detailLine(text))
            return result
        }
        if options.includesDetails {
            result.append(detailLine(details(of: prompt)))
        }
        result.append(PrintContentRenderer.render(prompt.content, format: prompt.format, options: options))
        return result
    }

    private static func title(_ string: String) -> NSAttributedString {
        let font = PrintStyle.titleFont
        return PrintStyle.paragraph(
            PrintStyle.text(string, font: font),
            font: font,
            style: PrintStyle.paragraphStyle(spacingAfter: 4)
        )
    }

    private static func detailLine(_ string: String) -> NSAttributedString {
        let font = PrintStyle.detailFont
        return PrintStyle.paragraph(
            PrintStyle.text(string, font: font, color: PrintStyle.secondaryColor),
            font: font,
            style: PrintStyle.paragraphStyle(spacingAfter: 8)
        )
    }
}
#endif
