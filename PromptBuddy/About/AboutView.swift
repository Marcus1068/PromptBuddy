//
//  AboutView.swift
//  PromptBuddy
//

import SwiftUI

/// The About window: app icon, version, author and links to the project on GitHub.
struct AboutView: View {
    @Environment(ThemeStore.self) private var themeStore
    private let info = AppInfo.current

    var body: some View {
        VStack {
            AppIconImage()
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

            Text("Deine Prompts – gesammelt, geordnet und auf allen Geräten griffbereit.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical)

            AboutAuthorView()

            // Side by side where there's room, stacked on narrow iPhone screens.
            ViewThatFits(in: .horizontal) {
                HStack {
                    AboutLinkButtons()
                }
                VStack {
                    AboutLinkButtons()
                }
            }
            .buttonStyle(.glass)
            .padding(.vertical)

            Text(AppInfo.copyright(currentYear: Calendar.current.component(.year, from: .now)))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .padding()
        .macFixedWidth(400)
        // On iPhone and iPad the sheet draws the background, so it fills the whole sheet.
        .macBackground {
            ThemeBackground(palette: themeStore.palette, opacity: BackgroundIntensity.vivid.opacity)
        }
    }
}

#Preview {
    AboutView()
        .environment(ThemeStore())
}
