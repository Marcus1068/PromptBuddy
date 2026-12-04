//
//  PrintAccessoryController.swift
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
import SwiftUI

/// Adds the PromptBuddy options to the Print panel and tells it when the preview has to be redrawn.
@MainActor
final class PrintAccessoryController: NSViewController, NSPrintPanelAccessorizing {
    /// Counts the changes of the options. The Print panel watches it and then redraws its preview.
    @objc dynamic private(set) var revision = 0

    private let options: PrintOptions
    private let showsStepOption: Bool

    init(options: PrintOptions, showsStepOption: Bool) {
        self.options = options
        self.showsStepOption = showsStepOption
        super.init(nibName: nil, bundle: nil)
        title = "PromptBuddy"
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func loadView() {
        let rootView = PrintAccessoryView(options: options, showsStepOption: showsStepOption)
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.setFrameSize(hostingView.fittingSize)
        view = hostingView
    }

    /// Call after the options changed and the printout was laid out again.
    func optionsDidChange() {
        willChangeValue(forKey: "localizedSummaryItems")
        revision += 1
        didChangeValue(forKey: "localizedSummaryItems")
    }

    // MARK: - NSPrintPanelAccessorizing

    func localizedSummaryItems() -> [[NSPrintPanel.AccessorySummaryKey: String]] {
        var items = [
            summary(String(localized: "Details drucken"), options.includesDetails),
            summary(String(localized: "Platzhalter hervorheben"), options.highlightsPlaceholders)
        ]
        if showsStepOption {
            items.append(summary(String(localized: "Jeden Schritt auf neuer Seite"), options.startsStepsOnNewPage))
        }
        return items
    }

    func keyPathsForValuesAffectingPreview() -> Set<String> {
        ["revision"]
    }

    private func summary(_ name: String, _ isOn: Bool) -> [NSPrintPanel.AccessorySummaryKey: String] {
        [.itemName: name, .itemDescription: isOn ? String(localized: "Ein") : String(localized: "Aus")]
    }
}
#endif
