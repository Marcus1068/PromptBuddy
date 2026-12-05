//
//  PrintControllerIOS.swift
//  PromptBuddyiOS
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

import UIKit

/// Shows the system print dialog of iPhone and iPad for prompts and sequences, with its page preview, printer choice
/// and "Save to Files" as PDF. The layout options are set in Settings under Print.
///
/// SwiftUI has no print dialog, so this uses UIKit's `UIPrintInteractionController`.
@MainActor
enum PrintController {
    /// Margins of the printed page in points: 2 cm at every edge.
    private static let pageMargin: CGFloat = 57

    static func printDocument(_ document: PrintDocument) {
        let info = UIPrintInfo.printInfo()
        info.jobName = document.title
        info.outputType = .general

        let insets = UIEdgeInsets(top: pageMargin, left: pageMargin, bottom: pageMargin, right: pageMargin)
        let formatters = PrintHTMLBuilder.pages(for: document, options: PrintOptions().layoutOptions).map { page in
            let formatter = UIMarkupTextPrintFormatter(markupText: page)
            formatter.perPageContentInsets = insets
            return formatter
        }
        let renderer = PrintPageRenderer(formatters: formatters)

        let controller = UIPrintInteractionController.shared
        controller.printInfo = info
        controller.printPageRenderer = renderer
        controller.present(animated: true)
    }
}
