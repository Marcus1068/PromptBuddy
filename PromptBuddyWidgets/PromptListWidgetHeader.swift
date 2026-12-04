//
//  PromptListWidgetHeader.swift
//  PromptBuddyWidgets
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

/// The title of the prompts widget: which prompts it shows.
struct PromptListWidgetHeader: View {
    let source: WidgetPromptSource
    let tagName: String?

    var body: some View {
        Group {
            switch source {
            case .favorites:
                Label("Favoriten", systemImage: "star")
            case .recentlyUsed:
                Label("Zuletzt verwendet", systemImage: "clock")
            case .tag:
                if let tagName {
                    Label(tagName, systemImage: "tag")
                } else {
                    Label("Tag", systemImage: "tag")
                }
            }
        }
        .font(.caption)
        .bold()
        .lineLimit(1)
        .foregroundStyle(.tint)
    }
}
