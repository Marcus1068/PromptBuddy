//
//  AboutLinkButtons.swift
//  PromptBuddy
//

import SwiftUI

/// The links to the project and its issue tracker in the About window.
struct AboutLinkButtons: View {
    var body: some View {
        Link(destination: AppInfo.projectURL) {
            Label("Projekt auf GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                .lineLimit(1)
        }
        .help(AppInfo.projectURL.absoluteString)

        Link(destination: AppInfo.issuesURL) {
            Label("Fehler melden", systemImage: "ladybug")
                .lineLimit(1)
        }
        .help(AppInfo.issuesURL.absoluteString)
    }
}
