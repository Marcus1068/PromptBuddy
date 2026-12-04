//
//  TagSidebarRow.swift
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

import SwiftData
import SwiftUI

/// A tag in the sidebar, in its color and with its number of prompts.
struct TagSidebarRow: View {
    let tag: PromptTag

    var body: some View {
        Label {
            Text(tag.name)
        } icon: {
            Image(systemName: "tag.fill")
                .foregroundStyle(tag.color.color)
        }
        .badge(tag.promptCount)
    }
}
