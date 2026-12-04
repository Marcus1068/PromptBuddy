//
//  RootView.swift
//  PromptBuddyiOS
//

import SwiftData
import SwiftUI

/// The library plus the sheets that are separate windows on the Mac.
struct RootView: View {
    @Environment(AppPresentationState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        LibraryView()
            .sheet(isPresented: $appState.showsSettings) {
                SettingsSheet()
            }
            .sheet(isPresented: $appState.showsAbout) {
                AboutSheet()
            }
    }
}

#Preview {
    let container = PreviewSampleData.makeContainer()
    RootView()
        .environment(LibraryModel(modelContext: container.mainContext))
        .environment(CloudSyncMonitor(usesCloudKit: false))
        .environment(AppPresentationState())
        .themedWindow()
        .environment(ThemeStore())
        .modelContainer(container)
}

#Preview("Editor") {
    let container = PreviewSampleData.makeContainer()
    let prompts = (try? container.mainContext.fetch(FetchDescriptor<Prompt>(sortBy: [SortDescriptor(\.title)]))) ?? []
    NavigationStack {
        if let prompt = prompts.first {
            PromptEditorView(prompt: prompt)
        }
    }
    .environment(LibraryModel(modelContext: container.mainContext))
    .themedWindow()
    .environment(ThemeStore())
    .modelContainer(container)
}
