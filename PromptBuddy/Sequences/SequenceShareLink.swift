//
//  SequenceShareLink.swift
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

import SwiftUI

/// Shares a sequence with its prompts as a ZIP file, by AirDrop, Mail or Messages. The receiver imports it.
struct SequenceShareLink: View {
    let sequence: PromptSequence

    var body: some View {
        ShareLink(
            "Teilen …",
            item: SequenceShareFile(sequence: sequence),
            preview: SharePreview(sequence.displayName)
        )
        .disabled((sequence.steps ?? []).isEmpty)
        .help("Ablauf mit seinen Prompts als Datei teilen, etwa per AirDrop")
    }
}
