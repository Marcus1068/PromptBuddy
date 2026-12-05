//
//  PlaceholderFillSheet.swift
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

import SwiftData
import SwiftUI

/// Asks for placeholder values next to a live preview, then copies or shares the filled-in prompt.
struct PlaceholderFillSheet: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.dismiss) private var dismiss
    let prompt: Prompt
    let action: PlaceholderFillAction
    @State private var model: PlaceholderFillModel
    @State private var sharedVia: String?

    init(prompt: Prompt, action: PlaceholderFillAction) {
        self.prompt = prompt
        self.action = action
        _model = State(initialValue: PlaceholderFillModel(text: prompt.expandedContent))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Side by side where there's room (Mac, iPad), stacked on iPhone.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    PlaceholderFillForm(model: model, showsPreview: false)
                        .frame(width: 340)
                    Divider()
                    PlaceholderFillPreview(model: model)
                }
                .frame(minWidth: 640)

                PlaceholderFillForm(model: model, showsPreview: true)
            }

            Divider()

            PlaceholderFillBar(
                status: statusText,
                isWarning: sharedVia == nil && (!model.isComplete || !model.namesWithInvalidURL.isEmpty),
                hasShared: sharedVia != nil,
                prefersSharing: action == .share,
                shareText: model.filledText,
                shareSubject: prompt.displayTitle,
                onCancel: { dismiss() },
                onCopy: copy,
                onShared: recordShare
            )
        }
        .themedBackground()
        .macMinimumSize(width: 760, height: 440)
        .navigationTitle(prompt.displayTitle)
        .onAppear {
            model.applyInitialValues(remembered: library.rememberedPlaceholderValues(for: model.names))
        }
    }

    private var statusText: String {
        if let sharedVia {
            return String(localized: "Geteilt über \(sharedVia).")
        }
        if let name = model.namesWithInvalidURL.first {
            return String(localized: "„\(name)“ ist keine gültige Adresse.")
        }
        if !model.isComplete {
            return String(localized: "Leere Platzhalter bleiben im Text stehen.")
        }
        return ""
    }

    private func copy() {
        Clipboard.copy(model.filledText)
        library.recordUse(of: prompt, values: model.values, remember: model.remembersValues)
        dismiss()
    }

    private func recordShare(via serviceName: String?) {
        library.recordUse(of: prompt, values: model.values, remember: model.remembersValues)
        sharedVia = serviceName
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    let prompt = Prompt(
        title: "Server aufsetzen",
        content: "My ISO is at <path>.\nInstall Ubuntu {{Version}} and open <website URL>.\n<rules>Keep this.</rules>"
    )
    PlaceholderFillSheet(prompt: prompt, action: .share)
        .environment(LibraryModel(modelContext: container.mainContext))
        .environment(ThemeStore())
        .modelContainer(container)
}
