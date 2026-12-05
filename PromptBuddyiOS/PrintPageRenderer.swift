//
//  PrintPageRenderer.swift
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

/// Prints several print formatters one after the other, each starting on a new page. Places them again whenever the
/// print dialog asks for the page count, for example after the paper size changed.
///
/// The dialog asks on a background thread, where no formatter may be created, so they are made beforehand.
nonisolated final class PrintPageRenderer: UIPrintPageRenderer {
    private let formatters: [UIPrintFormatter]

    init(formatters: [UIPrintFormatter]) {
        self.formatters = formatters
        super.init()
    }

    /// Adds the formatters one at a time and lets UIKit count the pages so far, which it does safely on the print
    /// dialog's background thread. Each formatter then starts on the page after them.
    override var numberOfPages: Int {
        printFormatters = nil
        var nextPage = 0
        for formatter in formatters {
            addPrintFormatter(formatter, startingAtPageAt: nextPage)
            nextPage = max(super.numberOfPages, nextPage + 1)
        }
        return nextPage
    }
}
