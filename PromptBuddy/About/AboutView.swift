//
//  AboutView.swift
//  PromptBuddy
//

import AppKit
import SwiftUI

/// The About window: app icon, version, author and links to the project on GitHub.
struct AboutView: View {
    @Environment(ThemeStore.self) private var themeStore
    private let info = AppInfo.current

    var body: some View {
        VStack {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 128, height: 128)
                .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                .accessibilityHidden(true)

            Text(info.name)
                .font(.largeTitle)
                .bold()

            Text(info.versionDescription)
                .font(.callout)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .textSelection(.enabled)

            Text("Deine Prompts – gesammelt, geordnet und auf allen Macs griffbereit.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical)

            AboutAuthorView()

            HStack {
                Link(destination: AppInfo.projectURL) {
                    Label("Projekt auf GitHub", systemImage: "chevron.left.forwardslash.chevron.right")
                }
                .help(AppInfo.projectURL.absoluteString)

                Link(destination: AppInfo.issuesURL) {
                    Label("Fehler melden", systemImage: "ladybug")
                }
                .help(AppInfo.issuesURL.absoluteString)
            }
            .buttonStyle(.glass)
            .padding(.vertical)

            Text(AppInfo.copyright(currentYear: Calendar.current.component(.year, from: .now)))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .padding()
        .frame(width: 400)
        .background {
            ThemeBackground(palette: themeStore.palette, opacity: BackgroundIntensity.vivid.opacity)
        }
    }
}

#Preview {
    AboutView()
        .environment(ThemeStore())
}
