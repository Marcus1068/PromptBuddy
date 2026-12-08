//
//  PromptFormatPicker.swift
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

/// Markdown, Text or Code, and for code a menu with the language.
struct PromptFormatPicker: View {
    @Bindable var prompt: Prompt
    /// The language chosen last, so switching back to Code restores it.
    @AppStorage("editor.lastCodeFormat") private var lastCodeFormat = PromptFormat.swift

    var body: some View {
        HStack {
            Picker("Format", selection: kind) {
                ForEach(PromptFormatKind.allCases) { kind in
                    Text(kind.displayName).tag(kind)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()

            if prompt.format.isCode {
                Picker("Sprache", selection: language) {
                    ForEach(PromptFormat.codeFormats) { format in
                        Text(format.displayName).tag(format)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .fixedSize()
            }
        }
    }

    private var kind: Binding<PromptFormatKind> {
        Binding {
            PromptFormatKind(prompt.format)
        } set: { newKind in
            guard newKind != PromptFormatKind(prompt.format) else { return }
            prompt.format = newKind.format(lastCodeFormat: lastCodeFormat)
        }
    }

    private var language: Binding<PromptFormat> {
        Binding {
            prompt.format
        } set: { newFormat in
            prompt.format = newFormat
            lastCodeFormat = newFormat
        }
    }
}
