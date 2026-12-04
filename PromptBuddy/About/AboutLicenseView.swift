//
//  AboutLicenseView.swift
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

/// The license notice in the About window: PromptBuddy is free software under the GNU GPL, without any warranty.
struct AboutLicenseView: View {
    var body: some View {
        VStack {
            Text("""
                PromptBuddy ist freie Software unter der GNU General Public License, \
                Version 3 oder später, und wird ohne jede Gewährleistung bereitgestellt.
                """)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Link("GNU General Public License lesen", destination: AppInfo.licenseURL)
                .help(AppInfo.licenseURL.absoluteString)
        }
        .font(.caption)
        .foregroundStyle(.tertiary)
    }
}
