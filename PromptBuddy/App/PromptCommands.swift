//
//  PromptCommands.swift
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

/// Menu bar commands for the library window.
struct PromptCommands: Commands {
    let library: LibraryModel
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("Neuer Prompt") {
                showMainWindow()
                library.createPrompt()
            }
            .keyboardShortcut("n")

            Button("Neuer Prompt aus Zwischenablage") {
                showMainWindow()
                library.createPromptFromClipboard()
            }
            .keyboardShortcut("v", modifiers: [.command, .shift])

            Button("Neuer Ablauf") {
                showMainWindow()
                library.createSequence()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])

            Divider()

            Button("Importieren …") {
                showMainWindow()
                library.isImporterPresented = true
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])

            Button("Alle Prompts exportieren …") {
                showMainWindow()
                library.exportAllPrompts()
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])

            Divider()

            Button("Backup erstellen …") {
                showMainWindow()
                library.createBackup()
            }
            .keyboardShortcut("b", modifiers: [.command, .option])

            Button("Backup wiederherstellen …") {
                showMainWindow()
                library.isBackupRestorePresented = true
            }
        }

        CommandGroup(replacing: .printItem) {
            let sequence = library.printableSequence

            #if os(macOS)
            Button("Seite einrichten …") {
                PrintController.showPageSetup()
            }
            .keyboardShortcut("p", modifiers: [.command, .shift])
            #endif

            Button(sequence == nil ? String(localized: "Prompt drucken …") : String(localized: "Ablauf drucken …")) {
                if let document = library.printableDocument {
                    PrintController.printDocument(document)
                }
            }
            .keyboardShortcut("p")
            .disabled(sequence == nil && library.detailPrompt == nil)
        }

        CommandMenu("Prompt") {
            let prompt = library.detailPrompt

            Button("Kopieren") {
                if let prompt { library.copy(prompt) }
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(prompt == nil)

            Button("Als Codeblock kopieren") {
                if let prompt { library.copyAsCodeBlock(prompt) }
            }
            .keyboardShortcut("c", modifiers: [.command, .option, .shift])
            .disabled(prompt == nil)

            Button(
                prompt?.isFavorite == true
                    ? String(localized: "Aus Favoriten entfernen")
                    : String(localized: "Zu Favoriten hinzufügen")
            ) {
                if let prompt { library.toggleFavorite(prompt) }
            }
            .keyboardShortcut("d")
            .disabled(prompt == nil)

            Button("Duplizieren") {
                if let prompt { library.duplicate(prompt) }
            }
            .disabled(prompt == nil)

            Button("Exportieren …") {
                if let prompt { library.export([prompt]) }
            }
            .disabled(prompt == nil)

            Button("Versionsverlauf …") {
                library.historyPrompt = prompt
            }
            .keyboardShortcut("y", modifiers: [.command, .option])
            .disabled(prompt == nil || prompt?.isTrashed == true)

            if library.assistant.isAvailable {
                Button("Prompt verbessern …") {
                    library.improvementPrompt = prompt
                }
                .disabled(prompt == nil || prompt?.isTrashed == true || prompt?.format.isCode == true
                    || prompt?.content.isEmpty == true)
            }

            Divider()

            if prompt?.isTrashed == true {
                Button("Wiederherstellen") {
                    if let prompt { library.restoreFromTrash(prompt) }
                }
                Button("Endgültig löschen …") {
                    library.requestDeletion(of: prompt)
                }
            } else {
                Button("In den Papierkorb") {
                    library.requestDeletion(of: prompt)
                }
                .disabled(prompt == nil)
            }
        }

        CommandGroup(after: .sidebar) {
            Button(
                library.showsInspector
                    ? String(localized: "Informationen ausblenden")
                    : String(localized: "Informationen einblenden")
            ) {
                library.showsInspector.toggle()
            }
            .keyboardShortcut("i", modifiers: [.command, .option])
        }
    }

    /// Brings the library window to the front on the Mac. iPhone and iPad always show it.
    private func showMainWindow() {
        #if os(macOS)
        openWindow(id: WindowID.main)
        #endif
    }
}
