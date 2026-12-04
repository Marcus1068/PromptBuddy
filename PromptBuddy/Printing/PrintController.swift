//
//  PrintController.swift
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

/// Shows the standard Print and Page Setup panels of macOS for prompts and sequences.
@MainActor
enum PrintController {
    /// Opens the Print panel for `document`, with its preview and the PromptBuddy options, as a sheet on the front
    /// window. From there it can be printed or saved as PDF.
    static func printDocument(_ document: PrintDocument) {
        let options = PrintOptions()
        let view = PrintableTextView(document: document, options: options.layoutOptions)
        let accessory = PrintAccessoryController(options: options, showsStepOption: document.hasSteps)
        options.onChange = { [weak view, weak accessory, weak options] in
            guard let options else { return }
            view?.update(options: options.layoutOptions)
            accessory?.optionsDidChange()
        }

        let operation = NSPrintOperation(view: view, printInfo: printInfo())
        operation.jobTitle = document.title
        operation.showsPrintPanel = true
        operation.showsProgressPanel = true
        operation.printPanel.options.formUnion([
            .showsCopies, .showsPageRange, .showsPaperSize, .showsOrientation, .showsScaling, .showsPreview
        ])
        operation.printPanel.addAccessoryController(accessory)

        if let window = frontWindow {
            operation.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
        } else {
            operation.run()
        }
    }

    /// Opens Page Setup for paper size and orientation. The choice applies to everything printed afterwards.
    static func showPageSetup() {
        let pageLayout = NSPageLayout()
        if let window = frontWindow {
            pageLayout.beginSheet(using: .shared, on: window, completionHandler: nil)
        } else {
            pageLayout.runModal(with: .shared)
        }
    }

    /// The page setup chosen by the user, with the layout a printout needs: text from the top left of the page,
    /// and headers and footers on unless turned off in the Print panel.
    private static func printInfo() -> NSPrintInfo {
        let info = NSPrintInfo.shared.copy() as? NSPrintInfo ?? NSPrintInfo()
        info.isHorizontallyCentered = false
        info.isVerticallyCentered = false
        info.horizontalPagination = .clip
        info.verticalPagination = .automatic
        info.dictionary()[NSPrintInfo.AttributeKey.headerAndFooter] = true
        return info
    }

    private static var frontWindow: NSWindow? {
        NSApp.keyWindow ?? NSApp.mainWindow
    }
}
#endif
