//
//  SamplePromptInstaller.swift
//  PromptBuddy
//

import SwiftData
import SwiftUI

/// Adds the sample prompts to a new library and merges sample copies from two devices.
/// It has no visible content; place it in the background of the main view.
struct SamplePromptInstaller: View {
    /// How long to wait for iCloud before deciding the library is empty, for example when offline.
    private static let importTimeout = Duration.seconds(15)

    @Environment(LibraryModel.self) private var library
    @Environment(CloudSyncMonitor.self) private var syncMonitor
    @Query private var prompts: [Prompt]

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .task(id: syncMonitor.hasCompletedFirstImport) {
                // The unit test host shares the app's settings; it must not mark the samples as checked.
                guard !PersistenceController.isRunningTests else { return }
                // Wait for the prompts already in iCloud, so a second device doesn't add the samples again.
                if !syncMonitor.hasCompletedFirstImport {
                    do {
                        try await Task.sleep(for: Self.importTimeout)
                    } catch {
                        return
                    }
                }
                library.installSamplePromptsIfNeeded()
            }
            .task(id: sampleCopyCount) {
                library.removeDuplicateSamplePrompts()
            }
    }

    private var sampleCopyCount: Int {
        let sampleIDs = SamplePrompt.identifiers
        return prompts.count { $0.uuid.map(sampleIDs.contains) ?? false }
    }
}
