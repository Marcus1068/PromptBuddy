//
//  LibraryView.swift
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
import UniformTypeIdentifiers

/// The main window: sidebar, list of prompts or steps, and the editor.
struct LibraryView: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \PromptTag.name) private var tags: [PromptTag]

    var body: some View {
        @Bindable var library = library

        // Each column draws the theme gradient. The detail column leaves it to the editor, whose inspector would
        // cover it.
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 190, ideal: 230)
                .themedColumnBackground()
        } content: {
            LibraryContentView()
                .navigationSplitViewColumnWidth(min: 280, ideal: 340)
                .themedColumnBackground()
        } detail: {
            PromptDetailView()
        }
        .background {
            if ScreenshotMode.isActive {
                #if DEBUG
                if let scene = ScreenshotMode.scene {
                    ScreenshotDirector(scene: scene)
                }
                #endif
            } else {
                WidgetSnapshotUpdater()
                SpotlightIndexUpdater()
                SamplePromptInstaller()
            }
            // Not on a column: on iPhone only the column on screen exists, and backups start from the sidebar there.
            Color.clear
                .backupPanels()
        }
        .searchable(
            text: $library.searchText,
            tokens: $library.searchTokens,
            suggestedTokens: .constant(suggestedTokens),
            prompt: "Prompts durchsuchen"
        ) { tag in
            Label(tag.name, systemImage: "tag")
        }
        .fileImporter(
            isPresented: $library.isImporterPresented,
            allowedContentTypes: PromptImporter.importableTypes,
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                library.importFiles(at: urls)
            case .failure(let error):
                library.alertMessage = error.localizedDescription
            }
        }
        .fileExporter(
            isPresented: isExporting,
            document: library.exportRequest?.document,
            contentType: library.exportRequest?.contentType ?? .plainText,
            defaultFilename: library.exportRequest?.defaultFilename
        ) { result in
            if case .failure(let error) = result {
                library.alertMessage = error.localizedDescription
            }
            library.exportRequest = nil
        }
        .sheet(item: $library.fillRequest) { request in
            PlaceholderFillSheet(prompt: request.prompt, action: request.action)
        }
        .sheet(item: $library.runningSequence) { sequence in
            SequenceRunnerSheet(sequence: sequence)
        }
        .sheet(item: $library.historyPrompt) { prompt in
            RevisionHistorySheet(prompt: prompt)
        }
        .sheet(item: $library.smartFolderDraft) { folder in
            SmartFolderEditorSheet(folder: folder)
        }
        .sheet(item: $library.improvementPrompt) { prompt in
            PromptImprovementSheet(prompt: prompt, assistant: library.assistant)
        }
        .confirmationDialog(
            "Prompt endgültig löschen?",
            isPresented: isConfirmingDeletion,
            presenting: library.promptPendingDeletion
        ) { prompt in
            Button("Endgültig löschen", role: .destructive) {
                library.delete(prompt)
            }
        } message: { prompt in
            Text(
                """
                „\(prompt.displayTitle)“ wird auf allen deinen Geräten gelöscht, mit seinem Versionsverlauf \
                und aus allen Abläufen. Das lässt sich nicht widerrufen.
                """
            )
        }
        .confirmationDialog("Papierkorb leeren?", isPresented: $library.isConfirmingEmptyTrash) {
            Button("Papierkorb leeren", role: .destructive) {
                library.emptyTrash()
            }
        } message: {
            Text("Alle Prompts im Papierkorb werden auf allen deinen Geräten endgültig gelöscht.")
        }
        .alert("PromptBuddy", isPresented: isShowingAlert, presenting: library.alertMessage) { _ in
            Button("OK") {}
        } message: { message in
            Text(message)
        }
        .task {
            library.purgeExpiredTrash()
            library.mergeDuplicateTags()
            if !ScreenshotMode.isActive { library.applyWidgetUsage() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                library.purgeExpiredTrash()
                library.mergeDuplicateTags()
                if !ScreenshotMode.isActive { library.applyWidgetUsage() }
            }
        }
        .onOpenURL { url in
            library.handle(url)
        }
    }

    /// Tags suggested as search tokens while typing.
    private var suggestedTokens: [PromptTag] {
        let query = TagNameNormalizer.normalize(library.searchText)
        guard !query.isEmpty else { return [] }
        return tags.filter { tag in
            !library.searchTokens.contains(tag) && tag.name.localizedStandardContains(query)
        }
    }

    private var isExporting: Binding<Bool> {
        Binding {
            library.exportRequest != nil
        } set: { isPresented in
            if !isPresented { library.exportRequest = nil }
        }
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding {
            library.promptPendingDeletion != nil
        } set: { isPresented in
            if !isPresented { library.promptPendingDeletion = nil }
        }
    }

    private var isShowingAlert: Binding<Bool> {
        Binding {
            library.alertMessage != nil
        } set: { isPresented in
            if !isPresented { library.alertMessage = nil }
        }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    LibraryView()
        .environment(LibraryModel(modelContext: container.mainContext))
        .environment(CloudSyncMonitor(usesCloudKit: false))
        .themedWindow()
        .environment(ThemeStore())
        .modelContainer(container)
}
