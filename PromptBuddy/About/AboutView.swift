//
//  AboutView.swift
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

            AboutLicenseView()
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
