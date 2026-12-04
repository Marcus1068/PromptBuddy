//
//  BackupPanelsModifier.swift
//  PromptBuddy
//

import SwiftUI
import UniformTypeIdentifiers

/// The save and open panels for backups.
///
/// They live in their own modifier because a view can't reliably host two `fileImporter`s or
/// `fileExporter`s, and the library window already uses one of each for prompt files.
struct BackupPanelsModifier: ViewModifier {
    @Environment(LibraryModel.self) private var library

    func body(content: Content) -> some View {
        @Bindable var library = library

        content
            .fileExporter(
                isPresented: isSavingBackup,
                document: library.backupRequest?.document,
                contentType: .zip,
                defaultFilename: library.backupRequest?.defaultFilename
            ) { result in
                library.finishBackup(result)
            }
            .fileImporter(
                isPresented: $library.isBackupRestorePresented,
                allowedContentTypes: [.zip]
            ) { result in
                switch result {
                case .success(let url):
                    library.restoreBackup(from: url)
                case .failure(let error):
                    library.alertMessage = error.localizedDescription
                }
            }
    }

    private var isSavingBackup: Binding<Bool> {
        Binding {
            library.backupRequest != nil
        } set: { isPresented in
            if !isPresented { library.backupRequest = nil }
        }
    }
}

extension View {
    /// Adds the panels for saving and restoring backups.
    func backupPanels() -> some View {
        modifier(BackupPanelsModifier())
    }
}
