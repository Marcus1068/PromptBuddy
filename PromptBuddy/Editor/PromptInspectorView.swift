//
//  PromptInspectorView.swift
//  PromptBuddy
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
