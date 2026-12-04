//
//  PromptCommands.swift
//  PromptBuddy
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
                openWindow(id: WindowID.main)
                library.createPrompt()
            }
            .keyboardShortcut("n")

            Button("Neuer Prompt aus Zwischenablage") {
                openWindow(id: WindowID.main)
                library.createPromptFromClipboard()
            }
            .keyboardShortcut("v", modifiers: [.command, .shift])

            Button("Neuer Ablauf") {
                openWindow(id: WindowID.main)
                library.createSequence()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])

            Divider()

            Button("Importieren …") {
                openWindow(id: WindowID.main)
                library.isImporterPresented = true
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])

            Button("Alle Prompts exportieren …") {
                openWindow(id: WindowID.main)
                library.exportAllPrompts()
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])

            Divider()

            Button("Backup erstellen …") {
                openWindow(id: WindowID.main)
                library.createBackup()
            }
            .keyboardShortcut("b", modifiers: [.command, .option])

            Button("Backup wiederherstellen …") {
                openWindow(id: WindowID.main)
                library.isBackupRestorePresented = true
            }
        }

        CommandMenu("Prompt") {
            let prompt = library.detailPrompt

            Button("Kopieren") {
                if let prompt { library.copy(prompt) }
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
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

            Divider()

            Button("Löschen …") {
                library.promptPendingDeletion = prompt
            }
            .disabled(prompt == nil)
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
}
