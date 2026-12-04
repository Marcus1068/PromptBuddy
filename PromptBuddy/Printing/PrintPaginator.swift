//
//  PrintPaginator.swift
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

import CoreGraphics

/// Splits a laid-out printout into pages. A page ends before the first line that doesn't fit, so no line is cut in
/// half, and before a line that should start a new page.
nonisolated enum PrintPaginator {
    /// The part of the printout on each page, from top to bottom.
    static func pages(for lines: [PrintLineFragment], pageHeight: CGFloat, width: CGFloat) -> [CGRect] {
        guard pageHeight > 0, let bottom = lines.map(\.maxY).max() else {
            return [CGRect(x: 0, y: 0, width: width, height: 1)]
        }
        var pages: [CGRect] = []
        var top: CGFloat = 0

        func endPage(at bottom: CGFloat) {
            pages.append(CGRect(x: 0, y: top, width: width, height: bottom - top))
            top = bottom
        }

        for line in lines {
            if line.startsNewPage, line.minY > top {
                endPage(at: line.minY)
            }
            // A line taller than a page, such as a huge heading, is cut where the page ends.
            while line.maxY - top > pageHeight {
                endPage(at: line.minY > top ? line.minY : top + pageHeight)
            }
        }
        endPage(at: max(bottom, top + 1))
        return pages
    }
}
