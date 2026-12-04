//
//  LibraryModel+Printing.swift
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

extension LibraryModel {
    /// The sequence that "Print" prints: the one shown in the sequence view. Otherwise it prints the shown prompt.
    var printableSequence: PromptSequence? {
        guard case .sequence(let id) = sidebarSelection else { return nil }
        return sequence(with: id)
    }

    /// What "Print" in the File menu prints: the shown sequence, or else the prompt in the editor.
    var printableDocument: PrintDocument? {
        if let sequence = printableSequence {
            return PrintDocument(sequence: sequence)
        }
        return detailPrompt.map { PrintDocument(prompt: $0) }
    }
}
