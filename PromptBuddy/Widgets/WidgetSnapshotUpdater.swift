//
//  WidgetSnapshotUpdater.swift
//  PromptBuddy
//

import OSLog
import SwiftData
import SwiftUI
import WidgetKit

/// Keeps the widget snapshot up to date. It has no visible content; place it in the background of the main view.
/// Changes are collected for a moment, so typing in the editor doesn't reload the widgets on every key press.
struct WidgetSnapshotUpdater: View {
    @Query private var prompts: [Prompt]

    private static let logger = Logger(subsystem: "de.marcus-deuss.PromptBuddy", category: "WidgetSnapshot")

    var body: some View {
        let snapshot = WidgetSnapshotBuilder.snapshot(from: prompts)
        Color.clear
            .accessibilityHidden(true)
            .task(id: snapshot) {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
                save(snapshot)
            }
    }

    private func save(_ snapshot: WidgetSnapshot) {
        guard snapshot != WidgetSnapshot.load() else { return }
        do {
            try snapshot.save()
            WidgetCenter.shared.reloadAllTimelines()
            ControlCenter.shared.reloadAllControls()
        } catch {
            Self.logger.error("Could not save widget snapshot: \(error.localizedDescription, privacy: .public)")
        }
    }
}
