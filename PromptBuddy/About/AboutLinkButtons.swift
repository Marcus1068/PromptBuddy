//
//  AboutLinkButtons.swift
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
