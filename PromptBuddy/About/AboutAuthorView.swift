//
//  AboutAuthorView.swift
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

/// The author line in the About window.
struct AboutAuthorView: View {
    var body: some View {
        VStack {
            Text("Entwickelt von")
                .font(.caption)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            Text(AppInfo.author)
                .font(.title3)
                .bold()
            #if os(iOS)
            Text("Mit SwiftUI, SwiftData und CloudKit für iPad und iPhone gebaut")
                .font(.caption)
                .foregroundStyle(.secondary)
            #else
            Text("Mit SwiftUI, SwiftData und CloudKit für macOS gebaut")
                .font(.caption)
                .foregroundStyle(.secondary)
            #endif
        }
        .padding()
        .frame(maxWidth: .infinity)
        .glassEffect(in: .rect(cornerRadius: 16))
    }
}
