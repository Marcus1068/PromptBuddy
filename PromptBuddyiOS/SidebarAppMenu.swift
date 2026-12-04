//
//  SidebarAppMenu.swift
//  PromptBuddyiOS
//

import SwiftUI

/// Opens Settings and About from the sidebar, since iPhone and iPad have no app menu like the Mac.
struct SidebarAppMenu: View {
    /// Optional, so shared previews of the sidebar work without the app's state.
    @Environment(AppPresentationState.self) private var appState: AppPresentationState?

    var body: some View {
        if let appState {
            menu(appState)
        }
    }

    private func menu(_ appState: AppPresentationState) -> some View {
        Menu("Mehr", systemImage: "ellipsis.circle") {
            Button("Einstellungen …", systemImage: "gearshape") {
                appState.showsSettings = true
            }
            Button("Über PromptBuddy", systemImage: "info.circle") {
                appState.showsAbout = true
            }
        }
        .labelStyle(.iconOnly)
    }
}
