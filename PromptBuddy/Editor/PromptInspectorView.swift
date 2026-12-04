//
//  PromptInspectorView.swift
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

/// The inspector of the editor.
///
/// On iPhone the inspector appears as a sheet, which gets a title, a Done button and the theme background there.
/// The sheet hides a navigation bar, so the title and button are a header of their own.
/// On iPad and the Mac it's a column beside the editor.
struct PromptInspectorView: View {
    @Environment(LibraryModel.self) private var library
    let prompt: Prompt
    /// Whether the inspector is shown as a sheet. It's read by the editor, because inside the inspector the size class
    /// is regular even when it appears as a sheet on iPhone.
    let isSheet: Bool

    var body: some View {
        if isSheet {
            PromptInspectorForm(prompt: prompt)
                .themedBackground()
                .safeAreaInset(edge: .top) {
                    InspectorSheetHeader {
                        library.showsInspector = false
                    }
                }
        } else {
            PromptInspectorForm(prompt: prompt)
        }
    }
}
